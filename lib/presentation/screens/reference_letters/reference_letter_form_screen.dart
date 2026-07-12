// lib/presentation/screens/reference_letters/reference_letter_form_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/store/app_store.dart';
import '../../../data/models/reference_letter_model.dart';
import '../../../data/repositories/reference_letter_repository.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/app_dropdown.dart';

class ReferenceLetterFormScreen extends StatefulWidget {
  final String? letterId;
  const ReferenceLetterFormScreen({super.key, this.letterId});

  @override
  State<ReferenceLetterFormScreen> createState() => _ReferenceLetterFormScreenState();
}

class _ReferenceLetterFormScreenState extends State<ReferenceLetterFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = ReferenceLetterRepository();
  bool _loading = false, _saving = false;

  final _refCtrl = TextEditingController();
  final _personCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  final _preparedByCtrl = TextEditingController();
  final _approvedByCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _issuedDate = DateTime.now();
  ReferenceLetterStatus _status = ReferenceLetterStatus.draft;
  ReferenceLetterModel? _existing;

  bool get _isEdit => widget.letterId != null;

  @override
  void initState() {
    super.initState();
    _preparedByCtrl.text = SessionService.currentUser?.name ?? '';
    if (_isEdit) _loadExisting();
  }

  @override
  void dispose() {
    _refCtrl.dispose();
    _personCtrl.dispose();
    _purposeCtrl.dispose();
    _preparedByCtrl.dispose();
    _approvedByCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    final letters = await _repo.getAll();
    _existing = letters.firstWhere((l) => l.id == widget.letterId);
    if (_existing != null) {
      _refCtrl.text = _existing!.referenceNumber;
      _personCtrl.text = _existing!.personOrOrganization;
      _purposeCtrl.text = _existing!.purpose;
      _preparedByCtrl.text = _existing!.preparedBy;
      _approvedByCtrl.text = _existing!.approvedBy;
      _notesCtrl.text = _existing!.notes ?? '';
      _issuedDate = _existing!.issuedDate;
      _status = _existing!.status;
    }
    setState(() => _loading = false);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _issuedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _issuedDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final model = ReferenceLetterModel(
        id: _existing?.id ?? '',
        referenceNumber: _refCtrl.text.trim(),
        personOrOrganization: _personCtrl.text.trim(),
        purpose: _purposeCtrl.text.trim(),
        issuedDate: _issuedDate,
        preparedBy: _preparedByCtrl.text.trim(),
        approvedBy: _approvedByCtrl.text.trim(),
        status: _status,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        createdBy: SessionService.currentUser?.name ?? '',
        createdAt: DateTime.now(),
      );
      if (_isEdit) {
        await _repo.update(model);
      } else {
        await _repo.insert(model);
      }
      await AppStore.instance.logActivity(
        actionType: _isEdit ? 'Updated' : 'Created',
        module: 'Reference Letter',
        recordTitle: '${model.referenceNumber} - ${model.personOrOrganization}',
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
        title: Text(_isEdit ? 'Edit Reference Letter' : 'New Reference Letter'),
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
                              label: 'Reference Number *',
                              hint: 'REF-2025-001',
                              controller: _refCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Person / Organization *',
                              hint: 'Full name or organization',
                              controller: _personCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Purpose *',
                              hint: 'e.g. Employment Reference, Internship Certificate',
                              controller: _purposeCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Issued Date *',
                              controller: TextEditingController(
                                  text: DateFormat('MMM d, yyyy').format(_issuedDate)),
                              readOnly: true,
                              onTap: _pickDate,
                              suffixIcon: const Icon(Icons.calendar_today_outlined),
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Prepared By *',
                              controller: _preparedByCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Approved By *',
                              hint: 'Name of approver',
                              controller: _approvedByCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppDropdown<ReferenceLetterStatus>(
                              label: 'Status',
                              value: _status,
                              items: ReferenceLetterStatus.values
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                                  .toList(),
                              onChanged: (v) => setState(() => _status = v ?? ReferenceLetterStatus.draft),
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Notes',
                              hint: 'Optional notes…',
                              controller: _notesCtrl,
                              maxLines: 3,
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
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text(_isEdit ? 'Save Changes' : 'Create Letter'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
