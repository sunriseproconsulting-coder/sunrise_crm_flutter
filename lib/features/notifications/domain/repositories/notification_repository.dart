import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/notification.dart';

abstract class NotificationRepository {
  /// Get all notifications
  Future<Either<Failure, List<AppNotification>>> getNotifications({
    int page = 1,
    int limit = 20,
    bool? unreadOnly,
  });

  /// Get unread count
  Future<Either<Failure, int>> getUnreadCount();

  /// Mark notification as read
  Future<Either<Failure, AppNotification>> markAsRead(int notificationId);

  /// Mark all notifications as read
  Future<Either<Failure, void>> markAllAsRead();

  /// Delete notification
  Future<Either<Failure, void>> deleteNotification(int notificationId);

  /// Get notification settings
  Future<Either<Failure, NotificationSettings>> getSettings();

  /// Update notification settings
  Future<Either<Failure, NotificationSettings>> updateSettings(
      NotificationSettings settings);

  /// Register FCM/Push token
  Future<Either<Failure, void>> registerPushToken(String token);
}
