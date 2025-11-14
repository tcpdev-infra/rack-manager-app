import '../../domain/entities/rack.dart';
import '../../../../services/database_service.dart';

class RackRepository {
  final DatabaseService _dbService = DatabaseService.instance;

  // CREATE
  Future<int> createRack(Rack rack) async {
    final db = await _dbService.database;
    return await db.insert('racks', rack.toMap());
  }

  // READ ALL
  Future<List<Rack>> getAllRacks() async {
    final db = await _dbService.database;
    final result = await db.query('racks', orderBy: 'codigo ASC');
    return result.map((map) => Rack.fromMap(map)).toList();
  }

  // READ ONE
  Future<Rack?> getRackById(int id) async {
    final db = await _dbService.database;
    final maps = await db.query(
      'racks',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Rack.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE
  Future<int> updateRack(Rack rack) async {
    final db = await _dbService.database;
    return await db.update(
      'racks',
      rack.toMap(),
      where: 'id = ?',
      whereArgs: [rack.id],
    );
  }

  // DELETE
  Future<int> deleteRack(int id) async {
    final db = await _dbService.database;
    return await db.delete(
      'racks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SEARCH
  Future<List<Rack>> searchRacks(String query) async {
    final db = await _dbService.database;
    final result = await db.query(
      'racks',
      where: 'codigo LIKE ? OR localizacao LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return result.map((map) => Rack.fromMap(map)).toList();
  }
}
