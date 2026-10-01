/// Live progress of one resource's elaboration run. Not persisted: it only
/// exists while the run is in progress.
///
/// A run has `1 + sections` steps: the outline, then one per section.
/// Sections are written up to [concurrency] at a time.
class ElaborationProgress {
  const ElaborationProgress({
    required this.startedAt,
    required this.currentStep,
    this.totalSteps,
    this.completedSteps = 0,
    this.sectionDurations = const [],
    this.stopping = false,
    this.concurrency = 1,
  });

  final DateTime startedAt;

  /// What is being generated right now, e.g. `Planning the lesson`.
  final String currentStep;

  /// `null` until the outline is known.
  final int? totalSteps;
  final int completedSteps;

  /// How long each section generated in this run took, used to estimate
  /// the time left.
  final List<Duration> sectionDurations;

  /// Whether the user asked to stop and the run is winding down.
  final bool stopping;

  /// How many sections are written at the same time.
  final int concurrency;

  /// Share of steps done, from 0 to 1. `null` while the total is unknown.
  double? get fraction {
    final total = totalSteps;
    if (total == null || total == 0) return null;
    return completedSteps / total;
  }

  /// Average section time multiplied by the sections left. `null` until a
  /// section has been timed.
  Duration? get estimatedRemaining {
    final total = totalSteps;
    if (total == null || sectionDurations.isEmpty) return null;
    final average =
        sectionDurations.reduce((a, b) => a + b) ~/ sectionDurations.length;
    return (average * (total - completedSteps)) ~/ concurrency;
  }

  ElaborationProgress copyWith({
    String? currentStep,
    int? totalSteps,
    int? completedSteps,
    List<Duration>? sectionDurations,
    bool? stopping,
    int? concurrency,
  }) {
    return ElaborationProgress(
      startedAt: startedAt,
      currentStep: currentStep ?? this.currentStep,
      totalSteps: totalSteps ?? this.totalSteps,
      completedSteps: completedSteps ?? this.completedSteps,
      sectionDurations: sectionDurations ?? this.sectionDurations,
      stopping: stopping ?? this.stopping,
      concurrency: concurrency ?? this.concurrency,
    );
  }
}
