// lib/data/models/activity_model.dart

class ActivityModel {
  final String id;
  final String actionType;
  final String module;
  final String recordTitle;
  final String performedBy;
  final DateTime dateTime;

  const ActivityModel({
    required this.id,
    required this.actionType,
    required this.module,
    required this.recordTitle,
    required this.performedBy,
    required this.dateTime,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'action_type': actionType,
        'module': module,
        'record_title': recordTitle,
        'performed_by': performedBy,
        'date_time': dateTime.toIso8601String(),
      };

  factory ActivityModel.fromMap(Map<String, dynamic> map) => ActivityModel(
        id: map['id'] as String,
        actionType: map['action_type'] as String,
        module: map['module'] as String,
        recordTitle: map['record_title'] as String,
        performedBy: map['performed_by'] as String,
        dateTime: DateTime.parse(map['date_time'] as String),
      );
}
