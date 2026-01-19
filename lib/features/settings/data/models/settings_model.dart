import '../../domain/entities/settings.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.name,
    required super.email,
    super.phone,
    super.avatar,
    required super.role,
    super.designation,
    super.department,
    super.teamLeadId,
    super.teamLeadName,
    super.dateOfJoining,
    required super.isActive,
    required super.createdAt,
    super.updatedAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'] ?? json['profile_image'],
      role: json['role'] ?? 'LEVEL1',
      designation: json['designation'],
      department: json['department'],
      teamLeadId: json['team_lead_id'] != null
          ? (json['team_lead_id'] is String
              ? int.parse(json['team_lead_id'])
              : json['team_lead_id'])
          : null,
      teamLeadName: json['team_lead_name'],
      dateOfJoining: json['date_of_joining'] != null
          ? DateTime.parse(json['date_of_joining'])
          : null,
      isActive: json['is_active'] == true || json['is_active'] == 1,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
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
      'designation': designation,
      'department': department,
      'team_lead_id': teamLeadId,
      'team_lead_name': teamLeadName,
      'date_of_joining': dateOfJoining?.toIso8601String().split('T')[0],
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class AppSettingsModel extends AppSettings {
  const AppSettingsModel({
    super.themeMode,
    super.language,
    super.biometricEnabled,
    super.autoSync,
    super.syncInterval,
    super.offlineMode,
  });

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    return AppSettingsModel(
      themeMode: json['theme_mode'] ?? 'system',
      language: json['language'] ?? 'en',
      biometricEnabled: json['biometric_enabled'] ?? false,
      autoSync: json['auto_sync'] ?? true,
      syncInterval: json['sync_interval'] ?? 15,
      offlineMode: json['offline_mode'] ?? false,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'theme_mode': themeMode,
      'language': language,
      'biometric_enabled': biometricEnabled,
      'auto_sync': autoSync,
      'sync_interval': syncInterval,
      'offline_mode': offlineMode,
    };
  }

  factory AppSettingsModel.fromEntity(AppSettings settings) {
    return AppSettingsModel(
      themeMode: settings.themeMode,
      language: settings.language,
      biometricEnabled: settings.biometricEnabled,
      autoSync: settings.autoSync,
      syncInterval: settings.syncInterval,
      offlineMode: settings.offlineMode,
    );
  }
}
