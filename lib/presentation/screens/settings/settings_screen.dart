// lib/presentation/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/session_service.dart';
import '../../../core/services/firebase_service.dart';
import '../../../data/repositories/budget_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../data/repositories/letter_repository.dart';
import '../../../data/repositories/reference_letter_repository.dart';
import '../../../data/repositories/staff_repository.dart';
import '../main_shell.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isSyncing = false;

  Future<void> _handleSync() async {
    setState(() => _isSyncing = true);

    try {
      // Pull data from Firestore first
      final remoteData = await FirebaseService.pullAll();

      // Insert/update into local DB
      final budgetRepo = BudgetRepository();
      final taskRepo = TaskRepository();
      final letterRepo = LetterRepository();
      final refLetterRepo = ReferenceLetterRepository();
      final staffRepo = StaffRepository();

      for (final budget in remoteData['budgets']) {
        await budgetRepo.update(budget);
      }
      for (final task in remoteData['tasks']) {
        await taskRepo.update(task);
      }
      for (final letter in remoteData['inboundLetters']) {
        await letterRepo.updateInbound(letter);
      }
      for (final letter in remoteData['outboundLetters']) {
        await letterRepo.updateOutbound(letter);
      }
      for (final letter in remoteData['referenceLetters']) {
        await refLetterRepo.update(letter);
      }
      for (final staff in remoteData['staff']) {
        await staffRepo.update(staff);
      }

      // Now push local data to Firestore
      await FirebaseService.syncAll(
        budgets: await budgetRepo.getAll(),
        tasks: await taskRepo.getAll(),
        inboundLetters: await letterRepo.getInbound(),
        outboundLetters: await letterRepo.getOutbound(),
        referenceLetters: await refLetterRepo.getAll(),
        staff: await staffRepo.getAll(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sync complete!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sync failed: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = SessionService.isAdmin();

    return Scaffold(
      appBar: AppBar(
        leading: const MenuIconButton(),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_sync_outlined,
                      color: AppColors.primary),
                  title: const Text('Sync Data'),
                  subtitle: const Text('Sync with Firebase Firestore'),
                  trailing: _isSyncing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _isSyncing ? null : _handleSync,
                ),
                const Divider(height: 1),
                if (isAdmin)
                  ListTile(
                    leading: const Icon(Icons.manage_accounts_outlined,
                        color: AppColors.primary),
                    title: const Text('User Management'),
                    subtitle: const Text('Manage staff accounts and roles'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/settings/users'),
                  ),
                if (isAdmin) const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline,
                      color: AppColors.primary),
                  title: const Text('My Profile'),
                  subtitle: const Text('View and update your profile'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/profile'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                  Divider(height: 20),
                  _InfoRow(label: 'App Name', value: AppConstants.appName),
                  _InfoRow(label: 'Version', value: '1.0.0'),
                  _InfoRow(
                      label: 'Description',
                      value: 'Fluentian Internal Operations Mobile App'),
                  _InfoRow(label: 'Storage', value: 'Local SQLite + Firebase'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: const Text('Sign Out',
                  style: TextStyle(color: AppColors.danger)),
              onTap: () async {
                await SessionService.clearUser();
                if (context.mounted) context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
