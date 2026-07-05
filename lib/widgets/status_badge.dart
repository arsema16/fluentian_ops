// lib/widgets/status_badge.dart
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../data/models/task_model.dart';
import '../data/models/letter_model.dart';
import '../data/models/reference_letter_model.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? textColor;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.textColor,
  });

  factory StatusBadge.fromTaskStatus(TaskStatus status) {
    Color color;
    switch (status) {
      case TaskStatus.pending:
        color = AppColors.statusPending;
        break;
      case TaskStatus.inProgress:
        color = AppColors.statusInProgress;
        break;
      case TaskStatus.underReview:
        color = AppColors.info;
        break;
      case TaskStatus.completed:
        color = AppColors.statusCompleted;
        break;
      case TaskStatus.cancelled:
        color = AppColors.statusCancelled;
        break;
    }
    return StatusBadge(label: status.label, color: color);
  }

  factory StatusBadge.fromTaskPriority(TaskPriority priority) {
    Color color;
    switch (priority) {
      case TaskPriority.low:
        color = AppColors.priorityLow;
        break;
      case TaskPriority.medium:
        color = AppColors.priorityMedium;
        break;
      case TaskPriority.high:
        color = AppColors.priorityHigh;
        break;
      case TaskPriority.urgent:
        color = AppColors.priorityUrgent;
        break;
    }
    return StatusBadge(label: priority.label, color: color);
  }

  factory StatusBadge.fromInboundStatus(InboundLetterStatus status) {
    Color color;
    switch (status) {
      case InboundLetterStatus.received:
        color = AppColors.info;
        break;
      case InboundLetterStatus.reviewed:
        color = AppColors.priorityMedium;
        break;
      case InboundLetterStatus.responded:
        color = AppColors.statusCompleted;
        break;
      case InboundLetterStatus.archived:
        color = AppColors.statusCancelled;
        break;
    }
    return StatusBadge(label: status.label, color: color);
  }

  factory StatusBadge.fromOutboundStatus(OutboundLetterStatus status) {
    Color color;
    switch (status) {
      case OutboundLetterStatus.drafted:
        color = AppColors.statusPending;
        break;
      case OutboundLetterStatus.sent:
        color = AppColors.info;
        break;
      case OutboundLetterStatus.delivered:
        color = AppColors.statusCompleted;
        break;
      case OutboundLetterStatus.archived:
        color = AppColors.statusCancelled;
        break;
    }
    return StatusBadge(label: status.label, color: color);
  }

  factory StatusBadge.fromRefLetterStatus(ReferenceLetterStatus status) {
    Color color;
    switch (status) {
      case ReferenceLetterStatus.draft:
        color = AppColors.statusPending;
        break;
      case ReferenceLetterStatus.approved:
        color = AppColors.info;
        break;
      case ReferenceLetterStatus.issued:
        color = AppColors.statusCompleted;
        break;
      case ReferenceLetterStatus.archived:
        color = AppColors.statusCancelled;
        break;
    }
    return StatusBadge(label: status.label, color: color);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? color,
        ),
      ),
    );
  }
}
