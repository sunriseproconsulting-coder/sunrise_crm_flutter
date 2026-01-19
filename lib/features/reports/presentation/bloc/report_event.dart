import 'package:equatable/equatable.dart';

import '../../domain/entities/report.dart';

abstract class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object?> get props => [];
}

class LoadLeadReport extends ReportEvent {
  final ReportFilter filter;

  const LoadLeadReport(this.filter);

  @override
  List<Object?> get props => [filter];
}

class LoadPerformanceReport extends ReportEvent {
  final ReportFilter filter;

  const LoadPerformanceReport(this.filter);

  @override
  List<Object?> get props => [filter];
}

class LoadTeamPerformance extends ReportEvent {
  final ReportFilter filter;

  const LoadTeamPerformance(this.filter);

  @override
  List<Object?> get props => [filter];
}

class LoadAttendanceReport extends ReportEvent {
  final ReportFilter filter;

  const LoadAttendanceReport(this.filter);

  @override
  List<Object?> get props => [filter];
}

class LoadTeamAttendanceReport extends ReportEvent {
  final ReportFilter filter;

  const LoadTeamAttendanceReport(this.filter);

  @override
  List<Object?> get props => [filter];
}

class ExportLeadReportEvent extends ReportEvent {
  final ReportFilter filter;
  final ExportFormat format;

  const ExportLeadReportEvent({
    required this.filter,
    required this.format,
  });

  @override
  List<Object?> get props => [filter, format];
}

class ExportPerformanceReportEvent extends ReportEvent {
  final ReportFilter filter;
  final ExportFormat format;

  const ExportPerformanceReportEvent({
    required this.filter,
    required this.format,
  });

  @override
  List<Object?> get props => [filter, format];
}

class ExportAttendanceReportEvent extends ReportEvent {
  final ReportFilter filter;
  final ExportFormat format;

  const ExportAttendanceReportEvent({
    required this.filter,
    required this.format,
  });

  @override
  List<Object?> get props => [filter, format];
}

class UpdateReportFilter extends ReportEvent {
  final ReportFilter filter;

  const UpdateReportFilter(this.filter);

  @override
  List<Object?> get props => [filter];
}
