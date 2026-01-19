import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/leave.dart';
import '../../domain/repositories/leave_repository.dart';
import '../datasources/leave_remote_datasource.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  final LeaveRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  LeaveRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Leave>>> getLeaves({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final leaves = await remoteDataSource.getLeaves(
          filter: filter,
          page: page,
          limit: limit,
        );
        return Right(leaves);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<Leave>>> getTeamLeaves({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final leaves = await remoteDataSource.getTeamLeaves(
          filter: filter,
          page: page,
          limit: limit,
        );
        return Right(leaves);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Leave>> getLeaveById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final leave = await remoteDataSource.getLeaveById(id);
        return Right(leave);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Leave>> applyLeave({
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final leave = await remoteDataSource.applyLeave(
          leaveType: leaveType,
          startDate: startDate,
          endDate: endDate,
          reason: reason,
        );
        return Right(leave);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Leave>> approveLeave(int leaveId) async {
    if (await networkInfo.isConnected) {
      try {
        final leave = await remoteDataSource.approveLeave(leaveId);
        return Right(leave);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Leave>> rejectLeave({
    required int leaveId,
    required String reason,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final leave = await remoteDataSource.rejectLeave(
          leaveId: leaveId,
          reason: reason,
        );
        return Right(leave);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Leave>> cancelLeave(int leaveId) async {
    if (await networkInfo.isConnected) {
      try {
        final leave = await remoteDataSource.cancelLeave(leaveId);
        return Right(leave);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<LeaveBalance>>> getLeaveBalance() async {
    if (await networkInfo.isConnected) {
      try {
        final balance = await remoteDataSource.getLeaveBalance();
        return Right(balance);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<LeaveType>>> getLeaveTypes() async {
    if (await networkInfo.isConnected) {
      try {
        final types = await remoteDataSource.getLeaveTypes();
        return Right(types);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
