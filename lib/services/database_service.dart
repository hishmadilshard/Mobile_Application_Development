import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/health_record.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    final path = join(await getDatabasesPath(), 'healthmate.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE health_records(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            steps INTEGER NOT NULL,
            calories INTEGER NOT NULL,
            water INTEGER NOT NULL
          )
        ''');

        
        await _insertDummyData(db);
      },
    );
  }

  Future<void> _insertDummyData(Database db) async {
    final dummyRecords = [
      HealthRecord(
        date: DateTime.now().subtract(const Duration(days: 2)).toString().split('T')[0],
        steps: 8432,
        calories: 420,
        water: 1800,
      ),
      HealthRecord(
        date: DateTime.now().subtract(const Duration(days: 1)).toString().split('T')[0],
        steps: 9567,
        calories: 480,
        water: 2200,
      ),
      HealthRecord(
        date: DateTime.now().toString().split('T')[0],
        steps: 7234,
        calories: 380,
        water: 1500,
      ),
    ];

    for (final record in dummyRecords) {
      await db.insert('health_records', record.toMap());
    }
  }

  Future<List<HealthRecord>> getRecords() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('health_records');
    return List.generate(maps.length, (i) => HealthRecord.fromMap(maps[i]));
  }

  Future<int> insertRecord(HealthRecord record) async {
    final db = await database;
    return await db.insert('health_records', record.toMap());
  }

  Future<int> updateRecord(HealthRecord record) async {
    final db = await database;
    return await db.update(
      'health_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteRecord(int id) async {
    final db = await database;
    return await db.delete(
      'health_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}