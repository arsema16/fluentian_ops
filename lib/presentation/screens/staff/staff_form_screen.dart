// lib/presentation/screens/staff/staff_form_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/store/app_store.dart';
import '../../../data/models/staff_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/staff_repository.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/app_dropdown.dart';

class StaffFormScreen extends StatefulWidget {
  final String? staffId;
  const StaffFormScreen({super.key, this.staffId});

  @override
  State<StaffFormScreen> createState() => _StaffFormScreenState();
}

class _StaffFormScreenState extends State<StaffFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = StaffRepository();
  final _authService = AuthService();
  bool _loading = false, _saving = false;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _deptCtrl = TextEditingController();
  final _supervisorCtrl = TextEditingController();
  final _projectCtrl = TextEditingController();
  final _submissionCtrl = TextEditingController();
  final _evalCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  StaffType _staffType = StaffType.staff;
  bool _isActive = true;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  InternProgressStatus _progressStatus = InternProgressStatus.notStarted;

  StaffModel? _existing;
  bool get _isEdit => widget.staffId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _loadExisting();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _roleCtrl.dispose();
    _deptCtrl.dispose();
    _supervisorCtrl.dispose();
    _projectCtrl.dispose();
    _submissionCtrl.dispose();
    _evalCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    final staff = await _repo.getAll();
    _existing = staff.firstWhere((s) => s.id == widget.staffId);
    if (_existing != null) {
      final s = _existing!;
      _nameCtrl.text = s.fullName;
      _emailCtrl.text = s.email;
      _phoneCtrl.text = s.phone ?? '';
      _roleCtrl.text = s.role;
      _deptCtrl.text = s.department;
      _supervisorCtrl.text = s.supervisor ?? '';
      _staffType = s.staffType;
      _isActive = s.isActive;
      _startDate = s.startDate;
      _endDate = s.endDate;
      _projectCtrl.text = s.assignedProject ?? '';
      _progressStatus = s.progressStatus ?? InternProgressStatus.notStarted;
      _submissionCtrl.text = s.finalSubmissionLink ?? '';
      _evalCtrl.text = s.evaluationNote ?? '';
    }
    setState(() => _loading = false);
  }

  Future<void> _pickDate({required bool isStart}) async {
    final current = isStart ? _startDate : (_endDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) { _startDate = picked; } else { _endDate = picked; }
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final model = StaffModel(
        id: _existing?.id ?? '',
        fullName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        role: _roleCtrl.text.trim(),
        department: _deptCtrl.text.trim(),
        isActive: _isActive,
        supervisor: _supervisorCtrl.text.trim().isEmpty ? null : _supervisorCtrl.text.trim(),
        startDate: _startDate,
        staffType: _staffType,
        endDate: _staffType == StaffType.intern ? _endDate : null,
        assignedProject: _staffType == StaffType.intern && _projectCtrl.text.trim().isNotEmpty
            ? _projectCtrl.text.trim()
            : null,
        progressStatus: _staffType == StaffType.intern ? _progressStatus : null,
        finalSubmissionLink: _staffType == StaffType.intern && _submissionCtrl.text.trim().isNotEmpty
            ? _submissionCtrl.text.trim()
            : null,
        evaluationNote: _evalCtrl.text.trim().isEmpty ? null : _evalCtrl.text.trim(),
        createdAt: DateTime.now(),
      );
      if (_isEdit) {
        await _repo.update(model);
      } else {
        // Create both staff record and user account
        await _repo.insert(model);
        await _authService.createUser(
          name: model.fullName,
          email: model.email,
          password: _passwordCtrl.text.trim(),
          role: UserRole.staff,
          department: model.department,
          phone: model.phone,
        );
      }
      await AppStore.instance.logActivity(
        actionType: _isEdit ? 'Updated' : 'Added',
        module: _staffType == StaffType.intern ? 'Intern' : 'Staff',
        recordTitle: model.fullName,
        performedBy: SessionService.currentUser?.name ?? '',
      );
      if (mounted) { Navigator.pop(context, true); }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) { setState(() => _saving = false); }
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
        title: Text(_isEdit ? 'Edit Record' : 'Add Staff/Intern'),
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
                    // Type + Active
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Record Type',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 8),
                            SegmentedButton<StaffType>(
                              segments: const [
                                ButtonSegment(
                                    value: StaffType.staff,
                                    label: Text('Staff'),
                                    icon: Icon(Icons.person_outline)),
                                ButtonSegment(
                                    value: StaffType.intern,
                                    label: Text('Intern'),
                                    icon: Icon(Icons.school_outlined)),
                              ],
                              selected: {_staffType},
                              onSelectionChanged: (v) =>
                                  setState(() => _staffType = v.first),
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile(
                              value: _isActive,
                              onChanged: (v) => setState(() => _isActive = v),
                              title: const Text('Active',
                                  style: TextStyle(fontSize: 13)),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Basic info
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            AppTextField(
                              label: 'Full Name *',
                              controller: _nameCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Email *',
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Required';
                                if (!v.contains('@')) return 'Invalid email';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Phone',
                              hint: 'e.g. +1 234 567 8900 (include country code)',
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Role / Position *',
                              hint: 'e.g. Software Developer, HR Officer',
                              controller: _roleCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Department / Team *',
                              controller: _deptCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Supervisor',
                              hint: 'Direct supervisor name',
                              controller: _supervisorCtrl,
                            ),
                            if (!_isEdit) ...[
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Password *',
                                controller: _passwordCtrl,
                                obscureText: true,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return 'Required';
                                  if (!AuthService.isPasswordStrong(v)) {
                                    return 'Password must be at least 8 characters, include uppercase, lowercase, and number';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Confirm Password *',
                                controller: _confirmPasswordCtrl,
                                obscureText: true,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return 'Required';
                                  if (v != _passwordCtrl.text) return 'Passwords do not match';
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Start Date *',
                              controller: TextEditingController(
                                  text: DateFormat('MMM d, yyyy').format(_startDate)),
                              readOnly: true,
                              onTap: () => _pickDate(isStart: true),
                              suffixIcon: const Icon(Icons.calendar_today_outlined),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Intern-specific
                    if (_staffType == StaffType.intern) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Intern Details',
                                  style: TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'End Date',
                                controller: TextEditingController(
                                    text: _endDate != null
                                        ? DateFormat('MMM d, yyyy').format(_endDate!)
                                        : ''),
                                readOnly: true,
                                hint: 'Select end date',
                                onTap: () => _pickDate(isStart: false),
                                suffixIcon: const Icon(Icons.calendar_today_outlined),
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Assigned Project',
                                controller: _projectCtrl,
                                hint: 'Project name',
                              ),
                              const SizedBox(height: 14),
                              AppDropdown<InternProgressStatus>(
                                label: 'Progress Status',
                                value: _progressStatus,
                                items: InternProgressStatus.values
                                    .map((s) => DropdownMenuItem(
                                        value: s, child: Text(s.label)))
                                    .toList(),
                                onChanged: (v) => setState(
                                    () => _progressStatus = v ?? InternProgressStatus.notStarted),
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Final Submission Link',
                                hint: 'GitHub repo or submission URL',
                                controller: _submissionCtrl,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: AppTextField(
                          label: 'Evaluation Note',
                          hint: 'Performance notes or evaluation…',
                          controller: _evalCtrl,
                          maxLines: 3,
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
                                width: 20, height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Text(_isEdit ? 'Save Changes' : 'Add Record'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
