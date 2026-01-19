import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/notifications/domain/entities/notification.dart';
import 'package:sunrise_crm/features/notifications/domain/usecases/notification_usecases.dart';
import 'package:sunrise_crm/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:sunrise_crm/features/notifications/presentation/bloc/notification_event.dart';
import 'package:sunrise_crm/features/notifications/presentation/bloc/notification_state.dart';

class MockGetNotifications extends Mock implements GetNotifications {}

class MockGetUnreadCount extends Mock implements GetUnreadCount {}

class MockMarkAsRead extends Mock implements MarkAsRead {}

class MockMarkAllAsRead extends Mock implements MarkAllAsRead {}

class MockDeleteNotification extends Mock implements DeleteNotification {}

class MockGetNotificationSettings extends Mock
    implements GetNotificationSettings {}

class MockUpdateNotificationSettings extends Mock
    implements UpdateNotificationSettings {}

void main() {
  late NotificationBloc bloc;
  late MockGetNotifications mockGetNotifications;
  late MockGetUnreadCount mockGetUnreadCount;
  late MockMarkAsRead mockMarkAsRead;
  late MockMarkAllAsRead mockMarkAllAsRead;
  late MockDeleteNotification mockDeleteNotification;
  late MockGetNotificationSettings mockGetSettings;
  late MockUpdateNotificationSettings mockUpdateSettings;

  setUp(() {
    mockGetNotifications = MockGetNotifications();
    mockGetUnreadCount = MockGetUnreadCount();
    mockMarkAsRead = MockMarkAsRead();
    mockMarkAllAsRead = MockMarkAllAsRead();
    mockDeleteNotification = MockDeleteNotification();
    mockGetSettings = MockGetNotificationSettings();
    mockUpdateSettings = MockUpdateNotificationSettings();

    bloc = NotificationBloc(
      getNotifications: mockGetNotifications,
      getUnreadCount: mockGetUnreadCount,
      markAsRead: mockMarkAsRead,
      markAllAsRead: mockMarkAllAsRead,
      deleteNotification: mockDeleteNotification,
      getNotificationSettings: mockGetSettings,
      updateNotificationSettings: mockUpdateSettings,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final tNotification = AppNotification(
    id: 1,
    userId: 1,
    type: 'lead',
    title: 'New Lead Assigned',
    message: 'You have a new lead: John Doe',
    isRead: false,
    createdAt: DateTime(2024, 1, 1),
  );

  final tNotificationList = [tNotification];

  const tSettings = NotificationSettings(
    pushEnabled: true,
    emailEnabled: true,
    leadNotifications: true,
    followupNotifications: true,
    activityNotifications: true,
    leaveNotifications: true,
    attendanceNotifications: true,
    systemNotifications: true,
    soundEnabled: true,
    vibrationEnabled: true,
  );

  test('initial state should be NotificationInitial', () {
    expect(bloc.state, isA<NotificationInitial>());
  });

  group('LoadNotifications', () {
    blocTest<NotificationBloc, NotificationState>(
      'emits [NotificationLoading, NotificationLoaded] when notifications are fetched successfully',
      build: () {
        when(() => mockGetNotifications(
              page: any(named: 'page'),
              limit: any(named: 'limit'),
              unreadOnly: any(named: 'unreadOnly'),
            )).thenAnswer((_) async => Right(tNotificationList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadNotifications()),
      expect: () => [
        isA<NotificationLoading>(),
        isA<NotificationLoaded>()
            .having((s) => s.notifications.length, 'notifications length', 1)
            .having((s) => s.notifications[0].title, 'title', 'New Lead Assigned'),
      ],
    );

    blocTest<NotificationBloc, NotificationState>(
      'emits [NotificationLoading, NotificationError] when fetch fails',
      build: () {
        when(() => mockGetNotifications(
              page: any(named: 'page'),
              limit: any(named: 'limit'),
              unreadOnly: any(named: 'unreadOnly'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Server error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadNotifications()),
      expect: () => [
        isA<NotificationLoading>(),
        isA<NotificationError>().having((s) => s.message, 'message', 'Server error'),
      ],
    );

    blocTest<NotificationBloc, NotificationState>(
      'loads unread only when filter is set',
      build: () {
        when(() => mockGetNotifications(
              page: any(named: 'page'),
              limit: any(named: 'limit'),
              unreadOnly: true,
            )).thenAnswer((_) async => Right(tNotificationList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadNotifications(unreadOnly: true)),
      expect: () => [
        isA<NotificationLoading>(),
        isA<NotificationLoaded>()
            .having((s) => s.unreadOnlyFilter, 'unreadOnlyFilter', true),
      ],
    );
  });

  group('LoadUnreadCount', () {
    blocTest<NotificationBloc, NotificationState>(
      'emits UnreadCountLoaded when count is fetched',
      build: () {
        when(() => mockGetUnreadCount()).thenAnswer((_) async => const Right(5));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadUnreadCount()),
      expect: () => [
        isA<UnreadCountLoaded>().having((s) => s.count, 'count', 5),
      ],
    );

    blocTest<NotificationBloc, NotificationState>(
      'does not emit error when fetch fails (silent failure)',
      build: () {
        when(() => mockGetUnreadCount())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Failed')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadUnreadCount()),
      expect: () => [],
    );
  });

  group('MarkNotificationAsRead', () {
    blocTest<NotificationBloc, NotificationState>(
      'updates notification in list when marked as read',
      seed: () => NotificationLoaded(
        notifications: tNotificationList,
        unreadCount: 1,
      ),
      build: () {
        when(() => mockMarkAsRead(1)).thenAnswer(
          (_) async => Right(tNotification.copyWith(isRead: true)),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(const MarkNotificationAsRead(1)),
      expect: () => [
        isA<NotificationLoaded>()
            .having((s) => s.notifications[0].isRead, 'isRead', true)
            .having((s) => s.unreadCount, 'unreadCount', 0),
      ],
    );
  });

  group('MarkAllNotificationsAsRead', () {
    blocTest<NotificationBloc, NotificationState>(
      'emits [NotificationOperationInProgress, NotificationOperationSuccess] when successful',
      build: () {
        when(() => mockMarkAllAsRead()).thenAnswer((_) async => const Right(null));
        when(() => mockGetNotifications(
              page: any(named: 'page'),
              limit: any(named: 'limit'),
              unreadOnly: any(named: 'unreadOnly'),
            )).thenAnswer((_) async => Right([tNotification.copyWith(isRead: true)]));
        return bloc;
      },
      act: (bloc) => bloc.add(const MarkAllNotificationsAsRead()),
      expect: () => [
        isA<NotificationOperationInProgress>(),
        isA<NotificationOperationSuccess>()
            .having((s) => s.message, 'message', 'All notifications marked as read'),
        isA<NotificationLoading>(),
        isA<NotificationLoaded>(),
      ],
    );

    blocTest<NotificationBloc, NotificationState>(
      'emits error when mark all fails',
      build: () {
        when(() => mockMarkAllAsRead())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Failed')));
        return bloc;
      },
      act: (bloc) => bloc.add(const MarkAllNotificationsAsRead()),
      expect: () => [
        isA<NotificationOperationInProgress>(),
        isA<NotificationError>().having((s) => s.message, 'message', 'Failed'),
      ],
    );
  });

  group('DeleteNotificationEvent', () {
    blocTest<NotificationBloc, NotificationState>(
      'removes notification from list when deleted',
      seed: () => NotificationLoaded(
        notifications: tNotificationList,
        unreadCount: 1,
      ),
      build: () {
        when(() => mockDeleteNotification(1)).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteNotificationEvent(1)),
      expect: () => [
        isA<NotificationLoaded>()
            .having((s) => s.notifications.length, 'notifications length', 0)
            .having((s) => s.unreadCount, 'unreadCount', 0),
      ],
    );
  });

  group('LoadNotificationSettings', () {
    blocTest<NotificationBloc, NotificationState>(
      'emits [NotificationLoading, NotificationSettingsLoaded] when settings are fetched',
      build: () {
        when(() => mockGetSettings()).thenAnswer((_) async => const Right(tSettings));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadNotificationSettings()),
      expect: () => [
        isA<NotificationLoading>(),
        isA<NotificationSettingsLoaded>()
            .having((s) => s.settings.pushEnabled, 'pushEnabled', true),
      ],
    );

    blocTest<NotificationBloc, NotificationState>(
      'emits error when settings fetch fails',
      build: () {
        when(() => mockGetSettings())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Failed')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadNotificationSettings()),
      expect: () => [
        isA<NotificationLoading>(),
        isA<NotificationError>().having((s) => s.message, 'message', 'Failed'),
      ],
    );
  });

  group('UpdateNotificationSettingsEvent', () {
    blocTest<NotificationBloc, NotificationState>(
      'emits [NotificationOperationInProgress, NotificationOperationSuccess, NotificationSettingsLoaded] when settings are updated',
      build: () {
        final updatedSettings = tSettings.copyWith(pushEnabled: false);
        when(() => mockUpdateSettings(updatedSettings))
            .thenAnswer((_) async => Right(updatedSettings));
        return bloc;
      },
      act: (bloc) => bloc.add(
        UpdateNotificationSettingsEvent(tSettings.copyWith(pushEnabled: false)),
      ),
      expect: () => [
        isA<NotificationOperationInProgress>(),
        isA<NotificationOperationSuccess>()
            .having((s) => s.message, 'message', 'Settings updated successfully'),
        isA<NotificationSettingsLoaded>()
            .having((s) => s.settings.pushEnabled, 'pushEnabled', false),
      ],
    );
  });

  group('LoadMoreNotifications', () {
    blocTest<NotificationBloc, NotificationState>(
      'loads more notifications and appends to existing list',
      seed: () => NotificationLoaded(
        notifications: tNotificationList,
        currentPage: 1,
        hasMore: true,
      ),
      build: () {
        when(() => mockGetNotifications(
              page: 2,
              limit: any(named: 'limit'),
              unreadOnly: any(named: 'unreadOnly'),
            )).thenAnswer((_) async => Right([
              tNotification.copyWith(id: 2, title: 'Another notification'),
            ]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadMoreNotifications()),
      expect: () => [
        isA<NotificationLoadingMore>()
            .having((s) => s.currentNotifications.length, 'currentNotifications length', 1),
        isA<NotificationLoaded>()
            .having((s) => s.notifications.length, 'notifications length', 2)
            .having((s) => s.currentPage, 'currentPage', 2),
      ],
    );

    blocTest<NotificationBloc, NotificationState>(
      'does not load more when hasMore is false',
      seed: () => NotificationLoaded(
        notifications: tNotificationList,
        currentPage: 1,
        hasMore: false,
      ),
      build: () => bloc,
      act: (bloc) => bloc.add(const LoadMoreNotifications()),
      expect: () => [],
    );
  });

  group('AppNotification entity', () {
    test('should support value equality', () {
      final notification1 = AppNotification(
        id: 1,
        userId: 1,
        type: 'lead',
        title: 'Test',
        message: 'Test message',
        isRead: false,
        createdAt: DateTime(2024, 1, 1),
      );

      final notification2 = AppNotification(
        id: 1,
        userId: 1,
        type: 'lead',
        title: 'Test',
        message: 'Test message',
        isRead: false,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(notification1, notification2);
    });

    test('copyWith should create new instance with updated values', () {
      final updated = tNotification.copyWith(isRead: true);

      expect(updated.isRead, true);
      expect(updated.id, 1);
      expect(updated.title, 'New Lead Assigned');
    });
  });

  group('NotificationSettings entity', () {
    test('should support value equality', () {
      const settings1 = NotificationSettings(
        pushEnabled: true,
        emailEnabled: true,
      );

      const settings2 = NotificationSettings(
        pushEnabled: true,
        emailEnabled: true,
      );

      expect(settings1, settings2);
    });

    test('copyWith should create new instance with updated values', () {
      final updated = tSettings.copyWith(pushEnabled: false);

      expect(updated.pushEnabled, false);
      expect(updated.emailEnabled, true);
    });

    test('toJson should return correct map', () {
      final json = tSettings.toJson();

      expect(json['push_enabled'], true);
      expect(json['email_enabled'], true);
      expect(json['lead_notifications'], true);
    });

    test('fromJson should create correct instance', () {
      final json = {
        'push_enabled': false,
        'email_enabled': true,
        'lead_notifications': true,
      };

      final settings = NotificationSettings.fromJson(json);

      expect(settings.pushEnabled, false);
      expect(settings.emailEnabled, true);
      expect(settings.leadNotifications, true);
    });
  });
}
