// lib/data/repositories/budget_repository.dart
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  final _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  Future<List<BudgetModel>> getAll({
    String? type,
    String? category,
    DateTime? from,
    DateTime? to,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (type != null) {
      conditions.add('type = ?');
      args.add(type);
    }
    if (category != null) {
      conditions.add('category = ?');
      args.add(category);
    }
    if (from != null) {
      conditions.add('date >= ?');
      args.add(from.toIso8601String());
    }
    if (to != null) {
      conditions.add('date <= ?');
      args.add(to.toIso8601String());
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final rows = await db.query('budget',
      where: where, whereArgs: args.isNotEmpty ? args : null, orderBy: 'date DESC');
    return rows.map(BudgetModel.fromMap).toList();
  }

  Future<BudgetModel> insert(BudgetModel model) async {
    final db = await _dbHelper.database;
    final item = BudgetModel(
      id: _uuid.v4(),
      type: model.type,
      amount: model.amount,
      category: model.category,
      paymentMethod: model.paymentMethod,
      date: model.date,
      note: model.note,
      receiptPath: model.receiptPath,
      addedBy: model.addedBy,
      createdAt: DateTime.now(),
    );
    await db.insert('budget', item.toMap());
    return item;
  }

  Future<void> update(BudgetModel model) async {
    final db = await _dbHelper.database;
    await db.update('budget', model.toMap(), where: 'id = ?', whereArgs: [model.id]);
  }

  Future<BudgetModel?> getById(String id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('budget', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return BudgetModel.fromMap(rows.first);
  }

  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete('budget', where: 'id = ?', whereArgs: [id]);
  }

  Future<double> getTotalIncome({DateTime? month}) async {
    final db = await _dbHelper.database;
    List<Map<String, dynamic>> rows;
    if (month != null) {
      final start = DateTime(month.year, month.month, 1);
      final end = DateTime(month.year, month.month + 1, 1);
      rows = await db.query('budget',
          where: 'type = ? AND date >= ? AND date < ?',
          whereArgs: ['income', start.toIso8601String(), end.toIso8601String()]);
    } else {
      rows = await db.query('budget', where: 'type = ?', whereArgs: ['income']);
    }
    double total = 0;
    for (final r in rows) {
      total += (r['amount'] as num).toDouble();
    }
    return total;
  }

  Future<double> getTotalExpenses({DateTime? month}) async {
    final db = await _dbHelper.database;
    List<Map<String, dynamic>> rows;
    if (month != null) {
      final start = DateTime(month.year, month.month, 1);
      final end = DateTime(month.year, month.month + 1, 1);
      rows = await db.query('budget',
          where: 'type = ? AND date >= ? AND date < ?',
          whereArgs: ['expense', start.toIso8601String(), end.toIso8601String()]);
    } else {
      rows = await db.query('budget', where: 'type = ?', whereArgs: ['expense']);
    }
    double total = 0;
    for (final r in rows) {
      total += (r['amount'] as num).toDouble();
    }
    return total;
  }

  Future<Map<String, double>> getExpensesByCategory({DateTime? month}) async {
    final all = await getAll(type: 'expense', from: month != null ? DateTime(month.year, month.month, 1) : null,
        to: month != null ? DateTime(month.year, month.month + 1, 0) : null);
    final Map<String, double> result = {};
    for (final item in all) {
      result[item.category] = (result[item.category] ?? 0) + item.amount;
    }
    return result;
  }
}
