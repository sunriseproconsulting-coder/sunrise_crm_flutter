import 'package:equatable/equatable.dart';

class LeadReport extends Equatable {
  final int totalLeads;
  final int newLeads;
  final int convertedLeads;
  final int lostLeads;
  final double conversionRate;
  final Map<String, int> leadsBySource;
  final Map<String, int> leadsByStatus;
  final Map<String, int> leadsByPriority;
  final List<LeadTrend> trends;
  final DateTime startDate;
  final DateTime endDate;

  const LeadReport({
    required this.totalLeads,
    required this.newLeads,
    required this.convertedLeads,
    required this.lostLeads,
    required this.conversionRate,
    required this.leadsBySource,
    required this.leadsByStatus,
    required this.leadsByPriority,
    required this.trends,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [
        totalLeads,
        newLeads,
        convertedLeads,
        lostLeads,
        conversionRate,
        leadsBySource,
        leadsByStatus,
        leadsByPriority,
        trends,
        startDate,
        endDate,
      ];
}

class LeadTrend extends Equatable {
  final DateTime date;
  final int count;
  final int converted;

  const LeadTrend({
    required this.date,
    required this.count,
    required this.converted,
  });

  @override
  List<Object?> get props => [date, count, converted];
}

class PerformanceReport extends Equatable {
  final int userId;
  final String userName;
  final int totalLeads;
  final int convertedLeads;
  final int activitiesLogged;
  final int followUpsCompleted;
  final int siteVisits;
  final double conversionRate;
  final double activityScore;
  final List<DailyPerformance> dailyPerformance;
  final DateTime startDate;
  final DateTime endDate;

  const PerformanceReport({
    required this.userId,
    required this.userName,
    required this.totalLeads,
    required this.convertedLeads,
    required this.activitiesLogged,
    required this.followUpsCompleted,
    required this.siteVisits,
    required this.conversionRate,
    required this.activityScore,
    required this.dailyPerformance,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [
        userId,
        userName,
        totalLeads,
        convertedLeads,
        activitiesLogged,
        followUpsCompleted,
        siteVisits,
        conversionRate,
        activityScore,
        dailyPerformance,
        startDate,
        endDate,
      ];
}

class DailyPerformance extends Equatable {
  final DateTime date;
  final int leads;
  final int activities;
  final int conversions;

  const DailyPerformance({
    required this.date,
    required this.leads,
    required this.activities,
    required this.conversions,
  });

  @override
  List<Object?> get props => [date, leads, activities, conversions];
}

class TeamPerformance extends Equatable {
  final int userId;
  final String userName;
  final String? avatar;
  final int totalLeads;
  final int convertedLeads;
  final int activitiesLogged;
  final double conversionRate;
  final int rank;

  const TeamPerformance({
    required this.userId,
    required this.userName,
    this.avatar,
    required this.totalLeads,
    required this.convertedLeads,
    required this.activitiesLogged,
    required this.conversionRate,
    required this.rank,
  });

  @override
  List<Object?> get props => [
        userId,
        userName,
        avatar,
        totalLeads,
        convertedLeads,
        activitiesLogged,
        conversionRate,
        rank,
      ];
}

class AttendanceReport extends Equatable {
  final int userId;
  final String userName;
  final int totalDays;
  final int presentDays;
  final int absentDays;
  final int lateDays;
  final int halfDays;
  final int leaveDays;
  final double attendancePercentage;
  final Duration totalWorkHours;
  final Duration avgWorkHours;
  final List<DailyAttendance> dailyAttendance;
  final DateTime startDate;
  final DateTime endDate;

  const AttendanceReport({
    required this.userId,
    required this.userName,
    required this.totalDays,
    required this.presentDays,
    required this.absentDays,
    required this.lateDays,
    required this.halfDays,
    required this.leaveDays,
    required this.attendancePercentage,
    required this.totalWorkHours,
    required this.avgWorkHours,
    required this.dailyAttendance,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [
        userId,
        userName,
        totalDays,
        presentDays,
        absentDays,
        lateDays,
        halfDays,
        leaveDays,
        attendancePercentage,
        totalWorkHours,
        avgWorkHours,
        dailyAttendance,
        startDate,
        endDate,
      ];
}

class DailyAttendance extends Equatable {
  final DateTime date;
  final String status;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final Duration? workHours;

  const DailyAttendance({
    required this.date,
    required this.status,
    this.checkIn,
    this.checkOut,
    this.workHours,
  });

  @override
  List<Object?> get props => [date, status, checkIn, checkOut, workHours];
}

class ReportFilter extends Equatable {
  final DateTime startDate;
  final DateTime endDate;
  final int? userId;
  final String? teamId;
  final String? status;

  const ReportFilter({
    required this.startDate,
    required this.endDate,
    this.userId,
    this.teamId,
    this.status,
  });

  ReportFilter copyWith({
    DateTime? startDate,
    DateTime? endDate,
    int? userId,
    String? teamId,
    String? status,
  }) {
    return ReportFilter(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      userId: userId ?? this.userId,
      teamId: teamId ?? this.teamId,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [startDate, endDate, userId, teamId, status];
}

enum ExportFormat { pdf, excel, csv }

class ExportResult extends Equatable {
  final String filePath;
  final ExportFormat format;
  final String reportType;
  final DateTime generatedAt;

  const ExportResult({
    required this.filePath,
    required this.format,
    required this.reportType,
    required this.generatedAt,
  });

  @override
  List<Object?> get props => [filePath, format, reportType, generatedAt];
}
