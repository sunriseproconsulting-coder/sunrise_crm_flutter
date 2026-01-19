import 'package:equatable/equatable.dart';

import '../../domain/entities/report.dart';

abstract class ReportState extends Equatable {
  const ReportState();

  @override
  List<Object?> get props => [];
}

class ReportInitial extends ReportState {
  const ReportInitial();
}

class ReportLoading extends ReportState {
  const ReportLoading();
}

class LeadReportLoaded extends ReportState {
  final LeadReport report;
  final ReportFilter filter;

  const LeadReportLoaded({
    required this.report,
    required this.filter,
  });

  @override
  List<Object?> get props => [report, filter];
}

class PerformanceReportLoaded extends ReportState {
  final PerformanceReport report;
  final ReportFilter filter;

  const PerformanceReportLoaded({
    required this.report,
    required this.filter,
  });

  @override
  List<Object?> get props => [report, filter];
}

class TeamPerformanceLoaded extends ReportState {
  final List<TeamPerformance> performances;
  final ReportFilter filter;

  const TeamPerformanceLoaded({
    required this.performances,
    required this.filter,
  });

  @override
  List<Object?> get props => [performances, filter];
}

class AttendanceReportLoaded extends ReportState {
  final AttendanceReport report;
  final ReportFilter filter;

  const AttendanceReportLoaded({
    required this.report,
    required this.filter,
  });

  @override
  List<Object?> get props => [report, filter];
}

class TeamAttendanceReportLoaded extends ReportState {
  final List<AttendanceReport> reports;
  final ReportFilter filter;

  const TeamAttendanceReportLoaded({
    required this.reports,
    required this.filter,
  });

  @override
  List<Object?> get props => [reports, filter];
}

class ReportExporting extends ReportState {
  const ReportExporting();
}

class ReportExported extends ReportState {
  final ExportResult result;

  const ReportExported(this.result);

  @override
  List<Object?> get props => [result];
}

class ReportError extends ReportState {
  final String message;

  const ReportError(this.message);

  @override
  List<Object?> get props => [message];
}
