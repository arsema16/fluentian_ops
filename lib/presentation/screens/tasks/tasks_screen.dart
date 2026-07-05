// lib/presentation/screens/tasks/tasks_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/confirm_dialog.dart';
import '../../../widgets/status_badge.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _repo = TaskRepository();
  List<TaskModel> _tasks = [];
  bool _loading = true;

  TaskStatus? _filterStatus;
  final _searchCtrl = TextEditingController();
  String _search = '';

  final _isAdminOrManager = SessionService.isAdminOrManager();
  final _currentUser = SessionService.currentUser;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final tasks = await _repo.getAll(
      assigneeId: _isAdminOrManager ? null : _currentUser?.id,
      status: _filterStatus,
      search: _search.isEmpty ? null : _search,
    );
    if (mounted) setState(() { _tasks = tasks; _loading = false; });
  }

  Future<void> _delete(TaskModel task) async {
    final confirm = await showConfirmDialog(context,
        title: 'Delete Task',
        message: 'Delete "${task.title}"? This cannot be undone.');
    if (!confirm) return;
    await _repo.delete(task.id);
    await DatabaseHelper().logActivity(
      actionType: 'Deleted',
      module: 'Task',
      recordTitle: task.title,
      performedBy: _currentUser?.name ?? '',
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text('Tasks'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/tasks/add');
          _load();
        },
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
      body: Column(
        children: [
          // Search + filter bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) { _search = v; _load(); },
                    decoration: InputDecoration(
                      hintText: 'Search tasks…',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      suffixIcon: _search.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () { _searchCtrl.clear(); _search = ''; _load(); },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  selected: _filterStatus != null,
                  label: _filterStatus?.label ?? 'All',
                  onTap: _showFilterSheet,
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                    ? EmptyState(
                        message: 'No tasks found',
                        subtitle: _isAdminOrManager
                            ? 'Create a task to assign to your team'
                            : 'No tasks assigned to you yet',
                        icon: Icons.task_alt_outlined,
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                          itemCount: _tasks.length,
                          itemBuilder: (_, i) => _TaskTile(
                            task: _tasks[i],
                            onTap: () async {
                              await context.push('/tasks/detail/${_tasks[i].id}');
                              _load();
                            },
                            onEdit: _isAdminOrManager
                                ? () async {
                                    await context.push('/tasks/edit/${_tasks[i].id}');
                                    _load();
                                  }
                                : null,
                            onDelete: _isAdminOrManager
                                ? () => _delete(_tasks[i])
                                : null,
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Filter by Status',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            ListTile(
              title: const Text('All'),
              trailing: _filterStatus == null
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () {
                Navigator.pop(context);
                setState(() => _filterStatus = null);
                _load();
              },
            ),
            ...TaskStatus.values.map((s) => ListTile(
                  title: Text(s.label),
                  trailing: _filterStatus == s
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _filterStatus = s);
                    _load();
                  },
                )),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final bool selected;
  final String label;
  final VoidCallback onTap;

  const _FilterChip({required this.selected, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? AppColors.primary : AppColors.divider),
        ),
        child: Row(
          children: [
            Icon(Icons.filter_list,
                size: 16,
                color: selected ? Colors.white : AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.white : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _TaskTile({
    required this.task,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  Color get _priorityColor {
    switch (task.priority) {
      case TaskPriority.low:
        return AppColors.priorityLow;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.urgent:
        return AppColors.priorityUrgent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.dueDate.isBefore(DateTime.now()) &&
        task.status != TaskStatus.completed &&
        task.status != TaskStatus.cancelled;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        onLongPress: (onEdit != null || onDelete != null) ? () => _showActions(context) : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _priorityColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(task.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 15)),
                        const SizedBox(height: 4),
                        Text(task.description,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  StatusBadge.fromTaskStatus(task.status),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(task.assigneeName,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const Spacer(),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: isOverdue ? AppColors.danger : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('MMM d').format(task.dueDate),
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverdue ? AppColors.danger : AppColors.textSecondary,
                      fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge.fromTaskPriority(task.priority),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onEdit != null)
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit Task'),
                onTap: () { Navigator.pop(context); onEdit!(); },
              ),
            if (onDelete != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.danger),
                title: const Text('Delete Task', style: TextStyle(color: AppColors.danger)),
                onTap: () { Navigator.pop(context); onDelete!(); },
              ),
          ],
        ),
      ),
    );
  }
}
