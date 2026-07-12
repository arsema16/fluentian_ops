// lib/data/repositories/reference_letter_repository.dart
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';
import '../models/reference_letter_model.dart';

class ReferenceLetterRepository {
  final _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  Future<List<ReferenceLetterModel>> getAll({
    String? status,
    String? search,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (status != null) {
      conditions.add('status = ?');
      args.add(status);
    }
    if (search != null && search.isNotEmpty) {
      conditions.add('(person_or_organization LIKE ? OR reference_number LIKE ? OR purpose LIKE ?)');
      args.addAll(['%$search%', '%$search%', '%$search%']);
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final rows = await db.query('reference_letters',
      where: where, whereArgs: args.isNotEmpty ? args : null, orderBy: 'created_at DESC');
    return rows.map(ReferenceLetterModel.fromMap).toList();
  }

  Future<ReferenceLetterModel> insert(ReferenceLetterModel model) async {
    final db = await _dbHelper.database;
    final item = ReferenceLetterModel(
      id: _uuid.v4(),
      referenceNumber: model.referenceNumber,
      personOrOrganization: model.personOrOrganization,
      purpose: model.purpose,
      issuedDate: model.issuedDate,
      preparedBy: model.preparedBy,
      approvedBy: model.approvedBy,
      status: model.status,
      notes: model.notes,
      attachmentPath: model.attachmentPath,
      createdBy: model.createdBy,
      createdAt: DateTime.now(),
    );
    await db.insert('reference_letters', item.toMap());
    return item;
  }

  Future<void> update(ReferenceLetterModel model) async {
    final db = await _dbHelper.database;
    await db.update('reference_letters', model.toMap(),
      where: 'id = ?', whereArgs: [model.id]);
  }

  Future<ReferenceLetterModel?> getById(String id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('reference_letters', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return ReferenceLetterModel.fromMap(rows.first);
  }

  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete('reference_letters', where: 'id = ?', whereArgs: [id]);
  }
}
