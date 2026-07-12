// lib/data/repositories/letter_repository.dart
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';
import '../models/letter_model.dart';

class LetterRepository {
  final _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  // ── Inbound ──────────────────────────────────────────────────────────────

  Future<List<InboundLetterModel>> getInbound({
    String? status,
    DateTime? from,
    DateTime? to,
    String? search,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (status != null) {
      conditions.add('status = ?');
      args.add(status);
    }
    if (from != null) {
      conditions.add('received_date >= ?');
      args.add(from.toIso8601String());
    }
    if (to != null) {
      conditions.add('received_date <= ?');
      args.add(to.toIso8601String());
    }
    if (search != null && search.isNotEmpty) {
      conditions.add('(subject LIKE ? OR sender LIKE ? OR reference_number LIKE ?)');
      args.addAll(['%$search%', '%$search%', '%$search%']);
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final rows = await db.query('inbound_letters',
      where: where, whereArgs: args.isNotEmpty ? args : null, orderBy: 'received_date DESC');
    return rows.map(InboundLetterModel.fromMap).toList();
  }

  Future<InboundLetterModel> insertInbound(InboundLetterModel model) async {
    final db = await _dbHelper.database;
    final item = InboundLetterModel(
      id: _uuid.v4(),
      referenceNumber: model.referenceNumber,
      sender: model.sender,
      receivedDate: model.receivedDate,
      subject: model.subject,
      description: model.description,
      assignedPerson: model.assignedPerson,
      status: model.status,
      attachmentPath: model.attachmentPath,
      createdBy: model.createdBy,
      createdAt: DateTime.now(),
    );
    await db.insert('inbound_letters', item.toMap());
    return item;
  }

  Future<void> updateInbound(InboundLetterModel model) async {
    final db = await _dbHelper.database;
    await db.update('inbound_letters', model.toMap(), where: 'id = ?', whereArgs: [model.id]);
  }

  Future<InboundLetterModel?> getInboundById(String id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('inbound_letters', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return InboundLetterModel.fromMap(rows.first);
  }

  Future<void> deleteInbound(String id) async {
    final db = await _dbHelper.database;
    await db.delete('inbound_letters', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countInbound() async {
    final db = await _dbHelper.database;
    final rows = await db.query('inbound_letters');
    return rows.length;
  }

  // ── Outbound ─────────────────────────────────────────────────────────────

  Future<List<OutboundLetterModel>> getOutbound({
    String? status,
    DateTime? from,
    DateTime? to,
    String? search,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (status != null) {
      conditions.add('status = ?');
      args.add(status);
    }
    if (from != null) {
      conditions.add('sent_date >= ?');
      args.add(from.toIso8601String());
    }
    if (to != null) {
      conditions.add('sent_date <= ?');
      args.add(to.toIso8601String());
    }
    if (search != null && search.isNotEmpty) {
      conditions.add('(subject LIKE ? OR recipient LIKE ? OR reference_number LIKE ?)');
      args.addAll(['%$search%', '%$search%', '%$search%']);
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final rows = await db.query('outbound_letters',
      where: where, whereArgs: args.isNotEmpty ? args : null, orderBy: 'sent_date DESC');
    return rows.map(OutboundLetterModel.fromMap).toList();
  }

  Future<OutboundLetterModel> insertOutbound(OutboundLetterModel model) async {
    final db = await _dbHelper.database;
    final item = OutboundLetterModel(
      id: _uuid.v4(),
      referenceNumber: model.referenceNumber,
      recipient: model.recipient,
      sentDate: model.sentDate,
      subject: model.subject,
      description: model.description,
      preparedBy: model.preparedBy,
      status: model.status,
      attachmentPath: model.attachmentPath,
      createdBy: model.createdBy,
      createdAt: DateTime.now(),
    );
    await db.insert('outbound_letters', item.toMap());
    return item;
  }

  Future<void> updateOutbound(OutboundLetterModel model) async {
    final db = await _dbHelper.database;
    await db.update('outbound_letters', model.toMap(), where: 'id = ?', whereArgs: [model.id]);
  }

  Future<OutboundLetterModel?> getOutboundById(String id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('outbound_letters', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return OutboundLetterModel.fromMap(rows.first);
  }

  Future<void> deleteOutbound(String id) async {
    final db = await _dbHelper.database;
    await db.delete('outbound_letters', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countOutbound() async {
    final db = await _dbHelper.database;
    final rows = await db.query('outbound_letters');
    return rows.length;
  }
}
