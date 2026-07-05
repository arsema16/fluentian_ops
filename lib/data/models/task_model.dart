// lib/data/models/task_model.dart

enum TaskPriority { low, medium, high, urgent }

extension TaskPriorityExt on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.urgent:
        return 'Urgent';
    }
  }

  static TaskPriority fromString(String v) {
    switch (v.toLowerCase()) {
      case 'medium':
        return TaskPriority.medium;
      case 'high':
        return TaskPriority.high;
      case 'urgent':
        return TaskPriority.urgent;
      default:
        return TaskPriority.low;
    }
  }
}

enum TaskStatus { pending, inProgress, underReview, completed, cancelled }

extension TaskStatusExt on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.underReview:
        return 'Under Review';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.cancelled:
        return 'Cancelled';
    }
  }

  static TaskStatus fromString(String v) {
    switch (v.toLowerCase()) {
      case 'inprogress':
      case 'in_progress':
        return TaskStatus.inProgress;
      case 'underreview':
      case 'under_review':
        return TaskStatus.underReview;
      case 'completed':
        return TaskStatus.completed;
      case 'cancelled':
        return TaskStatus.cancelled;
      default:
        return TaskStatus.pending;
    }
  }

  String get dbValue {
    switch (this) {
      case TaskStatus.inProgress:
        return 'in_progress';
      case TaskStatus.underReview:
        return 'under_review';
      default:
        return name;
    }
  }
}

class TaskComment {
  final String id;
  final String taskId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;

  const TaskComment({
    required this.id,
    required this.taskId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'task_id': taskId,
        'author_id': authorId,
        'author_name': authorName,
        'content': content,
        'created_at': createdAt.toIso8601String(),
      };

  factory TaskComment.fromMap(Map<String, dynamic> map) => TaskComment(
        id: map['id'] as String,
        taskId: map['task_id'] as String,
        authorId: map['author_id'] as String,
        authorName: map['author_name'] as String,
        content: map['content'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String assigneeId;
  final String assigneeName;
  final String createdById;
  final String createdByName;
  final TaskPriority priority;
  final DateTime dueDate;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<TaskComment> comments;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.assigneeId,
    required this.assigneeName,
    required this.createdById,
    required this.createdByName,
    required this.priority,
    required this.dueDate,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.comments = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'assignee_id': assigneeId,
        'assignee_name': assigneeName,
        'created_by_id': createdById,
        'created_by_name': createdByName,
        'priority': priority.name,
        'due_date': dueDate.toIso8601String(),
        'status': status.dbValue,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  factory TaskModel.fromMap(Map<String, dynamic> map) => TaskModel(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String,
        assigneeId: map['assignee_id'] as String,
        assigneeName: map['assignee_name'] as String,
        createdById: map['created_by_id'] as String,
        createdByName: map['created_by_name'] as String,
        priority: TaskPriorityExt.fromString(map['priority'] as String),
        dueDate: DateTime.parse(map['due_date'] as String),
        status: TaskStatusExt.fromString(map['status'] as String),
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: map['updated_at'] != null
            ? DateTime.parse(map['updated_at'] as String)
            : null,
      );

  TaskModel copyWith({
    String? title,
    String? description,
    String? assigneeId,
    String? assigneeName,
    TaskPriority? priority,
    DateTime? dueDate,
    TaskStatus? status,
    DateTime? updatedAt,
    List<TaskComment>? comments,
  }) =>
      TaskModel(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        assigneeId: assigneeId ?? this.assigneeId,
        assigneeName: assigneeName ?? this.assigneeName,
        createdById: createdById,
        createdByName: createdByName,
        priority: priority ?? this.priority,
        dueDate: dueDate ?? this.dueDate,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        comments: comments ?? this.comments,
      );
}
