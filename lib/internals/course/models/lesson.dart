import 'package:uuid/uuid.dart';

import 'resource.dart';

class Lesson {
  String id;
  String name;
  DateTime date;
  List<Resource> resources;

  Lesson(this.id, this.name, this.date, [List<Resource>? resources])
    : resources = resources ?? [];

  static Lesson create(String name, {DateTime? date}) {
    final lessonDate = date ?? DateTime.now();
    return Lesson(const Uuid().v4(), name, lessonDate);
  }

  void addResource(Resource resource) => resources.add(resource);

  void removeResource(String resourceId) =>
      resources.removeWhere((resource) => resource.id == resourceId);
}
