import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/repositories/auth_repository.dart';
import '../../auth/stores/auth_store.dart';
import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../../sync/stores/remote_lesson_store.dart';
import '../models/lesson.dart';
import '../models/resource.dart';

/// Shows whether a resource's lesson summary is saved in Firestore, and
/// offers an "Upload" button when it isn't. Renders nothing when signed
/// out, or while the resource has no finished summary to upload.
class ResourceCloudStatus extends ConsumerStatefulWidget {
  const ResourceCloudStatus({
    super.key,
    required this.lesson,
    required this.resource,
  });

  final Lesson lesson;
  final Resource resource;

  @override
  ConsumerState<ResourceCloudStatus> createState() => _ResourceCloudStatusState();
}

class _ResourceCloudStatusState extends ConsumerState<ResourceCloudStatus> {
  bool _uploading = false;

  Future<void> _upload() async {
    setState(() => _uploading = true);
    try {
      await ref
          .read(remoteLessonStoreProvider.notifier)
          .upload(widget.lesson, widget.resource);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Couldn’t upload: ${AuthRepository.describeError(e)}')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    final resource = widget.resource;
    final signedIn = ref.watch(authUserProvider).value != null;
    if (!signedIn ||
        resource.status != ResourceStatus.ready ||
        resource.elaboration == null) {
      return const SizedBox.shrink();
    }

    final uploaded = ref.watch(
      remoteLessonStoreProvider.select(
        (lessons) => lessons.values.any((l) => l.resources.containsKey(resource.id)),
      ),
    );
    if (uploaded) {
      return Tooltip(
        message: 'Saved in the cloud',
        child: Icon(Icons.cloud_done_outlined, size: 16, color: colors.statusPositive),
      );
    }
    if (_uploading) return const DSLoading(size: 13);
    return DSTextButton(
      label: 'Upload',
      small: true,
      leadingIcon: Icons.cloud_upload_outlined,
      onPressed: _upload,
    );
  }
}
