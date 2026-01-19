import '../../domain/entities/dashboard_stats.dart';

/// Dashboard stats model for serialization
class DashboardStatsModel extends DashboardStats {
  const DashboardStatsModel({
    super.totalLeads,
    super.newLeads,
    super.hotLeads,
    super.warmLeads,
    super.coldLeads,
    super.convertedLeads,
    super.lostLeads,
    super.pendingFollowups,
    super.overdueFollowups,
    super.todayFollowups,
    super.totalActivities,
    super.todayActivities,
    super.conversionRate,
    super.leadsBySource,
    super.leadsByStatus,
    super.teamPerformance,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    // Parse leads by source
    Map<String, int> parseMapIntValue(dynamic value) {
      if (value == null) return {};
      if (value is Map) {
        return value.map((k, v) => MapEntry(k.toString(), _parseInt(v)));
      }
      return {};
    }

    // Parse team performance
    List<PerformanceData> parseTeamPerformance(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value
            .map((e) => PerformanceDataModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    }

    return DashboardStatsModel(
      totalLeads: _parseInt(json['total_leads'] ?? json['totalLeads']),
      newLeads: _parseInt(json['new_leads'] ?? json['newLeads'] ?? json['new_leads_this_month']),
      hotLeads: _parseInt(json['hot_leads'] ?? json['hotLeads']),
      warmLeads: _parseInt(json['warm_leads'] ?? json['warmLeads']),
      coldLeads: _parseInt(json['cold_leads'] ?? json['coldLeads']),
      convertedLeads: _parseInt(json['converted_leads'] ?? json['convertedLeads'] ?? json['converted_this_month']),
      lostLeads: _parseInt(json['lost_leads'] ?? json['lostLeads']),
      pendingFollowups: _parseInt(json['pending_followups'] ?? json['pendingFollowups'] ?? json['today_followups']),
      overdueFollowups: _parseInt(json['overdue_followups'] ?? json['overdueFollowups']),
      todayFollowups: _parseInt(json['today_followups'] ?? json['todayFollowups']),
      totalActivities: _parseInt(json['total_activities'] ?? json['totalActivities']),
      todayActivities: _parseInt(json['today_activities'] ?? json['todayActivities']),
      conversionRate: _parseDouble(json['conversion_rate'] ?? json['conversionRate']),
      leadsBySource: parseMapIntValue(json['leads_by_source'] ?? json['leadsBySource']),
      leadsByStatus: parseMapIntValue(json['leads_by_status'] ?? json['leadsByStatus']),
      teamPerformance: parseTeamPerformance(json['team_performance'] ?? json['teamPerformance']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_leads': totalLeads,
      'new_leads': newLeads,
      'hot_leads': hotLeads,
      'warm_leads': warmLeads,
      'cold_leads': coldLeads,
      'converted_leads': convertedLeads,
      'lost_leads': lostLeads,
      'pending_followups': pendingFollowups,
      'overdue_followups': overdueFollowups,
      'today_followups': todayFollowups,
      'total_activities': totalActivities,
      'today_activities': todayActivities,
      'conversion_rate': conversionRate,
      'leads_by_source': leadsBySource,
      'leads_by_status': leadsByStatus,
      'team_performance': teamPerformance
          .map((e) => (e as PerformanceDataModel).toJson())
          .toList(),
    };
  }
}

/// Performance data model
class PerformanceDataModel extends PerformanceData {
  const PerformanceDataModel({
    required super.userId,
    required super.userName,
    super.leadsAssigned,
    super.leadsConverted,
    super.activitiesLogged,
    super.conversionRate,
  });

  factory PerformanceDataModel.fromJson(Map<String, dynamic> json) {
    return PerformanceDataModel(
      userId: _parseInt(json['user_id'] ?? json['userId']),
      userName: json['user_name'] ?? json['userName'] ?? '',
      leadsAssigned: _parseInt(json['leads_assigned'] ?? json['leadsAssigned']),
      leadsConverted: _parseInt(json['leads_converted'] ?? json['leadsConverted']),
      activitiesLogged: _parseInt(json['activities_logged'] ?? json['activitiesLogged']),
      conversionRate: _parseDouble(json['conversion_rate'] ?? json['conversionRate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'user_name': userName,
      'leads_assigned': leadsAssigned,
      'leads_converted': leadsConverted,
      'activities_logged': activitiesLogged,
      'conversion_rate': conversionRate,
    };
  }
}

/// Recent activity model
class RecentActivityModel extends RecentActivity {
  const RecentActivityModel({
    required super.id,
    required super.type,
    required super.description,
    super.leadName,
    super.leadId,
    required super.userName,
    required super.userId,
    required super.createdAt,
    super.metadata,
  });

  factory RecentActivityModel.fromJson(Map<String, dynamic> json) {
    return RecentActivityModel(
      id: _parseInt(json['id']),
      type: json['type'] ?? json['activity_type'] ?? 'note',
      description: json['description'] ?? json['notes'] ?? '',
      leadName: json['lead_name'] ?? json['leadName'],
      leadId: json['lead_id'] != null ? _parseInt(json['lead_id']) : null,
      userName: json['user_name'] ?? json['userName'] ?? '',
      userId: _parseInt(json['user_id'] ?? json['userId']),
      createdAt: _parseDateTime(json['created_at'] ?? json['createdAt']),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'description': description,
      'lead_name': leadName,
      'lead_id': leadId,
      'user_name': userName,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
      'metadata': metadata,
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

double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

DateTime _parseDateTime(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
