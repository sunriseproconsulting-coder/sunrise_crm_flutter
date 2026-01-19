import 'package:equatable/equatable.dart';

import '../../domain/entities/notification.dart';

abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<AppNotification> notifications;
  final int currentPage;
  final bool hasMore;
  final int unreadCount;
  final bool? unreadOnlyFilter;

  const NotificationLoaded({
    required this.notifications,
    this.currentPage = 1,
    this.hasMore = true,
    this.unreadCount = 0,
    this.unreadOnlyFilter,
  });

  @override
  List<Object?> get props => [
        notifications,
        currentPage,
        hasMore,
        unreadCount,
        unreadOnlyFilter,
      ];

  NotificationLoaded copyWith({
    List<AppNotification>? notifications,
    int? currentPage,
    bool? hasMore,
    int? unreadCount,
    bool? unreadOnlyFilter,
  }) {
    return NotificationLoaded(
      notifications: notifications ?? this.notifications,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      unreadCount: unreadCount ?? this.unreadCount,
      unreadOnlyFilter: unreadOnlyFilter ?? this.unreadOnlyFilter,
    );
  }
}

class NotificationLoadingMore extends NotificationState {
  final List<AppNotification> currentNotifications;

  const NotificationLoadingMore({required this.currentNotifications});

  @override
  List<Object?> get props => [currentNotifications];
}

class UnreadCountLoaded extends NotificationState {
  final int count;

  const UnreadCountLoaded({required this.count});

  @override
  List<Object?> get props => [count];
}

class NotificationSettingsLoaded extends NotificationState {
  final NotificationSettings settings;

  const NotificationSettingsLoaded({required this.settings});

  @override
  List<Object?> get props => [settings];
}

class NotificationOperationInProgress extends NotificationState {}

class NotificationOperationSuccess extends NotificationState {
  final String message;

  const NotificationOperationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class NotificationError extends NotificationState {
  final String message;

  const NotificationError({required this.message});

  @override
  List<Object?> get props => [message];
}
