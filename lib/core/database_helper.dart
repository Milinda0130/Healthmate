import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../features/health/models/health_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('healthmate.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT';
    const intType = 'INTEGER';

    await db.execute('''
CREATE TABLE health_records (
  id $idType,
  date $textType,
  steps $intType,
  calories $intType,
  water $intType
)
''');
    
    // Dummy data
    await db.insert('health_records', {
      'date': DateTime.now().toIso8601String().split('T')[0],
      'steps': 5000,
      'calories': 200,
      'water': 1000
    });
     await db.insert('health_records', {
      'date': DateTime.now().subtract(const Duration(days: 1)).toIso8601String().split('T')[0],
      'steps': 7000,
      'calories': 350,
      'water': 1500
    });
  }

  Future<int> create(HealthRecord record) async {
    final db = await instance.database;
    return await db.insert('health_records', record.toMap());
  }

  Future<HealthRecord> readRecord(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'health_records',
      columns: ['id', 'date', 'steps', 'calories', 'water'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return HealthRecord.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  Future<List<HealthRecord>> readAllRecords() async {
    final db = await instance.database;
    final result = await db.query('health_records', orderBy: 'date DESC');
    return result.map((json) => HealthRecord.fromMap(json)).toList();
  }

  Future<int> update(HealthRecord record) async {
    final db = await instance.database;
    return db.update(
      'health_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'health_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
