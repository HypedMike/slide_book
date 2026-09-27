import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/state/navigation_store.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/quiz_question.dart';
import '../stores/course_store.dart';

enum _Mark { known, review }

/// Question-by-question quiz session with a recap screen — `isQuiz` in the
/// design.
class QuizView extends ConsumerStatefulWidget {
  const QuizView({super.key});

  @override
  ConsumerState<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends ConsumerState<QuizView> {
  int _index = 0;
  bool _revealed = false;
  int? _selected;
  final Map<String, _Mark> _marks = {};

  void _restart() => setState(() {
        _index = 0;
        _revealed = false;
        _selected = null;
        _marks.clear();
      });

  void _advance(List<QuizQuestion> questions, _Mark mark) => setState(() {
        _marks[questions[_index].id] = mark;
        _index++;
        _revealed = false;
        _selected = null;
      });

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    final lesson = ref.watch(selectedLessonProvider);
    final questions = lesson?.quiz ?? const [];
    if (lesson == null || questions.isEmpty) return const SizedBox.shrink();

    final done = _index >= questions.length;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
      child: Center(
        child: done
            ? _buildRecap(colors, questions)
            : _buildActive(colors, questions, lesson.name),
      ),
    );
  }

  Widget _buildActive(AppColors colors, List<QuizQuestion> questions, String lessonName) {
    final question = questions[_index];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lessonName,
                style: dsText(weight: FontWeight.w600, size: 13, color: colors.labelAlternative),
              ),
              Text(
                'Question ${_index + 1} of ${questions.length}',
                style: dsText(weight: FontWeight.w600, size: 13, color: colors.labelAlternative),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: _index / questions.length,
              minHeight: 6,
              backgroundColor: colors.fillNormal,
              color: colors.primaryNormal,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              border: Border.all(color: colors.lineNeutral),
              borderRadius: BorderRadius.circular(AppRadius.r16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.text,
                  style: dsText(weight: FontWeight.w700, size: 19, height: 1.5, color: colors.labelStrong),
                ),
                const SizedBox(height: 18),
                if (question.isMultipleChoice)
                  Column(
                    children: [
                      for (var i = 0; i < question.options.length; i++)
                        _OptionRow(
                          text: question.options[i],
                          selected: _selected == i,
                          revealed: _revealed,
                          correct: question.correctOptionIndex == i,
                          onTap: _revealed ? null : () => setState(() => _selected = i),
                        ),
                    ],
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.lineNeutral),
                      borderRadius: BorderRadius.circular(AppRadius.r10),
                    ),
                    child: Text(
                      'Think through your answer, then reveal the explanation.',
                      style: dsText(weight: FontWeight.w500, size: 14, height: 1.6, color: colors.labelAssistive),
                    ),
                  ),
                if (_revealed)
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: colors.fillAlternative,
                      borderRadius: BorderRadius.circular(AppRadius.r10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(Icons.info, size: 18, color: colors.primaryNormal),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            question.explanation,
                            style: dsText(weight: FontWeight.w500, size: 13.5, height: 1.6, color: colors.labelNormal),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!_revealed)
                      DSButton(
                        label: 'Reveal answer',
                        outlined: true,
                        onPressed: () => setState(() => _revealed = true),
                      )
                    else ...[
                      DSButton(
                        label: 'Mark to review',
                        outlined: true,
                        onPressed: () => _advance(questions, _Mark.review),
                      ),
                      const SizedBox(width: 10),
                      DSButton(
                        label: 'Mark as known',
                        onPressed: () => _advance(questions, _Mark.known),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecap(AppColors colors, List<QuizQuestion> questions) {
    final known = _marks.values.where((m) => m == _Mark.known).length;
    final review = _marks.values.where((m) => m == _Mark.review).length;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        children: [
          Icon(Icons.check_circle, size: 40, color: colors.statusPositive),
          const SizedBox(height: 12),
          Text(
            'Session complete',
            style: dsText(weight: FontWeight.w700, size: 22, height: 1.4, color: colors.labelStrong),
          ),
          const SizedBox(height: 4),
          Text(
            '$known known · $review to review',
            style: dsText(weight: FontWeight.w500, size: 14, color: colors.labelAlternative),
          ),
          const SizedBox(height: 20),
          Column(
            children: [
              for (final q in questions)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.lineNeutral),
                    borderRadius: BorderRadius.circular(AppRadius.r10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        switch (_marks[q.id]) {
                          _Mark.known => Icons.check_circle,
                          _Mark.review => Icons.error,
                          null => Icons.schedule,
                        },
                        size: 16,
                        color: switch (_marks[q.id]) {
                          _Mark.known => colors.statusPositive,
                          _Mark.review => colors.statusCautionary,
                          null => colors.labelAssistive,
                        },
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          q.text,
                          style: dsText(weight: FontWeight.w500, size: 13.5, height: 1.5, color: colors.labelNormal),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DSButton(label: 'Restart', outlined: true, onPressed: _restart),
              const SizedBox(width: 10),
              DSButton(
                label: 'Back to lesson',
                onPressed: () => ref.read(navigationStoreProvider.notifier).goLesson(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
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
