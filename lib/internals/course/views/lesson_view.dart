import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../components/ai_panel.dart';
import '../components/resource_detail_panel.dart';
import '../components/resources_panel.dart';
import '../date_format.dart';
import '../models/lesson.dart';
import '../models/resource.dart';
import '../stores/course_store.dart';
import '../stores/lesson_store.dart';

/// The lesson workspace: uploaded resources, the AI lesson (summary and
/// exercises) on the selected one, and its preview — `isLesson` in the
/// design.
class LessonView extends ConsumerStatefulWidget {
  const LessonView({super.key});

  @override
  ConsumerState<LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends ConsumerState<LessonView> {
  AiTab _tab = AiTab.summary;
  String? _selectedResourceId;

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    final course = ref.watch(selectedCourseProvider);
    final lesson = ref.watch(selectedLessonProvider);
    if (course == null || lesson == null) return const SizedBox.shrink();
    final lessonNumber =
        ref.watch(lessonsForCourseProvider(course.id)).indexOf(lesson) + 1;
    final selectedResource =
        _findResource(lesson, _selectedResourceId) ??
        (lesson.resources.isEmpty ? null : lesson.resources.first);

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
                        ResourcesPanel(
                          lesson: lesson,
                          selectedResourceId: selectedResource?.id,
                          onSelectResource: _selectResource,
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 520,
                          child: AiPanel(
                            lesson: lesson,
                            resource: selectedResource,
                            tab: _tab,
                            onTab: _setTab,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ResourceDetailPanel(resource: selectedResource),
                      ],
                    ),
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 300,
                      child: ResourcesPanel(
                        lesson: lesson,
                        selectedResourceId: selectedResource?.id,
                        onSelectResource: _selectResource,
                      ),
                    ),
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
                        child: AiPanel(
                          lesson: lesson,
                          resource: selectedResource,
                          tab: _tab,
                          onTab: _setTab,
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    SizedBox(
                      width: 260,
                      child: ResourceDetailPanel(resource: selectedResource),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _setTab(AiTab tab) => setState(() => _tab = tab);

  void _selectResource(String id) => setState(() => _selectedResourceId = id);

  Resource? _findResource(Lesson lesson, String? id) {
    if (id == null) return null;
    for (final resource in lesson.resources) {
      if (resource.id == id) return resource;
    }
    return null;
  }
}
