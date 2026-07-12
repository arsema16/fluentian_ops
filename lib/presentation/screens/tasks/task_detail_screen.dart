// lib/presentation/screens/tasks/task_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/store/app_store.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../widgets/info_row.dart';
import '../../../widgets/status_badge.dart';

class TaskDetailScreen extends StatefulWidget {
  final String taskId;
  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _repo = TaskRepository();
  TaskModel? _task;
  bool _loading = true;
  final _commentCtrl = TextEditingController();
  bool _submittingComment = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final task = await _repo.getById(widget.taskId);
    if (mounted) setState(() { _task = task; _loading = false; });
  }

  Future<void> _updateStatus(TaskStatus status) async {
    if (_task == null) return;
    final updated = _task!.copyWith(status: status, updatedAt: DateTime.now());
    await _repo.update(updated);
    await AppStore.instance.logActivity(
      actionType: 'Updated',
      module: 'Task',
      recordTitle: '${_task!.title} → ${status.label}',
      performedBy: SessionService.currentUser?.name ?? '',
    );
    _load();
  }

  Future<void> _addComment() async {
    final content = _commentCtrl.text.trim();
    if (content.isEmpty) return;
    setState(() => _submittingComment = true);
    await _repo.addComment(
      taskId: widget.taskId,
      authorId: SessionService.currentUser!.id,
      authorName: SessionService.currentUser!.name,
      content: content,
    );
    _commentCtrl.clear();
    await _load();
    setState(() => _submittingComment = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task Detail')),
        body: const Center(child: Text('Task not found.')),
      );
    }

    final task = _task!;
    final canEdit = SessionService.isAdminOrManager();
    final isOverdue = task.dueDate.isBefore(DateTime.now()) &&
        task.status != TaskStatus.completed &&
        task.status != TaskStatus.cancelled;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Task Detail'),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/tasks/edit/${task.id}');
                _load();
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(task.title,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      StatusBadge.fromTaskStatus(task.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(task.description,
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.textSecondary)),
                  const Divider(height: 24),
                  InfoRow(label: 'Assigned To', value: task.assigneeName),
                  InfoRow(label: 'Created By', value: task.createdByName),
                  InfoRow(
                    label: 'Priority',
                    value: '',
                    trailing: StatusBadge.fromTaskPriority(task.priority),
                  ),
                  InfoRow(
                    label: 'Due Date',
                    value: '',
                    trailing: Text(
                      DateFormat('MMM d, yyyy').format(task.dueDate),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isOverdue ? AppColors.danger : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (isOverdue)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '⚠ Overdue',
                        style: TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  InfoRow(
                    label: 'Created',
                    value: DateFormat('MMM d, yyyy').format(task.createdAt),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Status update
          if (task.status != TaskStatus.completed && task.status != TaskStatus.cancelled)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Update Status',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: TaskStatus.values
                          .where((s) => s != task.status)
                          .map((s) => OutlinedButton(
                                onPressed: () => _updateStatus(s),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: _statusColor(s),
                                  ),
                                ),
                                child: Text(s.label,
                                    style: TextStyle(color: _statusColor(s), fontSize: 12)),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),

          // Comments
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Comments (${task.comments.length})',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  if (task.comments.isEmpty)
                    const Text('No comments yet.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ...task.comments.map((c) => _CommentTile(comment: c)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Add a comment…',
                            isDense: true,
                          ),
                          maxLines: 2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _submittingComment ? null : _addComment,
                        icon: _submittingComment
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.send, color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(TaskStatus s) {
    switch (s) {
      case TaskStatus.pending:
        return AppColors.statusPending;
      case TaskStatus.inProgress:
        return AppColors.statusInProgress;
      case TaskStatus.underReview:
        return AppColors.info;
      case TaskStatus.completed:
        return AppColors.statusCompleted;
      case TaskStatus.cancelled:
        return AppColors.statusCancelled;
    }
  }
}

class _CommentTile extends StatelessWidget {
  final TaskComment comment;
  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  comment.authorName.isNotEmpty ? comment.authorName[0] : '?',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Text(comment.authorName,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const Spacer(),
              Text(
                DateFormat('MMM d, HH:mm').format(comment.createdAt),
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(comment.content, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
