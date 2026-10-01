import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/models/ai_cancellation.dart';
import '../../ai/models/prompt_kind.dart';
import '../../ai/providers/ai_provider.dart';
import '../../ai/stores/ai_chat_provider_store.dart';
import '../../settings/stores/settings_store.dart';
import '../models/elaboration_progress.dart';
import '../models/lesson.dart';
import '../models/resource.dart';
import '../models/resource_elaboration.dart';
import '../services/resource_elaborator.dart';
import 'lesson_store.dart';
import 'resources_directory_store.dart';

/// Runs AI elaborations of resources in the background and exposes their
/// live progress, keyed by resource id. A resource has an entry only while
/// its run is in progress.
///
/// Runs live here rather than in a widget so they keep going when the user
/// navigates away from the lesson. Every step is saved to the lesson as
/// soon as it finishes, so a stopped or failed run can be continued with
/// [start], which only generates what is missing.
class ElaborationStore extends Notifier<Map<String, ElaborationProgress>> {
  final _cancellations = <String, AiCancellation>{};

  @override
  Map<String, ElaborationProgress> build() => const {};

  bool isRunning(String resourceId) => state.containsKey(resourceId);

  /// Elaborates [resource] (which belongs to [lesson]), picking up where a
  /// previous run left off. Does nothing if it is already running.
  Future<void> start(Lesson lesson, Resource resource) async {
    if (isRunning(resource.id)) return;
    final cancellation = AiCancellation();
    _cancellations[resource.id] = cancellation;
    _setProgress(
      resource.id,
      ElaborationProgress(
        startedAt: DateTime.now(),
        currentStep: 'Preparing',
      ),
    );

    try {
      resource
        ..status = ResourceStatus.processing
        ..error = null;
      await _save(lesson, resource);
      await _run(lesson, resource, cancellation);
      resource.status = ResourceStatus.ready;
    } on AiCancelledException {
      resource.status = ResourceStatus.stopped;
    } catch (e) {
      resource
        ..status = ResourceStatus.error
        ..error = describeError(e);
    } finally {
      cancellation.client.close();
      _cancellations.remove(resource.id);
      state = {...state}..remove(resource.id);
    }
    await _save(lesson, resource);
  }

  /// Asks the run for [resourceId] to stop. Sections already generated are
  /// kept.
  void stop(String resourceId) {
    final progress = state[resourceId];
    if (progress == null) return;
    _cancellations[resourceId]?.cancel();
    _setProgress(resourceId, progress.copyWith(stopping: true));
  }

  Future<void> _run(
    Lesson lesson,
    Resource resource,
    AiCancellation cancellation,
  ) async {
    if (!resource.isFile) {
      throw const ElaborationUnavailableException(
        'Links can’t be elaborated yet.',
      );
    }
    final provider = ref.read(aiChatProviderProvider);
    if (provider == null) {
      throw const ElaborationUnavailableException(
        'Add an API key in Settings first.',
      );
    }
    final bytes = await ref.read(resourceFileStorageProvider)?.readFile(resource);
    if (bytes == null) {
      throw const ElaborationUnavailableException('The file couldn’t be found.');
    }
    cancellation.throwIfCancelled();

    final settings = ref.read(settingsStoreProvider);
    final elaborator = ResourceElaborator(
      provider,
      prompts: {
        for (final kind in PromptKind.values)
          if (settings.promptFor(kind) case final prompt?) kind: prompt,
      },
    );
    final source = ResourceElaborator.attachmentFor(resource, bytes);

    var elaboration = resource.elaboration;
    if (elaboration == null || elaboration.sections.isEmpty) {
      _updateProgress(resource.id, (p) => p.copyWith(currentStep: 'Planning the lesson'));
      final language = settings.outputLanguage;
      final sections = await elaborator.outline(
        source: source,
        language: language,
        cancellation: cancellation,
      );
      elaboration = ResourceElaboration(language: language, sections: sections);
      resource.elaboration = elaboration;
      await _save(lesson, resource);
    }

    final total = 1 + elaboration.sections.length;
    _updateProgress(
      resource.id,
      (p) => p.copyWith(
        totalSteps: total,
        completedSteps: 1 + elaboration!.generatedCount,
      ),
    );

    for (final (index, section) in elaboration.sections.indexed) {
      if (section.isGenerated) continue;
      cancellation.throwIfCancelled();
      _updateProgress(
        resource.id,
        (p) => p.copyWith(
          currentStep:
              'Writing section ${index + 1} of ${elaboration!.sections.length}: ${section.title}',
        ),
      );
      final sectionStart = DateTime.now();
      section.blocks = await elaborator.section(
        source: source,
        elaboration: elaboration,
        index: index,
        cancellation: cancellation,
      );
      final took = DateTime.now().difference(sectionStart);
      await _save(lesson, resource);
      _updateProgress(
        resource.id,
        (p) => p.copyWith(
          completedSteps: p.completedSteps + 1,
          sectionDurations: [...p.sectionDurations, took],
        ),
      );
    }
  }

  /// Persists [lesson], unless it or [resource] was deleted meanwhile (in
  /// which case the run is cancelled rather than resurrecting them).
  Future<void> _save(Lesson lesson, Resource resource) async {
    final lessonExists = ref.read(lessonStoreProvider).any((l) => l.id == lesson.id);
    if (!lessonExists || !lesson.resources.contains(resource)) {
      _cancellations[resource.id]?.cancel();
      return;
    }
    await ref.read(lessonStoreProvider.notifier).saveLesson(lesson);
  }

  void _setProgress(String resourceId, ElaborationProgress progress) {
    state = {...state, resourceId: progress};
  }

  void _updateProgress(
    String resourceId,
    ElaborationProgress Function(ElaborationProgress) update,
  ) {
    final progress = state[resourceId];
    if (progress != null) _setProgress(resourceId, update(progress));
  }

  /// A short, user-facing explanation of why a run failed.
  static String describeError(Object error) {
    return switch (error) {
      ElaborationUnavailableException(:final message) => message,
      ElaborationFormatException(:final message) => '$message.',
      AiProviderException(statusCode: 401 || 403) =>
        'The API key was rejected. Check it in Settings.',
      AiProviderException(statusCode: 429) =>
        'Rate limit or quota reached. Try again later.',
      AiProviderException(:final statusCode, :final message) =>
        'AI request failed${statusCode != null ? ' ($statusCode)' : ''}: ${_truncate(message)}',
      _ => _truncate(error.toString()),
    };
  }

  static String _truncate(String text) =>
      text.length <= 300 ? text : '${text.substring(0, 300)}…';
}

/// Thrown when a run can't start for a reason the user must fix first.
class ElaborationUnavailableException implements Exception {
  const ElaborationUnavailableException(this.message);
  final String message;

  @override
  String toString() => message;
}

final elaborationStoreProvider =
    NotifierProvider<ElaborationStore, Map<String, ElaborationProgress>>(
      ElaborationStore.new,
    );
