import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_datasource.dart';

/// Implementation of AttendanceRepository
class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  AttendanceRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, Attendance?>> getTodayAttendance() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final attendance = await remoteDataSource.getTodayAttendance();
      return Right(attendance);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Attendance>> checkIn({
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final attendance = await remoteDataSource.checkIn(
        latitude: latitude,
        longitude: longitude,
        address: address,
      );
      return Right(attendance);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Attendance>> checkOut({
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final attendance = await remoteDataSource.checkOut(
        latitude: latitude,
        longitude: longitude,
        address: address,
      );
      return Right(attendance);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Attendance>>> getAttendanceHistory({
    required int month,
    required int year,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final history = await remoteDataSource.getAttendanceHistory(
        month: month,
        year: year,
      );
      return Right(history);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AttendanceSummary>> getAttendanceSummary({
    required int month,
    required int year,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final summary = await remoteDataSource.getAttendanceSummary(
        month: month,
        year: year,
      );
      return Right(summary);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Attendance>>> getTeamAttendance({
    required DateTime date,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final teamAttendance = await remoteDataSource.getTeamAttendance(
        date: date,
      );
      return Right(teamAttendance);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Attendance?>> getAttendanceByDate({
    required int userId,
    required DateTime date,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      // This would typically be a specific API call
      // For now, we'll fetch from history
      final history = await remoteDataSource.getAttendanceHistory(
        month: date.month,
        year: date.year,
      );

      final attendance = history.where((a) =>
          a.userId == userId &&
          a.date.year == date.year &&
          a.date.month == date.month &&
          a.date.day == date.day).firstOrNull;

      return Right(attendance);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Attendance>> markAttendance({
    required int userId,
    required DateTime date,
    required String status,
    String? notes,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final attendance = await remoteDataSource.markAttendance(
        userId: userId,
        date: date,
        status: status,
        notes: notes,
      );
      return Right(attendance);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
