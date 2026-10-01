import '../../course/models/resource.dart';

/// What Firestore knows about a resource saved to the cloud (its content
/// lives in a separate `sections` subcollection).
class RemoteResource {
  const RemoteResource({
    required this.id,
    required this.name,
    required this.type,
    required this.source,
    required this.language,
  });

  final String id;
  final String name;
  final ResourceType type;

  /// The URL for links, only the file name for files (local paths are
  /// meaningless on other devices).
  final String source;

  /// Language of the saved lesson.
  final String language;

  factory RemoteResource.fromJson(String id, Map<String, dynamic> json) {
    return RemoteResource(
      id: id,
      name: json['name'] as String,
      type: ResourceType.values.byName(json['type'] as String),
      source: json['source'] as String? ?? '',
      language: json['language'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'type': type.name,
    'source': source,
    'language': language,
  };
}

/// A lesson document in Firestore: the lesson, enough of its course to
/// recreate it on another device, and its saved resources.
class RemoteLesson {
  const RemoteLesson({
    required this.id,
    required this.courseId,
    required this.courseName,
    this.courseCode,
    this.courseInstructor,
    required this.name,
    required this.date,
    this.resources = const {},
  });

  final String id;
  final String courseId;
  final String courseName;
  final String? courseCode;
  final String? courseInstructor;
  final String name;
  final DateTime date;
  final Map<String, RemoteResource> resources;

  RemoteLesson withResource(RemoteResource resource) => RemoteLesson(
    id: id,
    courseId: courseId,
    courseName: courseName,
    courseCode: courseCode,
    courseInstructor: courseInstructor,
    name: name,
    date: date,
    resources: {...resources, resource.id: resource},
  );

  RemoteLesson withoutResource(String resourceId) => RemoteLesson(
    id: id,
    courseId: courseId,
    courseName: courseName,
    courseCode: courseCode,
    courseInstructor: courseInstructor,
    name: name,
    date: date,
    resources: {...resources}..remove(resourceId),
  );

  factory RemoteLesson.fromJson(String id, Map<String, dynamic> json) {
    final resources = (json['resources'] as Map?) ?? const {};
    return RemoteLesson(
      id: id,
      courseId: json['courseId'] as String,
      courseName: json['courseName'] as String? ?? 'Course',
      courseCode: json['courseCode'] as String?,
      courseInstructor: json['courseInstructor'] as String?,
      name: json['name'] as String,
      date: DateTime.parse(json['date'] as String),
      resources: {
        for (final e in resources.entries)
          e.key as String: RemoteResource.fromJson(
            e.key as String,
            Map<String, dynamic>.from(e.value as Map),
          ),
      },
    );
  }

  /// The lesson's own fields (without [resources], which are merged in
  /// separately so concurrent uploads don't overwrite each other).
  Map<String, dynamic> toJson() => {
    'courseId': courseId,
    'courseName': courseName,
    'courseCode': courseCode,
    'courseInstructor': courseInstructor,
    'name': name,
    'date': date.toIso8601String(),
  };
}
