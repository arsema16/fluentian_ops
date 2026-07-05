// lib/presentation/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/session_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = SessionService.isAdmin();

    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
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
                  _InfoRow(label: 'Storage', value: 'Local SQLite Database'),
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
