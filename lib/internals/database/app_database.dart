import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A minimal, swappable interface for a local relational database.
///
/// The API intentionally mirrors `sqflite`'s so that implementations can
/// wrap it directly, while keeping call sites (repositories) free of any
/// dependency on a specific database package. Swapping [SqliteDatabase]
/// (see `sqlite_database.dart`) for another backend only requires a new
/// implementation of this interface.
abstract class AppDatabase {
  /// Runs a statement that doesn't return rows, e.g. `CREATE TABLE`.
  Future<void> execute(String sql, [List<Object?>? arguments]);

  /// Convenience wrapper around a `SELECT` on [table].
  Future<List<Map<String, Object?>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  });

  /// Runs an arbitrary `SELECT` and returns the matching rows.
  Future<List<Map<String, Object?>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]);

  /// Inserts [values] into [table], replacing on conflict. Returns the row id.
  Future<int> insert(String table, Map<String, Object?> values);

  /// Updates rows in [table] matching [where]. Returns the number changed.
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
  });

  /// Deletes rows from [table] matching [where]. Returns the number removed.
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  });

  /// Runs [action] atomically: if it throws, all writes made through the
  /// [AppDatabase] passed to it are rolled back.
  Future<T> transaction<T>(Future<T> Function(AppDatabase txn) action);

  /// Closes the underlying connection.
  Future<void> close();
}

/// Must be overridden in `main` with an opened [AppDatabase].
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('appDatabaseProvider not overridden'),
);
