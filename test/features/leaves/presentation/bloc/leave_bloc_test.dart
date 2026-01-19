import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/leaves/domain/entities/leave.dart';
import 'package:sunrise_crm/features/leaves/domain/usecases/leave_usecases.dart';
import 'package:sunrise_crm/features/leaves/presentation/bloc/leave_bloc.dart';
import 'package:sunrise_crm/features/leaves/presentation/bloc/leave_event.dart';
import 'package:sunrise_crm/features/leaves/presentation/bloc/leave_state.dart';

class MockGetLeaves extends Mock implements GetLeaves {}

class MockGetTeamLeaves extends Mock implements GetTeamLeaves {}

class MockGetLeaveById extends Mock implements GetLeaveById {}

class MockApplyLeave extends Mock implements ApplyLeave {}

class MockApproveLeave extends Mock implements ApproveLeave {}

class MockRejectLeave extends Mock implements RejectLeave {}

class MockCancelLeave extends Mock implements CancelLeave {}

class MockGetLeaveBalance extends Mock implements GetLeaveBalance {}

class MockGetLeaveTypes extends Mock implements GetLeaveTypes {}

void main() {
  late LeaveBloc bloc;
  late MockGetLeaves mockGetLeaves;
  late MockGetTeamLeaves mockGetTeamLeaves;
  late MockGetLeaveById mockGetLeaveById;
  late MockApplyLeave mockApplyLeave;
  late MockApproveLeave mockApproveLeave;
  late MockRejectLeave mockRejectLeave;
  late MockCancelLeave mockCancelLeave;
  late MockGetLeaveBalance mockGetLeaveBalance;
  late MockGetLeaveTypes mockGetLeaveTypes;

  setUp(() {
    mockGetLeaves = MockGetLeaves();
    mockGetTeamLeaves = MockGetTeamLeaves();
    mockGetLeaveById = MockGetLeaveById();
    mockApplyLeave = MockApplyLeave();
    mockApproveLeave = MockApproveLeave();
    mockRejectLeave = MockRejectLeave();
    mockCancelLeave = MockCancelLeave();
    mockGetLeaveBalance = MockGetLeaveBalance();
    mockGetLeaveTypes = MockGetLeaveTypes();

    bloc = LeaveBloc(
      getLeaves: mockGetLeaves,
      getTeamLeaves: mockGetTeamLeaves,
      getLeaveById: mockGetLeaveById,
      applyLeave: mockApplyLeave,
      approveLeave: mockApproveLeave,
      rejectLeave: mockRejectLeave,
      cancelLeave: mockCancelLeave,
      getLeaveBalance: mockGetLeaveBalance,
      getLeaveTypes: mockGetLeaveTypes,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final tLeave = Leave(
    id: 1,
    userId: 1,
    userName: 'Test User',
    leaveType: 'casual',
    startDate: DateTime(2024, 1, 15),
    endDate: DateTime(2024, 1, 17),
    totalDays: 3,
    reason: 'Personal work',
    status: 'pending',
    createdAt: DateTime(2024, 1, 1),
  );

  final tLeaveList = [tLeave];

  final tBalance = const LeaveBalance(
    userId: 1,
    leaveType: 'casual',
    totalAllowed: 12,
    used: 3,
    pending: 2,
    available: 7,
  );

  final tBalanceList = [tBalance];

  setUpAll(() {
    registerFallbackValue(const LeaveFilter());
  });

  test('initial state should be LeaveInitial', () {
    expect(bloc.state, isA<LeaveInitial>());
  });

  group('LoadLeaves', () {
    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveLoading, LeaveLoaded] when leaves are fetched successfully',
      build: () {
        when(() => mockGetLeaves(
              filter: any(named: 'filter'),
              page: any(named: 'page'),
              limit: any(named: 'limit'),
            )).thenAnswer((_) async => Right(tLeaveList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadLeaves()),
      expect: () => [
        isA<LeaveLoading>(),
        isA<LeaveLoaded>()
            .having((s) => s.leaves.length, 'leaves length', 1)
            .having((s) => s.isTeamView, 'isTeamView', false),
      ],
    );

    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveLoading, LeaveError] when fetch fails',
      build: () {
        when(() => mockGetLeaves(
              filter: any(named: 'filter'),
              page: any(named: 'page'),
              limit: any(named: 'limit'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Server error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadLeaves()),
      expect: () => [
        isA<LeaveLoading>(),
        isA<LeaveError>().having((s) => s.message, 'message', 'Server error'),
      ],
    );

    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveLoading, LeaveLoaded] with filter',
      build: () {
        when(() => mockGetLeaves(
              filter: any(named: 'filter'),
              page: any(named: 'page'),
              limit: any(named: 'limit'),
            )).thenAnswer((_) async => Right(tLeaveList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadLeaves(filter: LeaveFilter(status: 'pending'))),
      expect: () => [
        isA<LeaveLoading>(),
        isA<LeaveLoaded>()
            .having((s) => s.currentFilter?.status, 'filter status', 'pending'),
      ],
    );
  });

  group('LoadTeamLeaves', () {
    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveLoading, LeaveLoaded] with isTeamView true',
      build: () {
        when(() => mockGetTeamLeaves(
              filter: any(named: 'filter'),
              page: any(named: 'page'),
              limit: any(named: 'limit'),
            )).thenAnswer((_) async => Right(tLeaveList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTeamLeaves()),
      expect: () => [
        isA<LeaveLoading>(),
        isA<LeaveLoaded>()
            .having((s) => s.isTeamView, 'isTeamView', true),
      ],
    );
  });

  group('GetLeaveDetail', () {
    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveDetailLoading, LeaveDetailLoaded] when leave is fetched',
      build: () {
        when(() => mockGetLeaveById(1)).thenAnswer((_) async => Right(tLeave));
        return bloc;
      },
      act: (bloc) => bloc.add(const GetLeaveDetail(1)),
      expect: () => [
        isA<LeaveDetailLoading>(),
        isA<LeaveDetailLoaded>().having((s) => s.leave.id, 'leave id', 1),
      ],
    );

    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveDetailLoading, LeaveError] when fetch fails',
      build: () {
        when(() => mockGetLeaveById(1))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Leave not found')));
        return bloc;
      },
      act: (bloc) => bloc.add(const GetLeaveDetail(1)),
      expect: () => [
        isA<LeaveDetailLoading>(),
        isA<LeaveError>().having((s) => s.message, 'message', 'Leave not found'),
      ],
    );
  });

  group('ApplyLeaveEvent', () {
    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveOperationInProgress, LeaveOperationSuccess] when leave is applied',
      build: () {
        when(() => mockApplyLeave(
              leaveType: any(named: 'leaveType'),
              startDate: any(named: 'startDate'),
              endDate: any(named: 'endDate'),
              reason: any(named: 'reason'),
            )).thenAnswer((_) async => Right(tLeave));
        when(() => mockGetLeaves(
              filter: any(named: 'filter'),
              page: any(named: 'page'),
              limit: any(named: 'limit'),
            )).thenAnswer((_) async => Right(tLeaveList));
        return bloc;
      },
      act: (bloc) => bloc.add(ApplyLeaveEvent(
        leaveType: 'casual',
        startDate: DateTime(2024, 1, 15),
        endDate: DateTime(2024, 1, 17),
        reason: 'Personal work',
      )),
      expect: () => [
        isA<LeaveOperationInProgress>(),
        isA<LeaveOperationSuccess>()
            .having((s) => s.message, 'message', 'Leave application submitted successfully'),
        isA<LeaveLoading>(),
        isA<LeaveLoaded>(),
      ],
    );

    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveOperationInProgress, LeaveError] when apply fails',
      build: () {
        when(() => mockApplyLeave(
              leaveType: any(named: 'leaveType'),
              startDate: any(named: 'startDate'),
              endDate: any(named: 'endDate'),
              reason: any(named: 'reason'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Insufficient balance')));
        return bloc;
      },
      act: (bloc) => bloc.add(ApplyLeaveEvent(
        leaveType: 'casual',
        startDate: DateTime(2024, 1, 15),
        endDate: DateTime(2024, 1, 17),
        reason: 'Personal work',
      )),
      expect: () => [
        isA<LeaveOperationInProgress>(),
        isA<LeaveError>().having((s) => s.message, 'message', 'Insufficient balance'),
      ],
    );
  });

  group('ApproveLeaveEvent', () {
    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveOperationInProgress, LeaveOperationSuccess] when leave is approved',
      build: () {
        final approvedLeave = tLeave.copyWith(status: 'approved');
        when(() => mockApproveLeave(1)).thenAnswer((_) async => Right(approvedLeave));
        when(() => mockGetLeaves(
              filter: any(named: 'filter'),
              page: any(named: 'page'),
              limit: any(named: 'limit'),
            )).thenAnswer((_) async => Right([approvedLeave]));
        return bloc;
      },
      act: (bloc) => bloc.add(const ApproveLeaveEvent(1)),
      expect: () => [
        isA<LeaveOperationInProgress>(),
        isA<LeaveOperationSuccess>()
            .having((s) => s.message, 'message', 'Leave approved successfully'),
        isA<LeaveLoading>(),
        isA<LeaveLoaded>(),
      ],
    );
  });

  group('RejectLeaveEvent', () {
    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveOperationInProgress, LeaveOperationSuccess] when leave is rejected',
      build: () {
        final rejectedLeave = tLeave.copyWith(status: 'rejected', rejectionReason: 'Busy period');
        when(() => mockRejectLeave(leaveId: 1, reason: 'Busy period'))
            .thenAnswer((_) async => Right(rejectedLeave));
        when(() => mockGetLeaves(
              filter: any(named: 'filter'),
              page: any(named: 'page'),
              limit: any(named: 'limit'),
            )).thenAnswer((_) async => Right([rejectedLeave]));
        return bloc;
      },
      act: (bloc) => bloc.add(const RejectLeaveEvent(leaveId: 1, reason: 'Busy period')),
      expect: () => [
        isA<LeaveOperationInProgress>(),
        isA<LeaveOperationSuccess>()
            .having((s) => s.message, 'message', 'Leave rejected'),
        isA<LeaveLoading>(),
        isA<LeaveLoaded>(),
      ],
    );
  });

  group('CancelLeaveEvent', () {
    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveOperationInProgress, LeaveOperationSuccess] when leave is cancelled',
      build: () {
        final cancelledLeave = tLeave.copyWith(status: 'cancelled');
        when(() => mockCancelLeave(1)).thenAnswer((_) async => Right(cancelledLeave));
        when(() => mockGetLeaves(
              filter: any(named: 'filter'),
              page: any(named: 'page'),
              limit: any(named: 'limit'),
            )).thenAnswer((_) async => Right([cancelledLeave]));
        return bloc;
      },
      act: (bloc) => bloc.add(const CancelLeaveEvent(1)),
      expect: () => [
        isA<LeaveOperationInProgress>(),
        isA<LeaveOperationSuccess>()
            .having((s) => s.message, 'message', 'Leave cancelled successfully'),
        isA<LeaveLoading>(),
        isA<LeaveLoaded>(),
      ],
    );
  });

  group('LoadLeaveBalance', () {
    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveLoading, LeaveBalanceLoaded] when balance is fetched',
      build: () {
        when(() => mockGetLeaveBalance()).thenAnswer((_) async => Right(tBalanceList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadLeaveBalance()),
      expect: () => [
        isA<LeaveLoading>(),
        isA<LeaveBalanceLoaded>()
            .having((s) => s.balances.length, 'balances length', 1)
            .having((s) => s.balances[0].available, 'available', 7),
      ],
    );

    blocTest<LeaveBloc, LeaveState>(
      'emits [LeaveLoading, LeaveError] when fetch fails',
      build: () {
        when(() => mockGetLeaveBalance())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Failed to load')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadLeaveBalance()),
      expect: () => [
        isA<LeaveLoading>(),
        isA<LeaveError>().having((s) => s.message, 'message', 'Failed to load'),
      ],
    );
  });

  group('LoadMoreLeaves', () {
    blocTest<LeaveBloc, LeaveState>(
      'loads more leaves and appends to existing list',
      seed: () => LeaveLoaded(
        leaves: tLeaveList,
        currentPage: 1,
        hasMore: true,
      ),
      build: () {
        when(() => mockGetLeaves(
              filter: any(named: 'filter'),
              page: 2,
              limit: any(named: 'limit'),
            )).thenAnswer((_) async => Right([
              tLeave.copyWith(id: 2),
            ]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadMoreLeaves()),
      expect: () => [
        isA<LeaveLoadingMore>()
            .having((s) => s.currentLeaves.length, 'currentLeaves length', 1),
        isA<LeaveLoaded>()
            .having((s) => s.leaves.length, 'leaves length', 2)
            .having((s) => s.currentPage, 'currentPage', 2),
      ],
    );

    blocTest<LeaveBloc, LeaveState>(
      'does not load more when hasMore is false',
      seed: () => LeaveLoaded(
        leaves: tLeaveList,
        currentPage: 1,
        hasMore: false,
      ),
      build: () => bloc,
      act: (bloc) => bloc.add(const LoadMoreLeaves()),
      expect: () => [],
    );
  });

  group('Leave entity', () {
    test('should support value equality', () {
      final leave1 = Leave(
        id: 1,
        userId: 1,
        leaveType: 'casual',
        startDate: DateTime(2024, 1, 15),
        endDate: DateTime(2024, 1, 17),
        totalDays: 3,
        reason: 'Test',
        status: 'pending',
        createdAt: DateTime(2024, 1, 1),
      );

      final leave2 = Leave(
        id: 1,
        userId: 1,
        leaveType: 'casual',
        startDate: DateTime(2024, 1, 15),
        endDate: DateTime(2024, 1, 17),
        totalDays: 3,
        reason: 'Test',
        status: 'pending',
        createdAt: DateTime(2024, 1, 1),
      );

      expect(leave1, leave2);
    });

    test('copyWith should create new instance with updated values', () {
      final updated = tLeave.copyWith(status: 'approved');

      expect(updated.status, 'approved');
      expect(updated.id, 1);
      expect(updated.leaveType, 'casual');
    });

    test('isPending should return true for pending status', () {
      expect(tLeave.isPending, true);
      expect(tLeave.isApproved, false);
      expect(tLeave.isRejected, false);
    });

    test('isApproved should return true for approved status', () {
      final approvedLeave = tLeave.copyWith(status: 'approved');
      expect(approvedLeave.isApproved, true);
      expect(approvedLeave.isPending, false);
    });
  });

  group('LeaveBalance entity', () {
    test('should support value equality', () {
      const balance1 = LeaveBalance(
        userId: 1,
        leaveType: 'casual',
        totalAllowed: 12,
        used: 3,
        pending: 2,
        available: 7,
      );

      const balance2 = LeaveBalance(
        userId: 1,
        leaveType: 'casual',
        totalAllowed: 12,
        used: 3,
        pending: 2,
        available: 7,
      );

      expect(balance1, balance2);
    });
  });

  group('LeaveFilter', () {
    test('toQueryParams should return correct map', () {
      final filter = LeaveFilter(
        status: 'pending',
        leaveType: 'casual',
        userId: 1,
        fromDate: DateTime(2024, 1, 1),
        toDate: DateTime(2024, 1, 31),
      );

      final params = filter.toQueryParams();

      expect(params['status'], 'pending');
      expect(params['leave_type'], 'casual');
      expect(params['user_id'], 1);
      expect(params['from_date'], '2024-01-01');
      expect(params['to_date'], '2024-01-31');
    });

    test('toQueryParams should exclude null values', () {
      const filter = LeaveFilter(status: 'pending');

      final params = filter.toQueryParams();

      expect(params.containsKey('status'), true);
      expect(params.containsKey('leave_type'), false);
      expect(params.containsKey('user_id'), false);
    });
  });
}
