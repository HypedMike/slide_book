import 'dart:typed_data';

/// A file sent to the model alongside a message's text, e.g. a PDF or an
/// image the model should read.
class AiAttachment {
  const AiAttachment({
    required this.name,
    required this.mimeType,
    required this.bytes,
  });

  final String name;

  /// E.g. `application/pdf` or `image/png`.
  final String mimeType;
  final Uint8List bytes;

  bool get isPdf => mimeType == 'application/pdf';
  bool get isImage => mimeType.startsWith('image/');
}
