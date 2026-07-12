// lib/data/models/user_model.dart

enum UserRole { admin, manager, staff }

extension UserRoleExt on UserRole {
  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.manager:
        return 'Manager';
      case UserRole.staff:
        return 'Staff/Intern';
    }
  }

  static UserRole fromString(String value) {
    switch (value.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'manager':
        return UserRole.manager;
      default:
        return UserRole.staff;
    }
  }
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String passwordSalt; // New: unique salt per user
  final UserRole role;
  final String? department;
  final String? phone;
  final bool isActive;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt, // New
    required this.role,
    this.department,
    this.phone,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'password_salt': passwordSalt, // New
        'role': role.name,
        'department': department,
        'phone': phone,
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        passwordSalt: map['password_salt'] as String? ?? '', // Handle backwards compatibility
        role: UserRoleExt.fromString(map['role'] as String),
        department: map['department'] as String?,
        phone: map['phone'] as String?,
        isActive: (map['is_active'] as int) == 1,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  UserModel copyWith({
    String? name,
    String? email,
    String? passwordHash,
    String? passwordSalt,
    UserRole? role,
    String? department,
    String? phone,
    bool? isActive,
  }) =>
      UserModel(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        passwordHash: passwordHash ?? this.passwordHash,
        passwordSalt: passwordSalt ?? this.passwordSalt,
        role: role ?? this.role,
        department: department ?? this.department,
        phone: phone ?? this.phone,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );
}
