import 'package:idb_shim/idb_browser.dart';

import 'app_database.dart';

/// [AppDatabase] backed by IndexedDB (via `idb_shim`) — the persistence
/// used on web, where SQLite isn't available.
///
/// Each "table" maps to one IndexedDB object store keyed by the record's
/// `id` field, which covers the query shapes this app's repositories issue:
/// `id = ?` lookups/deletes, plus a single-column `ORDER BY` applied client
/// side. IndexedDB only creates object stores during a version upgrade
/// (not via ad hoc DDL), so [storeNames] is declared up front and [execute]
/// is a no-op.
class IndexedDbDatabase implements AppDatabase {
  IndexedDbDatabase._(this._db);

  final Database _db;

  /// Opens (creating if needed) the IndexedDB database named [name] with
  /// one object store per entry in [storeNames]. Pass [factory] to use a
  /// different [IdbFactory] — e.g. `idbFactoryMemory` in tests, where no
  /// real browser IndexedDB is available. Defaults to the real browser one.
  static Future<IndexedDbDatabase> open(
    String name, {
    required List<String> storeNames,
    int version = 1,
    IdbFactory? factory,
  }) async {
    final idbFactory = factory ?? idbFactoryBrowser;
    final db = await idbFactory.open(
      name,
      version: version,
      onUpgradeNeeded: (VersionChangeEvent event) {
        final db = event.database;
        for (final store in storeNames) {
          if (!db.objectStoreNames.contains(store)) {
            db.createObjectStore(store, keyPath: 'id');
          }
        }
      },
    );
    return IndexedDbDatabase._(db);
  }

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) async {}

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async {
    var rows = await _readAll(table, where, whereArgs);
    if (orderBy != null) rows = _applyOrderBy(rows, orderBy);
    if (columns != null) {
      rows = [
        for (final row in rows) {for (final c in columns) c: row[c]},
      ];
    }
    return rows;
  }

  @override
  Future<List<Map<String, Object?>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) async => [];

  @override
  Future<int> insert(String table, Map<String, Object?> values) async {
    final txn = _db.transaction(table, idbModeReadWrite);
    await txn.objectStore(table).put(Map.of(values));
    await txn.completed;
    return 1;
  }

  @override
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final matches = await _readAll(table, where, whereArgs);
    final txn = _db.transaction(table, idbModeReadWrite);
    final store = txn.objectStore(table);
    for (final row in matches) {
      await store.put({...row, ...values});
    }
    await txn.completed;
    return matches.length;
  }

  @override
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final matches = await _readAll(table, where, whereArgs);
    final txn = _db.transaction(table, idbModeReadWrite);
    final store = txn.objectStore(table);
    for (final row in matches) {
      await store.delete(row['id'] as Object);
    }
    await txn.completed;
    return matches.length;
  }

  @override
  Future<T> transaction<T>(Future<T> Function(AppDatabase txn) action) =>
      action(this);

  @override
  Future<void> close() async => _db.close();

  Future<List<Map<String, Object?>>> _readAll(
    String table,
    String? where,
    List<Object?>? whereArgs,
  ) async {
    final txn = _db.transaction(table, idbModeReadOnly);
    final store = txn.objectStore(table);

    final id = _idEquals(where, whereArgs);
    if (id != null) {
      final row = await store.getObject(id);
      await txn.completed;
      return row == null ? [] : [Map<String, Object?>.from(row as Map)];
    }

    final rows = await store
        .openCursor(autoAdvance: true)
        .map((cursor) => Map<String, Object?>.from(cursor.value as Map))
        .toList();
    await txn.completed;
    return rows;
  }

  /// Recognizes the only `where` shape this app issues: `"id = ?"`.
  Object? _idEquals(String? where, List<Object?>? whereArgs) {
    if (where == null || whereArgs == null || whereArgs.isEmpty) return null;
    final match = RegExp(r'^\s*id\s*=\s*\?\s*$').firstMatch(where);
    return match == null ? null : whereArgs.first;
  }

  List<Map<String, Object?>> _applyOrderBy(
    List<Map<String, Object?>> rows,
    String orderBy,
  ) {
    final parts = orderBy.trim().split(RegExp(r'\s+'));
    final column = parts.first;
    final descending = parts.length > 1 && parts[1].toUpperCase() == 'DESC';
    final sorted = List<Map<String, Object?>>.from(rows)
      ..sort((a, b) {
        final av = a[column];
        final bv = b[column];
        if (av is Comparable && bv is Comparable) return av.compareTo(bv);
        return 0;
      });
    return descending ? sorted.reversed.toList() : sorted;
  }
}
