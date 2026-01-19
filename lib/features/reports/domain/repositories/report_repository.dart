import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/report.dart';

abstract class ReportRepository {
  Future<Either<Failure, LeadReport>> getLeadReport(ReportFilter filter);

  Future<Either<Failure, PerformanceReport>> getPerformanceReport(
    ReportFilter filter,
  );

  Future<Either<Failure, List<TeamPerformance>>> getTeamPerformance(
    ReportFilter filter,
  );

  Future<Either<Failure, AttendanceReport>> getAttendanceReport(
    ReportFilter filter,
  );

  Future<Either<Failure, List<AttendanceReport>>> getTeamAttendanceReport(
    ReportFilter filter,
  );

  Future<Either<Failure, ExportResult>> exportLeadReport(
    ReportFilter filter,
    ExportFormat format,
  );

  Future<Either<Failure, ExportResult>> exportPerformanceReport(
    ReportFilter filter,
    ExportFormat format,
  );

  Future<Either<Failure, ExportResult>> exportAttendanceReport(
    ReportFilter filter,
    ExportFormat format,
  );
}
