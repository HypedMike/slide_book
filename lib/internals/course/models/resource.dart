import 'package:uuid/uuid.dart';

import 'resource_elaboration.dart';

enum ResourceType { pdf, image, link }

/// Where a resource is in the AI elaboration pipeline.
enum ResourceStatus {
  /// Fully elaborated (or nothing to elaborate).
  ready,

  /// An elaboration run is in progress.
  processing,

  /// The user stopped the run (or the app closed during it) before every
  /// section was generated. Can be continued.
  stopped,

  /// The last run failed; see [Resource.error]. Can be continued.
  error,
}

class Resource {
  String id;
  String name;
  ResourceType type;

  /// Absolute file path for PDFs and images, URL for links.
  String source;

  ResourceStatus status;

  /// The AI's lesson on this resource. `null` until the outline has been
  /// generated; may be partial when [status] is [ResourceStatus.stopped] or
  /// [ResourceStatus.error].
  ResourceElaboration? elaboration;

  /// Why the last elaboration run failed. Only set when [status] is
  /// [ResourceStatus.error].
  String? error;

  Resource(
    this.id,
    this.name,
    this.type,
    this.source, {
    this.status = ResourceStatus.ready,
    this.elaboration,
    this.error,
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

  /// Whether an interrupted or failed elaboration can be resumed.
  bool get canContinue =>
      status == ResourceStatus.stopped || status == ResourceStatus.error;

  factory Resource.fromJson(Map<String, dynamic> json) {
    var status = ResourceStatus.values.byName(
      json['status'] as String? ?? 'ready',
    );
    // Runs don't survive an app restart, so a resource saved mid-run is
    // really just stopped.
    if (status == ResourceStatus.processing) status = ResourceStatus.stopped;
    final elaboration = json['elaboration'] as Map<String, dynamic>?;
    return Resource(
      json['id'] as String,
      json['name'] as String,
      ResourceType.values.byName(json['type'] as String),
      json['source'] as String,
      status: status,
      elaboration: elaboration == null
          ? null
          : ResourceElaboration.fromJson(elaboration),
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'source': source,
      'status': status.name,
      'elaboration': elaboration?.toJson(),
      'error': error,
    };
  }
}
