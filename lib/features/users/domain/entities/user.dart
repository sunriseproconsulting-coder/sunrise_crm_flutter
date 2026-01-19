import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final String role;
  final bool isActive;
  final int? teamLeadId;
  final String? teamLeadName;
  final String? designation;
  final String? department;
  final DateTime? dateOfJoining;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    required this.role,
    required this.isActive,
    this.teamLeadId,
    this.teamLeadName,
    this.designation,
    this.department,
    this.dateOfJoining,
    required this.createdAt,
    this.updatedAt,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  String get roleName {
    switch (role) {
      case 'ADMIN':
        return 'Administrator';
      case 'HR':
        return 'HR Manager';
      case 'LEVEL2':
        return 'Team Lead';
      case 'LEVEL1':
        return 'Sales Executive';
      default:
        return role;
    }
  }

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? avatar,
    String? role,
    bool? isActive,
    int? teamLeadId,
    String? teamLeadName,
    String? designation,
    String? department,
    DateTime? dateOfJoining,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      teamLeadId: teamLeadId ?? this.teamLeadId,
      teamLeadName: teamLeadName ?? this.teamLeadName,
      designation: designation ?? this.designation,
      department: department ?? this.department,
      dateOfJoining: dateOfJoining ?? this.dateOfJoining,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        avatar,
        role,
        isActive,
        teamLeadId,
        teamLeadName,
        designation,
        department,
        dateOfJoining,
        createdAt,
        updatedAt,
      ];
}

class UserRole extends Equatable {
  final String code;
  final String name;
  final String? description;
  final List<String> permissions;

  const UserRole({
    required this.code,
    required this.name,
    this.description,
    this.permissions = const [],
  });

  @override
  List<Object?> get props => [code, name, description, permissions];
}

class TeamHierarchy extends Equatable {
  final User user;
  final List<TeamHierarchy> teamMembers;

  const TeamHierarchy({
    required this.user,
    this.teamMembers = const [],
  });

  @override
  List<Object?> get props => [user, teamMembers];
}

class UserFilter extends Equatable {
  final String? searchQuery;
  final String? role;
  final bool? isActive;
  final int? teamLeadId;
  final int page;
  final int perPage;

  const UserFilter({
    this.searchQuery,
    this.role,
    this.isActive,
    this.teamLeadId,
    this.page = 1,
    this.perPage = 20,
  });

  UserFilter copyWith({
    String? searchQuery,
    String? role,
    bool? isActive,
    int? teamLeadId,
    int? page,
    int? perPage,
  }) {
    return UserFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      teamLeadId: teamLeadId ?? this.teamLeadId,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }

  @override
  List<Object?> get props => [searchQuery, role, isActive, teamLeadId, page, perPage];
}

class Roles {
  static const String admin = 'ADMIN';
  static const String hr = 'HR';
  static const String level2 = 'LEVEL2';
  static const String level1 = 'LEVEL1';

  static const List<String> all = [admin, hr, level2, level1];

  static String getDisplayName(String role) {
    switch (role) {
      case admin:
        return 'Administrator';
      case hr:
        return 'HR Manager';
      case level2:
        return 'Team Lead';
      case level1:
        return 'Sales Executive';
      default:
        return role;
    }
  }
}
