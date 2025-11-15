import 'package:sqflite_common/sqlite_api.dart';
import 'package:flutter/foundation.dart'; // Para detectar Web/Mobile
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('rack_manager.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      // Se realmente quiser rodar no navegador, use uma solução como sembast_web
      throw UnsupportedError('Banco de dados local não suportado no navegador');
    } else {
      // Mobile (Android/iOS)
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);
      return await openDatabase(
        path,
        version: 4,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    // Tabela de Racks
    await db.execute('''
      CREATE TABLE racks (
        id $idType,
        codigo $textType,
        localizacao $textType,
        altura_u $integerType,
        status $textType,
        foto_base64 TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabela de Equipamentos
    await db.execute('''
      CREATE TABLE equipamentos (
        id $idType,
        rack_id INTEGER NOT NULL,
        tipo $textType,
        fabricante TEXT,
        modelo TEXT,
        numero_serie TEXT,
        posicao_u $integerType,
        quantidade_u $integerType,
        status $textType,
        foto_base64 TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (rack_id) REFERENCES racks (id) ON DELETE CASCADE
      )
    ''');

    // Tabela de Portas
    await db.execute('''
      CREATE TABLE portas (
        id $idType,
        equipamento_id INTEGER NOT NULL,
        numero_porta $integerType,
        tipo_porta $textType,
        status $textType,
        velocidade TEXT,
        conexao_destino TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (equipamento_id) REFERENCES equipamentos (id) ON DELETE CASCADE
      )
    ''');
    // Tabela de Histórico
    await db.execute('''
  CREATE TABLE historico (
    id $idType,
    entity_type $textType,
    entity_id $integerType,
    action $textType,
    field_changed TEXT,
    old_value TEXT,
    new_value TEXT,
    user_name TEXT,
    timestamp TEXT NOT NULL
  )
''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute(
            'ALTER TABLE equipamentos ADD COLUMN created_at TEXT DEFAULT CURRENT_TIMESTAMP');
      } catch (e) {
        // Coluna já existe, ignora
      }
      try {
        await db.execute(
            'ALTER TABLE portas ADD COLUMN created_at TEXT DEFAULT CURRENT_TIMESTAMP');
      } catch (e) {
        // Coluna já existe, ignora
      }
    }

    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE racks ADD COLUMN foto_base64 TEXT');
      } catch (e) {
        // Coluna já existe, ignora
      }
      try {
        await db
            .execute('ALTER TABLE equipamentos ADD COLUMN foto_base64 TEXT');
      } catch (e) {
        // Coluna já existe, ignora
      }
    }

    if (oldVersion < 4) {
      // Migração da versão 3 para 4 - adicionar tabela de histórico
      try {
        await db.execute('''
      CREATE TABLE IF NOT EXISTS historico (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entity_type TEXT NOT NULL,
        entity_id INTEGER NOT NULL,
        action TEXT NOT NULL,
        field_changed TEXT,
        old_value TEXT,
        new_value TEXT,
        user_name TEXT,
        timestamp TEXT NOT NULL
      )
    ''');
      } catch (e) {
        // Tabela já existe, ignora
      }
    }
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
