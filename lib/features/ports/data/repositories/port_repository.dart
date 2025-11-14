import 'package:sqflite_common/sqlite_api.dart';
import '../../domain/entities/port.dart';
import '../../../../services/database_service.dart';

class PortRepository {
  final DatabaseService _dbService = DatabaseService.instance;

  // CREATE
  Future<int> createPort(Port port) async {
    final db = await _dbService.database;
    return await db.insert('portas', port.toMap());
  }

  // CREATE MULTIPLE (para criar várias portas de uma vez)
  Future<void> createMultiplePorts(List<Port> ports) async {
    final db = await _dbService.database;
    final batch = db.batch();
    for (var port in ports) {
      batch.insert('portas', port.toMap());
    }
    await batch.commit();
  }

  // READ ALL
  Future<List<Port>> getAllPorts() async {
    final db = await _dbService.database;
    final result = await db.query('portas', orderBy: 'numero_porta ASC');
    return result.map((map) => Port.fromMap(map)).toList();
  }

  // READ BY EQUIPMENT
  Future<List<Port>> getPortsByEquipment(int equipmentId) async {
    final db = await _dbService.database;
    final result = await db.query(
      'portas',
      where: 'equipamento_id = ?',
      whereArgs: [equipmentId],
      orderBy: 'numero_porta ASC',
    );
    return result.map((map) => Port.fromMap(map)).toList();
  }

  // READ ONE
  Future<Port?> getPortById(int id) async {
    final db = await _dbService.database;
    final maps = await db.query(
      'portas',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Port.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE
  Future<int> updatePort(Port port) async {
    final db = await _dbService.database;
    return await db.update(
      'portas',
      port.toMap(),
      where: 'id = ?',
      whereArgs: [port.id],
    );
  }

  // DELETE
  Future<int> deletePort(int id) async {
    final db = await _dbService.database;
    return await db.delete(
      'portas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE BY EQUIPMENT (quando deletar um equipamento)
  Future<int> deletePortsByEquipment(int equipmentId) async {
    final db = await _dbService.database;
    return await db.delete(
      'portas',
      where: 'equipamento_id = ?',
      whereArgs: [equipmentId],
    );
  }

  // SEARCH
  Future<List<Port>> searchPorts(String query) async {
    final db = await _dbService.database;
    final result = await db.query(
      'portas',
      where: 'conexao_destino LIKE ?',
      whereArgs: ['%$query%'],
    );
    return result.map((map) => Port.fromMap(map)).toList();
  }
}
