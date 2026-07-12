// lib/data/repositories/staff_repository.dart
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';
import '../models/staff_model.dart';

class StaffRepository {
  final _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  Future<List<StaffModel>> getAll({
    StaffType? staffType,
    bool? isActive,
    String? search,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (staffType != null) {
      conditions.add('staff_type = ?');
      args.add(staffType.name);
    }
    if (isActive != null) {
      conditions.add('is_active = ?');
      args.add(isActive ? 1 : 0);
    }
    if (search != null && search.isNotEmpty) {
      conditions.add('(full_name LIKE ? OR email LIKE ? OR department LIKE ?)');
      args.addAll(['%$search%', '%$search%', '%$search%']);
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final rows = await db.query('staff',
      where: where, whereArgs: args.isNotEmpty ? args : null, orderBy: 'full_name ASC');
    return rows.map(StaffModel.fromMap).toList();
  }

  Future<StaffModel> insert(StaffModel model) async {
    final db = await _dbHelper.database;
    final item = StaffModel(
      id: _uuid.v4(),
      fullName: model.fullName,
      email: model.email,
      phone: model.phone,
      role: model.role,
      department: model.department,
      isActive: model.isActive,
      supervisor: model.supervisor,
      startDate: model.startDate,
      staffType: model.staffType,
      endDate: model.endDate,
      assignedProject: model.assignedProject,
      progressStatus: model.progressStatus,
      finalSubmissionLink: model.finalSubmissionLink,
      evaluationNote: model.evaluationNote,
      createdAt: DateTime.now(),
    );
    await db.insert('staff', item.toMap());
    return item;
  }

  Future<void> update(StaffModel model) async {
    final db = await _dbHelper.database;
    await db.update('staff', model.toMap(), where: 'id = ?', whereArgs: [model.id]);
  }

  Future<StaffModel?> getById(String id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('staff', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return StaffModel.fromMap(rows.first);
  }

  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete('staff', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countActive() async {
    final db = await _dbHelper.database;
    final rows = await db.query('staff', where: 'is_active = 1');
    return rows.length;
  }
}
