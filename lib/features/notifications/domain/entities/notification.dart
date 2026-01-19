import 'package:equatable/equatable.dart';

/// App Notification entity
class AppNotification extends Equatable {
  final int id;
  final int userId;
  final String type;
  final String title;
  final String message;
  final String? data; // JSON string with additional data
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.data,
    required this.isRead,
    required this.createdAt,
    this.readAt,
  });

  AppNotification copyWith({
    int? id,
    int? userId,
    String? type,
    String? title,
    String? message,
    String? data,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        title,
        message,
        data,
        isRead,
        createdAt,
        readAt,
      ];
}

/// Notification types
class NotificationType {
  static const String lead = 'lead';
  static const String followup = 'followup';
  static const String activity = 'activity';
  static const String query = 'query';
  static const String leave = 'leave';
  static const String attendance = 'attendance';
  static const String system = 'system';
  static const String reminder = 'reminder';

  static const List<String> values = [
    lead,
    followup,
    activity,
    query,
    leave,
    attendance,
    system,
    reminder,
  ];

  static String getDisplayName(String type) {
    switch (type) {
      case lead:
        return 'Lead Update';
      case followup:
        return 'Follow-up';
      case activity:
        return 'Activity';
      case query:
        return 'Query';
      case leave:
        return 'Leave';
      case attendance:
        return 'Attendance';
      case system:
        return 'System';
      case reminder:
        return 'Reminder';
      default:
        return type.toUpperCase();
    }
  }
}

/// Notification settings entity
class NotificationSettings extends Equatable {
  final bool pushEnabled;
  final bool emailEnabled;
  final bool leadNotifications;
  final bool followupNotifications;
  final bool activityNotifications;
  final bool leaveNotifications;
  final bool attendanceNotifications;
  final bool systemNotifications;
  final bool soundEnabled;
  final bool vibrationEnabled;

  const NotificationSettings({
    this.pushEnabled = true,
    this.emailEnabled = true,
    this.leadNotifications = true,
    this.followupNotifications = true,
    this.activityNotifications = true,
    this.leaveNotifications = true,
    this.attendanceNotifications = true,
    this.systemNotifications = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
  });

  NotificationSettings copyWith({
    bool? pushEnabled,
    bool? emailEnabled,
    bool? leadNotifications,
    bool? followupNotifications,
    bool? activityNotifications,
    bool? leaveNotifications,
    bool? attendanceNotifications,
    bool? systemNotifications,
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) {
    return NotificationSettings(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      leadNotifications: leadNotifications ?? this.leadNotifications,
      followupNotifications: followupNotifications ?? this.followupNotifications,
      activityNotifications: activityNotifications ?? this.activityNotifications,
      leaveNotifications: leaveNotifications ?? this.leaveNotifications,
      attendanceNotifications: attendanceNotifications ?? this.attendanceNotifications,
      systemNotifications: systemNotifications ?? this.systemNotifications,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'push_enabled': pushEnabled,
      'email_enabled': emailEnabled,
      'lead_notifications': leadNotifications,
      'followup_notifications': followupNotifications,
      'activity_notifications': activityNotifications,
      'leave_notifications': leaveNotifications,
      'attendance_notifications': attendanceNotifications,
      'system_notifications': systemNotifications,
      'sound_enabled': soundEnabled,
      'vibration_enabled': vibrationEnabled,
    };
  }

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      pushEnabled: json['push_enabled'] ?? true,
      emailEnabled: json['email_enabled'] ?? true,
      leadNotifications: json['lead_notifications'] ?? true,
      followupNotifications: json['followup_notifications'] ?? true,
      activityNotifications: json['activity_notifications'] ?? true,
      leaveNotifications: json['leave_notifications'] ?? true,
      attendanceNotifications: json['attendance_notifications'] ?? true,
      systemNotifications: json['system_notifications'] ?? true,
      soundEnabled: json['sound_enabled'] ?? true,
      vibrationEnabled: json['vibration_enabled'] ?? true,
    );
  }

  @override
  List<Object?> get props => [
        pushEnabled,
        emailEnabled,
        leadNotifications,
        followupNotifications,
        activityNotifications,
        leaveNotifications,
        attendanceNotifications,
        systemNotifications,
        soundEnabled,
        vibrationEnabled,
      ];
}
