// lib/data/repositories/task_repository.dart
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';
import '../models/task_model.dart';

class TaskRepository {
  final _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  Future<List<TaskModel>> getAll({
    String? assigneeId,
    TaskStatus? status,
    String? search,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (assigneeId != null) {
      conditions.add('assignee_id = ?');
      args.add(assigneeId);
    }
    if (status != null) {
      conditions.add('status = ?');
      args.add(status.dbValue);
    }
    if (search != null && search.isNotEmpty) {
      conditions.add('(title LIKE ? OR description LIKE ?)');
      args.addAll(['%$search%', '%$search%']);
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final rows = await db.query('tasks',
      where: where, whereArgs: args.isNotEmpty ? args : null, orderBy: 'created_at DESC');
    final tasks = rows.map(TaskModel.fromMap).toList();

    // Load comments
    final result = <TaskModel>[];
    for (final task in tasks) {
      final commentRows = await db.query('task_comments',
          where: 'task_id = ?', whereArgs: [task.id], orderBy: 'created_at ASC');
      final comments = commentRows.map(TaskComment.fromMap).toList();
      result.add(task.copyWith(comments: comments));
    }
    return result;
  }

  Future<TaskModel?> getById(String id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('tasks', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    final task = TaskModel.fromMap(rows.first);
    final commentRows = await db.query('task_comments',
      where: 'task_id = ?', whereArgs: [id], orderBy: 'created_at ASC');
    return task.copyWith(comments: commentRows.map(TaskComment.fromMap).toList());
  }

  Future<TaskModel> insert(TaskModel model) async {
    final db = await _dbHelper.database;
    final item = TaskModel(
      id: _uuid.v4(),
      title: model.title,
      description: model.description,
      assigneeId: model.assigneeId,
      assigneeName: model.assigneeName,
      createdById: model.createdById,
      createdByName: model.createdByName,
      priority: model.priority,
      dueDate: model.dueDate,
      status: TaskStatus.pending,
      createdAt: DateTime.now(),
    );
    await db.insert('tasks', item.toMap());
    return item;
  }

  Future<void> update(TaskModel model) async {
    final db = await _dbHelper.database;
    final updated = model.copyWith(updatedAt: DateTime.now());
    await db.update('tasks', updated.toMap(), where: 'id = ?', whereArgs: [model.id]);
  }

  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete('task_comments', where: 'task_id = ?', whereArgs: [id]);
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<TaskComment> addComment({
    required String taskId,
    required String authorId,
    required String authorName,
    required String content,
  }) async {
    final db = await _dbHelper.database;
    final comment = TaskComment(
      id: _uuid.v4(),
      taskId: taskId,
      authorId: authorId,
      authorName: authorName,
      content: content,
      createdAt: DateTime.now(),
    );
    await db.insert('task_comments', comment.toMap());
    return comment;
  }

  Future<int> countByStatus(TaskStatus status) async {
    final db = await _dbHelper.database;
    final rows = await db.query('tasks', where: 'status = ?', whereArgs: [status.dbValue]);
    return rows.length;
  }
}
