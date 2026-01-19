import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_remote_datasource.dart';

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ReportRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, LeadReport>> getLeadReport(ReportFilter filter) async {
    if (await networkInfo.isConnected) {
      try {
        final report = await remoteDataSource.getLeadReport(filter);
        return Right(report);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, PerformanceReport>> getPerformanceReport(
    ReportFilter filter,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final report = await remoteDataSource.getPerformanceReport(filter);
        return Right(report);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<TeamPerformance>>> getTeamPerformance(
    ReportFilter filter,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final performance = await remoteDataSource.getTeamPerformance(filter);
        return Right(performance);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, AttendanceReport>> getAttendanceReport(
    ReportFilter filter,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final report = await remoteDataSource.getAttendanceReport(filter);
        return Right(report);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<AttendanceReport>>> getTeamAttendanceReport(
    ReportFilter filter,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final reports = await remoteDataSource.getTeamAttendanceReport(filter);
        return Right(reports);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ExportResult>> exportLeadReport(
    ReportFilter filter,
    ExportFormat format,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.exportLeadReport(filter, format);
        return Right(result);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ExportResult>> exportPerformanceReport(
    ReportFilter filter,
    ExportFormat format,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.exportPerformanceReport(filter, format);
        return Right(result);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ExportResult>> exportAttendanceReport(
    ReportFilter filter,
    ExportFormat format,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.exportAttendanceReport(filter, format);
        return Right(result);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
