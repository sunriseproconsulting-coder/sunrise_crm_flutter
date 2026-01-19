import 'package:equatable/equatable.dart';

/// User entity representing the domain model
class User extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? avatar;
  final int? teamLeadId;
  final String? teamLeadName;
  final bool isActive;
  final List<String> permissions;
  final DateTime? createdAt;
  final DateTime? lastLogin;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.avatar,
    this.teamLeadId,
    this.teamLeadName,
    this.isActive = true,
    this.permissions = const [],
    this.createdAt,
    this.lastLogin,
  });

  /// Check if user has admin role
  bool get isAdmin => role.toUpperCase() == 'ADMIN';

  /// Check if user has HR role
  bool get isHR => role.toUpperCase() == 'HR';

  /// Check if user is a team lead (LEVEL2)
  bool get isTeamLead => role.toUpperCase() == 'LEVEL2';

  /// Check if user is a regular user (LEVEL1)
  bool get isRegularUser => role.toUpperCase() == 'LEVEL1';

  /// Check if user has a specific permission
  bool hasPermission(String permission) {
    if (isAdmin) return true; // Admin has all permissions
    return permissions.contains(permission);
  }

  /// Check if user can manage other users
  bool get canManageUsers => isAdmin || isHR;

  /// Check if user can view team data
  bool get canViewTeamData => isAdmin || isHR || isTeamLead;

  /// Check if user can manage finances
  bool get canManageFinance => isAdmin || isHR;

  /// Get display role name
  String get displayRole {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return 'Administrator';
      case 'HR':
        return 'HR Manager';
      case 'LEVEL2':
        return 'Team Lead';
      case 'LEVEL1':
      default:
        return 'Sales Executive';
    }
  }

  /// Get initials for avatar
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  /// Create a copy with updated fields
  User copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? avatar,
    int? teamLeadId,
    String? teamLeadName,
    bool? isActive,
    List<String>? permissions,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      teamLeadId: teamLeadId ?? this.teamLeadId,
      teamLeadName: teamLeadName ?? this.teamLeadName,
      isActive: isActive ?? this.isActive,
      permissions: permissions ?? this.permissions,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        role,
        avatar,
        teamLeadId,
        teamLeadName,
        isActive,
        permissions,
        createdAt,
        lastLogin,
      ];
}
