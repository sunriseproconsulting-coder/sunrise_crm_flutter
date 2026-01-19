import '../../domain/entities/notification.dart';

class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.id,
    required super.userId,
    required super.type,
    required super.title,
    required super.message,
    super.data,
    required super.isRead,
    required super.createdAt,
    super.readAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      userId: json['user_id'] is String
          ? int.parse(json['user_id'])
          : json['user_id'],
      type: json['type'] ?? 'system',
      title: json['title'] ?? '',
      message: json['message'] ?? json['body'] ?? '',
      data: json['data']?.toString(),
      isRead: json['is_read'] == true ||
          json['is_read'] == 1 ||
          json['read'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'title': title,
      'message': message,
      'data': data,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'read_at': readAt?.toIso8601String(),
    };
  }
}

class NotificationSettingsModel extends NotificationSettings {
  const NotificationSettingsModel({
    super.pushEnabled,
    super.emailEnabled,
    super.leadNotifications,
    super.followupNotifications,
    super.activityNotifications,
    super.leaveNotifications,
    super.attendanceNotifications,
    super.systemNotifications,
    super.soundEnabled,
    super.vibrationEnabled,
  });

  factory NotificationSettingsModel.fromJson(Map<String, dynamic> json) {
    return NotificationSettingsModel(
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

  factory NotificationSettingsModel.fromEntity(NotificationSettings settings) {
    return NotificationSettingsModel(
      pushEnabled: settings.pushEnabled,
      emailEnabled: settings.emailEnabled,
      leadNotifications: settings.leadNotifications,
      followupNotifications: settings.followupNotifications,
      activityNotifications: settings.activityNotifications,
      leaveNotifications: settings.leaveNotifications,
      attendanceNotifications: settings.attendanceNotifications,
      systemNotifications: settings.systemNotifications,
      soundEnabled: settings.soundEnabled,
      vibrationEnabled: settings.vibrationEnabled,
    );
  }
}
