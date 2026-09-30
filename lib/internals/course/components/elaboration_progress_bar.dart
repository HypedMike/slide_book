import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/elaboration_progress.dart';

/// Progress of a running elaboration: the current step, a progress bar,
/// elapsed/estimated time, and a Stop button.
class ElaborationProgressBar extends ConsumerStatefulWidget {
  const ElaborationProgressBar({
    super.key,
    required this.progress,
    required this.onStop,
  });

  final ElaborationProgress progress;
  final VoidCallback onStop;

  @override
  ConsumerState<ElaborationProgressBar> createState() => _ElaborationProgressBarState();
}

class _ElaborationProgressBarState extends ConsumerState<ElaborationProgressBar> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    // Keeps the elapsed time counting between progress updates.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    final progress = widget.progress;
    final elapsed = DateTime.now().difference(progress.startedAt);
    final remaining = progress.estimatedRemaining;
    final total = progress.totalSteps;

    final details = [
      if (total != null) 'Step ${(progress.completedSteps + 1).clamp(1, total)} of $total',
      '${_formatDuration(elapsed)} elapsed',
      if (remaining != null) 'about ${_formatRemaining(remaining)} left',
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: colors.fillAlternative,
        borderRadius: BorderRadius.circular(AppRadius.r8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  progress.stopping ? 'Stopping…' : progress.currentStep,
                  overflow: TextOverflow.ellipsis,
                  style: dsText(weight: FontWeight.w600, size: 12.5, color: colors.labelNormal),
                ),
              ),
              const SizedBox(width: 8),
              DSTextButton(
                label: 'Stop',
                leadingIcon: Icons.stop_circle_outlined,
                small: true,
                onPressed: progress.stopping ? null : widget.onStop,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: progress.fraction,
              minHeight: 4,
              color: colors.primaryNormal,
              backgroundColor: colors.fillNormal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            details,
            style: dsText(weight: FontWeight.w500, size: 12, color: colors.labelAlternative),
          ),
        ],
      ),
    );
  }

  static String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  static String _formatRemaining(Duration d) {
    if (d.inSeconds < 60) return '${d.inSeconds} s';
    return '${(d.inSeconds / 60).ceil()} min';
  }
}
