// lib/presentation/screens/letters/outbound_letter_form_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/store/app_store.dart';
import '../../../data/models/letter_model.dart';
import '../../../data/repositories/letter_repository.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/app_dropdown.dart';

class OutboundLetterFormScreen extends StatefulWidget {
  final String? letterId;
  const OutboundLetterFormScreen({super.key, this.letterId});

  @override
  State<OutboundLetterFormScreen> createState() => _OutboundLetterFormScreenState();
}

class _OutboundLetterFormScreenState extends State<OutboundLetterFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = LetterRepository();
  bool _loading = false, _saving = false;

  final _refCtrl = TextEditingController();
  final _recipientCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _preparedByCtrl = TextEditingController();
  DateTime _sentDate = DateTime.now();
  OutboundLetterStatus _status = OutboundLetterStatus.drafted;
  OutboundLetterModel? _existing;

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
    _recipientCtrl.dispose();
    _subjectCtrl.dispose();
    _descCtrl.dispose();
    _preparedByCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    final letters = await _repo.getOutbound();
    _existing = letters.firstWhere((l) => l.id == widget.letterId);
    if (_existing != null) {
      _refCtrl.text = _existing!.referenceNumber;
      _recipientCtrl.text = _existing!.recipient;
      _subjectCtrl.text = _existing!.subject;
      _descCtrl.text = _existing!.description;
      _preparedByCtrl.text = _existing!.preparedBy;
      _sentDate = _existing!.sentDate;
      _status = _existing!.status;
    }
    setState(() => _loading = false);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _sentDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final model = OutboundLetterModel(
        id: _existing?.id ?? '',
        referenceNumber: _refCtrl.text.trim(),
        recipient: _recipientCtrl.text.trim(),
        sentDate: _sentDate,
        subject: _subjectCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        preparedBy: _preparedByCtrl.text.trim(),
        status: _status,
        createdBy: SessionService.currentUser?.name ?? '',
        createdAt: DateTime.now(),
      );
      if (_isEdit) {
        await _repo.updateOutbound(model);
      } else {
        await _repo.insertOutbound(model);
      }
      await AppStore.instance.logActivity(
        actionType: _isEdit ? 'Updated' : 'Registered',
        module: 'Outbound Letter',
        recordTitle: '${model.referenceNumber} - ${model.subject}',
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
        title: Text(_isEdit ? 'Edit Outbound Letter' : 'Register Outbound Letter'),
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
                              hint: 'OUT-2025-001',
                              controller: _refCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Recipient *',
                              hint: 'Organization or person name',
                              controller: _recipientCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Sent Date *',
                              controller: TextEditingController(
                                  text: DateFormat('MMM d, yyyy').format(_sentDate)),
                              readOnly: true,
                              onTap: _pickDate,
                              suffixIcon: const Icon(Icons.calendar_today_outlined),
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Subject *',
                              hint: 'Letter subject',
                              controller: _subjectCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Description *',
                              hint: 'Brief description of letter content',
                              controller: _descCtrl,
                              maxLines: 3,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Prepared By *',
                              controller: _preparedByCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppDropdown<OutboundLetterStatus>(
                              label: 'Status',
                              value: _status,
                              items: OutboundLetterStatus.values
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                                  .toList(),
                              onChanged: (v) => setState(() => _status = v ?? OutboundLetterStatus.drafted),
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
                            : Text(_isEdit ? 'Save Changes' : 'Register Letter'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
