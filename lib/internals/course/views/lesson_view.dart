import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/state/navigation_store.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../date_format.dart';
import '../models/lesson.dart';
import '../models/resource.dart';
import '../models/summary_block.dart';
import '../stores/course_store.dart';
import '../stores/lesson_store.dart';
import '../stores/resources_directory_store.dart';

enum _AiTab { summary, questions }

/// The lesson workspace: uploaded resources, AI summary/questions, and a
/// PDF preview — `isLesson` in the design.
class LessonView extends ConsumerStatefulWidget {
  const LessonView({super.key});

  @override
  ConsumerState<LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends ConsumerState<LessonView> {
  _AiTab _tab = _AiTab.summary;
  final Set<String> _revealed = {};

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    final course = ref.watch(selectedCourseProvider);
    final lesson = ref.watch(selectedLessonProvider);
    if (course == null || lesson == null) return const SizedBox.shrink();
    final lessonNumber =
        ref.watch(lessonsForCourseProvider(course.id)).indexOf(lesson) + 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${course.name} · Lesson $lessonNumber',
                      style: dsText(weight: FontWeight.w600, size: 12.5, color: colors.labelAlternative),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      lesson.name,
                      style: dsText(
                        weight: FontWeight.w700,
                        size: 24,
                        height: 1.3,
                        trackingEm: -0.023,
                        color: colors.labelStrong,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatLongDate(lesson.date),
                      style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelAssistive),
                    ),
                  ],
                ),
              ),
              DSButton(
                label: 'Start quiz',
                leadingIcon: Icons.auto_awesome,
                onPressed: lesson.quiz.isEmpty
                    ? null
                    : () => ref.read(navigationStoreProvider.notifier).goQuiz(),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        _ResourcesPanel(lesson: lesson),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 420,
                          child: _AiPanel(
                            lesson: lesson,
                            tab: _tab,
                            onTab: _setTab,
                            revealed: _revealed,
                            onReveal: _toggleReveal,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const _PdfPreviewPanel(),
                      ],
                    ),
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 300, child: _ResourcesPanel(lesson: lesson)),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(color: colors.lineNeutral),
                            right: BorderSide(color: colors.lineNeutral),
                          ),
                        ),
                        child: _AiPanel(
                          lesson: lesson,
                          tab: _tab,
                          onTab: _setTab,
                          revealed: _revealed,
                          onReveal: _toggleReveal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    const SizedBox(width: 260, child: _PdfPreviewPanel()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _setTab(_AiTab tab) => setState(() => _tab = tab);

  void _toggleReveal(String id) => setState(() {
        if (!_revealed.add(id)) _revealed.remove(id);
      });
}

class _ResourcesPanel extends ConsumerStatefulWidget {
  const _ResourcesPanel({required this.lesson});

  final Lesson lesson;

  @override
  ConsumerState<_ResourcesPanel> createState() => _ResourcesPanelState();
}

class _ResourcesPanelState extends ConsumerState<_ResourcesPanel> {
  static const _allowedExtensions = ['pdf', 'png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp'];

  bool _adding = false;

  Future<void> _addResource() async {
    setState(() => _adding = true);
    try {
      var storage = ref.read(resourceFileStorageProvider);
      if (storage == null) {
        // Desktop/mobile: no folder chosen yet for saving resource files.
        await ref.read(resourcesDirectoryStoreProvider.notifier).pickDirectory();
        storage = ref.read(resourceFileStorageProvider);
        if (storage == null) return;
      }

      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
        withData: true,
      );
      final file = picked?.files.isEmpty ?? true ? null : picked!.files.first;
      if (file == null || file.bytes == null) return;

      final resource = await storage.saveFile(widget.lesson.id, file.name, file.bytes!);
      resource.status = ResourceStatus.ready;
      widget.lesson.addResource(resource);
      await ref.read(lessonStoreProvider.notifier).saveLesson(widget.lesson);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Couldn’t add resource: $e')));
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    final lesson = widget.lesson;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Resources',
                style: dsText(weight: FontWeight.w600, size: 15, height: 1.3, color: colors.labelStrong),
              ),
            ),
            const DSIconButton(icon: Icons.refresh, size: 20),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: DSButton(
            label: 'Add resource',
            leadingIcon: Icons.add,
            onPressed: _adding ? null : _addResource,
          ),
        ),
        const SizedBox(height: 12),
        if (lesson.resources.isEmpty)
          Text(
            'No resources uploaded yet.',
            style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelAssistive),
          )
        else
          Expanded(
            child: ListView.separated(
              itemCount: lesson.resources.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) => _ResourceCard(resource: lesson.resources[i]),
            ),
          ),
      ],
    );
  }
}

class _ResourceCard extends ConsumerWidget {
  const _ResourceCard({required this.resource});

  final Resource resource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final (label, color) = switch (resource.status) {
      ResourceStatus.ready => ('Ready', colors.statusPositive),
      ResourceStatus.processing => ('Processing…', colors.labelAlternative),
      ResourceStatus.error => ('Couldn’t process this file', colors.statusNegative),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: colors.lineNeutral),
        borderRadius: BorderRadius.circular(AppRadius.r10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              resource.type == ResourceType.link ? Icons.link : Icons.description_outlined,
              size: 18,
              color: colors.labelAlternative,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.name,
                  overflow: TextOverflow.ellipsis,
                  style: dsText(weight: FontWeight.w600, size: 13, color: colors.labelStrong),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (resource.status == ResourceStatus.processing) ...[
                      const DSLoading(size: 13),
                      const SizedBox(width: 6),
                    ],
                    Text(label, style: dsText(weight: FontWeight.w600, size: 12, color: color)),
                    if (resource.status == ResourceStatus.error) ...[
                      const SizedBox(width: 6),
                      const DSTextButton(label: 'Retry', small: true),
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
}

class _AiPanel extends ConsumerWidget {
  const _AiPanel({
    required this.lesson,
    required this.tab,
    required this.onTab,
    required this.revealed,
    required this.onReveal,
  });

  final Lesson lesson;
  final _AiTab tab;
  final ValueChanged<_AiTab> onTab;
  final Set<String> revealed;
  final ValueChanged<String> onReveal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final processing = lesson.resources.any((r) => r.status == ResourceStatus.processing);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DSTabBar<_AiTab>(
          items: const [(_AiTab.summary, 'Summary'), (_AiTab.questions, 'Questions')],
          value: tab,
          onChanged: onTab,
        ),
        if (processing)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: colors.fillAlternative,
              borderRadius: BorderRadius.circular(AppRadius.r8),
            ),
            child: Row(
              children: [
                const DSLoading(size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Regenerating as remaining resources finish processing.',
                    style: dsText(weight: FontWeight.w500, size: 12.5, color: colors.labelAlternative),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: tab == _AiTab.summary
                ? _SummaryTab(lesson: lesson, colors: colors)
                : _QuestionsTab(
                    lesson: lesson,
                    colors: colors,
                    revealed: revealed,
                    onReveal: onReveal,
                  ),
          ),
        ),
      ],
    );
  }
}

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({required this.lesson, required this.colors});

  final Lesson lesson;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    if (lesson.summary.isEmpty) {
      return Text(
        'No summary yet — upload a resource to generate one.',
        style: dsText(weight: FontWeight.w500, size: 14, color: colors.labelAssistive),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in lesson.summary) _SummaryBlockWidget(block: block, colors: colors),
      ],
    );
  }
}

class _SummaryBlockWidget extends StatelessWidget {
  const _SummaryBlockWidget({required this.block, required this.colors});

  final SummaryBlock block;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return switch (block) {
      SummaryHeading(:final text) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6),
          child: Text(
            text,
            style: dsText(weight: FontWeight.w600, size: 15, height: 1.4, color: colors.labelStrong),
          ),
        ),
      SummaryParagraph(:final text) => Text(
          text,
          style: dsText(weight: FontWeight.w500, size: 14, height: 1.65, color: colors.labelNormal),
        ),
      SummaryTerms(:final terms) => Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final t in terms) ContentBadge(label: t, accentColor: colors.accentViolet)],
        ),
      SummaryBullets(:final items) => Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: dsText(weight: FontWeight.w500, size: 14, color: colors.labelNormal)),
                      Expanded(
                        child: Text(
                          item,
                          style: dsText(weight: FontWeight.w500, size: 14, height: 1.6, color: colors.labelNormal),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
    };
  }
}

class _QuestionsTab extends StatelessWidget {
  const _QuestionsTab({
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

class _PdfPreviewPanel extends ConsumerWidget {
  const _PdfPreviewPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preview',
          style: dsText(weight: FontWeight.w600, size: 13, color: colors.labelStrong),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.fillAlternative,
              borderRadius: BorderRadius.circular(AppRadius.r12),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: colors.bgNormal,
                borderRadius: BorderRadius.circular(AppRadius.r8),
                boxShadow: AppShadows.field,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  DSSkeleton(widthFraction: 0.75),
                  SizedBox(height: 8),
                  DSSkeleton(),
                  SizedBox(height: 8),
                  DSSkeleton(widthFraction: 0.9),
                  SizedBox(height: 16),
                  DSSkeleton(widthFraction: 0.5),
                  SizedBox(height: 8),
                  DSSkeleton(),
                  SizedBox(height: 8),
                  DSSkeleton(),
                  SizedBox(height: 8),
                  DSSkeleton(widthFraction: 0.8),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
