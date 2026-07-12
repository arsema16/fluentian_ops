// lib/core/services/session_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/user_model.dart';

class SessionService {
  static const _keyUserId = 'session_user_id';
  static const _keyUserEmail = 'session_user_email';
  static const _keyUserName = 'session_user_name';
  static const _keyUserRole = 'session_user_role';
  static const _keyUserDept = 'session_user_dept';
  static const _keyUserPhone = 'session_user_phone';

  static UserModel? _currentUser;

  static UserModel? get currentUser => _currentUser;

  static bool get isLoggedIn => _currentUser != null;

  /// Persist the user and keep it in memory.
  static Future<void> setUser(UserModel user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserId, user.id);
    await prefs.setString(_keyUserEmail, user.email);
    await prefs.setString(_keyUserName, user.name);
    await prefs.setString(_keyUserRole, user.role.name);
    if (user.department != null) {
      await prefs.setString(_keyUserDept, user.department!);
    } else {
      await prefs.remove(_keyUserDept);
    }
    if (user.phone != null) {
      await prefs.setString(_keyUserPhone, user.phone!);
    } else {
      await prefs.remove(_keyUserPhone);
    }
  }

  /// Try to restore a previously saved session.
  /// Returns true if a session was found and restored.
  static Future<bool> tryRestoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_keyUserId);
    if (id == null || id.isEmpty) return false;

    final email = prefs.getString(_keyUserEmail) ?? '';
    final name = prefs.getString(_keyUserName) ?? '';
    final roleStr = prefs.getString(_keyUserRole) ?? 'staff';
    final dept = prefs.getString(_keyUserDept);
    final phone = prefs.getString(_keyUserPhone);

    _currentUser = UserModel(
      id: id,
      name: name,
      email: email,
      passwordHash: '', // not stored — not needed post-login
      passwordSalt: '', // not stored — not needed post-login
      role: UserRoleExt.fromString(roleStr),
      department: dept,
      phone: phone,
      isActive: true,
      createdAt: DateTime.now(),
    );
    return true;
  }

  /// Clear the in-memory user and wipe SharedPreferences.
  static Future<void> clearUser() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserRole);
    await prefs.remove(_keyUserDept);
    await prefs.remove(_keyUserPhone);
  }

  static bool hasRole(UserRole role) => _currentUser?.role == role;

  static bool isAdmin() => _currentUser?.role == UserRole.admin;

  static bool isAdminOrManager() =>
      _currentUser?.role == UserRole.admin ||
      _currentUser?.role == UserRole.manager;
}
