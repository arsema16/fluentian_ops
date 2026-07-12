// lib/presentation/screens/budget/budget_form_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/store/app_store.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/repositories/budget_repository.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/app_dropdown.dart';

class BudgetFormScreen extends StatefulWidget {
  final String? budgetId;
  const BudgetFormScreen({super.key, this.budgetId});

  @override
  State<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends State<BudgetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = BudgetRepository();
  bool _loading = false;
  bool _saving = false;

  BudgetType _type = BudgetType.expense;
  final _amountCtrl = TextEditingController();
  String? _category;
  String? _paymentMethod;
  DateTime _date = DateTime.now();
  final _noteCtrl = TextEditingController();
  String? _receiptPath;

  BudgetModel? _existing;

  bool get _isEdit => widget.budgetId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _loadExisting();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    final budgets = await _repo.getAll();
    _existing = budgets.firstWhere((b) => b.id == widget.budgetId);
    if (_existing != null) {
      _type = _existing!.type;
      _amountCtrl.text = _existing!.amount.toString();
      _category = _existing!.category;
      _paymentMethod = _existing!.paymentMethod;
      _date = _existing!.date;
      _noteCtrl.text = _existing!.note ?? '';
      _receiptPath = _existing!.receiptPath;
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
        _receiptPath = result.files.single.name;
      });
    }
  }

  List<String> get _categories => _type == BudgetType.income
      ? BudgetModel.incomeCategories
      : BudgetModel.expenseCategories;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final model = BudgetModel(
      id: _existing?.id ?? '',
      type: _type,
      amount: double.parse(_amountCtrl.text.trim()),
      category: _category!,
      paymentMethod: _paymentMethod!,
      date: _date,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      receiptPath: _receiptPath,
      addedBy: SessionService.currentUser?.name ?? 'Unknown',
      createdAt: DateTime.now(),
    );

    try {
      if (_isEdit && _existing != null) {
        await _repo.update(model.copyWith());
        await AppStore.instance.logActivity(
          actionType: 'Updated',
          module: 'Budget',
          recordTitle: '${model.type.label}: ${model.amount}',
          performedBy: SessionService.currentUser?.name ?? '',
        );
      } else {
        await _repo.insert(model);
        await AppStore.instance.logActivity(
          actionType: 'Created',
          module: 'Budget',
          recordTitle: '${model.type.label}: ${model.amount}',
          performedBy: SessionService.currentUser?.name ?? '',
        );
      }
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
        title: Text(_isEdit ? 'Edit Record' : 'Add Budget Record'),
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
                    // Type toggle
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Record Type',
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 8),
                            SegmentedButton<BudgetType>(
                              segments: const [
                                ButtonSegment(
                                    value: BudgetType.income,
                                    label: Text('Income'),
                                    icon: Icon(Icons.trending_up)),
                                ButtonSegment(
                                    value: BudgetType.expense,
                                    label: Text('Expense'),
                                    icon: Icon(Icons.trending_down)),
                              ],
                              selected: {_type},
                              onSelectionChanged: (v) {
                                setState(() {
                                  _type = v.first;
                                  _category = null;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            AppTextField(
                              label: 'Amount *',
                              hint: '0.00',
                              controller: _amountCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Amount is required';
                                if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
                                if (double.parse(v.trim()) <= 0) return 'Amount must be greater than 0';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            AppDropdown<String>(
                              label: 'Category *',
                              value: _category,
                              hint: 'Select category',
                              items: _categories
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (v) => setState(() => _category = v),
                              validator: (v) => v == null ? 'Category is required' : null,
                            ),
                            const SizedBox(height: 14),

                            AppDropdown<String>(
                              label: 'Payment Method *',
                              value: _paymentMethod,
                              hint: 'Select method',
                              items: BudgetModel.paymentMethods
                                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                                  .toList(),
                              onChanged: (v) => setState(() => _paymentMethod = v),
                              validator: (v) => v == null ? 'Payment method is required' : null,
                            ),
                            const SizedBox(height: 14),

                            AppTextField(
                              label: 'Date *',
                              controller: TextEditingController(
                                  text: DateFormat('MMM d, yyyy').format(_date)),
                              readOnly: true,
                              onTap: _pickDate,
                              suffixIcon: const Icon(Icons.calendar_today_outlined),
                            ),
                            const SizedBox(height: 14),

                            AppTextField(
                              label: 'Note / Description',
                              hint: 'Optional note…',
                              controller: _noteCtrl,
                              maxLines: 3,
                            ),
                            const SizedBox(height: 14),
                            // Receipt attachment
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text('Receipt / Attachment',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                const SizedBox(height: 8),
                                if (_receiptPath != null)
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
                                          child: Text(_receiptPath!,
                                              style: const TextStyle(fontSize: 13)),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.close, color: AppColors.danger),
                                          onPressed: () => setState(() => _receiptPath = null),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  icon: const Icon(Icons.upload_file),
                                  label: const Text('Upload Receipt'),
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
                            ? const SizedBox(
                                width: 20,
                                height: 20,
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

extension on BudgetModel {
  BudgetModel copyWith({
    String? id,
    BudgetType? type,
    double? amount,
    String? category,
    String? paymentMethod,
    DateTime? date,
    String? note,
    String? receiptPath,
    String? addedBy,
    DateTime? createdAt,
  }) =>
      BudgetModel(
        id: id ?? this.id,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        category: category ?? this.category,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        date: date ?? this.date,
        note: note ?? this.note,
        receiptPath: receiptPath ?? this.receiptPath,
        addedBy: addedBy ?? this.addedBy,
        createdAt: createdAt ?? this.createdAt,
      );
}
