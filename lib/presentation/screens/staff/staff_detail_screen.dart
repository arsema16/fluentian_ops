// lib/presentation/screens/staff/staff_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/models/staff_model.dart';
import '../../../data/repositories/staff_repository.dart';
import '../../../widgets/info_row.dart';

class StaffDetailScreen extends StatefulWidget {
  final String staffId;
  const StaffDetailScreen({super.key, required this.staffId});

  @override
  State<StaffDetailScreen> createState() => _StaffDetailScreenState();
}

class _StaffDetailScreenState extends State<StaffDetailScreen> {
  final _repo = StaffRepository();
  StaffModel? _staff;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final staff = await _repo.getById(widget.staffId);
    if (mounted) setState(() { _staff = staff; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_staff == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Staff/Intern Detail')),
        body: const Center(child: Text('Staff not found.')),
      );
    }

    final staff = _staff!;
    final canEdit = SessionService.isAdminOrManager();
    final isIntern = staff.staffType == StaffType.intern;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Staff/Intern Detail'),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/staff/edit/${staff.id}');
                _load();
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(staff.fullName,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: staff.isActive ? AppColors.accent.withValues(alpha: 0.1) : AppColors.danger.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          staff.isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            color: staff.isActive ? AppColors.accent : AppColors.danger,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(isIntern ? 'Intern' : 'Staff',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 14)),
                  const Divider(height: 24),
                  InfoRow(label: 'Email', value: staff.email),
                  if (staff.phone != null)
                    InfoRow(label: 'Phone', value: staff.phone!),
                  InfoRow(label: 'Role', value: staff.role),
                  InfoRow(label: 'Department', value: staff.department),
                  if (staff.supervisor != null)
                    InfoRow(label: 'Supervisor', value: staff.supervisor!),
                  InfoRow(
                    label: 'Start Date',
                    value: DateFormat('MMM d, yyyy').format(staff.startDate),
                  ),
                  if (isIntern) ...[
                    const SizedBox(height: 12),
                    const Text('Intern Details',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const Divider(height: 24),
                    if (staff.endDate != null)
                      InfoRow(
                        label: 'End Date',
                        value: DateFormat('MMM d, yyyy').format(staff.endDate!),
                      ),
                    if (staff.assignedProject != null)
                      InfoRow(label: 'Assigned Project', value: staff.assignedProject!),
                    if (staff.progressStatus != null)
                      InfoRow(
                        label: 'Progress',
                        value: staff.progressStatus!.label,
                      ),
                    if (staff.finalSubmissionLink != null)
                      InfoRow(label: 'Submission Link', value: staff.finalSubmissionLink!),
                    if (staff.evaluationNote != null)
                      InfoRow(label: 'Evaluation', value: staff.evaluationNote!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
