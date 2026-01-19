import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.phone,
    super.avatar,
    required super.role,
    required super.isActive,
    super.teamLeadId,
    super.teamLeadName,
    super.designation,
    super.department,
    super.dateOfJoining,
    required super.createdAt,
    super.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      role: json['role'] ?? 'LEVEL1',
      isActive: json['is_active'] == 1 || json['is_active'] == true || json['status'] == 'active',
      teamLeadId: json['team_lead_id'],
      teamLeadName: json['team_lead_name'],
      designation: json['designation'],
      department: json['department'],
      dateOfJoining: json['date_of_joining'] != null
          ? DateTime.tryParse(json['date_of_joining'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'role': role,
      'is_active': isActive ? 1 : 0,
      'team_lead_id': teamLeadId,
      'team_lead_name': teamLeadName,
      'designation': designation,
      'department': department,
      'date_of_joining': dateOfJoining?.toIso8601String().split('T')[0],
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class UserRoleModel extends UserRole {
  const UserRoleModel({
    required super.code,
    required super.name,
    super.description,
    super.permissions,
  });

  factory UserRoleModel.fromJson(Map<String, dynamic> json) {
    return UserRoleModel(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      permissions: (json['permissions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'description': description,
      'permissions': permissions,
    };
  }
}

class TeamHierarchyModel extends TeamHierarchy {
  const TeamHierarchyModel({
    required User user,
    List<TeamHierarchy> teamMembers = const [],
  }) : super(user: user, teamMembers: teamMembers);

  factory TeamHierarchyModel.fromJson(Map<String, dynamic> json) {
    return TeamHierarchyModel(
      user: UserModel.fromJson(json['user'] ?? json),
      teamMembers: (json['team_members'] as List<dynamic>?)
              ?.map((e) => TeamHierarchyModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': (user as UserModel).toJson(),
      'team_members': teamMembers
          .map((e) => (e as TeamHierarchyModel).toJson())
          .toList(),
    };
  }
}
