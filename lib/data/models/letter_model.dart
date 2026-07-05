// lib/data/models/letter_model.dart

enum LetterType { inbound, outbound }

enum InboundLetterStatus { received, reviewed, responded, archived }

extension InboundLetterStatusExt on InboundLetterStatus {
  String get label {
    switch (this) {
      case InboundLetterStatus.received:
        return 'Received';
      case InboundLetterStatus.reviewed:
        return 'Reviewed';
      case InboundLetterStatus.responded:
        return 'Responded';
      case InboundLetterStatus.archived:
        return 'Archived';
    }
  }

  static InboundLetterStatus fromString(String v) {
    switch (v.toLowerCase()) {
      case 'reviewed':
        return InboundLetterStatus.reviewed;
      case 'responded':
        return InboundLetterStatus.responded;
      case 'archived':
        return InboundLetterStatus.archived;
      default:
        return InboundLetterStatus.received;
    }
  }
}

enum OutboundLetterStatus { drafted, sent, delivered, archived }

extension OutboundLetterStatusExt on OutboundLetterStatus {
  String get label {
    switch (this) {
      case OutboundLetterStatus.drafted:
        return 'Drafted';
      case OutboundLetterStatus.sent:
        return 'Sent';
      case OutboundLetterStatus.delivered:
        return 'Delivered';
      case OutboundLetterStatus.archived:
        return 'Archived';
    }
  }

  static OutboundLetterStatus fromString(String v) {
    switch (v.toLowerCase()) {
      case 'sent':
        return OutboundLetterStatus.sent;
      case 'delivered':
        return OutboundLetterStatus.delivered;
      case 'archived':
        return OutboundLetterStatus.archived;
      default:
        return OutboundLetterStatus.drafted;
    }
  }
}

class InboundLetterModel {
  final String id;
  final String referenceNumber;
  final String sender;
  final DateTime receivedDate;
  final String subject;
  final String description;
  final String assignedPerson;
  final InboundLetterStatus status;
  final String? attachmentPath;
  final String createdBy;
  final DateTime createdAt;

  const InboundLetterModel({
    required this.id,
    required this.referenceNumber,
    required this.sender,
    required this.receivedDate,
    required this.subject,
    required this.description,
    required this.assignedPerson,
    required this.status,
    this.attachmentPath,
    required this.createdBy,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'reference_number': referenceNumber,
        'sender': sender,
        'received_date': receivedDate.toIso8601String(),
        'subject': subject,
        'description': description,
        'assigned_person': assignedPerson,
        'status': status.name,
        'attachment_path': attachmentPath,
        'created_by': createdBy,
        'created_at': createdAt.toIso8601String(),
      };

  factory InboundLetterModel.fromMap(Map<String, dynamic> map) =>
      InboundLetterModel(
        id: map['id'] as String,
        referenceNumber: map['reference_number'] as String,
        sender: map['sender'] as String,
        receivedDate: DateTime.parse(map['received_date'] as String),
        subject: map['subject'] as String,
        description: map['description'] as String,
        assignedPerson: map['assigned_person'] as String,
        status: InboundLetterStatusExt.fromString(map['status'] as String),
        attachmentPath: map['attachment_path'] as String?,
        createdBy: map['created_by'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}

class OutboundLetterModel {
  final String id;
  final String referenceNumber;
  final String recipient;
  final DateTime sentDate;
  final String subject;
  final String description;
  final String preparedBy;
  final OutboundLetterStatus status;
  final String? attachmentPath;
  final String createdBy;
  final DateTime createdAt;

  const OutboundLetterModel({
    required this.id,
    required this.referenceNumber,
    required this.recipient,
    required this.sentDate,
    required this.subject,
    required this.description,
    required this.preparedBy,
    required this.status,
    this.attachmentPath,
    required this.createdBy,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'reference_number': referenceNumber,
        'recipient': recipient,
        'sent_date': sentDate.toIso8601String(),
        'subject': subject,
        'description': description,
        'prepared_by': preparedBy,
        'status': status.name,
        'attachment_path': attachmentPath,
        'created_by': createdBy,
        'created_at': createdAt.toIso8601String(),
      };

  factory OutboundLetterModel.fromMap(Map<String, dynamic> map) =>
      OutboundLetterModel(
        id: map['id'] as String,
        referenceNumber: map['reference_number'] as String,
        recipient: map['recipient'] as String,
        sentDate: DateTime.parse(map['sent_date'] as String),
        subject: map['subject'] as String,
        description: map['description'] as String,
        preparedBy: map['prepared_by'] as String,
        status: OutboundLetterStatusExt.fromString(map['status'] as String),
        attachmentPath: map['attachment_path'] as String?,
        createdBy: map['created_by'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
