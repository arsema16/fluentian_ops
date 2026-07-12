// lib/presentation/screens/letters/inbound_letter_form_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/store/app_store.dart';
import '../../../data/models/letter_model.dart';
import '../../../data/repositories/letter_repository.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/app_dropdown.dart';

class InboundLetterFormScreen extends StatefulWidget {
  final String? letterId;
  const InboundLetterFormScreen({super.key, this.letterId});

  @override
  State<InboundLetterFormScreen> createState() => _InboundLetterFormScreenState();
}

class _InboundLetterFormScreenState extends State<InboundLetterFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = LetterRepository();
  bool _loading = false, _saving = false;

  final _refCtrl = TextEditingController();
  final _senderCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _assignedCtrl = TextEditingController();
  DateTime _receivedDate = DateTime.now();
  InboundLetterStatus _status = InboundLetterStatus.received;
  String? _attachmentPath;
  InboundLetterModel? _existing;

  bool get _isEdit => widget.letterId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _loadExisting();
  }

  @override
  void dispose() {
    _refCtrl.dispose();
    _senderCtrl.dispose();
    _subjectCtrl.dispose();
    _descCtrl.dispose();
    _assignedCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    final letters = await _repo.getInbound();
    _existing = letters.firstWhere((l) => l.id == widget.letterId);
    if (_existing != null) {
      _refCtrl.text = _existing!.referenceNumber;
      _senderCtrl.text = _existing!.sender;
      _subjectCtrl.text = _existing!.subject;
      _descCtrl.text = _existing!.description;
      _assignedCtrl.text = _existing!.assignedPerson;
      _receivedDate = _existing!.receivedDate;
      _status = _existing!.status;
      _attachmentPath = _existing!.attachmentPath;
    }
    setState(() => _loading = false);
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (result != null) {
      setState(() {
        _attachmentPath = result.files.single.name;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _receivedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _receivedDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final model = InboundLetterModel(
        id: _existing?.id ?? '',
        referenceNumber: _refCtrl.text.trim(),
        sender: _senderCtrl.text.trim(),
        receivedDate: _receivedDate,
        subject: _subjectCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        assignedPerson: _assignedCtrl.text.trim(),
        status: _status,
        attachmentPath: _attachmentPath,
        createdBy: SessionService.currentUser?.name ?? '',
        createdAt: DateTime.now(),
      );
      if (_isEdit) {
        await _repo.updateInbound(model);
      } else {
        await _repo.insertInbound(model);
      }
      await AppStore.instance.logActivity(
        actionType: _isEdit ? 'Updated' : 'Registered',
        module: 'Inbound Letter',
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
        title: Text(_isEdit ? 'Edit Inbound Letter' : 'Register Inbound Letter'),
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
                              hint: 'IN-2025-001',
                              controller: _refCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Sender *',
                              hint: 'Organization or person name',
                              controller: _senderCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Received Date *',
                              controller: TextEditingController(
                                  text: DateFormat('MMM d, yyyy').format(_receivedDate)),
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
                              label: 'Assigned Person *',
                              hint: 'Who this letter is assigned to',
                              controller: _assignedCtrl,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            AppDropdown<InboundLetterStatus>(
                              label: 'Status',
                              value: _status,
                              items: InboundLetterStatus.values
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                                  .toList(),
                              onChanged: (v) => setState(() => _status = v ?? InboundLetterStatus.received),
                            ),
                            const SizedBox(height: 14),
                            // Attachment
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text('Attachment',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                const SizedBox(height: 8),
                                if (_attachmentPath != null)
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.attach_file, color: AppColors.primary),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(_attachmentPath!,
                                              style: const TextStyle(fontSize: 13)),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.close, color: AppColors.danger),
                                          onPressed: () => setState(() => _attachmentPath = null),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  icon: const Icon(Icons.upload_file),
                                  label: const Text('Upload Attachment'),
                                  onPressed: _pickFile,
                                ),
                              ],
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
