import 'package:sqflite/sqflite.dart';

import 'app_database.dart';
import 'secure_session_storage.dart';

/// Stores the locally-paired display metadata when Android KeyStore is not
/// available. It contains no POS credentials or order data.
class DatabaseSessionStorage implements SessionStorage {
  DatabaseSessionStorage({required Future<AppDatabase> Function() openDatabase})
    : _openDatabase = openDatabase;

  static const _key = 'display_session_fallback';

  final Future<AppDatabase> Function() _openDatabase;
  Future<AppDatabase>? _database;

  Future<AppDatabase> get _db => _database ??= _openDatabase();

  @override
  Future<void> clear() async {
    await (await _db).database.delete(
      'sync_state',
      where: 'key = ?',
      whereArgs: [_key],
    );
  }

  @override
  Future<String?> read() async {
    final rows = await (await _db).database.query(
      'sync_state',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single['value'] as String?;
  }

  @override
  Future<void> write(String value) async {
    await (await _db).database.insert('sync_state', {
      'key': _key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
