// lib/main.dart
import 'package:flutter/material.dart';
import 'core/constants/app_colors.dart';
import 'core/router/app_router.dart';
import 'core/services/session_service.dart';
import 'core/theme/app_theme.dart';
import 'data/database/database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FluentianApp());
}

/// Root app — always starts with the splash route which handles init.
class FluentianApp extends StatelessWidget {
  const FluentianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fluentian Ops',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String _status = 'Starting…';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // Step 1: initialise SQLite (creates schema + seeds on first launch)
    if (mounted) setState(() => _status = 'Loading database…');
    await DatabaseHelper().database;

    // Step 2: restore saved login session
    if (mounted) setState(() => _status = 'Restoring session…');
    await SessionService.tryRestoreSession();

    if (!mounted) return;

    // Step 3: navigate to the go_router shell
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const _RouterShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Logo box ──────────────────────────────────────────
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: const Center(
                child: Text(
                  'F',
                  style: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    height: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // ── App name ──────────────────────────────────────────
            const Text(
              'Fluentian Ops',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Internal Operations Platform',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 52),

            // ── Spinner ───────────────────────────────────────────
            const SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _status,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thin wrapper that hands control to go_router after init is done.
class _RouterShell extends StatelessWidget {
  const _RouterShell();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Fluentian Ops',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
