import 'package:sqflite_common/sqlite_api.dart';
import '../../domain/entities/equipment.dart';
import '../../../../services/database_service.dart';

class EquipmentRepository {
  final DatabaseService _dbService = DatabaseService.instance;

  // CREATE
  Future<int> createEquipment(Equipment equipment) async {
    final db = await _dbService.database;
    return await db.insert('equipamentos', equipment.toMap());
  }

  // READ ALL
  Future<List<Equipment>> getAllEquipments() async {
    final db = await _dbService.database;
    final result = await db.query('equipamentos', orderBy: 'tipo ASC');
    return result.map((map) => Equipment.fromMap(map)).toList();
  }

  // READ BY RACK
  Future<List<Equipment>> getEquipmentsByRack(int rackId) async {
    final db = await _dbService.database;
    final result = await db.query(
      'equipamentos',
      where: 'rack_id = ?',
      whereArgs: [rackId],
      orderBy: 'posicao_u ASC',
    );
    return result.map((map) => Equipment.fromMap(map)).toList();
  }

  // READ ONE
  Future<Equipment?> getEquipmentById(int id) async {
    final db = await _dbService.database;
    final maps = await db.query(
      'equipamentos',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Equipment.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE
  Future<int> updateEquipment(Equipment equipment) async {
    final db = await _dbService.database;
    return await db.update(
      'equipamentos',
      equipment.toMap(),
      where: 'id = ?',
      whereArgs: [equipment.id],
    );
  }

  // DELETE
  Future<int> deleteEquipment(int id) async {
    final db = await _dbService.database;
    return await db.delete(
      'equipamentos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SEARCH
  Future<List<Equipment>> searchEquipments(String query) async {
    final db = await _dbService.database;
    final result = await db.query(
      'equipamentos',
      where: 'tipo LIKE ? OR modelo LIKE ? OR numero_serie LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return result.map((map) => Equipment.fromMap(map)).toList();
  }
}
