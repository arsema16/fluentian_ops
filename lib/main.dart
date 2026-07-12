// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/router/app_router.dart';
import 'core/services/session_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'data/store/app_store.dart';

String? _startupError;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // ignore: avoid_print
    print('Firebase initialization error: $e');
  }

  // Capture errors during early initialization to avoid a white screen.
  try {
    await NotificationService.initialize(); // initialize local notifications
    await AppStore.init(); // initialize in-memory store and seed demo data
    await SessionService.tryRestoreSession(); // restore login
  } catch (e, st) {
    // Save for display and log to console.
    _startupError = e.toString();
    // ignore: avoid_print
    print('Startup error: $e\n$st');
  }

  // Ensure Flutter framework errors are also logged.
  FlutterError.onError = (details) {
    // ignore: avoid_print
    print('Flutter error: ${details.exception}\n${details.stack}');
  };

  // Show uncaught build/frame errors in the UI to avoid a blank white screen.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    // ignore: avoid_print
    print('ErrorWidget caught: ${details.exception}\n${details.stack}');
    return Material(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('An unexpected error occurred:\n${details.exception}',
              style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
        ),
      ),
    );
  };

  runApp(const FluentianApp());
}

class FluentianApp extends StatelessWidget {
  const FluentianApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (_startupError != null) {
      return MaterialApp(
        title: 'Fluentian Ops - Error',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Scaffold(
          appBar: AppBar(title: const Text('Startup Error')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Failed to initialize app: $_startupError',
                  style: const TextStyle(color: Colors.red)),
            ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: 'Fluentian Ops',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
