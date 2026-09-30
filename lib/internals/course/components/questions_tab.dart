import 'package:flutter/material.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_tokens.dart';
import '../models/lesson.dart';

/// The AI-generated quiz questions tab in `AiPanel`, or an empty-state
/// message before any resource has produced a quiz.
class QuestionsTab extends StatelessWidget {
  const QuestionsTab({
    super.key,
    required this.lesson,
    required this.colors,
    required this.revealed,
    required this.onReveal,
  });

  final Lesson lesson;
  final AppColors colors;
  final Set<String> revealed;
  final ValueChanged<String> onReveal;

  @override
  Widget build(BuildContext context) {
    if (lesson.quiz.isEmpty) {
      return Text(
        'No questions yet — upload a resource to generate a quiz.',
        style: dsText(weight: FontWeight.w500, size: 14, color: colors.labelAssistive),
      );
    }
    return Column(
      children: [
        for (final q in lesson.quiz)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: colors.lineNeutral),
              borderRadius: BorderRadius.circular(AppRadius.r10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        q.text,
                        style: dsText(weight: FontWeight.w600, size: 14, height: 1.5, color: colors.labelStrong),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ContentBadge(label: q.isMultipleChoice ? 'Multiple choice' : 'Open'),
                  ],
                ),
                if (q.isMultipleChoice)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final opt in q.options)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              opt,
                              style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelAlternative),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (revealed.contains(q.id))
                  Container(
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: colors.fillAlternative,
                      borderRadius: BorderRadius.circular(AppRadius.r8),
                    ),
                    child: Text(
                      q.explanation,
                      style: dsText(weight: FontWeight.w500, size: 13, height: 1.6, color: colors.labelNormal),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: DSTextButton(
                      label: 'Reveal answer',
                      small: true,
                      onPressed: () => onReveal(q.id),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
