import 'package:uuid/uuid.dart';

class Course {
  String id;
  String name;
  DateTime createdAt;
  DateTime updatedAt;

  Course(this.id, this.name, this.createdAt, this.updatedAt);

  static Course create(
    String name, {
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final creationDate = createdAt ?? DateTime.now();
    final updateDate = updatedAt ?? DateTime.now();
    return Course(const Uuid().v4(), name, creationDate, updateDate);
  }
}
