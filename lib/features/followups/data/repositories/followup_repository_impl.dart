import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/followup.dart';
import '../../domain/repositories/followup_repository.dart';
import '../datasources/followup_remote_datasource.dart';
import '../models/followup_model.dart';

/// Implementation of FollowupRepository
class FollowupRepositoryImpl implements FollowupRepository {
  final FollowupRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  FollowupRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Followup>>> getFollowups({
    required int page,
    int limit = 20,
    FollowupFilter? filter,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final followups = await remoteDataSource.getFollowups(
        page: page,
        limit: limit,
        filter: filter,
      );
      return Right(followups);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Followup>> getFollowupById(int id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final followup = await remoteDataSource.getFollowupById(id);
      return Right(followup);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Followup>>> getTodayFollowups() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final followups = await remoteDataSource.getTodayFollowups();
      return Right(followups);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Followup>>> getOverdueFollowups() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final followups = await remoteDataSource.getOverdueFollowups();
      return Right(followups);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Followup>>> getUpcomingFollowups() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final followups = await remoteDataSource.getUpcomingFollowups();
      return Right(followups);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Followup>>> getLeadFollowups(int leadId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final followups = await remoteDataSource.getLeadFollowups(leadId);
      return Right(followups);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Followup>> createFollowup({
    required int leadId,
    required DateTime scheduledAt,
    required String type,
    required String priority,
    String? notes,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final data = FollowupModel.createRequestBody(
        leadId: leadId,
        scheduledAt: scheduledAt,
        type: type,
        priority: priority,
        notes: notes,
      );
      final followup = await remoteDataSource.createFollowup(data);
      return Right(followup);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Followup>> updateFollowup({
    required int id,
    DateTime? scheduledAt,
    String? type,
    String? priority,
    String? notes,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final data = FollowupModel.updateRequestBody(
        scheduledAt: scheduledAt,
        type: type,
        priority: priority,
        notes: notes,
      );
      final followup = await remoteDataSource.updateFollowup(id, data);
      return Right(followup);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Followup>> completeFollowup({
    required int id,
    String? completionNotes,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final followup = await remoteDataSource.completeFollowup(id, completionNotes);
      return Right(followup);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Followup>> cancelFollowup(int id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final followup = await remoteDataSource.cancelFollowup(id);
      return Right(followup);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Followup>> snoozeFollowup({
    required int id,
    required DateTime snoozeUntil,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final followup = await remoteDataSource.snoozeFollowup(id, snoozeUntil);
      return Right(followup);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteFollowup(int id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.deleteFollowup(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getFollowupCounts() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final counts = await remoteDataSource.getFollowupCounts();
      return Right(counts);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
