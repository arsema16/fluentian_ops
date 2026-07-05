// lib/data/database/database_helper.dart
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';

class DatabaseHelper {
  static DatabaseHelper? _instance;
  static Database? _db;

  DatabaseHelper._();

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._();
    return _instance!;
  }

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    // Desktop platforms need the FFI implementation
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    // Android and iOS use the native sqflite — no extra setup needed.

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL,
        department TEXT,
        phone TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // Budget table
    await db.execute('''
      CREATE TABLE budget (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        payment_method TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        receipt_path TEXT,
        added_by TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Tasks table
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        assignee_id TEXT NOT NULL,
        assignee_name TEXT NOT NULL,
        created_by_id TEXT NOT NULL,
        created_by_name TEXT NOT NULL,
        priority TEXT NOT NULL,
        due_date TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT
      )
    ''');

    // Task comments table
    await db.execute('''
      CREATE TABLE task_comments (
        id TEXT PRIMARY KEY,
        task_id TEXT NOT NULL,
        author_id TEXT NOT NULL,
        author_name TEXT NOT NULL,
        content TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY(task_id) REFERENCES tasks(id) ON DELETE CASCADE
      )
    ''');

    // Inbound letters table
    await db.execute('''
      CREATE TABLE inbound_letters (
        id TEXT PRIMARY KEY,
        reference_number TEXT NOT NULL,
        sender TEXT NOT NULL,
        received_date TEXT NOT NULL,
        subject TEXT NOT NULL,
        description TEXT NOT NULL,
        assigned_person TEXT NOT NULL,
        status TEXT NOT NULL,
        attachment_path TEXT,
        created_by TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Outbound letters table
    await db.execute('''
      CREATE TABLE outbound_letters (
        id TEXT PRIMARY KEY,
        reference_number TEXT NOT NULL,
        recipient TEXT NOT NULL,
        sent_date TEXT NOT NULL,
        subject TEXT NOT NULL,
        description TEXT NOT NULL,
        prepared_by TEXT NOT NULL,
        status TEXT NOT NULL,
        attachment_path TEXT,
        created_by TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Reference letters table
    await db.execute('''
      CREATE TABLE reference_letters (
        id TEXT PRIMARY KEY,
        reference_number TEXT NOT NULL,
        person_or_organization TEXT NOT NULL,
        purpose TEXT NOT NULL,
        issued_date TEXT NOT NULL,
        prepared_by TEXT NOT NULL,
        approved_by TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT,
        attachment_path TEXT,
        created_by TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Staff/Intern table
    await db.execute('''
      CREATE TABLE staff (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT,
        role TEXT NOT NULL,
        department TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        supervisor TEXT,
        start_date TEXT NOT NULL,
        staff_type TEXT NOT NULL,
        end_date TEXT,
        assigned_project TEXT,
        progress_status TEXT,
        final_submission_link TEXT,
        evaluation_note TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Activity log table
    await db.execute('''
      CREATE TABLE activity_log (
        id TEXT PRIMARY KEY,
        action_type TEXT NOT NULL,
        module TEXT NOT NULL,
        record_title TEXT NOT NULL,
        performed_by TEXT NOT NULL,
        date_time TEXT NOT NULL
      )
    ''');

    // Seed default accounts
    await _seedUsers(db);
    // Seed demo data
    await _seedDemoData(db);
  }

  Future<void> _seedUsers(Database db) async {
    const uuid = Uuid();
    final now = DateTime.now().toIso8601String();

    // Pre-computed bcrypt hashes (cost 10) — avoids blocking the UI on first launch.
    // Passwords: Admin@1234 / Manager@1234 / Staff@1234
    const adminHash   = r'$2a$10$VbWM1cRCZiOfwR00QmWpvusky.T1rF3DEWJDeFPkVFGNZ.ePx8H8C';
    const managerHash = r'$2a$10$dcyyt10yQsiAktMBRpQFuelRYimX1zwdcp4CcW2puo08wIuC3qWJm';
    const staffHash   = r'$2a$10$q2ofYHXzJIwAP98GFepYvOsQeoQjAiYCjqThONnDgDiKPzHS/k5z6';

    final users = [
      {
        'id': uuid.v4(),
        'name': 'System Admin',
        'email': AppConstants.adminEmail,
        'password_hash': adminHash,
        'role': 'admin',
        'department': 'Management',
        'phone': '+1234567890',
        'is_active': 1,
        'created_at': now,
      },
      {
        'id': uuid.v4(),
        'name': 'Office Manager',
        'email': AppConstants.managerEmail,
        'password_hash': managerHash,
        'role': 'manager',
        'department': 'Operations',
        'phone': '+1234567891',
        'is_active': 1,
        'created_at': now,
      },
      {
        'id': uuid.v4(),
        'name': 'Alex Intern',
        'email': AppConstants.staffEmail,
        'password_hash': staffHash,
        'role': 'staff',
        'department': 'Development',
        'phone': '+1234567892',
        'is_active': 1,
        'created_at': now,
      },
    ];

    for (final user in users) {
      await db.insert('users', user);
    }
  }

  Future<void> _seedDemoData(Database db) async {
    const uuid = Uuid();
    final now = DateTime.now();
    final nowStr = now.toIso8601String();

    // Budget seed
    final budgetItems = [
      {
        'id': uuid.v4(),
        'type': 'income',
        'amount': 15000.0,
        'category': 'Project Revenue',
        'payment_method': 'Bank Transfer',
        'date': now.subtract(const Duration(days: 5)).toIso8601String(),
        'note': 'Q2 project payment received',
        'receipt_path': null,
        'added_by': 'System Admin',
        'created_at': nowStr,
      },
      {
        'id': uuid.v4(),
        'type': 'expense',
        'amount': 2500.0,
        'category': 'Office Supplies',
        'payment_method': 'Cash',
        'date': now.subtract(const Duration(days: 3)).toIso8601String(),
        'note': 'Office equipment purchase',
        'receipt_path': null,
        'added_by': 'Office Manager',
        'created_at': nowStr,
      },
      {
        'id': uuid.v4(),
        'type': 'expense',
        'amount': 800.0,
        'category': 'Utilities',
        'payment_method': 'Bank Transfer',
        'date': now.subtract(const Duration(days: 1)).toIso8601String(),
        'note': 'Monthly electricity bill',
        'receipt_path': null,
        'added_by': 'Office Manager',
        'created_at': nowStr,
      },
    ];

    for (final item in budgetItems) {
      await db.insert('budget', item);
    }

    // Tasks seed
    final adminIdRow = await db.query('users', where: 'role = ?', whereArgs: ['admin'], limit: 1);
    final staffIdRow = await db.query('users', where: 'role = ?', whereArgs: ['staff'], limit: 1);
    final adminId = adminIdRow.isNotEmpty ? adminIdRow.first['id'] as String : '';
    final staffId = staffIdRow.isNotEmpty ? staffIdRow.first['id'] as String : '';

    final tasks = [
      {
        'id': uuid.v4(),
        'title': 'Finalize Q2 Report',
        'description': 'Compile and finalize the quarterly operations report for Q2.',
        'assignee_id': staffId,
        'assignee_name': 'Alex Intern',
        'created_by_id': adminId,
        'created_by_name': 'System Admin',
        'priority': 'high',
        'due_date': now.add(const Duration(days: 3)).toIso8601String(),
        'status': 'in_progress',
        'created_at': nowStr,
        'updated_at': null,
      },
      {
        'id': uuid.v4(),
        'title': 'Update Staff Records',
        'description': 'Review and update all staff and intern records in the system.',
        'assignee_id': staffId,
        'assignee_name': 'Alex Intern',
        'created_by_id': adminId,
        'created_by_name': 'System Admin',
        'priority': 'medium',
        'due_date': now.add(const Duration(days: 7)).toIso8601String(),
        'status': 'pending',
        'created_at': nowStr,
        'updated_at': null,
      },
      {
        'id': uuid.v4(),
        'title': 'Review Budget Entries',
        'description': 'Cross-check all budget entries for the current month.',
        'assignee_id': adminId,
        'assignee_name': 'System Admin',
        'created_by_id': adminId,
        'created_by_name': 'System Admin',
        'priority': 'urgent',
        'due_date': now.add(const Duration(days: 1)).toIso8601String(),
        'status': 'pending',
        'created_at': nowStr,
        'updated_at': null,
      },
    ];

    for (final task in tasks) {
      await db.insert('tasks', task);
    }

    // Inbound letters seed
    await db.insert('inbound_letters', {
      'id': uuid.v4(),
      'reference_number': 'IN-2025-001',
      'sender': 'Ministry of Education',
      'received_date': now.subtract(const Duration(days: 2)).toIso8601String(),
      'subject': 'Internship Program Endorsement',
      'description': 'Official endorsement of the Fluentian internship program.',
      'assigned_person': 'System Admin',
      'status': 'received',
      'attachment_path': null,
      'created_by': 'System Admin',
      'created_at': nowStr,
    });

    // Outbound letters seed
    await db.insert('outbound_letters', {
      'id': uuid.v4(),
      'reference_number': 'OUT-2025-001',
      'recipient': 'Local University',
      'sent_date': now.subtract(const Duration(days: 4)).toIso8601String(),
      'subject': 'Internship Offer Letter',
      'description': 'Formal offer for internship positions at Fluentian.',
      'prepared_by': 'System Admin',
      'status': 'delivered',
      'attachment_path': null,
      'created_by': 'System Admin',
      'created_at': nowStr,
    });

    // Reference letter seed
    await db.insert('reference_letters', {
      'id': uuid.v4(),
      'reference_number': 'REF-2025-001',
      'person_or_organization': 'Alex Intern',
      'purpose': 'Employment Reference',
      'issued_date': now.subtract(const Duration(days: 1)).toIso8601String(),
      'prepared_by': 'Office Manager',
      'approved_by': 'System Admin',
      'status': 'issued',
      'notes': 'Excellent performance during internship.',
      'attachment_path': null,
      'created_by': 'System Admin',
      'created_at': nowStr,
    });

    // Staff seed
    await db.insert('staff', {
      'id': uuid.v4(),
      'full_name': 'Sarah Johnson',
      'email': 'sarah.j@fluentian.com',
      'phone': '+1234567893',
      'role': 'Senior Developer',
      'department': 'Development',
      'is_active': 1,
      'supervisor': 'System Admin',
      'start_date': now.subtract(const Duration(days: 180)).toIso8601String(),
      'staff_type': 'staff',
      'end_date': null,
      'assigned_project': null,
      'progress_status': null,
      'final_submission_link': null,
      'evaluation_note': null,
      'created_at': nowStr,
    });

    await db.insert('staff', {
      'id': uuid.v4(),
      'full_name': 'Alex Intern',
      'email': 'alex.intern@fluentian.com',
      'phone': '+1234567892',
      'role': 'Mobile Developer Intern',
      'department': 'Development',
      'is_active': 1,
      'supervisor': 'Sarah Johnson',
      'start_date': now.subtract(const Duration(days: 60)).toIso8601String(),
      'staff_type': 'intern',
      'end_date': now.add(const Duration(days: 30)).toIso8601String(),
      'assigned_project': 'Fluentian Ops Mobile App',
      'progress_status': 'in_progress',
      'final_submission_link': null,
      'evaluation_note': 'Showing strong progress.',
      'created_at': nowStr,
    });

    // Activity log seed
    final activities = [
      {
        'id': uuid.v4(),
        'action_type': 'Created',
        'module': 'Budget',
        'record_title': 'Project Revenue - 15000',
        'performed_by': 'System Admin',
        'date_time': now.subtract(const Duration(days: 5)).toIso8601String(),
      },
      {
        'id': uuid.v4(),
        'action_type': 'Created',
        'module': 'Task',
        'record_title': 'Finalize Q2 Report',
        'performed_by': 'System Admin',
        'date_time': now.subtract(const Duration(hours: 3)).toIso8601String(),
      },
      {
        'id': uuid.v4(),
        'action_type': 'Registered',
        'module': 'Inbound Letter',
        'record_title': 'IN-2025-001 - Internship Program Endorsement',
        'performed_by': 'System Admin',
        'date_time': now.subtract(const Duration(days: 2)).toIso8601String(),
      },
      {
        'id': uuid.v4(),
        'action_type': 'Issued',
        'module': 'Reference Letter',
        'record_title': 'REF-2025-001 - Alex Intern',
        'performed_by': 'System Admin',
        'date_time': now.subtract(const Duration(days: 1)).toIso8601String(),
      },
    ];

    for (final a in activities) {
      await db.insert('activity_log', a);
    }
  }

  Future<void> logActivity({
    required String actionType,
    required String module,
    required String recordTitle,
    required String performedBy,
  }) async {
    final db = await database;
    await db.insert('activity_log', {
      'id': const Uuid().v4(),
      'action_type': actionType,
      'module': module,
      'record_title': recordTitle,
      'performed_by': performedBy,
      'date_time': DateTime.now().toIso8601String(),
    });
  }
}
