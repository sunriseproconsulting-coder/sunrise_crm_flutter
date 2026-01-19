import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/report.dart';
import '../repositories/report_repository.dart';

class GetLeadReport {
  final ReportRepository repository;

  GetLeadReport(this.repository);

  Future<Either<Failure, LeadReport>> call(ReportFilter filter) {
    return repository.getLeadReport(filter);
  }
}

class GetPerformanceReport {
  final ReportRepository repository;

  GetPerformanceReport(this.repository);

  Future<Either<Failure, PerformanceReport>> call(ReportFilter filter) {
    return repository.getPerformanceReport(filter);
  }
}

class GetTeamPerformance {
  final ReportRepository repository;

  GetTeamPerformance(this.repository);

  Future<Either<Failure, List<TeamPerformance>>> call(ReportFilter filter) {
    return repository.getTeamPerformance(filter);
  }
}

class GetAttendanceReport {
  final ReportRepository repository;

  GetAttendanceReport(this.repository);

  Future<Either<Failure, AttendanceReport>> call(ReportFilter filter) {
    return repository.getAttendanceReport(filter);
  }
}

class GetTeamAttendanceReport {
  final ReportRepository repository;

  GetTeamAttendanceReport(this.repository);

  Future<Either<Failure, List<AttendanceReport>>> call(ReportFilter filter) {
    return repository.getTeamAttendanceReport(filter);
  }
}

class ExportLeadReport {
  final ReportRepository repository;

  ExportLeadReport(this.repository);

  Future<Either<Failure, ExportResult>> call(
    ReportFilter filter,
    ExportFormat format,
  ) {
    return repository.exportLeadReport(filter, format);
  }
}

class ExportPerformanceReport {
  final ReportRepository repository;

  ExportPerformanceReport(this.repository);

  Future<Either<Failure, ExportResult>> call(
    ReportFilter filter,
    ExportFormat format,
  ) {
    return repository.exportPerformanceReport(filter, format);
  }
}

class ExportAttendanceReport {
  final ReportRepository repository;

  ExportAttendanceReport(this.repository);

  Future<Either<Failure, ExportResult>> call(
    ReportFilter filter,
    ExportFormat format,
  ) {
    return repository.exportAttendanceReport(filter, format);
  }
}
