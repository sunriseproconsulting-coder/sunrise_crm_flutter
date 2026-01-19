import '../../domain/entities/user.dart';
import '../../../dashboard/data/models/dashboard_models.dart';

/// User model for data layer (serialization/deserialization)
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.phone,
    required super.role,
    super.avatar,
    super.teamLeadId,
    super.teamLeadName,
    super.isActive = true,
    super.permissions = const [],
    super.createdAt,
    super.lastLogin,
  });

  /// Create from JSON (API response)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Parse permissions - can be array or comma-separated string
    List<String> parsePermissions(dynamic value) {
      if (value == null) return [];
      if (value is List) return value.map((e) => e.toString()).toList();
      if (value is String && value.isNotEmpty) {
        return value.split(',').map((e) => e.trim()).toList();
      }
      return [];
    }

    // Parse datetime
    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value);
      }
      return null;
    }

    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? json['mobile'],
      role: json['role'] ?? json['user_role'] ?? 'LEVEL1',
      avatar: json['avatar'] ?? json['profile_image'],
      teamLeadId: json['team_lead_id'] != null
          ? (json['team_lead_id'] is int
              ? json['team_lead_id']
              : int.tryParse(json['team_lead_id'].toString()))
          : null,
      teamLeadName: json['team_lead_name'],
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['status'] == 'active',
      permissions: parsePermissions(json['permissions']),
      createdAt: parseDateTime(json['created_at']),
      lastLogin: parseDateTime(json['last_login']),
    );
  }

  /// Convert to JSON (for caching)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'avatar': avatar,
      'team_lead_id': teamLeadId,
      'team_lead_name': teamLeadName,
      'is_active': isActive,
      'permissions': permissions,
      'created_at': createdAt?.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
    };
  }

  /// Create from User entity
  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      role: user.role,
      avatar: user.avatar,
      teamLeadId: user.teamLeadId,
      teamLeadName: user.teamLeadName,
      isActive: user.isActive,
      permissions: user.permissions,
      createdAt: user.createdAt,
      lastLogin: user.lastLogin,
    );
  }

  /// Convert to User entity
  User toEntity() {
    return User(
      id: id,
      name: name,
      email: email,
      phone: phone,
      role: role,
      avatar: avatar,
      teamLeadId: teamLeadId,
      teamLeadName: teamLeadName,
      isActive: isActive,
      permissions: permissions,
      createdAt: createdAt,
      lastLogin: lastLogin,
    );
  }
}

/// Login response model
class LoginResponseModel {
  final bool success;
  final String? message;
  final String? token;
  final UserModel? user;

  const LoginResponseModel({
    required this.success,
    this.message,
    this.token,
    this.user,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    // Handle nested data structure from API
    final data = json['data'] ?? json;

    return LoginResponseModel(
      success: json['success'] == true,
      message: json['message'],
      token: data['token'] ?? json['token'],
      user: data['user'] != null
          ? UserModel.fromJson(data['user'])
          : (json['user'] != null ? UserModel.fromJson(json['user']) : null),
    );
  }
}

/// Startup response model - combines user, dashboard, and notifications
class StartupResponseModel {
  final UserModel user;
  final DashboardStatsModel? dashboardStats;
  final List<RecentActivityModel> recentActivities;
  final int unreadNotifications;

  const StartupResponseModel({
    required this.user,
    this.dashboardStats,
    this.recentActivities = const [],
    this.unreadNotifications = 0,
  });

  factory StartupResponseModel.fromJson(Map<String, dynamic> json) {
    // Parse recent activities
    List<RecentActivityModel> parseActivities(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value
            .map((e) => RecentActivityModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    }

    // Parse dashboard data
    final dashboard = json['dashboard'] as Map<String, dynamic>?;

    return StartupResponseModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      dashboardStats: dashboard?['stats'] != null
          ? DashboardStatsModel.fromJson(dashboard!['stats'] as Map<String, dynamic>)
          : null,
      recentActivities: parseActivities(dashboard?['recent_activities']),
      unreadNotifications: json['unread_notifications'] as int? ?? 0,
    );
  }
}
