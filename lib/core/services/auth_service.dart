// lib/core/services/auth_service.dart
import 'package:bcrypt/bcrypt.dart';
import '../../data/database/database_helper.dart';
import '../../data/models/user_model.dart';

class AuthService {
  final DatabaseHelper _db = DatabaseHelper();

  Future<UserModel?> login(String email, String password) async {
    final db = await _db.database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND is_active = 1',
      whereArgs: [email.toLowerCase().trim()],
    );
    if (rows.isEmpty) return null;

    final user = UserModel.fromMap(rows.first);
    final match = BCrypt.checkpw(password, user.passwordHash);
    if (!match) return null;

    return user;
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await _db.database;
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
    final db = await _db.database;
    final hash = BCrypt.hashpw(password, BCrypt.gensalt());
    await db.insert('users', UserModel(
      id: _uuid(),
      name: name,
      email: email.toLowerCase().trim(),
      passwordHash: hash,
      role: role,
      department: department,
      phone: phone,
      createdAt: DateTime.now(),
    ).toMap());
  }

  Future<void> updateUser(UserModel user) async {
    final db = await _db.database;
    await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<void> updatePassword(String userId, String newPassword) async {
    final db = await _db.database;
    final hash = BCrypt.hashpw(newPassword, BCrypt.gensalt());
    await db.update('users', {'password_hash': hash},
        where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> toggleUserStatus(String userId, bool isActive) async {
    final db = await _db.database;
    await db.update('users', {'is_active': isActive ? 1 : 0},
        where: 'id = ?', whereArgs: [userId]);
  }

  String _uuid() {
    final now = DateTime.now().microsecondsSinceEpoch;
    return 'u-$now-${now % 9999}';
  }
}
