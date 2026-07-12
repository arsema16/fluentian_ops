
import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_model.dart';
import '../models/budget_model.dart';
import '../models/task_model.dart';
import '../models/letter_model.dart';
import '../models/reference_letter_model.dart';
import '../models/staff_model.dart';
import '../models/activity_model.dart';
import '../../core/constants/app_constants.dart';

class DatabaseHelper {
  static const _dbName = 'fluentian_ops.db';
  static const _dbVersion = 2; // Bump version for migration

  // Singleton pattern
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Initialize FFI for desktop
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    // Get database path
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add password_salt column for version 2
      await db.execute('ALTER TABLE users ADD COLUMN password_salt TEXT DEFAULT ""');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create users table (with password_salt)
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL DEFAULT "",
        role TEXT NOT NULL,
        department TEXT,
        phone TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // Create budget table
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

    // Create tasks table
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
        updated_at TEXT NOT NULL
      )
    ''');

    // Create task comments table
    await db.execute('''
      CREATE TABLE task_comments (
        id TEXT PRIMARY KEY,
        task_id TEXT NOT NULL,
        author_id TEXT NOT NULL,
        author_name TEXT NOT NULL,
        content TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE
      )
    ''');

    // Create inbound letters table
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

    // Create outbound letters table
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

    // Create reference letters table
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

    // Create staff table
    await db.execute('''
      CREATE TABLE staff (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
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

    // Create activity log table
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

    // Seed initial data
    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    // Helper to hash passwords for seeding
    String hashPassword(String password, String salt) {
      final bytes = utf8.encode(password + salt);
      final digest = sha256.convert(bytes);
      return digest.toString();
    }

    // Seed users with unique salts and hashes
    const String adminSalt = 'AdminSalt123!@#';
    const String managerSalt = 'ManagerSalt123!@#';
    const String staffSalt = 'StaffSalt123!@#';
    const String staff2Salt = 'Staff2Salt123!@#';
    const String intern2Salt = 'Intern2Salt123!@#';
    const String intern3Salt = 'Intern3Salt123!@#';

    final users = [
      UserModel(
        id: 'admin-1',
        name: 'System Admin',
        email: AppConstants.adminEmail,
        passwordHash: hashPassword(AppConstants.adminPassword, adminSalt),
        passwordSalt: adminSalt,
        role: UserRole.admin,
        department: 'Management',
        phone: '+1234567890',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      UserModel(
        id: 'manager-1',
        name: 'Office Manager',
        email: AppConstants.managerEmail,
        passwordHash: hashPassword(AppConstants.managerPassword, managerSalt),
        passwordSalt: managerSalt,
        role: UserRole.manager,
        department: 'Operations',
        phone: '+1234567891',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      UserModel(
        id: 'staff-1',
        name: 'Alex Intern',
        email: AppConstants.staffEmail,
        passwordHash: hashPassword(AppConstants.staffPassword, staffSalt),
        passwordSalt: staffSalt,
        role: UserRole.staff,
        department: 'Development',
        phone: '+1234567892',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      UserModel(
        id: 'staff-2',
        name: 'Sarah Chen',
        email: 'sarah@fluentian.com',
        passwordHash: hashPassword('Sarah@1234', staff2Salt),
        passwordSalt: staff2Salt,
        role: UserRole.staff,
        department: 'Design',
        phone: '+1234567893',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      UserModel(
        id: 'intern-2',
        name: 'Mike Johnson',
        email: 'mike.intern@fluentian.com',
        passwordHash: hashPassword('Mike@1234', intern2Salt),
        passwordSalt: intern2Salt,
        role: UserRole.staff,
        department: 'Marketing',
        phone: '+1234567894',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      UserModel(
        id: 'intern-3',
        name: 'Lisa Wang',
        email: 'lisa.intern@fluentian.com',
        passwordHash: hashPassword('Lisa@1234', intern3Salt),
        passwordSalt: intern3Salt,
        role: UserRole.staff,
        department: 'Development',
        phone: '+1234567895',
        isActive: true,
        createdAt: DateTime.now(),
      ),
    ];

    for (var user in users) {
      await db.insert('users', user.toMap());
    }

    // Seed initial budget data
    final budgetRecords = [
      BudgetModel(
        id: 'budget-1',
        type: BudgetType.income,
        amount: 15000.0,
        category: 'Project Revenue',
        paymentMethod: 'Bank Transfer',
        date: DateTime.now().subtract(const Duration(days: 5)),
        note: 'Q2 project payment received',
        addedBy: 'System Admin',
        createdAt: DateTime.now(),
      ),
      BudgetModel(
        id: 'budget-2',
        type: BudgetType.expense,
        amount: 2500.0,
        category: 'Office Supplies',
        paymentMethod: 'Cash',
        date: DateTime.now().subtract(const Duration(days: 3)),
        note: 'Office equipment purchase',
        addedBy: 'Office Manager',
        createdAt: DateTime.now(),
      ),
    ];

    for (var budget in budgetRecords) {
      await db.insert('budget', budget.toMap());
    }

    // Seed staff records
    final staffRecords = [
      StaffModel(
        id: 'staff-rec-1',
        fullName: 'Alex Intern',
        email: AppConstants.staffEmail,
        phone: '+1234567892',
        role: 'Junior Developer',
        department: 'Development',
        supervisor: 'Office Manager',
        startDate: DateTime.now().subtract(const Duration(days: 60)),
        staffType: StaffType.intern,
        endDate: DateTime.now().add(const Duration(days: 30)),
        assignedProject: 'Mobile App Development',
        progressStatus: InternProgressStatus.inProgress,
        createdAt: DateTime.now(),
      ),
      StaffModel(
        id: 'staff-rec-2',
        fullName: 'Sarah Chen',
        email: 'sarah@fluentian.com',
        phone: '+1234567893',
        role: 'UI/UX Designer',
        department: 'Design',
        supervisor: 'Office Manager',
        startDate: DateTime.now().subtract(const Duration(days: 180)),
        staffType: StaffType.staff,
        createdAt: DateTime.now(),
      ),
      StaffModel(
        id: 'staff-rec-3',
        fullName: 'Mike Johnson',
        email: 'mike.intern@fluentian.com',
        phone: '+1234567894',
        role: 'Marketing Intern',
        department: 'Marketing',
        supervisor: 'Office Manager',
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        staffType: StaffType.intern,
        endDate: DateTime.now().add(const Duration(days: 60)),
        assignedProject: 'Social Media Campaign',
        progressStatus: InternProgressStatus.notStarted,
        createdAt: DateTime.now(),
      ),
      StaffModel(
        id: 'staff-rec-4',
        fullName: 'Lisa Wang',
        email: 'lisa.intern@fluentian.com',
        phone: '+1234567895',
        role: 'Backend Developer Intern',
        department: 'Development',
        supervisor: 'System Admin',
        startDate: DateTime.now().subtract(const Duration(days: 45)),
        staffType: StaffType.intern,
        endDate: DateTime.now().add(const Duration(days: 45)),
        assignedProject: 'API Integration',
        progressStatus: InternProgressStatus.inProgress,
        createdAt: DateTime.now(),
      ),
    ];

    for (var staff in staffRecords) {
      await db.insert('staff', staff.toMap());
    }

    // Seed initial activity
    final activity = ActivityModel(
      id: 'activity-1',
      actionType: 'Created',
      module: 'Budget',
      recordTitle: 'Project Revenue - 15000',
      performedBy: 'System Admin',
      dateTime: DateTime.now().subtract(const Duration(days: 5)),
    );

    await db.insert('activity_log', activity.toMap());
  }

  // Helper methods to clear all data (for testing)
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('users');
    await db.delete('budget');
    await db.delete('tasks');
    await db.delete('inbound_letters');
    await db.delete('outbound_letters');
    await db.delete('reference_letters');
    await db.delete('staff');
    await db.delete('activity_log');
    await _seedInitialData(db);
  }
}
