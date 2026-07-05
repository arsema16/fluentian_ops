// lib/presentation/screens/activity/activity_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/activity_model.dart';
import '../../../data/repositories/activity_repository.dart';
import '../../../widgets/empty_state.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final _repo = ActivityRepository();
  List<ActivityModel> _activities = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _repo.getAll();
    if (mounted) setState(() { _activities = items; _loading = false; });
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
        title: const Text('Activity Log'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _activities.isEmpty
              ? const EmptyState(
                  message: 'No activity yet',
                  icon: Icons.history_outlined,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _activities.length,
                    itemBuilder: (_, i) => _ActivityCard(item: _activities[i]),
                  ),
                ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final ActivityModel item;
  const _ActivityCard({required this.item});

  Color get _moduleColor {
    switch (item.module.toLowerCase()) {
      case 'budget':
        return AppColors.accent;
      case 'task':
        return AppColors.info;
      case 'inbound letter':
      case 'outbound letter':
        return AppColors.primaryLight;
      case 'reference letter':
        return AppColors.primary;
      case 'staff':
      case 'intern':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData get _moduleIcon {
    switch (item.module.toLowerCase()) {
      case 'budget':
        return Icons.account_balance_wallet_outlined;
      case 'task':
        return Icons.task_alt_outlined;
      case 'inbound letter':
        return Icons.move_to_inbox_outlined;
      case 'outbound letter':
        return Icons.outbox_outlined;
      case 'reference letter':
        return Icons.description_outlined;
      case 'staff':
      case 'intern':
        return Icons.people_outline;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _moduleColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_moduleIcon, color: _moduleColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _moduleColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.actionType,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _moduleColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(item.module,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(item.recordTitle,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 12, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(item.performedBy,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              DateFormat('MMM d\nHH:mm').format(item.dateTime),
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary),
              textAlign: TextAlign.end,
            ),
          ],
        ),
      ),
    );
  }
}
