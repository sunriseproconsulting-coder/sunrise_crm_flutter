import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/activities/domain/entities/activity.dart';
import 'package:sunrise_crm/features/activities/domain/usecases/activity_usecases.dart';
import 'package:sunrise_crm/features/activities/presentation/bloc/activity_bloc.dart';
import 'package:sunrise_crm/features/activities/presentation/bloc/activity_event.dart';
import 'package:sunrise_crm/features/activities/presentation/bloc/activity_state.dart';

class MockGetActivities extends Mock implements GetActivities {}
class MockGetLeadActivities extends Mock implements GetLeadActivities {}
class MockGetTodayActivities extends Mock implements GetTodayActivities {}
class MockLogCall extends Mock implements LogCall {}
class MockLogWhatsApp extends Mock implements LogWhatsApp {}
class MockLogSms extends Mock implements LogSms {}
class MockLogEmail extends Mock implements LogEmail {}
class MockLogSiteVisit extends Mock implements LogSiteVisit {}
class MockLogMeeting extends Mock implements LogMeeting {}
class MockLogNote extends Mock implements LogNote {}
class MockDeleteActivity extends Mock implements DeleteActivity {}

void main() {
  late ActivityBloc bloc;
  late MockGetActivities mockGetActivities;
  late MockGetLeadActivities mockGetLeadActivities;
  late MockGetTodayActivities mockGetTodayActivities;
  late MockLogCall mockLogCall;
  late MockLogWhatsApp mockLogWhatsApp;
  late MockLogSms mockLogSms;
  late MockLogEmail mockLogEmail;
  late MockLogSiteVisit mockLogSiteVisit;
  late MockLogMeeting mockLogMeeting;
  late MockLogNote mockLogNote;
  late MockDeleteActivity mockDeleteActivity;

  setUp(() {
    mockGetActivities = MockGetActivities();
    mockGetLeadActivities = MockGetLeadActivities();
    mockGetTodayActivities = MockGetTodayActivities();
    mockLogCall = MockLogCall();
    mockLogWhatsApp = MockLogWhatsApp();
    mockLogSms = MockLogSms();
    mockLogEmail = MockLogEmail();
    mockLogSiteVisit = MockLogSiteVisit();
    mockLogMeeting = MockLogMeeting();
    mockLogNote = MockLogNote();
    mockDeleteActivity = MockDeleteActivity();

    bloc = ActivityBloc(
      getActivities: mockGetActivities,
      getLeadActivities: mockGetLeadActivities,
      getTodayActivities: mockGetTodayActivities,
      logCall: mockLogCall,
      logWhatsApp: mockLogWhatsApp,
      logSms: mockLogSms,
      logEmail: mockLogEmail,
      logSiteVisit: mockLogSiteVisit,
      logMeeting: mockLogMeeting,
      logNote: mockLogNote,
      deleteActivity: mockDeleteActivity,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final tActivity = Activity(
    id: 1,
    leadId: 1,
    leadName: 'Test Lead',
    type: ActivityType.call,
    notes: 'Test notes',
    outcome: CallOutcome.connected,
    duration: 120,
    createdBy: 1,
    createdByName: 'Test User',
    createdAt: DateTime(2024, 1, 1),
  );

  final tActivityList = [tActivity];

  setUpAll(() {
    registerFallbackValue(GetActivitiesParams());
    registerFallbackValue(LogCallParams(leadId: 1, duration: 0, outcome: CallOutcome.connected));
    registerFallbackValue(LogSiteVisitParams(leadId: 1));
  });

  test('initial state should be ActivityInitial', () {
    expect(bloc.state, isA<ActivityInitial>());
  });

  group('LoadActivities', () {
    blocTest<ActivityBloc, ActivityState>(
      'emits [ActivityLoading, ActivityLoaded] when activities are fetched',
      build: () {
        when(() => mockGetActivities(any())).thenAnswer((_) async => Right(tActivityList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadActivities()),
      expect: () => [
        isA<ActivityLoading>(),
        isA<ActivityLoaded>()
            .having((s) => s.activities.length, 'activities length', 1),
      ],
    );

    blocTest<ActivityBloc, ActivityState>(
      'emits [ActivityLoading, ActivityError] when fetch fails',
      build: () {
        when(() => mockGetActivities(any())).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'Server error')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadActivities()),
      expect: () => [
        isA<ActivityLoading>(),
        isA<ActivityError>().having((s) => s.message, 'message', 'Server error'),
      ],
    );
  });

  group('LoadLeadActivities', () {
    blocTest<ActivityBloc, ActivityState>(
      'emits [ActivityLoading, LeadActivityLoaded] when lead activities are fetched',
      build: () {
        when(() => mockGetLeadActivities(1)).thenAnswer((_) async => Right(tActivityList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadLeadActivities(1)),
      expect: () => [
        isA<ActivityLoading>(),
        isA<LeadActivityLoaded>()
            .having((s) => s.leadId, 'leadId', 1)
            .having((s) => s.activities.length, 'activities length', 1),
      ],
    );
  });

  group('LoadTodayActivities', () {
    blocTest<ActivityBloc, ActivityState>(
      'emits [ActivityLoading, TodayActivityLoaded] when today activities are fetched',
      build: () {
        when(() => mockGetTodayActivities()).thenAnswer((_) async => Right(tActivityList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTodayActivities()),
      expect: () => [
        isA<ActivityLoading>(),
        isA<TodayActivityLoaded>()
            .having((s) => s.activities.length, 'activities length', 1),
      ],
    );
  });

  group('LogCallActivity', () {
    blocTest<ActivityBloc, ActivityState>(
      'emits [ActivityOperationInProgress, ActivityOperationSuccess] when call is logged',
      build: () {
        when(() => mockLogCall(any())).thenAnswer((_) async => Right(tActivity));
        return bloc;
      },
      act: (bloc) => bloc.add(LogCallActivity(
        leadId: 1,
        duration: 120,
        outcome: CallOutcome.connected,
        notes: 'Test notes',
      )),
      expect: () => [
        isA<ActivityOperationInProgress>(),
        isA<ActivityOperationSuccess>(),
      ],
    );
  });

  group('DeleteActivityEvent', () {
    blocTest<ActivityBloc, ActivityState>(
      'emits [ActivityOperationInProgress, ActivityOperationSuccess] when activity is deleted',
      build: () {
        when(() => mockDeleteActivity(1)).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteActivityEvent(1)),
      expect: () => [
        isA<ActivityOperationInProgress>(),
        isA<ActivityOperationSuccess>(),
      ],
    );

    blocTest<ActivityBloc, ActivityState>(
      'emits [ActivityOperationInProgress, ActivityError] when delete fails',
      build: () {
        when(() => mockDeleteActivity(1)).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'Failed to delete')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteActivityEvent(1)),
      expect: () => [
        isA<ActivityOperationInProgress>(),
        isA<ActivityError>().having((s) => s.message, 'message', 'Failed to delete'),
      ],
    );
  });

  group('Activity entity', () {
    test('should support value equality', () {
      final activity1 = Activity(
        id: 1,
        leadId: 1,
        leadName: 'Test',
        type: ActivityType.call,
        createdBy: 1,
        createdAt: DateTime(2024, 1, 1),
      );

      final activity2 = Activity(
        id: 1,
        leadId: 1,
        leadName: 'Test',
        type: ActivityType.call,
        createdBy: 1,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(activity1, activity2);
    });
  });

  group('ActivityType', () {
    test('should have correct values', () {
      expect(ActivityType.call, 'call');
      expect(ActivityType.whatsapp, 'whatsapp');
      expect(ActivityType.sms, 'sms');
      expect(ActivityType.email, 'email');
      expect(ActivityType.siteVisit, 'site_visit');
      expect(ActivityType.meeting, 'meeting');
      expect(ActivityType.note, 'note');
    });
  });

  group('CallOutcome', () {
    test('should have correct values', () {
      expect(CallOutcome.connected, 'connected');
      expect(CallOutcome.noAnswer, 'no_answer');
      expect(CallOutcome.busy, 'busy');
      expect(CallOutcome.wrongNumber, 'wrong_number');
    });
  });
}
