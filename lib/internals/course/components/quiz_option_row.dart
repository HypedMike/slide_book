import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';

/// A single selectable multiple-choice option in the quiz, with
/// selected/correct/incorrect states once the answer is revealed.
class QuizOptionRow extends StatelessWidget {
  const QuizOptionRow({
    super.key,
    required this.text,
    required this.selected,
    required this.revealed,
    required this.correct,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final bool revealed;
  final bool correct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final colors = ref.watch(appColorsProvider);
        final showCheck = revealed && correct;
        final showCross = revealed && selected && !correct;
        final ring = showCheck
            ? colors.statusPositive
            : showCross
                ? colors.statusNegative
                : colors.lineNeutral;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.r10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: selected && !revealed ? colors.fillNormal : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.r10),
                  border: Border.all(color: ring),
                ),
                child: Row(
                  children: [
                    DSRadioDot(checked: selected),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: dsText(weight: FontWeight.w500, size: 14.5, height: 1.5, color: colors.labelNormal),
                      ),
                    ),
                    if (showCheck) Icon(Icons.check_circle, size: 18, color: colors.statusPositive),
                    if (showCross) Icon(Icons.cancel, size: 18, color: colors.statusNegative),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
