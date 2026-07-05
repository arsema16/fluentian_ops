// lib/presentation/screens/reports/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/repositories/budget_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../data/repositories/letter_repository.dart';
import '../../../data/repositories/staff_repository.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/staff_model.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  final _budgetRepo = BudgetRepository();
  final _taskRepo = TaskRepository();
  final _letterRepo = LetterRepository();
  final _staffRepo = StaffRepository();

  late TabController _tabs;
  bool _loading = true;

  // Budget
  double _income = 0, _expenses = 0;
  Map<String, double> _expenseByCategory = {};

  // Tasks
  Map<TaskStatus, int> _taskCounts = {};

  // Letters
  int _inboundCount = 0, _outboundCount = 0;

  // Staff
  int _staffCount = 0, _internCount = 0;

  DateTime _selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final income = await _budgetRepo.getTotalIncome(month: _selectedMonth);
      final expenses = await _budgetRepo.getTotalExpenses(month: _selectedMonth);
      final expByCategory = await _budgetRepo.getExpensesByCategory(month: _selectedMonth);

      final Map<TaskStatus, int> tCounts = {};
      for (final s in TaskStatus.values) {
        tCounts[s] = await _taskRepo.countByStatus(s);
      }

      final inbound = await _letterRepo.countInbound();
      final outbound = await _letterRepo.countOutbound();

      final allStaff = await _staffRepo.getAll(staffType: StaffType.staff);
      final allInterns = await _staffRepo.getAll(staffType: StaffType.intern);

      if (mounted) {
        setState(() {
          _income = income;
          _expenses = expenses;
          _expenseByCategory = expByCategory;
          _taskCounts = tCounts;
          _inboundCount = inbound;
          _outboundCount = outbound;
          _staffCount = allStaff.length;
          _internCount = allInterns.length;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      setState(() => _selectedMonth = picked);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00');

    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text('Reports'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Budget'),
            Tab(text: 'Tasks'),
            Tab(text: 'Letters'),
            Tab(text: 'Staff'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabs,
              children: [
                // Budget report
                _BudgetReport(
                  income: _income,
                  expenses: _expenses,
                  balance: _income - _expenses,
                  expenseByCategory: _expenseByCategory,
                  fmt: fmt,
                  selectedMonth: _selectedMonth,
                  onPickMonth: _pickMonth,
                ),
                // Tasks report
                _TaskReport(taskCounts: _taskCounts),
                // Letters report
                _LettersReport(inbound: _inboundCount, outbound: _outboundCount),
                // Staff report
                _StaffReport(staffCount: _staffCount, internCount: _internCount),
              ],
            ),
    );
  }
}

class _BudgetReport extends StatelessWidget {
  final double income, expenses, balance;
  final Map<String, double> expenseByCategory;
  final NumberFormat fmt;
  final DateTime selectedMonth;
  final VoidCallback onPickMonth;

  const _BudgetReport({
    required this.income,
    required this.expenses,
    required this.balance,
    required this.expenseByCategory,
    required this.fmt,
    required this.selectedMonth,
    required this.onPickMonth,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Monthly Budget Report',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: onPickMonth,
                icon: const Icon(Icons.calendar_month, size: 16),
                label: Text(DateFormat('MMM yyyy').format(selectedMonth)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ReportCard(
            title: 'Financial Summary',
            children: [
              _ReportRow('Total Income', fmt.format(income), color: AppColors.accent),
              _ReportRow('Total Expenses', fmt.format(expenses), color: AppColors.danger),
              const Divider(),
              _ReportRow('Net Balance', fmt.format(balance),
                  color: balance >= 0 ? AppColors.accent : AppColors.danger,
                  isBold: true),
            ],
          ),
          const SizedBox(height: 16),
          if (expenseByCategory.isNotEmpty)
            _ReportCard(
              title: 'Expenses by Category',
              children: expenseByCategory.entries
                  .map((e) => _ReportRow(e.key, fmt.format(e.value)))
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _TaskReport extends StatelessWidget {
  final Map<TaskStatus, int> taskCounts;
  const _TaskReport({required this.taskCounts});

  @override
  Widget build(BuildContext context) {
    final total = taskCounts.values.fold(0, (a, b) => a + b);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _ReportCard(
        title: 'Task Summary',
        children: [
          ...taskCounts.entries.map(
            (e) => _ReportRow(e.key.label, e.value.toString()),
          ),
          const Divider(),
          _ReportRow('Total Tasks', total.toString(), isBold: true),
        ],
      ),
    );
  }
}

class _LettersReport extends StatelessWidget {
  final int inbound, outbound;
  const _LettersReport({required this.inbound, required this.outbound});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _ReportCard(
        title: 'Letter Registry Summary',
        children: [
          _ReportRow('Inbound Letters', inbound.toString()),
          _ReportRow('Outbound Letters', outbound.toString()),
          const Divider(),
          _ReportRow('Total Letters', (inbound + outbound).toString(), isBold: true),
        ],
      ),
    );
  }
}

class _StaffReport extends StatelessWidget {
  final int staffCount, internCount;
  const _StaffReport({required this.staffCount, required this.internCount});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _ReportCard(
        title: 'Staff & Intern Summary',
        children: [
          _ReportRow('Staff Members', staffCount.toString()),
          _ReportRow('Interns', internCount.toString()),
          const Divider(),
          _ReportRow('Total', (staffCount + internCount).toString(), isBold: true),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _ReportCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool isBold;

  const _ReportRow(this.label, this.value, {this.color, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          ),
          Text(value,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                  color: color ?? AppColors.textPrimary)),
        ],
      ),
    );
  }
}
