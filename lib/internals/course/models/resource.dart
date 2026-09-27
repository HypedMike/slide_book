import 'package:uuid/uuid.dart';

enum ResourceType { pdf, image, link }

class Resource {
  String id;
  String name;
  ResourceType type;

  /// Absolute file path for PDFs and images, URL for links.
  String source;

  Resource(this.id, this.name, this.type, this.source);

  static Resource createFile(String name, ResourceType type, String filePath) {
    assert(type != ResourceType.link, 'Use createLink for links');
    return Resource(const Uuid().v4(), name, type, filePath);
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
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'type': type.name, 'source': source};
  }
}
