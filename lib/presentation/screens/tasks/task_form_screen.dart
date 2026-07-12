// lib/presentation/screens/tasks/task_form_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../../core/constants/app_colors.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/session_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/store/app_store.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/app_dropdown.dart';

class TaskFormScreen extends StatefulWidget {
  final String? taskId;
  const TaskFormScreen({super.key, this.taskId});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = TaskRepository();
  final _authService = AuthService();

  bool _loading = false;
  bool _saving = false;

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  TaskPriority _priority = TaskPriority.medium;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 3));
  TaskStatus _status = TaskStatus.pending;

  UserModel? _assignee;
  List<UserModel> _users = [];
  TaskModel? _existing;

  bool get _isEdit => widget.taskId != null;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    if (_isEdit) _loadExisting();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    final users = await _authService.getAllUsers();
    if (mounted) setState(() => _users = users);
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    final task = await _repo.getById(widget.taskId!);
    if (task != null) {
      _existing = task;
      _titleCtrl.text = task.title;
      _descCtrl.text = task.description;
      _priority = task.priority;
      _dueDate = task.dueDate;
      _status = task.status;
    }
    setState(() => _loading = false);
    // Set assignee after users are loaded
    if (_existing != null && _users.isNotEmpty) {
      _assignee = _users.firstWhere(
        (u) => u.id == _existing!.assigneeId,
        orElse: () => _users.first,
      );
      setState(() {});
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_assignee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an assignee')),
      );
      return;
    }
    setState(() => _saving = true);

    final currentUser = SessionService.currentUser!;
    try {
      TaskModel task;
      if (_isEdit && _existing != null) {
        task = _existing!.copyWith(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          assigneeId: _assignee!.id,
          assigneeName: _assignee!.name,
          priority: _priority,
          dueDate: _dueDate,
          status: _status,
          updatedAt: DateTime.now(),
        );
        await _repo.update(task);
        await AppStore.instance.logActivity(
          actionType: 'Updated',
          module: 'Task',
          recordTitle: task.title,
          performedBy: currentUser.name,
        );
      } else {
        task = TaskModel(
          id: '',
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          assigneeId: _assignee!.id,
          assigneeName: _assignee!.name,
          createdById: currentUser.id,
          createdByName: currentUser.name,
          priority: _priority,
          dueDate: _dueDate,
          status: TaskStatus.pending,
          createdAt: DateTime.now(),
        );
        await _repo.insert(task);
        await AppStore.instance.logActivity(
          actionType: 'Created',
          module: 'Task',
          recordTitle: task.title,
          performedBy: currentUser.name,
        );
      }

      // Schedule a notification for the due date (1 day before)
      final notificationId = task.id.hashCode;
      final scheduledDate = tz.TZDateTime.from(
        _dueDate.subtract(const Duration(days: 1)),
        tz.local,
      );

      await NotificationService.scheduleNotification(
        id: notificationId,
        title: 'Task Reminder',
        body: '"${task.title}" is due tomorrow!',
        scheduledDate: scheduledDate,
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(_isEdit ? 'Edit Task' : 'New Task'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            AppTextField(
                              label: 'Task Title *',
                              hint: 'Enter task title',
                              controller: _titleCtrl,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Title is required'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Description *',
                              hint: 'Describe the task…',
                              controller: _descCtrl,
                              maxLines: 4,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Description is required'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            AppDropdown<UserModel>(
                              label: 'Assign To *',
                              value: _assignee,
                              hint: 'Select assignee',
                              items: _users
                                  .map((u) => DropdownMenuItem(
                                      value: u,
                                      child: Text('${u.name} (${u.role.label})')))
                                  .toList(),
                              onChanged: (v) => setState(() => _assignee = v),
                              validator: (v) =>
                                  v == null ? 'Assignee is required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppDropdown<TaskPriority>(
                              label: 'Priority *',
                              value: _priority,
                              items: TaskPriority.values
                                  .map((p) => DropdownMenuItem(
                                      value: p, child: Text(p.label)))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _priority = v ?? TaskPriority.medium),
                            ),
                            const SizedBox(height: 14),
                            if (_isEdit)
                              AppDropdown<TaskStatus>(
                                label: 'Status',
                                value: _status,
                                items: TaskStatus.values
                                    .map((s) => DropdownMenuItem(
                                        value: s, child: Text(s.label)))
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _status = v ?? TaskStatus.pending),
                              ),
                            if (_isEdit) const SizedBox(height: 14),
                            AppTextField(
                              label: 'Due Date *',
                              controller: TextEditingController(
                                  text: DateFormat('MMM d, yyyy').format(_dueDate)),
                              readOnly: true,
                              onTap: _pickDate,
                              suffixIcon: const Icon(Icons.calendar_today_outlined),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _submit,
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Text(_isEdit ? 'Save Changes' : 'Create Task'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
