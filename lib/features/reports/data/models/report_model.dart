import '../../domain/entities/report.dart';

class LeadReportModel extends LeadReport {
  const LeadReportModel({
    required super.totalLeads,
    required super.newLeads,
    required super.convertedLeads,
    required super.lostLeads,
    required super.conversionRate,
    required super.leadsBySource,
    required super.leadsByStatus,
    required super.leadsByPriority,
    required super.trends,
    required super.startDate,
    required super.endDate,
  });

  factory LeadReportModel.fromJson(Map<String, dynamic> json) {
    return LeadReportModel(
      totalLeads: json['total_leads'] ?? 0,
      newLeads: json['new_leads'] ?? 0,
      convertedLeads: json['converted_leads'] ?? 0,
      lostLeads: json['lost_leads'] ?? 0,
      conversionRate: (json['conversion_rate'] ?? 0).toDouble(),
      leadsBySource: Map<String, int>.from(json['leads_by_source'] ?? {}),
      leadsByStatus: Map<String, int>.from(json['leads_by_status'] ?? {}),
      leadsByPriority: Map<String, int>.from(json['leads_by_priority'] ?? {}),
      trends: (json['trends'] as List<dynamic>?)
              ?.map((e) => LeadTrendModel.fromJson(e))
              .toList() ??
          [],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_leads': totalLeads,
      'new_leads': newLeads,
      'converted_leads': convertedLeads,
      'lost_leads': lostLeads,
      'conversion_rate': conversionRate,
      'leads_by_source': leadsBySource,
      'leads_by_status': leadsByStatus,
      'leads_by_priority': leadsByPriority,
      'trends': trends.map((e) => (e as LeadTrendModel).toJson()).toList(),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
    };
  }
}

class LeadTrendModel extends LeadTrend {
  const LeadTrendModel({
    required super.date,
    required super.count,
    required super.converted,
  });

  factory LeadTrendModel.fromJson(Map<String, dynamic> json) {
    return LeadTrendModel(
      date: DateTime.parse(json['date']),
      count: json['count'] ?? 0,
      converted: json['converted'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'count': count,
      'converted': converted,
    };
  }
}

class PerformanceReportModel extends PerformanceReport {
  const PerformanceReportModel({
    required super.userId,
    required super.userName,
    required super.totalLeads,
    required super.convertedLeads,
    required super.activitiesLogged,
    required super.followUpsCompleted,
    required super.siteVisits,
    required super.conversionRate,
    required super.activityScore,
    required super.dailyPerformance,
    required super.startDate,
    required super.endDate,
  });

  factory PerformanceReportModel.fromJson(Map<String, dynamic> json) {
    return PerformanceReportModel(
      userId: json['user_id'] ?? 0,
      userName: json['user_name'] ?? '',
      totalLeads: json['total_leads'] ?? 0,
      convertedLeads: json['converted_leads'] ?? 0,
      activitiesLogged: json['activities_logged'] ?? 0,
      followUpsCompleted: json['follow_ups_completed'] ?? 0,
      siteVisits: json['site_visits'] ?? 0,
      conversionRate: (json['conversion_rate'] ?? 0).toDouble(),
      activityScore: (json['activity_score'] ?? 0).toDouble(),
      dailyPerformance: (json['daily_performance'] as List<dynamic>?)
              ?.map((e) => DailyPerformanceModel.fromJson(e))
              .toList() ??
          [],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'user_name': userName,
      'total_leads': totalLeads,
      'converted_leads': convertedLeads,
      'activities_logged': activitiesLogged,
      'follow_ups_completed': followUpsCompleted,
      'site_visits': siteVisits,
      'conversion_rate': conversionRate,
      'activity_score': activityScore,
      'daily_performance':
          dailyPerformance.map((e) => (e as DailyPerformanceModel).toJson()).toList(),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
    };
  }
}

class DailyPerformanceModel extends DailyPerformance {
  const DailyPerformanceModel({
    required super.date,
    required super.leads,
    required super.activities,
    required super.conversions,
  });

  factory DailyPerformanceModel.fromJson(Map<String, dynamic> json) {
    return DailyPerformanceModel(
      date: DateTime.parse(json['date']),
      leads: json['leads'] ?? 0,
      activities: json['activities'] ?? 0,
      conversions: json['conversions'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'leads': leads,
      'activities': activities,
      'conversions': conversions,
    };
  }
}

class TeamPerformanceModel extends TeamPerformance {
  const TeamPerformanceModel({
    required super.userId,
    required super.userName,
    super.avatar,
    required super.totalLeads,
    required super.convertedLeads,
    required super.activitiesLogged,
    required super.conversionRate,
    required super.rank,
  });

  factory TeamPerformanceModel.fromJson(Map<String, dynamic> json) {
    return TeamPerformanceModel(
      userId: json['user_id'] ?? 0,
      userName: json['user_name'] ?? '',
      avatar: json['avatar'],
      totalLeads: json['total_leads'] ?? 0,
      convertedLeads: json['converted_leads'] ?? 0,
      activitiesLogged: json['activities_logged'] ?? 0,
      conversionRate: (json['conversion_rate'] ?? 0).toDouble(),
      rank: json['rank'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'user_name': userName,
      'avatar': avatar,
      'total_leads': totalLeads,
      'converted_leads': convertedLeads,
      'activities_logged': activitiesLogged,
      'conversion_rate': conversionRate,
      'rank': rank,
    };
  }
}

class AttendanceReportModel extends AttendanceReport {
  const AttendanceReportModel({
    required super.userId,
    required super.userName,
    required super.totalDays,
    required super.presentDays,
    required super.absentDays,
    required super.lateDays,
    required super.halfDays,
    required super.leaveDays,
    required super.attendancePercentage,
    required super.totalWorkHours,
    required super.avgWorkHours,
    required super.dailyAttendance,
    required super.startDate,
    required super.endDate,
  });

  factory AttendanceReportModel.fromJson(Map<String, dynamic> json) {
    return AttendanceReportModel(
      userId: json['user_id'] ?? 0,
      userName: json['user_name'] ?? '',
      totalDays: json['total_days'] ?? 0,
      presentDays: json['present_days'] ?? 0,
      absentDays: json['absent_days'] ?? 0,
      lateDays: json['late_days'] ?? 0,
      halfDays: json['half_days'] ?? 0,
      leaveDays: json['leave_days'] ?? 0,
      attendancePercentage: (json['attendance_percentage'] ?? 0).toDouble(),
      totalWorkHours: Duration(minutes: json['total_work_minutes'] ?? 0),
      avgWorkHours: Duration(minutes: json['avg_work_minutes'] ?? 0),
      dailyAttendance: (json['daily_attendance'] as List<dynamic>?)
              ?.map((e) => DailyAttendanceModel.fromJson(e))
              .toList() ??
          [],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'user_name': userName,
      'total_days': totalDays,
      'present_days': presentDays,
      'absent_days': absentDays,
      'late_days': lateDays,
      'half_days': halfDays,
      'leave_days': leaveDays,
      'attendance_percentage': attendancePercentage,
      'total_work_minutes': totalWorkHours.inMinutes,
      'avg_work_minutes': avgWorkHours.inMinutes,
      'daily_attendance':
          dailyAttendance.map((e) => (e as DailyAttendanceModel).toJson()).toList(),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
    };
  }
}

class DailyAttendanceModel extends DailyAttendance {
  const DailyAttendanceModel({
    required super.date,
    required super.status,
    super.checkIn,
    super.checkOut,
    super.workHours,
  });

  factory DailyAttendanceModel.fromJson(Map<String, dynamic> json) {
    return DailyAttendanceModel(
      date: DateTime.parse(json['date']),
      status: json['status'] ?? 'absent',
      checkIn: json['check_in'] != null ? DateTime.parse(json['check_in']) : null,
      checkOut: json['check_out'] != null ? DateTime.parse(json['check_out']) : null,
      workHours: json['work_minutes'] != null
          ? Duration(minutes: json['work_minutes'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'status': status,
      'check_in': checkIn?.toIso8601String(),
      'check_out': checkOut?.toIso8601String(),
      'work_minutes': workHours?.inMinutes,
    };
  }
}

class ExportResultModel extends ExportResult {
  const ExportResultModel({
    required super.filePath,
    required super.format,
    required super.reportType,
    required super.generatedAt,
  });

  factory ExportResultModel.fromJson(Map<String, dynamic> json) {
    return ExportResultModel(
      filePath: json['file_path'] ?? '',
      format: _parseExportFormat(json['format']),
      reportType: json['report_type'] ?? '',
      generatedAt: DateTime.parse(json['generated_at']),
    );
  }

  static ExportFormat _parseExportFormat(String? format) {
    switch (format) {
      case 'pdf':
        return ExportFormat.pdf;
      case 'excel':
        return ExportFormat.excel;
      case 'csv':
        return ExportFormat.csv;
      default:
        return ExportFormat.pdf;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'file_path': filePath,
      'format': format.name,
      'report_type': reportType,
      'generated_at': generatedAt.toIso8601String(),
    };
  }
}
