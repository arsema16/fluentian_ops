// lib/data/store/app_store.dart
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';

/// Simple in-memory application store used when a real database is not needed.
class AppStore {
  AppStore._internal();

  static final AppStore _instance = AppStore._internal();
  static AppStore get instance => _instance;

  static bool _initialized = false;

  /// Initialize the store and seed demo data. Call once at app startup.
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await DatabaseHelper.instance.database; // Initialize the database
  }

  Future<void> logActivity({
    required String actionType,
    required String module,
    required String recordTitle,
    required String performedBy,
  }) async {
    final uuid = const Uuid();
    final db = await DatabaseHelper.instance.database;
    await db.insert('activity_log', {
      'id': uuid.v4(),
      'action_type': actionType,
      'module': module,
      'record_title': recordTitle,
      'performed_by': performedBy,
      'date_time': DateTime.now().toIso8601String(),
    });
  }
}
