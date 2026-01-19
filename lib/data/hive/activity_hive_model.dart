import 'package:hive/hive.dart';

part 'activity_hive_model.g.dart';

/// Hive type adapter for Activity entity
/// Type ID: 2 (reserved for Activity)
@HiveType(typeId: 2)
class ActivityHiveModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final int userId;

  @HiveField(2)
  final String? userName;

  @HiveField(3)
  final int? leadId;

  @HiveField(4)
  final String? leadName;

  @HiveField(5)
  final String action;

  @HiveField(6)
  final String entityType;

  @HiveField(7)
  final int? entityId;

  @HiveField(8)
  final String? description;

  @HiveField(9)
  final String type;

  @HiveField(10)
  final String? interactionType;

  @HiveField(11)
  final String? additionalDataJson;

  @HiveField(12)
  final DateTime createdAt;

  ActivityHiveModel({
    required this.id,
    required this.userId,
    this.userName,
    this.leadId,
    this.leadName,
    required this.action,
    required this.entityType,
    this.entityId,
    this.description,
    required this.type,
    this.interactionType,
    this.additionalDataJson,
    required this.createdAt,
  });

  /// Convert from Map (API response)
  factory ActivityHiveModel.fromJson(Map<String, dynamic> json) {
    return ActivityHiveModel(
      id: _parseInt(json['id']),
      userId: _parseInt(json['user_id']),
      userName: json['user_name'],
      leadId: json['lead_id'] != null ? _parseInt(json['lead_id']) : null,
      leadName: json['lead_name'],
      action: json['action'] ?? '',
      entityType: json['entity_type'] ?? 'lead',
      entityId: json['entity_id'] != null ? _parseInt(json['entity_id']) : null,
      description: json['description'],
      type: json['type'] ?? json['action'] ?? '',
      interactionType: json['interaction_type'],
      additionalDataJson: json['additional_data']?.toString(),
      createdAt: _parseDateTime(json['created_at']),
    );
  }

  /// Convert to Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'lead_id': leadId,
      'lead_name': leadName,
      'action': action,
      'entity_type': entityType,
      'entity_id': entityId,
      'description': description,
      'type': type,
      'interaction_type': interactionType,
      'additional_data': additionalDataJson,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// Hive type adapter for Followup entity
/// Type ID: 3 (reserved for Followup)
@HiveType(typeId: 3)
class FollowupHiveModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final int leadId;

  @HiveField(2)
  final String? leadName;

  @HiveField(3)
  final int userId;

  @HiveField(4)
  final String? userName;

  @HiveField(5)
  final DateTime scheduledAt;

  @HiveField(6)
  final String type;

  @HiveField(7)
  final String status;

  @HiveField(8)
  final String? notes;

  @HiveField(9)
  final String? outcome;

  @HiveField(10)
  final DateTime? completedAt;

  @HiveField(11)
  final DateTime createdAt;

  @HiveField(12)
  final DateTime? updatedAt;

  FollowupHiveModel({
    required this.id,
    required this.leadId,
    this.leadName,
    required this.userId,
    this.userName,
    required this.scheduledAt,
    required this.type,
    required this.status,
    this.notes,
    this.outcome,
    this.completedAt,
    required this.createdAt,
    this.updatedAt,
  });

  /// Convert from Map (API response)
  factory FollowupHiveModel.fromJson(Map<String, dynamic> json) {
    return FollowupHiveModel(
      id: _parseInt(json['id']),
      leadId: _parseInt(json['lead_id']),
      leadName: json['lead_name'],
      userId: _parseInt(json['user_id']),
      userName: json['user_name'],
      scheduledAt: _parseDateTime(json['scheduled_at']),
      type: json['type'] ?? 'call',
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      outcome: json['outcome'],
      completedAt: json['completed_at'] != null
          ? _parseDateTime(json['completed_at'])
          : null,
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? _parseDateTime(json['updated_at'])
          : null,
    );
  }

  /// Convert to Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'lead_name': leadName,
      'user_id': userId,
      'user_name': userName,
      'scheduled_at': scheduledAt.toIso8601String(),
      'type': type,
      'status': status,
      'notes': notes,
      'outcome': outcome,
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Check if followup is overdue
  bool get isOverdue =>
      status == 'pending' && scheduledAt.isBefore(DateTime.now());

  /// Check if followup is today
  bool get isToday {
    final now = DateTime.now();
    return scheduledAt.year == now.year &&
        scheduledAt.month == now.month &&
        scheduledAt.day == now.day;
  }
}

/// Hive type adapter for Dashboard Stats
/// Type ID: 4 (reserved for Dashboard)
@HiveType(typeId: 4)
class DashboardStatsHiveModel extends HiveObject {
  @HiveField(0)
  final int totalLeads;

  @HiveField(1)
  final int newLeads;

  @HiveField(2)
  final int followupsToday;

  @HiveField(3)
  final int overdueFollowups;

  @HiveField(4)
  final int activitiesThisWeek;

  @HiveField(5)
  final int conversionRate;

  @HiveField(6)
  final int hotLeads;

  @HiveField(7)
  final int warmLeads;

  @HiveField(8)
  final int coldLeads;

  @HiveField(9)
  final DateTime cachedAt;

  DashboardStatsHiveModel({
    required this.totalLeads,
    required this.newLeads,
    required this.followupsToday,
    required this.overdueFollowups,
    required this.activitiesThisWeek,
    required this.conversionRate,
    required this.hotLeads,
    required this.warmLeads,
    required this.coldLeads,
    required this.cachedAt,
  });

  factory DashboardStatsHiveModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsHiveModel(
      totalLeads: _parseInt(json['total_leads'] ?? json['totalLeads']),
      newLeads: _parseInt(json['new_leads'] ?? json['newLeads']),
      followupsToday: _parseInt(json['followups_today'] ?? json['followupsToday']),
      overdueFollowups: _parseInt(json['overdue_followups'] ?? json['overdueFollowups']),
      activitiesThisWeek: _parseInt(json['activities_this_week'] ?? json['activitiesThisWeek']),
      conversionRate: _parseInt(json['conversion_rate'] ?? json['conversionRate']),
      hotLeads: _parseInt(json['hot_leads'] ?? json['hotLeads']),
      warmLeads: _parseInt(json['warm_leads'] ?? json['warmLeads']),
      coldLeads: _parseInt(json['cold_leads'] ?? json['coldLeads']),
      cachedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_leads': totalLeads,
      'new_leads': newLeads,
      'followups_today': followupsToday,
      'overdue_followups': overdueFollowups,
      'activities_this_week': activitiesThisWeek,
      'conversion_rate': conversionRate,
      'hot_leads': hotLeads,
      'warm_leads': warmLeads,
      'cold_leads': coldLeads,
    };
  }
}

/// Hive type adapter for User (for offline user list)
/// Type ID: 5 (reserved for User)
@HiveType(typeId: 5)
class UserHiveModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? email;

  @HiveField(3)
  final String? phone;

  @HiveField(4)
  final String role;

  @HiveField(5)
  final String status;

  @HiveField(6)
  final int? teamLeadId;

  @HiveField(7)
  final String? teamLeadName;

  @HiveField(8)
  final String? avatarUrl;

  UserHiveModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.role,
    required this.status,
    this.teamLeadId,
    this.teamLeadName,
    this.avatarUrl,
  });

  factory UserHiveModel.fromJson(Map<String, dynamic> json) {
    return UserHiveModel(
      id: _parseInt(json['id']),
      name: json['name'] ?? '',
      email: json['email'],
      phone: json['phone'],
      role: json['role'] ?? 'LEVEL1',
      status: json['status'] ?? 'active',
      teamLeadId: json['team_lead_id'] != null
          ? _parseInt(json['team_lead_id'])
          : null,
      teamLeadName: json['team_lead_name'],
      avatarUrl: json['avatar_url'] ?? json['avatar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'team_lead_id': teamLeadId,
      'team_lead_name': teamLeadName,
      'avatar_url': avatarUrl,
    };
  }
}

/// Hive type adapter for Notification
/// Type ID: 6 (reserved for Notification)
@HiveType(typeId: 6)
class NotificationHiveModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String body;

  @HiveField(3)
  final String type;

  @HiveField(4)
  final String? entityType;

  @HiveField(5)
  final int? entityId;

  @HiveField(6)
  final bool isRead;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final String? dataJson;

  NotificationHiveModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.entityType,
    this.entityId,
    this.isRead = false,
    required this.createdAt,
    this.dataJson,
  });

  factory NotificationHiveModel.fromJson(Map<String, dynamic> json) {
    return NotificationHiveModel(
      id: _parseInt(json['id']),
      title: json['title'] ?? '',
      body: json['body'] ?? json['message'] ?? '',
      type: json['type'] ?? 'general',
      entityType: json['entity_type'],
      entityId: json['entity_id'] != null ? _parseInt(json['entity_id']) : null,
      isRead: json['is_read'] == true || json['is_read'] == 1,
      createdAt: _parseDateTime(json['created_at']),
      dataJson: json['data']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type,
      'entity_type': entityType,
      'entity_id': entityId,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'data': dataJson,
    };
  }
}

// Helper functions
int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

DateTime _parseDateTime(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
