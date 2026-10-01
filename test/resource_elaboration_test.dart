import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:slide_book/internals/ai/models/ai_cancellation.dart';
import 'package:slide_book/internals/ai/models/ai_message.dart';
import 'package:slide_book/internals/ai/providers/ai_provider.dart';
import 'package:slide_book/internals/ai/stores/ai_chat_provider_store.dart';
import 'package:slide_book/internals/course/elaboration_html.dart';
import 'package:slide_book/internals/course/models/elaboration_block.dart';
import 'package:slide_book/internals/course/models/lesson.dart';
import 'package:slide_book/internals/course/models/resource.dart';
import 'package:slide_book/internals/course/models/resource_elaboration.dart';
import 'package:slide_book/internals/course/repositories/lesson_repository.dart';
import 'package:slide_book/internals/course/services/resource_elaborator.dart';
import 'package:slide_book/internals/course/storage/resource_file_storage.dart';
import 'package:slide_book/internals/course/stores/elaboration_store.dart';
import 'package:slide_book/internals/course/stores/lesson_store.dart';
import 'package:slide_book/internals/course/stores/resources_directory_store.dart';
import 'package:slide_book/internals/database/app_database.dart';
import 'package:slide_book/internals/settings/models/app_settings.dart';
import 'package:slide_book/internals/settings/repositories/settings_repository.dart';
import 'package:slide_book/internals/settings/stores/settings_store.dart';
import 'package:slide_book/internals/shared/theme/app_colors.dart';
import 'package:slide_book/internals/storage/local_storage.dart';

/// Replies with scripted answers in order, recording every call. A reply
/// can be a [Completer] to hold the call open until the test completes it.
class _FakeProvider implements AiChatProvider {
  _FakeProvider(this.replies);

  final List<Object> replies;
  final calls = <({List<AiMessage> messages, String? systemPrompt})>[];

  @override
  String get id => 'fake';

  @override
  Future<String> sendMessage(
    List<AiMessage> messages, {
    String? systemPrompt,
    bool jsonOutput = false,
    AiCancellation? cancellation,
  }) async {
    calls.add((messages: messages, systemPrompt: systemPrompt));
    final reply = replies.removeAt(0);
    final text = reply is Completer<String> ? await reply.future : reply as String;
    cancellation?.throwIfCancelled();
    return text;
  }
}

class _FakeFileStorage implements ResourceFileStorage {
  @override
  Future<Uint8List?> readFile(Resource resource) async => Uint8List.fromList([1, 2, 3]);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoDatabase implements AppDatabase {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Keeps lessons in memory instead of a database.
class _MemoryLessonRepository extends LessonRepository {
  _MemoryLessonRepository(this._lessons) : super(_NoDatabase());

  final List<Lesson> _lessons;
  int saves = 0;

  @override
  List<Lesson> get lessons => _lessons;

  @override
  Future<void> saveLesson(Lesson lesson) async => saves++;
}

String _outline(List<String> titles) => jsonEncode({
  'sections': [for (final t in titles) {'title': t, 'brief': 'About $t'}],
});

String _section(String text) => jsonEncode({
  'blocks': [
    {'type': 'markdown', 'markdown': text},
    {'type': 'exercise', 'title': 'Try it', 'html': '<p>$text</p>'},
  ],
});

void main() {
  group('ResourceElaborator parsing', () {
    test('decodes a JSON object wrapped in code fences and prose', () {
      final json = ResourceElaborator.decodeJsonObject(
        'Sure!\n```json\n{"sections": []}\n```',
      );
      expect(json, {'sections': []});
      expect(ResourceElaborator.decodeJsonObject('no json here'), isNull);
    });

    test('skips malformed blocks but keeps valid ones', () {
      final blocks = ResourceElaborator.parseSection({
        'blocks': [
          {'type': 'markdown', 'markdown': 'Hi'},
          {'type': 'visualization'},
          {'type': 'unknown', 'html': '<p></p>'},
          {'type': 'visualization', 'title': 'Plot', 'html': '<canvas></canvas>'},
        ],
      });
      expect(blocks, hasLength(2));
      expect(blocks[1], isA<VisualizationBlock>());
    });

    test('rejects an outline without sections', () {
      expect(
        () => ResourceElaborator.parseOutline({'sections': []}),
        throwsA(isA<ElaborationFormatException>()),
      );
    });

    test('asks once more when the reply is not JSON', () async {
      final provider = _FakeProvider(['oops, not json', _outline(['A'])]);
      final sections = await ResourceElaborator(provider).outline(
        source: ResourceElaborator.attachmentFor(
          Resource('r', 'notes.pdf', ResourceType.pdf, '/x/notes.pdf'),
          Uint8List(0),
        ),
        language: 'Italian',
      );
      expect(sections.single.title, 'A');
      expect(provider.calls, hasLength(2));
      expect(provider.calls.first.systemPrompt, contains('Italian'));
      expect(provider.calls.last.messages[1].content, 'oops, not json');
    });
  });

  group('ElaborationStore', () {
    late Lesson lesson;
    late Resource resource;
    late _MemoryLessonRepository repository;

    Future<ProviderContainer> makeContainer(
      _FakeProvider provider, {
      int parallelRequests = 1,
    }) async {
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorage.create();
      await SettingsRepository(storage).saveSettings(
        AppSettings(
          apiKey: 'key',
          outputLanguage: 'Italian',
          parallelRequests: parallelRequests,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          localStorageProvider.overrideWithValue(storage),
          lessonRepositoryProvider.overrideWithValue(repository),
          resourceFileStorageProvider.overrideWithValue(_FakeFileStorage()),
          aiChatProviderProvider.overrideWithValue(provider),
        ],
      );
      addTearDown(container.dispose);
      container.read(lessonStoreProvider);
      return container;
    }

    setUp(() {
      resource = Resource(
        'r1',
        'notes.pdf',
        ResourceType.pdf,
        '/x/notes.pdf',
        status: ResourceStatus.processing,
      );
      lesson = Lesson('l1', 'c1', 'Lexing', DateTime(2026), [resource]);
      repository = _MemoryLessonRepository([lesson]);
    });

    test('plans the lesson, then writes every section', () async {
      final provider = _FakeProvider([
        _outline(['Intro', 'Details']),
        _section('one'),
        _section('two'),
      ]);
      final container = await makeContainer(provider);

      await container.read(elaborationStoreProvider.notifier).start(lesson, resource);

      expect(resource.status, ResourceStatus.ready);
      final elaboration = resource.elaboration!;
      expect(elaboration.language, 'Italian');
      expect(elaboration.isComplete, isTrue);
      expect((elaboration.sections[1].blocks!.first as MarkdownBlock).markdown, 'two');
      expect(container.read(elaborationStoreProvider), isEmpty);
      expect(repository.saves, greaterThanOrEqualTo(4));
    });

    test('stop keeps finished sections and continue writes the rest', () async {
      final held = Completer<String>();
      final provider = _FakeProvider([_outline(['Intro', 'Details']), _section('one'), held]);
      final container = await makeContainer(provider);
      final store = container.read(elaborationStoreProvider.notifier);

      final run = store.start(lesson, resource);
      while (provider.calls.length < 3) {
        await Future<void>.delayed(Duration.zero);
      }
      final progress = container.read(elaborationStoreProvider)['r1']!;
      expect(progress.totalSteps, 3);
      expect(progress.completedSteps, 2);

      store.stop('r1');
      held.complete(_section('ignored'));
      await run;

      expect(resource.status, ResourceStatus.stopped);
      expect(resource.elaboration!.generatedCount, 1);

      provider.replies.add(_section('two'));
      await store.start(lesson, resource);

      expect(resource.status, ResourceStatus.ready);
      expect(provider.calls, hasLength(4), reason: 'the outline is not redone');
      expect((resource.elaboration!.sections[1].blocks!.first as MarkdownBlock).markdown, 'two');
    });

    test('writes up to the configured number of sections at once', () async {
      final held = [for (var i = 0; i < 4; i++) Completer<String>()];
      final provider = _FakeProvider([_outline(['A', 'B', 'C', 'D']), ...held]);
      final container = await makeContainer(provider, parallelRequests: 3);

      final run = container.read(elaborationStoreProvider.notifier).start(lesson, resource);
      while (provider.calls.length < 4) {
        await Future<void>.delayed(Duration.zero);
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(provider.calls, hasLength(4), reason: 'outline + 3 in flight, the 4th waits');
      expect(container.read(elaborationStoreProvider)['r1']!.concurrency, 3);

      held[0].complete(_section('a'));
      while (provider.calls.length < 5) {
        await Future<void>.delayed(Duration.zero);
      }
      for (final c in held.skip(1)) {
        c.complete(_section('x'));
      }
      await run;

      expect(resource.status, ResourceStatus.ready);
      expect(resource.elaboration!.isComplete, isTrue);
    });

    test('a failing section is reported once the others have finished', () async {
      final provider = _FakeProvider([_outline(['A', 'B']), 'not json', 'still not json', _section('b')]);
      final container = await makeContainer(provider, parallelRequests: 2);
      await container.read(elaborationStoreProvider.notifier).start(lesson, resource);

      expect(resource.status, ResourceStatus.error);
    });

    test('a failure is reported on the resource', () async {
      final provider = _FakeProvider([]);
      final container = await makeContainer(provider);
      await container.read(elaborationStoreProvider.notifier).start(lesson, resource);

      expect(resource.status, ResourceStatus.error);
      expect(resource.error, isNotNull);
      expect(resource.canContinue, isTrue);
    });
  });

  test('describeError explains a rejected API key', () {
    expect(
      ElaborationStore.describeError(AiProviderException('x', 'nope', statusCode: 401)),
      contains('API key'),
    );
  });

  test('a resource saved mid-run loads as stopped', () {
    final resource = Resource.fromJson({
      'id': 'r',
      'name': 'n',
      'type': 'pdf',
      'source': 's',
      'status': 'processing',
    });
    expect(resource.status, ResourceStatus.stopped);
  });

  group('ElaborationHtml', () {
    final elaboration = ResourceElaboration(
      language: 'English',
      sections: [
        ElaborationSection(
          title: 'Sums <1>',
          brief: '',
          blocks: const [
            MarkdownBlock(r'We have $a_1 * b_2$ and **bold**.'),
            VisualizationBlock(title: 'Plot', html: '<script>draw()</script>'),
            ExerciseBlock(title: 'Ex', html: '<b>exercise</b>'),
          ],
        ),
        ElaborationSection(title: 'Later', brief: ''),
      ],
    );

    test('summary keeps math intact and sandboxes visualizations', () {
      final html = ElaborationHtml.summary(elaboration, AppColors.light);
      expect(html, contains(r'$a_1 * b_2$'));
      expect(html, contains('<strong>bold</strong>'));
      expect(html, contains('Sums &lt;1&gt;'));
      expect(html, contains('sandbox="allow-scripts"'));
      expect(html, contains('draw()'));
      expect(html, isNot(contains('<b>exercise</b>')));
      expect(html, contains('hasn’t been written yet'));
      expect(html, contains('Content-Security-Policy'));
    });

    test('exercises only include sections with exercises', () {
      expect(ElaborationHtml.hasExercises(elaboration), isTrue);
      final html = ElaborationHtml.exercises(elaboration, AppColors.dark);
      expect(html, contains('exercise'));
      expect(html, isNot(contains('Later')));
    });
  });

  test('settings round-trip and fall back on unknown values', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorage.create();
    final container = ProviderContainer(
      overrides: [localStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);

    expect(container.read(settingsStoreProvider).hasApiKey, isFalse);
    expect(container.read(aiChatProviderProvider), isNull);

    await container.read(settingsStoreProvider.notifier).save(
      const AppSettings(provider: AiProviderKind.gemini, apiKey: 'k', outputLanguage: 'Italian'),
    );
    final reloaded = SettingsRepository(storage).getSettings();
    expect(reloaded.provider, AiProviderKind.gemini);
    expect(reloaded.outputLanguage, 'Italian');
    expect(container.read(aiChatProviderProvider)?.id, 'gemini');

    await container.read(settingsStoreProvider.notifier).save(
      const AppSettings(provider: AiProviderKind.claudeCode),
    );
    expect(container.read(aiChatProviderProvider)?.id, 'claude-code',
        reason: 'Claude Code needs no API key');

    expect(
      AppSettings.fromJson({'provider': 'nope', 'outputLanguage': 'Klingon'}).outputLanguage,
      'English',
    );
  });
}
