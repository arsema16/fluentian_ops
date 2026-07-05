// lib/presentation/screens/budget/budget_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/repositories/budget_repository.dart';
import '../../../data/database/database_helper.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/confirm_dialog.dart';
import '../../../core/services/session_service.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen>
    with SingleTickerProviderStateMixin {
  final _repo = BudgetRepository();
  late TabController _tabs;
  List<BudgetModel> _items = [];
  bool _loading = true;

  // Filters
  String? _filterCategory;
  DateTime? _filterFrom;
  DateTime? _filterTo;
  final _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final type = _tabs.index == 0
        ? null
        : _tabs.index == 1
            ? 'income'
            : 'expense';
    final items = await _repo.getAll(
      type: type,
      category: _filterCategory,
      from: _filterFrom,
      to: _filterTo,
    );
    final filtered = _search.isEmpty
        ? items
        : items
            .where((i) =>
                i.category.toLowerCase().contains(_search.toLowerCase()) ||
                (i.note?.toLowerCase().contains(_search.toLowerCase()) ??
                    false) ||
                i.addedBy.toLowerCase().contains(_search.toLowerCase()))
            .toList();
    if (mounted) setState(() { _items = filtered; _loading = false; });
  }

  Future<void> _delete(BudgetModel item) async {
    final confirm = await showConfirmDialog(context,
        title: 'Delete Record',
        message: 'Delete this ${item.type.label} record of ${item.amount}?');
    if (!confirm) return;
    await _repo.delete(item.id);
    await DatabaseHelper().logActivity(
      actionType: 'Deleted',
      module: 'Budget',
      recordTitle: '${item.type.label}: ${item.amount}',
      performedBy: SessionService.currentUser?.name ?? '',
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
        title: const Text('Budget Tracking'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Income'),
            Tab(text: 'Expenses'),
          ],
          onTap: (_) => _load(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/budget/add');
          _load();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Record'),
      ),
      body: Column(
        children: [
          _SummaryBar(repo: _repo),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) {
                _search = v;
                _load();
              },
              decoration: InputDecoration(
                hintText: 'Search by category, note, or added by…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _search = '';
                          _load();
                        },
                      )
                    : null,
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? EmptyState(
                        message: 'No records found',
                        subtitle: 'Tap + to add a budget entry',
                        icon: Icons.account_balance_wallet_outlined,
                        action: ElevatedButton.icon(
                          onPressed: () async {
                            await context.push('/budget/add');
                            _load();
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Record'),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                          itemCount: _items.length,
                          itemBuilder: (_, i) => _BudgetTile(
                            item: _items[i],
                            onEdit: () async {
                              await context.push('/budget/edit/${_items[i].id}');
                              _load();
                            },
                            onDelete: () => _delete(_items[i]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _SummaryBar extends StatefulWidget {
  final BudgetRepository repo;
  const _SummaryBar({required this.repo});

  @override
  State<_SummaryBar> createState() => _SummaryBarState();
}

class _SummaryBarState extends State<_SummaryBar> {
  double _income = 0, _expenses = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final income = await widget.repo.getTotalIncome();
    final expenses = await widget.repo.getTotalExpenses();
    if (mounted) setState(() { _income = income; _expenses = expenses; });
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00');
    final balance = _income - _expenses;
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _SummaryChip(label: 'Income', value: fmt.format(_income), color: AppColors.accent),
          const Spacer(),
          _SummaryChip(label: 'Expenses', value: fmt.format(_expenses), color: Colors.red[300]!),
          const Spacer(),
          _SummaryChip(
              label: 'Balance',
              value: fmt.format(balance),
              color: balance >= 0 ? Colors.white : Colors.red[300]!),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}

class _BudgetTile extends StatelessWidget {
  final BudgetModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BudgetTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = item.type == BudgetType.income;
    final fmt = NumberFormat('#,##0.00');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: (isIncome ? AppColors.accent : AppColors.danger).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isIncome ? Icons.trending_up : Icons.trending_down,
            color: isIncome ? AppColors.accent : AppColors.danger,
          ),
        ),
        title: Text(item.category, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.paymentMethod} · ${DateFormat('MMM d, yyyy').format(item.date)}',
                style: const TextStyle(fontSize: 12)),
            if (item.note != null)
              Text(item.note!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isIncome ? '+' : '-'} ${fmt.format(item.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: isIncome ? AppColors.accent : AppColors.danger,
              ),
            ),
            Text(item.addedBy, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
        onLongPress: () => _showActions(context),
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
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () { Navigator.pop(context); onEdit(); },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.danger),
              title: const Text('Delete', style: TextStyle(color: AppColors.danger)),
              onTap: () { Navigator.pop(context); onDelete(); },
            ),
          ],
        ),
      ),
    );
  }
}
