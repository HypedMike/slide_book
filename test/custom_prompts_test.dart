import 'package:flutter_test/flutter_test.dart';
import 'package:slide_book/internals/ai/models/prompt_kind.dart';
import 'package:slide_book/internals/course/models/resource_elaboration.dart';
import 'package:slide_book/internals/course/services/elaboration_prompts.dart';
import 'package:slide_book/internals/settings/models/app_settings.dart';

void main() {
  group('ElaborationPrompts', () {
    test('every default template contains its documented placeholders', () {
      for (final kind in PromptKind.values) {
        final text = ElaborationPrompts.defaultTemplate(kind);
        for (final name in kind.placeholders) {
          expect(text, contains('{{$name}}'), reason: '${kind.name} / $name');
        }
      }
    });

    test('renders placeholders in one pass and leaves unknown ones', () {
      expect(
        ElaborationPrompts.render('{{a}} {{b}} {{c}}', {'a': '{{b}}', 'b': 'x'}),
        '{{b}} x {{c}}',
      );
    });

    test('uses a custom template instead of the default', () {
      expect(
        ElaborationPrompts.outlineSystemPrompt('Italian', template: 'Write in {{language}}'),
        'Write in Italian',
      );
      expect(ElaborationPrompts.outlineSystemPrompt('Italian'), contains('Italian'));
    });

    test('section request fills the plan and section', () {
      final elaboration = ResourceElaboration(
        language: 'English',
        sections: [ElaborationSection(title: 'A', brief: 'a'), ElaborationSection(title: 'B', brief: 'b')],
      );
      final text = ElaborationPrompts.sectionUserPrompt('notes.pdf', elaboration, 1);
      expect(text, contains('"notes.pdf"'));
      expect(text, contains('section 2: "B"'));
      expect(text, isNot(contains('{{')));
    });
  });

  group('AppSettings prompts', () {
    test('round-trips custom prompts and ignores blank ones', () {
      final settings = const AppSettings().copyWith(
        prompts: {PromptKind.outlineUser: 'Plan {{resourceName}}', PromptKind.sectionUser: '  '},
      );
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.promptFor(PromptKind.outlineUser), 'Plan {{resourceName}}');
      expect(restored.promptFor(PromptKind.sectionUser), isNull);
      expect(restored.promptFor(PromptKind.outlineSystem), isNull);
    });

    test('parallel requests default to 3, round-trip and stay in range', () {
      expect(const AppSettings().parallelRequests, 3);
      expect(AppSettings.fromJson(const AppSettings(parallelRequests: 5).toJson()).parallelRequests, 5);
      expect(AppSettings.fromJson({'parallelRequests': 99}).parallelRequests, maxParallelRequests);
      expect(AppSettings.fromJson({'parallelRequests': 0}).parallelRequests, minParallelRequests);
      expect(AppSettings.fromJson({}).parallelRequests, 3);
    });
  });
}
