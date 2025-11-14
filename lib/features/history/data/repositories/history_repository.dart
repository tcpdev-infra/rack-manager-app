import 'package:sqflite_common/sqlite_api.dart';
import '../../domain/entities/history_entry.dart';
import '../../../../services/database_service.dart';

class HistoryRepository {
  final DatabaseService _dbService = DatabaseService.instance;

  // CREATE
  Future<int> createEntry(HistoryEntry entry) async {
    final db = await _dbService.database;
    return await db.insert('historico', entry.toMap());
  }

  // READ ALL
  Future<List<HistoryEntry>> getAllEntries({int? limit}) async {
    final db = await _dbService.database;
    final result = await db.query(
      'historico',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return result.map((map) => HistoryEntry.fromMap(map)).toList();
  }

  // READ BY ENTITY
  Future<List<HistoryEntry>> getEntriesByEntity(
    String entityType,
    int entityId,
  ) async {
    final db = await _dbService.database;
    final result = await db.query(
      'historico',
      where: 'entity_type = ? AND entity_id = ?',
      whereArgs: [entityType, entityId],
      orderBy: 'timestamp DESC',
    );
    return result.map((map) => HistoryEntry.fromMap(map)).toList();
  }

  // READ BY TYPE
  Future<List<HistoryEntry>> getEntriesByType(String entityType) async {
    final db = await _dbService.database;
    final result = await db.query(
      'historico',
      where: 'entity_type = ?',
      whereArgs: [entityType],
      orderBy: 'timestamp DESC',
    );
    return result.map((map) => HistoryEntry.fromMap(map)).toList();
  }

  // READ BY ACTION
  Future<List<HistoryEntry>> getEntriesByAction(String action) async {
    final db = await _dbService.database;
    final result = await db.query(
      'historico',
      where: 'action = ?',
      whereArgs: [action],
      orderBy: 'timestamp DESC',
    );
    return result.map((map) => HistoryEntry.fromMap(map)).toList();
  }

  // READ RECENT
  Future<List<HistoryEntry>> getRecentEntries(int count) async {
    final db = await _dbService.database;
    final result = await db.query(
      'historico',
      orderBy: 'timestamp DESC',
      limit: count,
    );
    return result.map((map) => HistoryEntry.fromMap(map)).toList();
  }

  // DELETE OLD ENTRIES
  Future<int> deleteOldEntries(DateTime before) async {
    final db = await _dbService.database;
    return await db.delete(
      'historico',
      where: 'timestamp < ?',
      whereArgs: [before.toIso8601String()],
    );
  }

  // COUNT TOTAL
  Future<int> getTotalCount() async {
    final db = await _dbService.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM historico');
    // MUDE ESTA LINHA:
    // return Sqflite.firstIntValue(result) ?? 0;
    // PARA:
    if (result.isNotEmpty && result.first['count'] != null) {
      return result.first['count'] as int;
    }
    return 0;
  }
}
