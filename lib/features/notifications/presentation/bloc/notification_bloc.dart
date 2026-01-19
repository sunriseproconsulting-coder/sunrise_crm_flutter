import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/notification_usecases.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final GetNotifications getNotifications;
  final GetUnreadCount getUnreadCount;
  final MarkAsRead markAsRead;
  final MarkAllAsRead markAllAsRead;
  final DeleteNotification deleteNotification;
  final GetNotificationSettings getNotificationSettings;
  final UpdateNotificationSettings updateNotificationSettings;

  bool? _currentUnreadOnlyFilter;
  int _currentPage = 1;
  int _unreadCount = 0;

  NotificationBloc({
    required this.getNotifications,
    required this.getUnreadCount,
    required this.markAsRead,
    required this.markAllAsRead,
    required this.deleteNotification,
    required this.getNotificationSettings,
    required this.updateNotificationSettings,
  }) : super(NotificationInitial()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<LoadMoreNotifications>(_onLoadMoreNotifications);
    on<LoadUnreadCount>(_onLoadUnreadCount);
    on<MarkNotificationAsRead>(_onMarkAsRead);
    on<MarkAllNotificationsAsRead>(_onMarkAllAsRead);
    on<DeleteNotificationEvent>(_onDeleteNotification);
    on<LoadNotificationSettings>(_onLoadSettings);
    on<UpdateNotificationSettingsEvent>(_onUpdateSettings);
    on<RefreshNotifications>(_onRefresh);
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    _currentUnreadOnlyFilter = event.unreadOnly;
    _currentPage = 1;

    final result = await getNotifications(
      page: 1,
      unreadOnly: event.unreadOnly,
    );

    result.fold(
      (failure) => emit(NotificationError(message: failure.message)),
      (notifications) => emit(NotificationLoaded(
        notifications: notifications,
        currentPage: 1,
        hasMore: notifications.length >= 20,
        unreadCount: _unreadCount,
        unreadOnlyFilter: event.unreadOnly,
      )),
    );
  }

  Future<void> _onLoadMoreNotifications(
    LoadMoreNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    final currentState = state;
    if (currentState is! NotificationLoaded || !currentState.hasMore) return;

    emit(NotificationLoadingMore(
        currentNotifications: currentState.notifications));

    final nextPage = currentState.currentPage + 1;
    final result = await getNotifications(
      page: nextPage,
      unreadOnly: _currentUnreadOnlyFilter,
    );

    result.fold(
      (failure) => emit(currentState),
      (newNotifications) {
        if (newNotifications.isEmpty) {
          emit(currentState.copyWith(hasMore: false));
        } else {
          emit(NotificationLoaded(
            notifications: [...currentState.notifications, ...newNotifications],
            currentPage: nextPage,
            hasMore: newNotifications.length >= 20,
            unreadCount: _unreadCount,
            unreadOnlyFilter: _currentUnreadOnlyFilter,
          ));
        }
      },
    );
  }

  Future<void> _onLoadUnreadCount(
    LoadUnreadCount event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await getUnreadCount();

    result.fold(
      (failure) => null, // Silently fail for unread count
      (count) {
        _unreadCount = count;
        emit(UnreadCountLoaded(count: count));
      },
    );
  }

  Future<void> _onMarkAsRead(
    MarkNotificationAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await markAsRead(event.notificationId);

    result.fold(
      (failure) => emit(NotificationError(message: failure.message)),
      (notification) {
        final currentState = state;
        if (currentState is NotificationLoaded) {
          final updatedList = currentState.notifications.map((n) {
            if (n.id == event.notificationId) {
              return notification;
            }
            return n;
          }).toList();

          _unreadCount = (_unreadCount - 1).clamp(0, _unreadCount);

          emit(currentState.copyWith(
            notifications: updatedList,
            unreadCount: _unreadCount,
          ));
        }
      },
    );
  }

  Future<void> _onMarkAllAsRead(
    MarkAllNotificationsAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationOperationInProgress());

    final result = await markAllAsRead();

    result.fold(
      (failure) => emit(NotificationError(message: failure.message)),
      (_) {
        _unreadCount = 0;
        emit(const NotificationOperationSuccess(
            message: 'All notifications marked as read'));
        add(const LoadNotifications());
      },
    );
  }

  Future<void> _onDeleteNotification(
    DeleteNotificationEvent event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await deleteNotification(event.notificationId);

    result.fold(
      (failure) => emit(NotificationError(message: failure.message)),
      (_) {
        final currentState = state;
        if (currentState is NotificationLoaded) {
          final deletedNotification = currentState.notifications
              .firstWhere((n) => n.id == event.notificationId);

          if (!deletedNotification.isRead) {
            _unreadCount = (_unreadCount - 1).clamp(0, _unreadCount);
          }

          final updatedList = currentState.notifications
              .where((n) => n.id != event.notificationId)
              .toList();

          emit(currentState.copyWith(
            notifications: updatedList,
            unreadCount: _unreadCount,
          ));
        }
      },
    );
  }

  Future<void> _onLoadSettings(
    LoadNotificationSettings event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());

    final result = await getNotificationSettings();

    result.fold(
      (failure) => emit(NotificationError(message: failure.message)),
      (settings) => emit(NotificationSettingsLoaded(settings: settings)),
    );
  }

  Future<void> _onUpdateSettings(
    UpdateNotificationSettingsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationOperationInProgress());

    final result = await updateNotificationSettings(event.settings);

    result.fold(
      (failure) => emit(NotificationError(message: failure.message)),
      (settings) {
        emit(const NotificationOperationSuccess(
            message: 'Settings updated successfully'));
        emit(NotificationSettingsLoaded(settings: settings));
      },
    );
  }

  Future<void> _onRefresh(
    RefreshNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    add(LoadNotifications(unreadOnly: _currentUnreadOnlyFilter));
  }
}
