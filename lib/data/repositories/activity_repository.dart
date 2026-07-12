// lib/data/repositories/activity_repository.dart
import '../database/database_helper.dart';
import '../models/activity_model.dart';

class ActivityRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<List<ActivityModel>> getRecent({int limit = 20}) async {
    final db = await _dbHelper.database;
    final rows = await db.query('activity_log',
        orderBy: 'date_time DESC', limit: limit);
    return rows.map(ActivityModel.fromMap).toList();
  }

  Future<List<ActivityModel>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('activity_log', orderBy: 'date_time DESC');
    return rows.map(ActivityModel.fromMap).toList();
  }
}
