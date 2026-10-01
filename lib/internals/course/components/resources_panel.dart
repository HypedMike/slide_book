import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/lesson.dart';
import '../models/resource.dart';
import '../stores/elaboration_store.dart';
import '../stores/lesson_store.dart';
import '../stores/resources_directory_store.dart';
import '../../sync/stores/remote_lesson_store.dart';
import 'resource_card.dart';
import 'resource_cloud_status.dart';

/// The lesson's "Resources" panel: an "Add resource" button and the list of
/// uploaded resources, one of which may be selected for preview.
///
/// Adding a resource selects it and starts its AI elaboration.
class ResourcesPanel extends ConsumerStatefulWidget {
  const ResourcesPanel({
    super.key,
    required this.lesson,
    required this.selectedResourceId,
    required this.onSelectResource,
  });

  final Lesson lesson;
  final String? selectedResourceId;
  final ValueChanged<String> onSelectResource;

  @override
  ConsumerState<ResourcesPanel> createState() => _ResourcesPanelState();
}

class _ResourcesPanelState extends ConsumerState<ResourcesPanel> {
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

      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      final resource = await storage.saveFile(widget.lesson.id, file.name, bytes);
      widget.lesson.addResource(resource);
      await ref.read(lessonStoreProvider.notifier).saveLesson(widget.lesson);
      widget.onSelectResource(resource.id);
      // Runs in the background; progress is shown in the AI panel.
      unawaited(ref.read(elaborationStoreProvider.notifier).start(widget.lesson, resource));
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

  Future<void> _deleteResource(Resource resource) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete resource?'),
        content: Text('“${resource.name}” and its generated lesson will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final elaboration = ref.read(elaborationStoreProvider.notifier);
      if (elaboration.isRunning(resource.id)) elaboration.stop(resource.id);
      await ref.read(resourceFileStorageProvider)?.deleteFile(resource);
      widget.lesson.removeResource(resource.id);
      await ref.read(lessonStoreProvider.notifier).saveLesson(widget.lesson);
      unawaited(
        ref
            .read(remoteLessonStoreProvider.notifier)
            .removeResource(widget.lesson.id, resource.id),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Couldn’t delete resource: $e')));
      }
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
              itemBuilder: (context, i) {
                final resource = lesson.resources[i];
                return ResourceCard(
                  resource: resource,
                  selected: resource.id == widget.selectedResourceId,
                  onTap: () => widget.onSelectResource(resource.id),
                  onDelete: () => _deleteResource(resource),
                  cloudStatus: ResourceCloudStatus(
                    lesson: lesson,
                    resource: resource,
                  ),
                  onContinue: () => ref
                      .read(elaborationStoreProvider.notifier)
                      .start(lesson, resource),
                );
              },
            ),
          ),
      ],
    );
  }
}
