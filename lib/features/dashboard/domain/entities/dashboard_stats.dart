import 'package:equatable/equatable.dart';

/// Dashboard statistics entity
class DashboardStats extends Equatable {
  final int totalLeads;
  final int newLeads;
  final int hotLeads;
  final int warmLeads;
  final int coldLeads;
  final int convertedLeads;
  final int lostLeads;
  final int pendingFollowups;
  final int overdueFollowups;
  final int todayFollowups;
  final int totalActivities;
  final int todayActivities;
  final double conversionRate;
  final Map<String, int> leadsBySource;
  final Map<String, int> leadsByStatus;
  final List<PerformanceData> teamPerformance;

  const DashboardStats({
    this.totalLeads = 0,
    this.newLeads = 0,
    this.hotLeads = 0,
    this.warmLeads = 0,
    this.coldLeads = 0,
    this.convertedLeads = 0,
    this.lostLeads = 0,
    this.pendingFollowups = 0,
    this.overdueFollowups = 0,
    this.todayFollowups = 0,
    this.totalActivities = 0,
    this.todayActivities = 0,
    this.conversionRate = 0.0,
    this.leadsBySource = const {},
    this.leadsByStatus = const {},
    this.teamPerformance = const [],
  });

  @override
  List<Object?> get props => [
        totalLeads,
        newLeads,
        hotLeads,
        warmLeads,
        coldLeads,
        convertedLeads,
        lostLeads,
        pendingFollowups,
        overdueFollowups,
        todayFollowups,
        totalActivities,
        todayActivities,
        conversionRate,
        leadsBySource,
        leadsByStatus,
        teamPerformance,
      ];
}

/// Team member performance data
class PerformanceData extends Equatable {
  final int userId;
  final String userName;
  final int leadsAssigned;
  final int leadsConverted;
  final int activitiesLogged;
  final double conversionRate;

  const PerformanceData({
    required this.userId,
    required this.userName,
    this.leadsAssigned = 0,
    this.leadsConverted = 0,
    this.activitiesLogged = 0,
    this.conversionRate = 0.0,
  });

  @override
  List<Object?> get props => [
        userId,
        userName,
        leadsAssigned,
        leadsConverted,
        activitiesLogged,
        conversionRate,
      ];
}

/// Recent activity entity
class RecentActivity extends Equatable {
  final int id;
  final String type;
  final String description;
  final String? leadName;
  final int? leadId;
  final String userName;
  final int userId;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  const RecentActivity({
    required this.id,
    required this.type,
    required this.description,
    this.leadName,
    this.leadId,
    required this.userName,
    required this.userId,
    required this.createdAt,
    this.metadata,
  });

  /// Get icon for activity type
  String get iconName {
    switch (type.toLowerCase()) {
      case 'call':
        return 'phone';
      case 'whatsapp':
        return 'chat';
      case 'sms':
        return 'sms';
      case 'email':
        return 'email';
      case 'meeting':
        return 'people';
      case 'site_visit':
        return 'location';
      case 'note':
        return 'note';
      case 'status_change':
        return 'swap';
      case 'lead_created':
        return 'person_add';
      case 'followup':
        return 'schedule';
      default:
        return 'info';
    }
  }

  /// Get time ago string
  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  @override
  List<Object?> get props => [
        id,
        type,
        description,
        leadName,
        leadId,
        userName,
        userId,
        createdAt,
        metadata,
      ];
}
