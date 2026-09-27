import 'package:uuid/uuid.dart';

enum ResourceType { pdf, image, link }

/// Where a file resource is in the AI ingestion pipeline. Links are always
/// [ready] since there is nothing to process.
enum ResourceStatus { ready, processing, error }

class Resource {
  String id;
  String name;
  ResourceType type;

  /// Absolute file path for PDFs and images, URL for links.
  String source;

  ResourceStatus status;

  Resource(
    this.id,
    this.name,
    this.type,
    this.source, {
    this.status = ResourceStatus.ready,
  });

  static Resource createFile(
    String name,
    ResourceType type,
    String filePath, {
    ResourceStatus status = ResourceStatus.processing,
  }) {
    assert(type != ResourceType.link, 'Use createLink for links');
    return Resource(const Uuid().v4(), name, type, filePath, status: status);
  }

  static Resource createLink(String name, String url) {
    return Resource(const Uuid().v4(), name, ResourceType.link, url);
  }

  bool get isFile => type != ResourceType.link;

  factory Resource.fromJson(Map<String, dynamic> json) {
    return Resource(
      json['id'] as String,
      json['name'] as String,
      ResourceType.values.byName(json['type'] as String),
      json['source'] as String,
      status: ResourceStatus.values.byName(
        json['status'] as String? ?? 'ready',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'source': source,
      'status': status.name,
    };
  }
}
