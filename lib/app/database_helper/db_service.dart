import 'package:smart_ring/app/database_helper/database_helper.dart';

class DbService {
  static Future<List<Map<String, dynamic>>> getAllActivitiesForUser(String userId) async {
    final dbHelper = DatabaseHelper.instance;
    final db = await dbHelper.database;
    return await db.query(
      DatabaseHelper.tableUserActivities,
      where: '${DatabaseHelper.columnUserId} = ?',
      whereArgs: [userId],
      orderBy: '${DatabaseHelper.columnEpoch} ASC',
    );
  }

  static Future<void> deleteOldestActivity(String userId, int epoch) async {
    final dbHelper = DatabaseHelper.instance;
    final db = await dbHelper.database;
    await db.delete(
      DatabaseHelper.tableUserActivities,
      where: '${DatabaseHelper.columnUserId} = ? AND ${DatabaseHelper.columnEpoch} = ?',
      whereArgs: [userId, epoch],
    );
    print("Deleted oldest activity for epoch: $epoch");
  }

  static Future<List<Map<String, dynamic>>> getActivityForEpoch(String userId, int epoch) async {
    final dbHelper = DatabaseHelper.instance;
    final db = await dbHelper.database;
    return await db.query(
      DatabaseHelper.tableUserActivities,
      where: '${DatabaseHelper.columnUserId} = ? AND ${DatabaseHelper.columnEpoch} = ?',
      whereArgs: [userId, epoch],
    );
  }


  // static Future<List<Map<String, dynamic>>> getActivityForDay(String userId, int startEpoch) async {
  //   final db = await DatabaseHelper.instance.database;
  //   final endEpoch = startEpoch + 86400; // 24 * 60 * 60 seconds
  //   final result = await db.query(
  //     DatabaseHelper.tableUserActivities,
  //     where: 'USER_ID = ? AND TIMESTAMP >= ? AND TIMESTAMP < ?',
  //     whereArgs: [userId, startEpoch, endEpoch],
  //   );
  //   return result;
  // }


  // static Future<List<Map<String, dynamic>>> getActivityBetweenEpochs(
  //     String userId, int startEpoch, int endEpoch) async {
  //   final dbHelper = DatabaseHelper.instance;
  //   final db = await dbHelper.database;
  //   return await db.query(
  //     DatabaseHelper.tableUserActivities,
  //     where: '${DatabaseHelper.columnUserId} = ? AND ${DatabaseHelper.columnEpoch} BETWEEN ? AND ?',
  //     whereArgs: [userId, startEpoch, endEpoch],
  //   );
  // }


  static Future<void> updateActivity(String userId, int epoch, Map<String, dynamic> activityRow) async {
    final dbHelper = DatabaseHelper.instance;
    final db = await dbHelper.database;
    await db.update(
      DatabaseHelper.tableUserActivities,
      activityRow,
      where: '${DatabaseHelper.columnUserId} = ? AND ${DatabaseHelper.columnEpoch} = ?',
      whereArgs: [userId, epoch],
    );
    print("Updated activity for epoch: $epoch");
  }

  static Future<void> insertActivity(Map<String, dynamic> activityRow) async {
    final dbHelper = DatabaseHelper.instance;
    final db = await dbHelper.database;
    await db.insert(DatabaseHelper.tableUserActivities, activityRow);
    print("Inserted activity for epoch: ${activityRow[DatabaseHelper.columnEpoch]}");
  }
}