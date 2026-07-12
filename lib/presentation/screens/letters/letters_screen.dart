// lib/presentation/screens/letters/letters_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/store/app_store.dart';
import '../../../data/models/letter_model.dart';
import '../../../data/repositories/letter_repository.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/confirm_dialog.dart';
import '../../../widgets/status_badge.dart';
import '../main_shell.dart';

class LettersScreen extends StatefulWidget {
  const LettersScreen({super.key});

  @override
  State<LettersScreen> createState() => _LettersScreenState();
}

class _LettersScreenState extends State<LettersScreen>
    with SingleTickerProviderStateMixin {
  final _repo = LetterRepository();
  late TabController _tabs;

  List<InboundLetterModel> _inbound = [];
  List<OutboundLetterModel> _outbound = [];
  bool _loading = true;

  final _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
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
    final search = _search.isEmpty ? null : _search;
    final inbound = await _repo.getInbound(search: search);
    final outbound = await _repo.getOutbound(search: search);
    if (mounted) setState(() { _inbound = inbound; _outbound = outbound; _loading = false; });
  }

  Future<void> _deleteInbound(InboundLetterModel item) async {
    final confirm = await showConfirmDialog(context,
        title: 'Delete Letter', message: 'Delete letter "${item.subject}"?');
    if (!confirm) return;
    await _repo.deleteInbound(item.id);
    await AppStore.instance.logActivity(
      actionType: 'Deleted',
      module: 'Inbound Letter',
      recordTitle: '${item.referenceNumber} - ${item.subject}',
      performedBy: SessionService.currentUser?.name ?? '',
    );
    _load();
  }

  Future<void> _deleteOutbound(OutboundLetterModel item) async {
    final confirm = await showConfirmDialog(context,
        title: 'Delete Letter', message: 'Delete letter "${item.subject}"?');
    if (!confirm) return;
    await _repo.deleteOutbound(item.id);
    await AppStore.instance.logActivity(
      actionType: 'Deleted',
      module: 'Outbound Letter',
      recordTitle: '${item.referenceNumber} - ${item.subject}',
      performedBy: SessionService.currentUser?.name ?? '',
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const MenuIconButton(),
        title: const Text('Letter Registry'),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: 'Inbound (${_inbound.length})'),
            Tab(text: 'Outbound (${_outbound.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final route = _tabs.index == 0
              ? '/letters/inbound/add'
              : '/letters/outbound/add';
          await context.push(route);
          _load();
        },
        icon: const Icon(Icons.add),
        label: Text(_tabs.index == 0 ? 'Inbound Letter' : 'Outbound Letter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) { _search = v; _load(); },
              decoration: InputDecoration(
                hintText: 'Search by subject, sender/recipient, ref…',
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
                : TabBarView(
                    controller: _tabs,
                    children: [
                      // Inbound
                      _inbound.isEmpty
                          ? EmptyState(
                              message: 'No inbound letters',
                              icon: Icons.move_to_inbox_outlined,
                              action: ElevatedButton.icon(
                                onPressed: () async {
                                  await context.push('/letters/inbound/add');
                                  _load();
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Register Inbound'),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _load,
                              child: ListView.builder(
                                padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                                itemCount: _inbound.length,
                                itemBuilder: (_, i) => _InboundTile(
                                  item: _inbound[i],
                                  onEdit: () async {
                                    await context.push('/letters/inbound/edit/${_inbound[i].id}');
                                    _load();
                                  },
                                  onDelete: () => _deleteInbound(_inbound[i]),
                                ),
                              ),
                            ),
                      // Outbound
                      _outbound.isEmpty
                          ? EmptyState(
                              message: 'No outbound letters',
                              icon: Icons.outbox_outlined,
                              action: ElevatedButton.icon(
                                onPressed: () async {
                                  await context.push('/letters/outbound/add');
                                  _load();
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Register Outbound'),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _load,
                              child: ListView.builder(
                                padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                                itemCount: _outbound.length,
                                itemBuilder: (_, i) => _OutboundTile(
                                  item: _outbound[i],
                                  onEdit: () async {
                                    await context.push('/letters/outbound/edit/${_outbound[i].id}');
                                    _load();
                                  },
                                  onDelete: () => _deleteOutbound(_outbound[i]),
                                ),
                              ),
                            ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _InboundTile extends StatelessWidget {
  final InboundLetterModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _InboundTile({required this.item, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.move_to_inbox_outlined, color: AppColors.info),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.subject, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('${item.referenceNumber} · From: ${item.sender}',
                      style: const TextStyle(fontSize: 12)),
                  Text(DateFormat('MMM d, yyyy').format(item.receivedDate),
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge.fromInboundStatus(item.status),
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

class _OutboundTile extends StatelessWidget {
  final OutboundLetterModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _OutboundTile({required this.item, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.outbox_outlined, color: AppColors.primaryLight),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.subject, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('${item.referenceNumber} · To: ${item.recipient}',
                      style: const TextStyle(fontSize: 12)),
                  Text(DateFormat('MMM d, yyyy').format(item.sentDate),
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge.fromOutboundStatus(item.status),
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
