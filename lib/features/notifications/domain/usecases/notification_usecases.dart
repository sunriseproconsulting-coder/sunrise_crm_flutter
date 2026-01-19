import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/notification.dart';
import '../repositories/notification_repository.dart';

/// Get notifications use case
class GetNotifications {
  final NotificationRepository repository;

  GetNotifications(this.repository);

  Future<Either<Failure, List<AppNotification>>> call({
    int page = 1,
    int limit = 20,
    bool? unreadOnly,
  }) {
    return repository.getNotifications(
      page: page,
      limit: limit,
      unreadOnly: unreadOnly,
    );
  }
}

/// Get unread count use case
class GetUnreadCount {
  final NotificationRepository repository;

  GetUnreadCount(this.repository);

  Future<Either<Failure, int>> call() {
    return repository.getUnreadCount();
  }
}

/// Mark notification as read use case
class MarkAsRead {
  final NotificationRepository repository;

  MarkAsRead(this.repository);

  Future<Either<Failure, AppNotification>> call(int notificationId) {
    return repository.markAsRead(notificationId);
  }
}

/// Mark all notifications as read use case
class MarkAllAsRead {
  final NotificationRepository repository;

  MarkAllAsRead(this.repository);

  Future<Either<Failure, void>> call() {
    return repository.markAllAsRead();
  }
}

/// Delete notification use case
class DeleteNotification {
  final NotificationRepository repository;

  DeleteNotification(this.repository);

  Future<Either<Failure, void>> call(int notificationId) {
    return repository.deleteNotification(notificationId);
  }
}

/// Get notification settings use case
class GetNotificationSettings {
  final NotificationRepository repository;

  GetNotificationSettings(this.repository);

  Future<Either<Failure, NotificationSettings>> call() {
    return repository.getSettings();
  }
}

/// Update notification settings use case
class UpdateNotificationSettings {
  final NotificationRepository repository;

  UpdateNotificationSettings(this.repository);

  Future<Either<Failure, NotificationSettings>> call(
      NotificationSettings settings) {
    return repository.updateSettings(settings);
  }
}

/// Register push token use case
class RegisterPushToken {
  final NotificationRepository repository;

  RegisterPushToken(this.repository);

  Future<Either<Failure, void>> call(String token) {
    return repository.registerPushToken(token);
  }
}
