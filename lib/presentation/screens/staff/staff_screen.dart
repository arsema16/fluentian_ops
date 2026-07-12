// lib/presentation/screens/staff/staff_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/store/app_store.dart';
import '../../../data/models/staff_model.dart';
import '../../../data/repositories/staff_repository.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/confirm_dialog.dart';
import '../main_shell.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen>
    with SingleTickerProviderStateMixin {
  final _repo = StaffRepository();
  late TabController _tabs;
  List<StaffModel> _items = [];
  bool _loading = true;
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
    StaffType? type = _tabs.index == 1
        ? StaffType.staff
        : _tabs.index == 2
            ? StaffType.intern
            : null;
    final items = await _repo.getAll(
      staffType: type,
      search: _search.isEmpty ? null : _search,
    );
    if (mounted) setState(() { _items = items; _loading = false; });
  }

  Future<void> _delete(StaffModel item) async {
    final confirm = await showConfirmDialog(context,
        title: 'Remove Record',
        message: 'Remove "${item.fullName}" from records?');
    if (!confirm) return;
    await _repo.delete(item.id);
    await AppStore.instance.logActivity(
      actionType: 'Deleted',
      module: item.staffType == StaffType.intern ? 'Intern' : 'Staff',
      recordTitle: item.fullName,
      performedBy: SessionService.currentUser?.name ?? '',
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const MenuIconButton(),
        title: const Text('Staff & Interns'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Staff'),
            Tab(text: 'Interns'),
          ],
          onTap: (_) => _load(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/staff/add');
          _load();
        },
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Record'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) { _search = v; _load(); },
              decoration: InputDecoration(
                hintText: 'Search by name, email, or department…',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () { _searchCtrl.clear(); _search = ''; _load(); },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? EmptyState(
                        message: 'No records found',
                        icon: Icons.people_outline,
                        action: ElevatedButton.icon(
                          onPressed: () async {
                            await context.push('/staff/add');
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
                          itemBuilder: (_, i) => _StaffTile(
                            item: _items[i],
                            onEdit: () async {
                              await context.push('/staff/edit/${_items[i].id}');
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

class _StaffTile extends StatelessWidget {
  final StaffModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _StaffTile({required this.item, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isIntern = item.staffType == StaffType.intern;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor:
                  (isIntern ? AppColors.info : AppColors.primary).withValues(alpha: 0.1),
              child: Text(
                item.fullName.isNotEmpty ? item.fullName[0].toUpperCase() : '?',
                style: TextStyle(
                  color: isIntern ? AppColors.info : AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('${item.role} · ${item.department}',
                      style: const TextStyle(fontSize: 12)),
                  if (isIntern && item.endDate != null)
                    Text('Ends: ${DateFormat('MMM d, yyyy').format(item.endDate!)}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isIntern
                        ? AppColors.info.withValues(alpha: 0.1)
                        : AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isIntern ? 'Intern' : 'Staff',
                    style: TextStyle(
                      fontSize: 11,
                      color: isIntern ? AppColors.info : AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: item.isActive
                        ? AppColors.accent.withValues(alpha: 0.1)
                        : AppColors.statusCancelled.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 10,
                      color: item.isActive ? AppColors.accent : AppColors.statusCancelled,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEdit,
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.danger),
                  onPressed: onDelete,
                  tooltip: 'Delete',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
