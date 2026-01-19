import 'package:equatable/equatable.dart';

/// App Settings entity
class AppSettings extends Equatable {
  final String themeMode; // light, dark, system
  final String language;
  final bool biometricEnabled;
  final bool autoSync;
  final int syncInterval; // in minutes
  final bool offlineMode;

  const AppSettings({
    this.themeMode = 'system',
    this.language = 'en',
    this.biometricEnabled = false,
    this.autoSync = true,
    this.syncInterval = 15,
    this.offlineMode = false,
  });

  AppSettings copyWith({
    String? themeMode,
    String? language,
    bool? biometricEnabled,
    bool? autoSync,
    int? syncInterval,
    bool? offlineMode,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      autoSync: autoSync ?? this.autoSync,
      syncInterval: syncInterval ?? this.syncInterval,
      offlineMode: offlineMode ?? this.offlineMode,
    );
  }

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

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: json['theme_mode'] ?? 'system',
      language: json['language'] ?? 'en',
      biometricEnabled: json['biometric_enabled'] ?? false,
      autoSync: json['auto_sync'] ?? true,
      syncInterval: json['sync_interval'] ?? 15,
      offlineMode: json['offline_mode'] ?? false,
    );
  }

  @override
  List<Object?> get props => [
        themeMode,
        language,
        biometricEnabled,
        autoSync,
        syncInterval,
        offlineMode,
      ];
}

/// User Profile entity
class UserProfile extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final String role;
  final String? designation;
  final String? department;
  final int? teamLeadId;
  final String? teamLeadName;
  final DateTime? dateOfJoining;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    required this.role,
    this.designation,
    this.department,
    this.teamLeadId,
    this.teamLeadName,
    this.dateOfJoining,
    required this.isActive,
    required this.createdAt,
    this.updatedAt,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 2).toUpperCase();
  }

  UserProfile copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? avatar,
    String? role,
    String? designation,
    String? department,
    int? teamLeadId,
    String? teamLeadName,
    DateTime? dateOfJoining,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      role: role ?? this.role,
      designation: designation ?? this.designation,
      department: department ?? this.department,
      teamLeadId: teamLeadId ?? this.teamLeadId,
      teamLeadName: teamLeadName ?? this.teamLeadName,
      dateOfJoining: dateOfJoining ?? this.dateOfJoining,
      isActive: isActive ?? this.isActive,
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
        designation,
        department,
        teamLeadId,
        teamLeadName,
        dateOfJoining,
        isActive,
        createdAt,
        updatedAt,
      ];
}

/// Theme modes
class ThemeModes {
  static const String light = 'light';
  static const String dark = 'dark';
  static const String system = 'system';

  static const List<String> values = [light, dark, system];

  static String getDisplayName(String mode) {
    switch (mode) {
      case light:
        return 'Light';
      case dark:
        return 'Dark';
      case system:
        return 'System';
      default:
        return mode;
    }
  }
}

/// Languages
class Languages {
  static const String english = 'en';
  static const String hindi = 'hi';

  static const List<String> values = [english, hindi];

  static String getDisplayName(String code) {
    switch (code) {
      case english:
        return 'English';
      case hindi:
        return 'Hindi';
      default:
        return code;
    }
  }
}
