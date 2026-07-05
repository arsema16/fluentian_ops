// lib/data/models/staff_model.dart

enum StaffType { staff, intern }

enum InternProgressStatus { notStarted, inProgress, submitted, completed }

extension InternProgressStatusExt on InternProgressStatus {
  String get label {
    switch (this) {
      case InternProgressStatus.notStarted:
        return 'Not Started';
      case InternProgressStatus.inProgress:
        return 'In Progress';
      case InternProgressStatus.submitted:
        return 'Submitted';
      case InternProgressStatus.completed:
        return 'Completed';
    }
  }

  static InternProgressStatus fromString(String v) {
    switch (v.toLowerCase()) {
      case 'inprogress':
      case 'in_progress':
        return InternProgressStatus.inProgress;
      case 'submitted':
        return InternProgressStatus.submitted;
      case 'completed':
        return InternProgressStatus.completed;
      default:
        return InternProgressStatus.notStarted;
    }
  }
}

class StaffModel {
  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String role;
  final String department;
  final bool isActive;
  final String? supervisor;
  final DateTime startDate;
  final StaffType staffType;
  // Intern-specific
  final DateTime? endDate;
  final String? assignedProject;
  final InternProgressStatus? progressStatus;
  final String? finalSubmissionLink;
  final String? evaluationNote;
  final DateTime createdAt;

  const StaffModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    required this.role,
    required this.department,
    this.isActive = true,
    this.supervisor,
    required this.startDate,
    required this.staffType,
    this.endDate,
    this.assignedProject,
    this.progressStatus,
    this.finalSubmissionLink,
    this.evaluationNote,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'role': role,
        'department': department,
        'is_active': isActive ? 1 : 0,
        'supervisor': supervisor,
        'start_date': startDate.toIso8601String(),
        'staff_type': staffType.name,
        'end_date': endDate?.toIso8601String(),
        'assigned_project': assignedProject,
        'progress_status': progressStatus?.name,
        'final_submission_link': finalSubmissionLink,
        'evaluation_note': evaluationNote,
        'created_at': createdAt.toIso8601String(),
      };

  factory StaffModel.fromMap(Map<String, dynamic> map) => StaffModel(
        id: map['id'] as String,
        fullName: map['full_name'] as String,
        email: map['email'] as String,
        phone: map['phone'] as String?,
        role: map['role'] as String,
        department: map['department'] as String,
        isActive: (map['is_active'] as int) == 1,
        supervisor: map['supervisor'] as String?,
        startDate: DateTime.parse(map['start_date'] as String),
        staffType: (map['staff_type'] as String) == 'intern'
            ? StaffType.intern
            : StaffType.staff,
        endDate: map['end_date'] != null
            ? DateTime.parse(map['end_date'] as String)
            : null,
        assignedProject: map['assigned_project'] as String?,
        progressStatus: map['progress_status'] != null
            ? InternProgressStatusExt.fromString(
                map['progress_status'] as String)
            : null,
        finalSubmissionLink: map['final_submission_link'] as String?,
        evaluationNote: map['evaluation_note'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
