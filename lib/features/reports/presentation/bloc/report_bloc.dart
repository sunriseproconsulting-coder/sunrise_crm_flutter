import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/report_usecases.dart';
import 'report_event.dart';
import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final GetLeadReport getLeadReport;
  final GetPerformanceReport getPerformanceReport;
  final GetTeamPerformance getTeamPerformance;
  final GetAttendanceReport getAttendanceReport;
  final GetTeamAttendanceReport getTeamAttendanceReport;
  final ExportLeadReport exportLeadReport;
  final ExportPerformanceReport exportPerformanceReport;
  final ExportAttendanceReport exportAttendanceReport;

  ReportBloc({
    required this.getLeadReport,
    required this.getPerformanceReport,
    required this.getTeamPerformance,
    required this.getAttendanceReport,
    required this.getTeamAttendanceReport,
    required this.exportLeadReport,
    required this.exportPerformanceReport,
    required this.exportAttendanceReport,
  }) : super(const ReportInitial()) {
    on<LoadLeadReport>(_onLoadLeadReport);
    on<LoadPerformanceReport>(_onLoadPerformanceReport);
    on<LoadTeamPerformance>(_onLoadTeamPerformance);
    on<LoadAttendanceReport>(_onLoadAttendanceReport);
    on<LoadTeamAttendanceReport>(_onLoadTeamAttendanceReport);
    on<ExportLeadReportEvent>(_onExportLeadReport);
    on<ExportPerformanceReportEvent>(_onExportPerformanceReport);
    on<ExportAttendanceReportEvent>(_onExportAttendanceReport);
  }

  Future<void> _onLoadLeadReport(
    LoadLeadReport event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ReportLoading());

    final result = await getLeadReport(event.filter);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (report) => emit(LeadReportLoaded(report: report, filter: event.filter)),
    );
  }

  Future<void> _onLoadPerformanceReport(
    LoadPerformanceReport event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ReportLoading());

    final result = await getPerformanceReport(event.filter);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (report) => emit(PerformanceReportLoaded(report: report, filter: event.filter)),
    );
  }

  Future<void> _onLoadTeamPerformance(
    LoadTeamPerformance event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ReportLoading());

    final result = await getTeamPerformance(event.filter);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (performances) =>
          emit(TeamPerformanceLoaded(performances: performances, filter: event.filter)),
    );
  }

  Future<void> _onLoadAttendanceReport(
    LoadAttendanceReport event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ReportLoading());

    final result = await getAttendanceReport(event.filter);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (report) => emit(AttendanceReportLoaded(report: report, filter: event.filter)),
    );
  }

  Future<void> _onLoadTeamAttendanceReport(
    LoadTeamAttendanceReport event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ReportLoading());

    final result = await getTeamAttendanceReport(event.filter);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (reports) =>
          emit(TeamAttendanceReportLoaded(reports: reports, filter: event.filter)),
    );
  }

  Future<void> _onExportLeadReport(
    ExportLeadReportEvent event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ReportExporting());

    final result = await exportLeadReport(event.filter, event.format);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (exportResult) => emit(ReportExported(exportResult)),
    );
  }

  Future<void> _onExportPerformanceReport(
    ExportPerformanceReportEvent event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ReportExporting());

    final result = await exportPerformanceReport(event.filter, event.format);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (exportResult) => emit(ReportExported(exportResult)),
    );
  }

  Future<void> _onExportAttendanceReport(
    ExportAttendanceReportEvent event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ReportExporting());

    final result = await exportAttendanceReport(event.filter, event.format);

    result.fold(
      (failure) => emit(ReportError(failure.message)),
      (exportResult) => emit(ReportExported(exportResult)),
    );
  }
}
