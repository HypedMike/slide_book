import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite_ffi;

import 'app_database.dart';

/// A schema migration: brings the database from [oldVersion] to [newVersion].
typedef DatabaseMigration =
    FutureOr<void> Function(AppDatabase db, int oldVersion, int newVersion);

/// [AppDatabase] backed by SQLite.
///
/// Uses `sqflite` directly on Android/iOS, and `sqflite_common_ffi` (which
/// loads the native `sqlite3` library) on desktop, so the same code works
/// on every platform this app ships to except web.
class SqliteDatabase implements AppDatabase {
  SqliteDatabase._(this._executor);

  final sqflite.DatabaseExecutor _executor;

  static const _fileName = 'slide_book.db';

  /// Opens (creating and migrating if needed) the app's SQLite database.
  static Future<SqliteDatabase> open({
    int version = 1,
    required FutureOr<void> Function(AppDatabase db, int version) onCreate,
    DatabaseMigration? onUpgrade,
  }) async {
    if (kIsWeb) {
      throw UnsupportedError('SqliteDatabase does not support web');
    }
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      sqflite_ffi.sqfliteFfiInit();
      sqflite.databaseFactory = sqflite_ffi.databaseFactoryFfi;
    }

    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    final path = p.join(directory.path, _fileName);

    final db = await sqflite.openDatabase(
      path,
      version: version,
      onCreate: (db, version) => onCreate(SqliteDatabase._(db), version),
      onUpgrade: onUpgrade == null
          ? null
          : (db, oldVersion, newVersion) =>
                onUpgrade(SqliteDatabase._(db), oldVersion, newVersion),
    );
    return SqliteDatabase._(db);
  }

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) =>
      _executor.execute(sql, arguments);

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) => _executor.query(
    table,
    columns: columns,
    where: where,
    whereArgs: whereArgs,
    orderBy: orderBy,
  );

  @override
  Future<List<Map<String, Object?>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) => _executor.rawQuery(sql, arguments);

  @override
  Future<int> insert(String table, Map<String, Object?> values) =>
      _executor.insert(
        table,
        values,
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );

  @override
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
  }) => _executor.update(table, values, where: where, whereArgs: whereArgs);

  @override
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) => _executor.delete(table, where: where, whereArgs: whereArgs);

  @override
  Future<T> transaction<T>(Future<T> Function(AppDatabase txn) action) {
    final executor = _executor;
    if (executor is! sqflite.Database) {
      throw StateError('Cannot start a transaction from within one');
    }
    return executor.transaction((txn) => action(SqliteDatabase._(txn)));
  }

  @override
  Future<void> close() {
    final executor = _executor;
    return executor is sqflite.Database ? executor.close() : Future.value();
  }
}
