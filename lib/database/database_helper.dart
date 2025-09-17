import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/entrenamiento.dart';
import '../models/progreso.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'boxeo_training.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabla de entrenamientos
    await db.execute('''
      CREATE TABLE entrenamientos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        fecha INTEGER NOT NULL,
        duracionMinutos INTEGER NOT NULL,
        tipo TEXT NOT NULL,
        rounds INTEGER NOT NULL,
        notas TEXT,
        intensidad REAL NOT NULL,
        completado INTEGER NOT NULL,
        sincronizado INTEGER NOT NULL
      )
    ''');

    // Tabla de progreso
    await db.execute('''
      CREATE TABLE progreso(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fecha INTEGER NOT NULL,
        peso REAL NOT NULL,
        flexiones INTEGER NOT NULL,
        abdominales INTEGER NOT NULL,
        saltos INTEGER NOT NULL,
        observaciones TEXT,
        sincronizado INTEGER NOT NULL
      )
    ''');
  }

  // Métodos para Entrenamientos
  Future<int> insertEntrenamiento(Entrenamiento entrenamiento) async {
    final db = await database;
    return await db.insert('entrenamientos', entrenamiento.toMap());
  }

  Future<List<Entrenamiento>> getAllEntrenamientos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'entrenamientos',
      orderBy: 'fecha DESC',
    );
    return List.generate(maps.length, (i) => Entrenamiento.fromMap(maps[i]));
  }

  Future<Entrenamiento?> getEntrenamiento(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'entrenamientos',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Entrenamiento.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateEntrenamiento(Entrenamiento entrenamiento) async {
    final db = await database;
    return await db.update(
      'entrenamientos',
      entrenamiento.toMap(),
      where: 'id = ?',
      whereArgs: [entrenamiento.id],
    );
  }

  Future<int> deleteEntrenamiento(int id) async {
    final db = await database;
    return await db.delete('entrenamientos', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Entrenamiento>> getEntrenamientosNoSincronizados() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'entrenamientos',
      where: 'sincronizado = ?',
      whereArgs: [0],
    );
    return List.generate(maps.length, (i) => Entrenamiento.fromMap(maps[i]));
  }

  // Métodos para Progreso
  Future<int> insertProgreso(Progreso progreso) async {
    final db = await database;
    return await db.insert('progreso', progreso.toMap());
  }

  Future<List<Progreso>> getAllProgreso() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'progreso',
      orderBy: 'fecha DESC',
    );
    return List.generate(maps.length, (i) => Progreso.fromMap(maps[i]));
  }

  Future<Progreso?> getProgreso(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'progreso',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Progreso.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateProgreso(Progreso progreso) async {
    final db = await database;
    return await db.update(
      'progreso',
      progreso.toMap(),
      where: 'id = ?',
      whereArgs: [progreso.id],
    );
  }

  Future<int> deleteProgreso(int id) async {
    final db = await database;
    return await db.delete('progreso', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Progreso>> getProgresoNoSincronizado() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'progreso',
      where: 'sincronizado = ?',
      whereArgs: [0],
    );
    return List.generate(maps.length, (i) => Progreso.fromMap(maps[i]));
  }

  // Método para marcar como sincronizado
  Future<void> marcarEntrenamientoSincronizado(int id) async {
    final db = await database;
    await db.update(
      'entrenamientos',
      {'sincronizado': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> marcarProgresoSincronizado(int id) async {
    final db = await database;
    await db.update(
      'progreso',
      {'sincronizado': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
