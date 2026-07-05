// lib/data/models/reference_letter_model.dart

enum ReferenceLetterStatus { draft, approved, issued, archived }

extension ReferenceLetterStatusExt on ReferenceLetterStatus {
  String get label {
    switch (this) {
      case ReferenceLetterStatus.draft:
        return 'Draft';
      case ReferenceLetterStatus.approved:
        return 'Approved';
      case ReferenceLetterStatus.issued:
        return 'Issued';
      case ReferenceLetterStatus.archived:
        return 'Archived';
    }
  }

  static ReferenceLetterStatus fromString(String v) {
    switch (v.toLowerCase()) {
      case 'approved':
        return ReferenceLetterStatus.approved;
      case 'issued':
        return ReferenceLetterStatus.issued;
      case 'archived':
        return ReferenceLetterStatus.archived;
      default:
        return ReferenceLetterStatus.draft;
    }
  }
}

class ReferenceLetterModel {
  final String id;
  final String referenceNumber;
  final String personOrOrganization;
  final String purpose;
  final DateTime issuedDate;
  final String preparedBy;
  final String approvedBy;
  final ReferenceLetterStatus status;
  final String? notes;
  final String? attachmentPath;
  final String createdBy;
  final DateTime createdAt;

  const ReferenceLetterModel({
    required this.id,
    required this.referenceNumber,
    required this.personOrOrganization,
    required this.purpose,
    required this.issuedDate,
    required this.preparedBy,
    required this.approvedBy,
    required this.status,
    this.notes,
    this.attachmentPath,
    required this.createdBy,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'reference_number': referenceNumber,
        'person_or_organization': personOrOrganization,
        'purpose': purpose,
        'issued_date': issuedDate.toIso8601String(),
        'prepared_by': preparedBy,
        'approved_by': approvedBy,
        'status': status.name,
        'notes': notes,
        'attachment_path': attachmentPath,
        'created_by': createdBy,
        'created_at': createdAt.toIso8601String(),
      };

  factory ReferenceLetterModel.fromMap(Map<String, dynamic> map) =>
      ReferenceLetterModel(
        id: map['id'] as String,
        referenceNumber: map['reference_number'] as String,
        personOrOrganization: map['person_or_organization'] as String,
        purpose: map['purpose'] as String,
        issuedDate: DateTime.parse(map['issued_date'] as String),
        preparedBy: map['prepared_by'] as String,
        approvedBy: map['approved_by'] as String,
        status: ReferenceLetterStatusExt.fromString(map['status'] as String),
        notes: map['notes'] as String?,
        attachmentPath: map['attachment_path'] as String?,
        createdBy: map['created_by'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
