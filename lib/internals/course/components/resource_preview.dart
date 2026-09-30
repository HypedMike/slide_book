import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../models/resource.dart';
import '../stores/resources_directory_store.dart';

/// Renders the file (or link) behind a [Resource]. PDFs/images are read
/// back from [resourceFileStorageProvider] lazily and cached per resource.
class ResourcePreview extends ConsumerStatefulWidget {
  const ResourcePreview({super.key, required this.resource});

  final Resource resource;

  @override
  ConsumerState<ResourcePreview> createState() => _ResourcePreviewState();
}

class _ResourcePreviewState extends ConsumerState<ResourcePreview> {
  Future<Uint8List?>? _bytesFuture;

  @override
  void initState() {
    super.initState();
    _loadBytes();
  }

  @override
  void didUpdateWidget(covariant ResourcePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resource.id != widget.resource.id) {
      setState(_loadBytes);
    }
  }

  void _loadBytes() {
    if (widget.resource.type == ResourceType.link) return;
    _bytesFuture = ref.read(resourceFileStorageProvider)?.readFile(widget.resource);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    final resource = widget.resource;

    if (resource.type == ResourceType.link) {
      return SelectableText(
        resource.source,
        style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelNormal),
      );
    }

    final bytesFuture = _bytesFuture;
    if (bytesFuture == null) {
      return Text(
        'Resource storage isn’t available.',
        style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelAssistive),
      );
    }

    return FutureBuilder<Uint8List?>(
      future: bytesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: DSLoading());
        }
        final bytes = snapshot.data;
        if (bytes == null) {
          return Text(
            'This file couldn’t be found.',
            style: dsText(weight: FontWeight.w500, size: 13, color: colors.labelAssistive),
          );
        }
        if (resource.type == ResourceType.image) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.r8),
            child: Image.memory(bytes, fit: BoxFit.contain),
          );
        }
        return PdfPreview(
          build: (format) async => bytes,
          allowPrinting: false,
          allowSharing: false,
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,
          useActions: false,
        );
      },
    );
  }
}
