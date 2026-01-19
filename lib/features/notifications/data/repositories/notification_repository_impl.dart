import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  NotificationRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications({
    int page = 1,
    int limit = 20,
    bool? unreadOnly,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final notifications = await remoteDataSource.getNotifications(
          page: page,
          limit: limit,
          unreadOnly: unreadOnly,
        );
        return Right(notifications);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadCount() async {
    if (await networkInfo.isConnected) {
      try {
        final count = await remoteDataSource.getUnreadCount();
        return Right(count);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, AppNotification>> markAsRead(
      int notificationId) async {
    if (await networkInfo.isConnected) {
      try {
        final notification = await remoteDataSource.markAsRead(notificationId);
        return Right(notification);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> markAllAsRead() async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.markAllAsRead();
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNotification(int notificationId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteNotification(notificationId);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, NotificationSettings>> getSettings() async {
    // Notification settings are client-side preferences
    // Return defaults if API doesn't support it
    try {
      if (await networkInfo.isConnected) {
        final settings = await remoteDataSource.getSettings();
        return Right(settings);
      }
    } catch (e) {
      // API doesn't support notification settings, use defaults
    }
    // Return default settings
    return const Right(NotificationSettings());
  }

  @override
  Future<Either<Failure, NotificationSettings>> updateSettings(
      NotificationSettings settings) async {
    // Notification settings are client-side preferences
    // Just return the settings as-is (should be saved locally)
    try {
      if (await networkInfo.isConnected) {
        final updated = await remoteDataSource.updateSettings(settings);
        return Right(updated);
      }
    } catch (e) {
      // API doesn't support notification settings
    }
    // Return the settings as successful (local-only)
    return Right(settings);
  }

  @override
  Future<Either<Failure, void>> registerPushToken(String token) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.registerPushToken(token);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
