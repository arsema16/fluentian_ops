// lib/data/repositories/dashboard_repository.dart
import '../database/database_helper.dart';
import '../models/activity_model.dart';
import '../models/task_model.dart';

class DashboardRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<double> getTotalIncome() async {
    final db = await _dbHelper.database;
    final rows = await db.query('budget', where: 'type = ?', whereArgs: ['income']);
    double total = 0;
    for (final r in rows) {
      total += (r['amount'] as num).toDouble();
    }
    return total;
  }

  Future<double> getTotalExpenses() async {
    final db = await _dbHelper.database;
    final rows = await db.query('budget', where: 'type = ?', whereArgs: ['expense']);
    double total = 0;
    for (final r in rows) {
      total += (r['amount'] as num).toDouble();
    }
    return total;
  }

  Future<int> getPendingTasksCount() async {
    final db = await _dbHelper.database;
    final rows = await db.query('tasks',
      where: 'status = ? OR status = ? OR status = ?',
      whereArgs: ['pending', 'in_progress', 'under_review']);
    return rows.length;
  }

  Future<int> getCompletedTasksCount() async {
    final db = await _dbHelper.database;
    final rows = await db.query('tasks', where: 'status = ?', whereArgs: ['completed']);
    return rows.length;
  }

  Future<int> getInboundLettersCount() async {
    final db = await _dbHelper.database;
    final rows = await db.query('inbound_letters');
    return rows.length;
  }

  Future<int> getOutboundLettersCount() async {
    final db = await _dbHelper.database;
    final rows = await db.query('outbound_letters');
    return rows.length;
  }

  Future<List<ActivityModel>> getRecentActivitiesData({int limit = 10}) async {
    final db = await _dbHelper.database;
    final rows = await db.query('activity_log',
      orderBy: 'date_time DESC', limit: limit);
    return rows.map(ActivityModel.fromMap).toList();
  }

  // Legacy: returns string list (used by existing bloc state)
  Future<List<String>> getRecentActivities() async {
    final activities = await getRecentActivitiesData(limit: 10);
    return activities
        .map((a) => '${a.actionType} · ${a.module}: ${a.recordTitle}')
        .toList();
  }

  Future<Map<String, int>> getTaskStatusBreakdown() async {
    final db = await _dbHelper.database;
    final result = <String, int>{};
    for (final status in TaskStatus.values) {
      final rows = await db.query('tasks',
          where: 'status = ?', whereArgs: [status.dbValue]);
      result[status.label] = rows.length;
    }
    return result;
  }
}
