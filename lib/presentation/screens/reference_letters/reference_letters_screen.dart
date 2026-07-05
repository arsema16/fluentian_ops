// lib/presentation/screens/reference_letters/reference_letters_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/models/reference_letter_model.dart';
import '../../../data/repositories/reference_letter_repository.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/confirm_dialog.dart';
import '../../../widgets/status_badge.dart';

class ReferenceLettersScreen extends StatefulWidget {
  const ReferenceLettersScreen({super.key});

  @override
  State<ReferenceLettersScreen> createState() => _ReferenceLettersScreenState();
}

class _ReferenceLettersScreenState extends State<ReferenceLettersScreen> {
  final _repo = ReferenceLetterRepository();
  List<ReferenceLetterModel> _items = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  String _search = '';
  ReferenceLetterStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _repo.getAll(
      status: _filterStatus?.name,
      search: _search.isEmpty ? null : _search,
    );
    if (mounted) setState(() { _items = items; _loading = false; });
  }

  Future<void> _delete(ReferenceLetterModel item) async {
    final confirm = await showConfirmDialog(context,
        title: 'Delete Reference Letter',
        message: 'Delete "${item.referenceNumber}"?');
    if (!confirm) return;
    await _repo.delete(item.id);
    await DatabaseHelper().logActivity(
      actionType: 'Deleted',
      module: 'Reference Letter',
      recordTitle: '${item.referenceNumber} - ${item.personOrOrganization}',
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
        title: const Text('Reference Letters'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/reference-letters/add');
          _load();
        },
        icon: const Icon(Icons.add),
        label: const Text('New Letter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) { _search = v; _load(); },
                    decoration: InputDecoration(
                      hintText: 'Search reference letters…',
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
                const SizedBox(width: 8),
                PopupMenuButton<ReferenceLetterStatus?>(
                  icon: Icon(
                    Icons.filter_list,
                    color: _filterStatus != null ? AppColors.primary : AppColors.textSecondary,
                  ),
                  onSelected: (v) { setState(() => _filterStatus = v); _load(); },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: null, child: Text('All')),
                    ...ReferenceLetterStatus.values.map((s) =>
                        PopupMenuItem(value: s, child: Text(s.label))),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? EmptyState(
                        message: 'No reference letters',
                        icon: Icons.description_outlined,
                        action: ElevatedButton.icon(
                          onPressed: () async {
                            await context.push('/reference-letters/add');
                            _load();
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('New Letter'),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                          itemCount: _items.length,
                          itemBuilder: (_, i) => _RefLetterTile(
                            item: _items[i],
                            onEdit: () async {
                              await context.push('/reference-letters/edit/${_items[i].id}');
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

class _RefLetterTile extends StatelessWidget {
  final ReferenceLetterModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _RefLetterTile({required this.item, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.description_outlined, color: AppColors.primary),
        ),
        title: Text(item.personOrOrganization,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.referenceNumber} · ${item.purpose}',
                style: const TextStyle(fontSize: 12)),
            Text('Issued: ${DateFormat('MMM d, yyyy').format(item.issuedDate)}',
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
        trailing: StatusBadge.fromRefLetterStatus(item.status),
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
