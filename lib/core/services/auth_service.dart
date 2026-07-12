// lib/core/services/auth_service.dart
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import '../../data/database/database_helper.dart';
import '../../data/models/user_model.dart';

class AuthService {
  final _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();
  final _random = Random.secure();

  // Generate a cryptographically secure random salt
  String _generateSalt({int length = 16}) {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#%^&*()';
    return List.generate(length, (index) => chars[_random.nextInt(chars.length)]).join();
  }

  // Hash password with unique per-user salt
  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode(password + salt);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Password strength validator
  static bool isPasswordStrong(String password) {
    if (password.length < 8) return false;
    bool hasUpperCase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowerCase = password.contains(RegExp(r'[a-z]'));
    bool hasDigits = password.contains(RegExp(r'[0-9]'));
    return hasUpperCase && hasLowerCase && hasDigits;
  }

  Future<UserModel?> login(String email, String password) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND is_active = 1',
      whereArgs: [email.toLowerCase().trim()],
    );
    if (rows.isEmpty) return null;

    final user = UserModel.fromMap(rows.first);
    
    // Handle backwards compatibility (if no salt, use old method)
    String hash;
    if (user.passwordSalt.isEmpty) {
      const oldSalt = 'fluentian_ops_salt_2024';
      hash = sha256.convert(utf8.encode(password + oldSalt)).toString();
    } else {
      hash = _hashPassword(password, user.passwordSalt);
    }
    
    if (user.passwordHash != hash && user.passwordHash != '') return null;

    return user;
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await _dbHelper.database;
    final rows = await db.query('users', orderBy: 'name ASC');
    return rows.map(UserModel.fromMap).toList();
  }

  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? department,
    String? phone,
  }) async {
    final db = await _dbHelper.database;
    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    await db.insert('users', UserModel(
      id: _uuid.v4(),
      name: name,
      email: email.toLowerCase().trim(),
      passwordHash: hash,
      passwordSalt: salt, // Store unique salt
      role: role,
      department: department,
      phone: phone,
      createdAt: DateTime.now(),
    ).toMap());
  }

  Future<void> updateUser(UserModel user) async {
    final db = await _dbHelper.database;
    await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  // Verify old password before update
  Future<bool> verifyPassword(String userId, String password) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
    if (rows.isEmpty) return false;

    final user = UserModel.fromMap(rows.first);
    String hash;
    if (user.passwordSalt.isEmpty) {
      const oldSalt = 'fluentian_ops_salt_2024';
      hash = sha256.convert(utf8.encode(password + oldSalt)).toString();
    } else {
      hash = _hashPassword(password, user.passwordSalt);
    }
    
    return user.passwordHash == hash;
  }

  Future<void> updatePassword(String userId, String newPassword) async {
    final db = await _dbHelper.database;
    final salt = _generateSalt(); // Generate new salt when password changes
    final hash = _hashPassword(newPassword, salt);
    await db.update('users', {
      'password_hash': hash,
      'password_salt': salt,
    }, where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> toggleUserStatus(String userId, bool isActive) async {
    final db = await _dbHelper.database;
    await db.update('users', {'is_active': isActive ? 1 : 0},
      where: 'id = ?', whereArgs: [userId]);
  }
}
