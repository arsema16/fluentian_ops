// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/session_service.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/main_shell.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/budget/budget_screen.dart';
import '../../presentation/screens/budget/budget_form_screen.dart';
import '../../presentation/screens/budget/budget_detail_screen.dart';
import '../../presentation/screens/tasks/tasks_screen.dart';
import '../../presentation/screens/tasks/task_form_screen.dart';
import '../../presentation/screens/tasks/task_detail_screen.dart';
import '../../presentation/screens/letters/letters_screen.dart';
import '../../presentation/screens/letters/inbound_letter_form_screen.dart';
import '../../presentation/screens/letters/outbound_letter_form_screen.dart';
import '../../presentation/screens/letters/inbound_letter_detail_screen.dart';
import '../../presentation/screens/letters/outbound_letter_detail_screen.dart';
import '../../presentation/screens/reference_letters/reference_letters_screen.dart';
import '../../presentation/screens/reference_letters/reference_letter_form_screen.dart';
import '../../presentation/screens/reference_letters/reference_letter_detail_screen.dart';
import '../../presentation/screens/staff/staff_screen.dart';
import '../../presentation/screens/staff/staff_form_screen.dart';
import '../../presentation/screens/staff/staff_detail_screen.dart';
import '../../presentation/screens/reports/reports_screen.dart';
import '../../presentation/screens/activity/activity_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/settings/user_management_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/login',
  redirect: (context, state) {
    final isLoggedIn = SessionService.isLoggedIn;
    final isLoginRoute = state.matchedLocation == '/login';
    if (!isLoggedIn && !isLoginRoute) return '/login';
    if (isLoggedIn && isLoginRoute) return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (ctx, _) => const LoginScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellKey,
      builder: (ctx, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (ctx, _) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/budget',
          builder: (ctx, _) => const BudgetScreen(),
          routes: [
            GoRoute(
              path: 'add',
              parentNavigatorKey: _rootKey,
              builder: (ctx, _) => const BudgetFormScreen(),
            ),
            GoRoute(
              path: 'edit/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) =>
                  BudgetFormScreen(budgetId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'detail/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) =>
                  BudgetDetailScreen(budgetId: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(
          path: '/tasks',
          builder: (ctx, _) => const TasksScreen(),
          routes: [
            GoRoute(
              path: 'add',
              parentNavigatorKey: _rootKey,
              builder: (ctx, _) => const TaskFormScreen(),
            ),
            GoRoute(
              path: 'edit/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) =>
                  TaskFormScreen(taskId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'detail/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) =>
                  TaskDetailScreen(taskId: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(
          path: '/letters',
          builder: (ctx, _) => const LettersScreen(),
          routes: [
            GoRoute(
              path: 'inbound/add',
              parentNavigatorKey: _rootKey,
              builder: (ctx, _) => const InboundLetterFormScreen(),
            ),
            GoRoute(
              path: 'inbound/edit/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) =>
                  InboundLetterFormScreen(letterId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'inbound/detail/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) =>
                  InboundLetterDetailScreen(letterId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'outbound/add',
              parentNavigatorKey: _rootKey,
              builder: (ctx, _) => const OutboundLetterFormScreen(),
            ),
            GoRoute(
              path: 'outbound/edit/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) => OutboundLetterFormScreen(
                  letterId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'outbound/detail/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) =>
                  OutboundLetterDetailScreen(letterId: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(
          path: '/reference-letters',
          builder: (ctx, _) => const ReferenceLettersScreen(),
          routes: [
            GoRoute(
              path: 'add',
              parentNavigatorKey: _rootKey,
              builder: (ctx, _) => const ReferenceLetterFormScreen(),
            ),
            GoRoute(
              path: 'edit/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) => ReferenceLetterFormScreen(
                  letterId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'detail/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) => ReferenceLetterDetailScreen(
                  letterId: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(
          path: '/staff',
          builder: (ctx, _) => const StaffScreen(),
          routes: [
            GoRoute(
              path: 'add',
              parentNavigatorKey: _rootKey,
              builder: (ctx, _) => const StaffFormScreen(),
            ),
            GoRoute(
              path: 'edit/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) =>
                  StaffFormScreen(staffId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'detail/:id',
              parentNavigatorKey: _rootKey,
              builder: (ctx, state) =>
                  StaffDetailScreen(staffId: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(
          path: '/reports',
          builder: (ctx, _) => const ReportsScreen(),
        ),
        GoRoute(
          path: '/activity',
          redirect: (ctx, state) {
            if (!SessionService.isAdminOrManager()) return '/dashboard';
            return null;
          },
          builder: (ctx, _) => const ActivityScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (ctx, _) => const SettingsScreen(),
          routes: [
            GoRoute(
              path: 'users',
              parentNavigatorKey: _rootKey,
              redirect: (ctx, state) {
                if (!SessionService.isAdmin()) return '/dashboard';
                return null;
              },
              builder: (ctx, _) => const UserManagementScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/profile',
          builder: (ctx, _) => const ProfileScreen(),
        ),
      ],
    ),
  ],
);
