import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // DB configuration
  // static final _databaseName = "smartRing.db";
  // static final _databaseVersion = 1;

  // static final table = 'userActivities';

  // Columns
  // static final columnUserId = 'USER_ID';
  // static final columnSteps = 'STEPS';
  // static final columnCalories = 'CALORIES';
  // static final columnDuration = 'DURATION';
  // static final columnTimeStamp = 'TIMESTAMP';

  static const _databaseName = 'smartRing.db';
  static const _databaseVersion = 1;

  static const tableUserActivities = 'userActivities';

  static const columnId = 'ID';
  static const columnUserId = 'USER_ID';
  static const columnSteps = 'STEPS';
  static const columnCalories = 'CALORIES';
  static const columnDuration = 'DURATION';
  static const columnEpoch = 'TIMESTAMP'; // Now stores EPOCH TIME (int)

  // Singleton setup
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  // Future<Database> get database async {
  //   if (_database != null) return _database!;
  //   _database = await _initDatabase();
  //   return _database!;
  // }

  Future<Database> get database async => _database ??= await _initDatabase();

  // _initDatabase() async {
  //   print("DB path: ${join(await getDatabasesPath(), 'smartRing.db')}");
  //   String path = join(await getDatabasesPath(), _databaseName);
  //   return await openDatabase(
  //     path,
  //     version: _databaseVersion,
  //     onCreate: _onCreate,
  //   );
  // }

  Future<Database> _initDatabase() async {
    print("DB path: ${join(await getDatabasesPath(), 'smartRing.db')}");
    final path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(path, version: _databaseVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableUserActivities (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnUserId TEXT,
        $columnSteps INTEGER,
        $columnCalories INTEGER,
        $columnDuration INTEGER,
        $columnEpoch INTEGER,
        UNIQUE($columnUserId, $columnEpoch)
      )
    ''');
  }

  // Insert
  Future<int> insert(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert(tableUserActivities, row,conflictAlgorithm: ConflictAlgorithm.replace,);
  }

  // Update
  Future<int> update(Map<String, dynamic> row, String userId, int epoch) async {
    final db = await database;
    return await db.update(
      tableUserActivities,
      row,
      where: '$columnUserId = ? AND $columnEpoch = ?',
      whereArgs: [userId, epoch],
    );
  }

  Future<Map<String, dynamic>?> getActivityByEpoch(String userId, int epoch) async {
    final db = await database;
    final result = await db.query(
      tableUserActivities,
      where: '$columnUserId = ? AND $columnEpoch = ?',
      whereArgs: [userId, epoch],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<List<Map<String, dynamic>>> queryAllRows() async {
    final db = await database;
    return await db.query(tableUserActivities);
  }

  // Count
  Future<int?> queryRowCount() async {
    Database db = await instance.database;
    return Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $tableUserActivities'));
  }



  // Delete
  Future<int> delete(int id) async {
    Database db = await instance.database;
    return await db.delete(tableUserActivities, where: '$columnUserId = ?', whereArgs: [id]);
  }

  Future<void> printAllData() async {
    Database db = await instance.database;
    List<Map<String, dynamic>> allRows = await db.query(tableUserActivities);

    for (var row in allRows) {
      print("Data Base Data Row: $row");
    }
  }
}
