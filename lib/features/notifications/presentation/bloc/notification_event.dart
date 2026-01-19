import 'package:equatable/equatable.dart';

import '../../domain/entities/notification.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotifications extends NotificationEvent {
  final bool? unreadOnly;

  const LoadNotifications({this.unreadOnly});

  @override
  List<Object?> get props => [unreadOnly];
}

class LoadMoreNotifications extends NotificationEvent {
  const LoadMoreNotifications();
}

class LoadUnreadCount extends NotificationEvent {
  const LoadUnreadCount();
}

class MarkNotificationAsRead extends NotificationEvent {
  final int notificationId;

  const MarkNotificationAsRead(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}

class MarkAllNotificationsAsRead extends NotificationEvent {
  const MarkAllNotificationsAsRead();
}

class DeleteNotificationEvent extends NotificationEvent {
  final int notificationId;

  const DeleteNotificationEvent(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}

class LoadNotificationSettings extends NotificationEvent {
  const LoadNotificationSettings();
}

class UpdateNotificationSettingsEvent extends NotificationEvent {
  final NotificationSettings settings;

  const UpdateNotificationSettingsEvent(this.settings);

  @override
  List<Object?> get props => [settings];
}

class RefreshNotifications extends NotificationEvent {
  const RefreshNotifications();
}
