import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';

/// Implementation of DashboardRepository
class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  // Cache for stats
  DashboardStats? _cachedStats;
  DateTime? _lastFetchTime;
  static const _cacheValidDuration = Duration(minutes: 5);

  DashboardRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, DashboardStats>> getStats() async {
    // Return cached data if valid
    if (_cachedStats != null && _lastFetchTime != null) {
      final now = DateTime.now();
      if (now.difference(_lastFetchTime!) < _cacheValidDuration) {
        return Right(_cachedStats!);
      }
    }

    // Fetch fresh data
    return await refreshStats();
  }

  @override
  Future<Either<Failure, DashboardStats>> refreshStats() async {
    if (!await networkInfo.isConnected) {
      // Return cached data if available when offline
      if (_cachedStats != null) {
        return Right(_cachedStats!);
      }
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final stats = await remoteDataSource.getStats();
      _cachedStats = stats;
      _lastFetchTime = DateTime.now();
      return Right(stats);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<RecentActivity>>> getRecentActivities({
    int limit = 20,
    int offset = 0,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final activities = await remoteDataSource.getRecentActivities(
        limit: limit,
        offset: offset,
      );
      return Right(activities);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
