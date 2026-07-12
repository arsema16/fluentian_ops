// lib/presentation/screens/budget/budget_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/repositories/budget_repository.dart';
import '../../../widgets/info_row.dart';

class BudgetDetailScreen extends StatefulWidget {
  final String budgetId;
  const BudgetDetailScreen({super.key, required this.budgetId});

  @override
  State<BudgetDetailScreen> createState() => _BudgetDetailScreenState();
}

class _BudgetDetailScreenState extends State<BudgetDetailScreen> {
  final _repo = BudgetRepository();
  BudgetModel? _budget;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final budget = await _repo.getById(widget.budgetId);
    if (mounted) setState(() { _budget = budget; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_budget == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Budget Detail')),
        body: const Center(child: Text('Budget not found.')),
      );
    }

    final budget = _budget!;
    final canEdit = SessionService.isAdminOrManager();
    final isIncome = budget.type == BudgetType.income;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Budget Detail'),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/budget/edit/${budget.id}');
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
                        child: Text(budget.category,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isIncome ? AppColors.accent.withValues(alpha: 0.1) : AppColors.danger.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isIncome ? 'Income' : 'Expense',
                          style: TextStyle(
                            color: isIncome ? AppColors.accent : AppColors.danger,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${isIncome ? '+' : '-'} ${NumberFormat('#,##0.00').format(budget.amount)}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isIncome ? AppColors.accent : AppColors.danger,
                    ),
                  ),
                  const Divider(height: 24),
                  InfoRow(label: 'Date', value: DateFormat('MMM d, yyyy').format(budget.date)),
                  InfoRow(label: 'Category', value: budget.category),
                  InfoRow(label: 'Payment Method', value: budget.paymentMethod),
                  InfoRow(label: 'Added By', value: budget.addedBy),
                  if (budget.note != null)
                    InfoRow(label: 'Note', value: budget.note!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
