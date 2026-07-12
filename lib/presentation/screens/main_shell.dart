// lib/presentation/screens/main_shell.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/session_service.dart';
import '../../data/models/user_model.dart';

class MainShell extends StatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return MainShellScaffoldKey(
      scaffoldKey: _scaffoldKey,
      child: Scaffold(
        key: _scaffoldKey,
        body: widget.child,
        drawer: _AppDrawer(),
      ),
    );
  }
}

/// A widget that provides access to the main shell's scaffold key
class MainShellScaffoldKey extends InheritedWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const MainShellScaffoldKey({
    super.key,
    required super.child,
    required this.scaffoldKey,
  });

  static MainShellScaffoldKey of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<MainShellScaffoldKey>();
    assert(result != null, 'No MainShellScaffoldKey found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(MainShellScaffoldKey old) => scaffoldKey != old.scaffoldKey;
}

/// A reusable menu icon button that opens the main shell's drawer
class MenuIconButton extends StatelessWidget {
  const MenuIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (ctx) => IconButton(
        icon: const Icon(Icons.menu),
        onPressed: () => MainShellScaffoldKey.of(ctx).scaffoldKey.currentState?.openDrawer(),
      ),
    );
  }
}

String _roleLabel(UserRole? role) {
  if (role == null) return '';
  switch (role) {
    case UserRole.admin:
      return 'Admin';
    case UserRole.manager:
      return 'Manager';
    case UserRole.staff:
      return 'Staff/Intern';
  }
}

class _AppDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = SessionService.currentUser;
    final isAdminOrManager = SessionService.isAdminOrManager();
    final isAdmin = SessionService.isAdmin();

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primary),
            accountName: Text(user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                (user?.name.isNotEmpty == true ? user!.name[0] : 'U').toUpperCase(),
                style: const TextStyle(
                    fontSize: 24, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
            otherAccountsPictures: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _roleLabel(user?.role),
                  style: const TextStyle(fontSize: 11, color: Colors.white),
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const _DrawerItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  route: '/dashboard',
                ),
                if (isAdminOrManager)
                  const _DrawerItem(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Budget',
                    route: '/budget',
                  ),
                const _DrawerItem(
                  icon: Icons.task_alt_outlined,
                  label: 'Tasks',
                  route: '/tasks',
                ),
                const _DrawerItem(
                  icon: Icons.mail_outline,
                  label: 'Letters',
                  route: '/letters',
                ),
                const _DrawerItem(
                  icon: Icons.description_outlined,
                  label: 'Reference Letters',
                  route: '/reference-letters',
                ),
                if (isAdminOrManager)
                  const _DrawerItem(
                    icon: Icons.people_outline,
                    label: 'Staff & Interns',
                    route: '/staff',
                  ),
                const _DrawerItem(
                  icon: Icons.bar_chart_outlined,
                  label: 'Reports',
                  route: '/reports',
                ),
                if (isAdminOrManager)
                  const _DrawerItem(
                    icon: Icons.history_outlined,
                    label: 'Activity Log',
                    route: '/activity',
                  ),
                const Divider(),
                const _DrawerItem(
                  icon: Icons.person_outline,
                  label: 'My Profile',
                  route: '/profile',
                ),
                const _DrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  route: '/settings',
                ),
                if (isAdmin)
                  const _DrawerItem(
                    icon: Icons.manage_accounts_outlined,
                    label: 'User Management',
                    route: '/settings/users',
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.danger),
            title: const Text('Logout', style: TextStyle(color: AppColors.danger)),
            onTap: () async {
              Navigator.pop(context);
              await SessionService.clearUser();
              if (context.mounted) context.go('/login');
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    final currentLocation = GoRouterState.of(context).matchedLocation;
    final isSelected = currentLocation == route ||
        (route != '/dashboard' && currentLocation.startsWith(route));

    return ListTile(
      leading: Icon(icon,
          color: isSelected ? AppColors.primary : AppColors.textSecondary),
      title: Text(label,
          style: TextStyle(
            color: isSelected ? AppColors.primary : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          )),
      tileColor: isSelected ? AppColors.primary.withValues(alpha: 0.08) : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      onTap: () {
        Navigator.pop(context);
        context.go(route);
      },
    );
  }
}
