import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/followups/domain/entities/followup.dart';
import 'package:sunrise_crm/features/followups/domain/usecases/followup_usecases.dart';
import 'package:sunrise_crm/features/followups/presentation/bloc/followup_bloc.dart';
import 'package:sunrise_crm/features/followups/presentation/bloc/followup_event.dart';
import 'package:sunrise_crm/features/followups/presentation/bloc/followup_state.dart';

class MockGetFollowups extends Mock implements GetFollowups {}
class MockGetTodayFollowups extends Mock implements GetTodayFollowups {}
class MockGetOverdueFollowups extends Mock implements GetOverdueFollowups {}
class MockGetUpcomingFollowups extends Mock implements GetUpcomingFollowups {}
class MockGetLeadFollowups extends Mock implements GetLeadFollowups {}
class MockGetFollowupCounts extends Mock implements GetFollowupCounts {}
class MockCreateFollowup extends Mock implements CreateFollowup {}
class MockUpdateFollowup extends Mock implements UpdateFollowup {}
class MockCompleteFollowup extends Mock implements CompleteFollowup {}
class MockCancelFollowup extends Mock implements CancelFollowup {}
class MockSnoozeFollowup extends Mock implements SnoozeFollowup {}
class MockDeleteFollowup extends Mock implements DeleteFollowup {}

void main() {
  late FollowupBloc bloc;
  late MockGetFollowups mockGetFollowups;
  late MockGetTodayFollowups mockGetTodayFollowups;
  late MockGetOverdueFollowups mockGetOverdueFollowups;
  late MockGetUpcomingFollowups mockGetUpcomingFollowups;
  late MockGetLeadFollowups mockGetLeadFollowups;
  late MockGetFollowupCounts mockGetFollowupCounts;
  late MockCreateFollowup mockCreateFollowup;
  late MockUpdateFollowup mockUpdateFollowup;
  late MockCompleteFollowup mockCompleteFollowup;
  late MockCancelFollowup mockCancelFollowup;
  late MockSnoozeFollowup mockSnoozeFollowup;
  late MockDeleteFollowup mockDeleteFollowup;

  setUp(() {
    mockGetFollowups = MockGetFollowups();
    mockGetTodayFollowups = MockGetTodayFollowups();
    mockGetOverdueFollowups = MockGetOverdueFollowups();
    mockGetUpcomingFollowups = MockGetUpcomingFollowups();
    mockGetLeadFollowups = MockGetLeadFollowups();
    mockGetFollowupCounts = MockGetFollowupCounts();
    mockCreateFollowup = MockCreateFollowup();
    mockUpdateFollowup = MockUpdateFollowup();
    mockCompleteFollowup = MockCompleteFollowup();
    mockCancelFollowup = MockCancelFollowup();
    mockSnoozeFollowup = MockSnoozeFollowup();
    mockDeleteFollowup = MockDeleteFollowup();

    bloc = FollowupBloc(
      getFollowups: mockGetFollowups,
      getTodayFollowups: mockGetTodayFollowups,
      getOverdueFollowups: mockGetOverdueFollowups,
      getUpcomingFollowups: mockGetUpcomingFollowups,
      getLeadFollowups: mockGetLeadFollowups,
      getFollowupCounts: mockGetFollowupCounts,
      createFollowup: mockCreateFollowup,
      updateFollowup: mockUpdateFollowup,
      completeFollowup: mockCompleteFollowup,
      cancelFollowup: mockCancelFollowup,
      snoozeFollowup: mockSnoozeFollowup,
      deleteFollowup: mockDeleteFollowup,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final tFollowup = Followup(
    id: 1,
    leadId: 1,
    leadName: 'Test Lead',
    leadPhone: '1234567890',
    scheduledAt: DateTime.now().add(const Duration(hours: 2)),
    type: FollowupType.call,
    priority: FollowupPriority.high,
    status: FollowupStatus.pending,
    notes: 'Test notes',
    createdBy: 1,
    createdByName: 'Test User',
    createdAt: DateTime(2024, 1, 1),
  );

  final tFollowupList = [tFollowup];

  final tCounts = {
    'today': 5,
    'overdue': 2,
    'upcoming': 10,
    'total': 17,
  };

  setUpAll(() {
    registerFallbackValue(GetFollowupsParams());
    registerFallbackValue(CreateFollowupParams(
      leadId: 1,
      scheduledAt: DateTime.now(),
      type: FollowupType.call,
      priority: FollowupPriority.medium,
    ));
    registerFallbackValue(UpdateFollowupParams(id: 1));
  });

  test('initial state should be FollowupInitial', () {
    expect(bloc.state, isA<FollowupInitial>());
  });

  group('LoadFollowups', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupLoading, FollowupsLoaded] when followups are fetched',
      build: () {
        when(() => mockGetFollowups(any())).thenAnswer((_) async => Right(tFollowupList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadFollowups()),
      expect: () => [
        isA<FollowupLoading>(),
        isA<FollowupsLoaded>()
            .having((s) => s.followups.length, 'followups length', 1),
      ],
    );

    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupLoading, FollowupError] when fetch fails',
      build: () {
        when(() => mockGetFollowups(any())).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'Server error')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadFollowups()),
      expect: () => [
        isA<FollowupLoading>(),
        isA<FollowupError>().having((s) => s.message, 'message', 'Server error'),
      ],
    );
  });

  group('LoadTodayFollowups', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupLoading, TodayFollowupsLoaded] when today followups are fetched',
      build: () {
        when(() => mockGetTodayFollowups()).thenAnswer((_) async => Right(tFollowupList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTodayFollowups()),
      expect: () => [
        isA<FollowupLoading>(),
        isA<TodayFollowupsLoaded>()
            .having((s) => s.followups.length, 'followups length', 1),
      ],
    );
  });

  group('LoadOverdueFollowups', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupLoading, OverdueFollowupsLoaded] when overdue followups are fetched',
      build: () {
        when(() => mockGetOverdueFollowups()).thenAnswer((_) async => Right(tFollowupList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadOverdueFollowups()),
      expect: () => [
        isA<FollowupLoading>(),
        isA<OverdueFollowupsLoaded>()
            .having((s) => s.followups.length, 'followups length', 1),
      ],
    );
  });

  group('LoadUpcomingFollowups', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupLoading, UpcomingFollowupsLoaded] when upcoming followups are fetched',
      build: () {
        when(() => mockGetUpcomingFollowups()).thenAnswer((_) async => Right(tFollowupList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadUpcomingFollowups()),
      expect: () => [
        isA<FollowupLoading>(),
        isA<UpcomingFollowupsLoaded>()
            .having((s) => s.followups.length, 'followups length', 1),
      ],
    );
  });

  group('LoadLeadFollowups', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupLoading, LeadFollowupsLoaded] when lead followups are fetched',
      build: () {
        when(() => mockGetLeadFollowups(1)).thenAnswer((_) async => Right(tFollowupList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadLeadFollowups(1)),
      expect: () => [
        isA<FollowupLoading>(),
        isA<LeadFollowupsLoaded>()
            .having((s) => s.leadId, 'leadId', 1)
            .having((s) => s.followups.length, 'followups length', 1),
      ],
    );
  });

  group('LoadFollowupCounts', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupCountsLoaded] when counts are fetched',
      build: () {
        when(() => mockGetFollowupCounts()).thenAnswer((_) async => Right(tCounts));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadFollowupCounts()),
      expect: () => [
        isA<FollowupCountsLoaded>()
            .having((s) => s.todayCount, 'todayCount', 5)
            .having((s) => s.overdueCount, 'overdueCount', 2)
            .having((s) => s.upcomingCount, 'upcomingCount', 10),
      ],
    );
  });

  group('CreateFollowupEvent', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupOperationInProgress, FollowupCreated] when followup is created',
      build: () {
        when(() => mockCreateFollowup(any())).thenAnswer((_) async => Right(tFollowup));
        return bloc;
      },
      act: (bloc) => bloc.add(CreateFollowupEvent(
        leadId: 1,
        scheduledAt: DateTime.now().add(const Duration(hours: 2)),
        type: FollowupType.call,
        priority: FollowupPriority.high,
        notes: 'Test notes',
      )),
      expect: () => [
        isA<FollowupOperationInProgress>(),
        isA<FollowupCreated>().having((s) => s.followup.leadName, 'leadName', 'Test Lead'),
      ],
    );

    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupOperationInProgress, FollowupError] when creation fails',
      build: () {
        when(() => mockCreateFollowup(any())).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'Failed to create')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(CreateFollowupEvent(
        leadId: 1,
        scheduledAt: DateTime.now().add(const Duration(hours: 2)),
        type: FollowupType.call,
        priority: FollowupPriority.high,
      )),
      expect: () => [
        isA<FollowupOperationInProgress>(),
        isA<FollowupError>().having((s) => s.message, 'message', 'Failed to create'),
      ],
    );
  });

  group('UpdateFollowupEvent', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupOperationInProgress, FollowupUpdated] when followup is updated',
      build: () {
        when(() => mockUpdateFollowup(any())).thenAnswer((_) async => Right(tFollowup));
        return bloc;
      },
      act: (bloc) => bloc.add(UpdateFollowupEvent(
        id: 1,
        notes: 'Updated notes',
      )),
      expect: () => [
        isA<FollowupOperationInProgress>(),
        isA<FollowupUpdated>(),
      ],
    );
  });

  group('CompleteFollowupEvent', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupOperationInProgress, FollowupCompleted] when followup is completed',
      build: () {
        final completedFollowup = Followup(
          id: 1,
          leadId: 1,
          leadName: 'Test Lead',
          scheduledAt: DateTime.now(),
          type: FollowupType.call,
          priority: FollowupPriority.high,
          status: FollowupStatus.completed,
          completionNotes: 'Completed successfully',
          completedAt: DateTime.now(),
          createdBy: 1,
          createdAt: DateTime(2024, 1, 1),
        );
        when(() => mockCompleteFollowup(id: 1, completionNotes: any(named: 'completionNotes')))
            .thenAnswer((_) async => Right(completedFollowup));
        return bloc;
      },
      act: (bloc) => bloc.add(const CompleteFollowupEvent(
        id: 1,
        completionNotes: 'Completed successfully',
      )),
      expect: () => [
        isA<FollowupOperationInProgress>(),
        isA<FollowupCompleted>().having((s) => s.followup.status, 'status', FollowupStatus.completed),
      ],
    );
  });

  group('CancelFollowupEvent', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupOperationInProgress, FollowupCancelled] when followup is cancelled',
      build: () {
        final cancelledFollowup = Followup(
          id: 1,
          leadId: 1,
          leadName: 'Test Lead',
          scheduledAt: DateTime.now(),
          type: FollowupType.call,
          priority: FollowupPriority.high,
          status: FollowupStatus.cancelled,
          createdBy: 1,
          createdAt: DateTime(2024, 1, 1),
        );
        when(() => mockCancelFollowup(1)).thenAnswer((_) async => Right(cancelledFollowup));
        return bloc;
      },
      act: (bloc) => bloc.add(const CancelFollowupEvent(1)),
      expect: () => [
        isA<FollowupOperationInProgress>(),
        isA<FollowupCancelled>().having((s) => s.followup.status, 'status', FollowupStatus.cancelled),
      ],
    );
  });

  group('SnoozeFollowupEvent', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupOperationInProgress, FollowupSnoozed] when followup is snoozed',
      build: () {
        final snoozedFollowup = Followup(
          id: 1,
          leadId: 1,
          leadName: 'Test Lead',
          scheduledAt: DateTime.now().add(const Duration(days: 1)),
          type: FollowupType.call,
          priority: FollowupPriority.high,
          status: FollowupStatus.snoozed,
          snoozedUntil: DateTime.now().add(const Duration(days: 1)),
          createdBy: 1,
          createdAt: DateTime(2024, 1, 1),
        );
        when(() => mockSnoozeFollowup(id: 1, snoozeUntil: any(named: 'snoozeUntil')))
            .thenAnswer((_) async => Right(snoozedFollowup));
        return bloc;
      },
      act: (bloc) => bloc.add(SnoozeFollowupEvent(
        id: 1,
        snoozeUntil: DateTime.now().add(const Duration(days: 1)),
      )),
      expect: () => [
        isA<FollowupOperationInProgress>(),
        isA<FollowupSnoozed>().having((s) => s.followup.status, 'status', FollowupStatus.snoozed),
      ],
    );
  });

  group('DeleteFollowupEvent', () {
    blocTest<FollowupBloc, FollowupState>(
      'emits [FollowupOperationInProgress, FollowupDeleted] when followup is deleted',
      build: () {
        when(() => mockDeleteFollowup(1)).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteFollowupEvent(1)),
      expect: () => [
        isA<FollowupOperationInProgress>(),
        isA<FollowupDeleted>().having((s) => s.followupId, 'followupId', 1),
      ],
    );
  });

  group('Followup entity', () {
    test('should support value equality', () {
      final now = DateTime.now();
      final followup1 = Followup(
        id: 1,
        leadId: 1,
        leadName: 'Test',
        scheduledAt: now,
        type: FollowupType.call,
        priority: FollowupPriority.high,
        status: FollowupStatus.pending,
        createdBy: 1,
        createdAt: DateTime(2024, 1, 1),
      );

      final followup2 = Followup(
        id: 1,
        leadId: 1,
        leadName: 'Test',
        scheduledAt: now,
        type: FollowupType.call,
        priority: FollowupPriority.high,
        status: FollowupStatus.pending,
        createdBy: 1,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(followup1, followup2);
    });

    test('isOverdue should return true for past scheduled date with pending status', () {
      final followup = Followup(
        id: 1,
        leadId: 1,
        leadName: 'Test',
        scheduledAt: DateTime.now().subtract(const Duration(hours: 2)),
        type: FollowupType.call,
        priority: FollowupPriority.high,
        status: FollowupStatus.pending,
        createdBy: 1,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(followup.isOverdue, true);
    });

    test('isOverdue should return false for future scheduled date', () {
      final followup = Followup(
        id: 1,
        leadId: 1,
        leadName: 'Test',
        scheduledAt: DateTime.now().add(const Duration(hours: 2)),
        type: FollowupType.call,
        priority: FollowupPriority.high,
        status: FollowupStatus.pending,
        createdBy: 1,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(followup.isOverdue, false);
    });

    test('isToday should return true for today scheduled date', () {
      final now = DateTime.now();
      final followup = Followup(
        id: 1,
        leadId: 1,
        leadName: 'Test',
        scheduledAt: DateTime(now.year, now.month, now.day, 14, 0),
        type: FollowupType.call,
        priority: FollowupPriority.high,
        status: FollowupStatus.pending,
        createdBy: 1,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(followup.isToday, true);
    });
  });

  group('FollowupType', () {
    test('should have correct values', () {
      expect(FollowupType.call, 'call');
      expect(FollowupType.meeting, 'meeting');
      expect(FollowupType.siteVisit, 'site_visit');
      expect(FollowupType.email, 'email');
      expect(FollowupType.whatsapp, 'whatsapp');
    });
  });

  group('FollowupPriority', () {
    test('should have correct values', () {
      expect(FollowupPriority.low, 'low');
      expect(FollowupPriority.medium, 'medium');
      expect(FollowupPriority.high, 'high');
    });
  });

  group('FollowupStatus', () {
    test('should have correct values', () {
      expect(FollowupStatus.pending, 'pending');
      expect(FollowupStatus.completed, 'completed');
      expect(FollowupStatus.cancelled, 'cancelled');
      expect(FollowupStatus.snoozed, 'snoozed');
    });
  });
}
