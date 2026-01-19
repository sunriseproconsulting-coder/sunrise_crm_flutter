import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/attendance/domain/entities/attendance.dart';
import 'package:sunrise_crm/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:sunrise_crm/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:sunrise_crm/features/attendance/presentation/bloc/attendance_event.dart';
import 'package:sunrise_crm/features/attendance/presentation/bloc/attendance_state.dart';

class MockGetTodayAttendance extends Mock implements GetTodayAttendance {}
class MockCheckIn extends Mock implements CheckIn {}
class MockCheckOut extends Mock implements CheckOut {}
class MockGetAttendanceHistory extends Mock implements GetAttendanceHistory {}
class MockGetAttendanceSummary extends Mock implements GetAttendanceSummary {}
class MockGetTeamAttendance extends Mock implements GetTeamAttendance {}
class MockMarkAttendance extends Mock implements MarkAttendance {}

void main() {
  late AttendanceBloc bloc;
  late MockGetTodayAttendance mockGetTodayAttendance;
  late MockCheckIn mockCheckIn;
  late MockCheckOut mockCheckOut;
  late MockGetAttendanceHistory mockGetAttendanceHistory;
  late MockGetAttendanceSummary mockGetAttendanceSummary;
  late MockGetTeamAttendance mockGetTeamAttendance;
  late MockMarkAttendance mockMarkAttendance;

  setUp(() {
    mockGetTodayAttendance = MockGetTodayAttendance();
    mockCheckIn = MockCheckIn();
    mockCheckOut = MockCheckOut();
    mockGetAttendanceHistory = MockGetAttendanceHistory();
    mockGetAttendanceSummary = MockGetAttendanceSummary();
    mockGetTeamAttendance = MockGetTeamAttendance();
    mockMarkAttendance = MockMarkAttendance();

    bloc = AttendanceBloc(
      getTodayAttendance: mockGetTodayAttendance,
      checkIn: mockCheckIn,
      checkOut: mockCheckOut,
      getAttendanceHistory: mockGetAttendanceHistory,
      getAttendanceSummary: mockGetAttendanceSummary,
      getTeamAttendance: mockGetTeamAttendance,
      markAttendance: mockMarkAttendance,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final tAttendance = Attendance(
    id: 1,
    userId: 1,
    userName: 'Test User',
    date: DateTime(2024, 1, 1),
    checkIn: DateTime(2024, 1, 1, 9, 0),
    checkInLatitude: 19.076,
    checkInLongitude: 72.877,
    checkInAddress: 'Test Address',
    status: AttendanceStatus.present,
    createdAt: DateTime(2024, 1, 1),
  );

  final tAttendanceSummary = AttendanceSummary(
    userId: 1,
    month: 1,
    year: 2024,
    presentDays: 18,
    absentDays: 1,
    halfDays: 0,
    leaveDays: 0,
    lateDays: 1,
    totalWorkingDays: 20,
    totalWorkingMinutes: 9600,
  );

  final tAttendanceList = [tAttendance];

  setUpAll(() {
    registerFallbackValue(CheckInParams(latitude: 0, longitude: 0, address: ''));
    registerFallbackValue(CheckOutParams(latitude: 0, longitude: 0, address: ''));
    registerFallbackValue(AttendanceHistoryParams(month: 1, year: 2024));
    registerFallbackValue(AttendanceSummaryParams(month: 1, year: 2024));
    registerFallbackValue(DateTime(2024, 1, 1));
    registerFallbackValue(MarkAttendanceParams(userId: 1, date: DateTime(2024, 1, 1), status: AttendanceStatus.present));
  });

  test('initial state should be AttendanceInitial', () {
    expect(bloc.state, isA<AttendanceInitial>());
  });

  group('LoadTodayAttendance', () {
    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceLoading, TodayAttendanceLoaded] when attendance exists',
      build: () {
        when(() => mockGetTodayAttendance()).thenAnswer((_) async => Right(tAttendance));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTodayAttendance()),
      expect: () => [
        isA<AttendanceLoading>(),
        isA<TodayAttendanceLoaded>()
            .having((s) => s.attendance?.status, 'status', AttendanceStatus.present),
      ],
    );

    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceLoading, TodayAttendanceLoaded] with null when no attendance',
      build: () {
        when(() => mockGetTodayAttendance()).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTodayAttendance()),
      expect: () => [
        isA<AttendanceLoading>(),
        isA<TodayAttendanceLoaded>().having((s) => s.attendance, 'attendance', null),
      ],
    );

    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceLoading, AttendanceError] when network failure',
      build: () {
        when(() => mockGetTodayAttendance()).thenAnswer(
          (_) async => const Left(NetworkFailure(message: 'No internet')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTodayAttendance()),
      expect: () => [
        isA<AttendanceLoading>(),
        isA<AttendanceError>().having((s) => s.message, 'message', 'No internet'),
      ],
    );
  });

  group('CheckInEvent', () {
    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceOperationInProgress, AttendanceOperationSuccess] when check-in is successful',
      build: () {
        when(() => mockCheckIn(any())).thenAnswer((_) async => Right(tAttendance));
        return bloc;
      },
      act: (bloc) => bloc.add(const CheckInEvent(
        latitude: 19.076,
        longitude: 72.877,
        address: 'Test Address',
      )),
      expect: () => [
        isA<AttendanceOperationInProgress>(),
        isA<AttendanceOperationSuccess>()
            .having((s) => s.attendance.checkInAddress, 'address', 'Test Address'),
      ],
      verify: (_) {
        verify(() => mockCheckIn(any())).called(1);
      },
    );

    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceOperationInProgress, AttendanceError] when check-in fails',
      build: () {
        when(() => mockCheckIn(any())).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'Already checked in')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(const CheckInEvent(
        latitude: 19.076,
        longitude: 72.877,
        address: 'Test Address',
      )),
      expect: () => [
        isA<AttendanceOperationInProgress>(),
        isA<AttendanceError>().having((s) => s.message, 'message', 'Already checked in'),
      ],
    );
  });

  group('CheckOutEvent', () {
    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceOperationInProgress, AttendanceOperationSuccess] when check-out is successful',
      build: () {
        final checkedOutAttendance = Attendance(
          id: 1,
          userId: 1,
          userName: 'Test User',
          date: DateTime(2024, 1, 1),
          checkIn: DateTime(2024, 1, 1, 9, 0),
          checkOut: DateTime(2024, 1, 1, 18, 0),
          checkInLatitude: 19.076,
          checkInLongitude: 72.877,
          checkOutLatitude: 19.077,
          checkOutLongitude: 72.878,
          checkInAddress: 'Check-in Address',
          checkOutAddress: 'Check-out Address',
          status: AttendanceStatus.present,
          createdAt: DateTime(2024, 1, 1),
        );
        when(() => mockCheckOut(any())).thenAnswer((_) async => Right(checkedOutAttendance));
        return bloc;
      },
      act: (bloc) => bloc.add(const CheckOutEvent(
        latitude: 19.077,
        longitude: 72.878,
        address: 'Check-out Address',
      )),
      expect: () => [
        isA<AttendanceOperationInProgress>(),
        isA<AttendanceOperationSuccess>()
            .having((s) => s.attendance.checkOutAddress, 'address', 'Check-out Address'),
      ],
    );

    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceOperationInProgress, AttendanceError] when check-out fails',
      build: () {
        when(() => mockCheckOut(any())).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'Not checked in')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(const CheckOutEvent(
        latitude: 19.077,
        longitude: 72.878,
        address: 'Check-out Address',
      )),
      expect: () => [
        isA<AttendanceOperationInProgress>(),
        isA<AttendanceError>().having((s) => s.message, 'message', 'Not checked in'),
      ],
    );
  });

  group('LoadAttendanceHistory', () {
    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceLoading, AttendanceHistoryLoaded] when history is fetched',
      build: () {
        when(() => mockGetAttendanceHistory(any()))
            .thenAnswer((_) async => Right(tAttendanceList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadAttendanceHistory(month: 1, year: 2024)),
      expect: () => [
        isA<AttendanceLoading>(),
        isA<AttendanceHistoryLoaded>()
            .having((s) => s.history.length, 'history length', 1),
      ],
    );
  });

  group('LoadAttendanceSummary', () {
    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceLoading, AttendanceSummaryLoaded] when summary is fetched',
      build: () {
        when(() => mockGetAttendanceSummary(any()))
            .thenAnswer((_) async => Right(tAttendanceSummary));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadAttendanceSummary(month: 1, year: 2024)),
      expect: () => [
        isA<AttendanceLoading>(),
        isA<AttendanceSummaryLoaded>()
            .having((s) => s.summary.presentDays, 'presentDays', 18)
            .having((s) => s.summary.absentDays, 'absentDays', 1),
      ],
    );
  });

  group('LoadTeamAttendance', () {
    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceLoading, TeamAttendanceLoaded] when team attendance is fetched',
      build: () {
        when(() => mockGetTeamAttendance(any()))
            .thenAnswer((_) async => Right(tAttendanceList));
        return bloc;
      },
      act: (bloc) => bloc.add(LoadTeamAttendance(DateTime(2024, 1, 1))),
      expect: () => [
        isA<AttendanceLoading>(),
        isA<TeamAttendanceLoaded>()
            .having((s) => s.teamAttendance.length, 'teamAttendance length', 1),
      ],
    );
  });

  group('MarkAttendanceEvent', () {
    blocTest<AttendanceBloc, AttendanceState>(
      'emits [AttendanceOperationInProgress, AttendanceOperationSuccess] when attendance is marked',
      build: () {
        when(() => mockMarkAttendance(any())).thenAnswer((_) async => Right(tAttendance));
        return bloc;
      },
      act: (bloc) => bloc.add(MarkAttendanceEvent(
        userId: 1,
        date: DateTime(2024, 1, 1),
        status: AttendanceStatus.present,
      )),
      expect: () => [
        isA<AttendanceOperationInProgress>(),
        isA<AttendanceOperationSuccess>(),
      ],
    );
  });

  group('Attendance entity', () {
    test('should support value equality', () {
      final attendance1 = Attendance(
        id: 1,
        userId: 1,
        userName: 'User',
        date: DateTime(2024, 1, 1),
        status: AttendanceStatus.present,
        createdAt: DateTime(2024, 1, 1),
      );

      final attendance2 = Attendance(
        id: 1,
        userId: 1,
        userName: 'User',
        date: DateTime(2024, 1, 1),
        status: AttendanceStatus.present,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(attendance1, attendance2);
    });

    test('hasCheckedIn should return true when checkIn is set', () {
      final attendance = Attendance(
        id: 1,
        userId: 1,
        userName: 'User',
        date: DateTime(2024, 1, 1),
        checkIn: DateTime(2024, 1, 1, 9, 0),
        status: AttendanceStatus.present,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(attendance.hasCheckedIn, true);
    });

    test('hasCheckedIn should return false when checkIn is null', () {
      final attendance = Attendance(
        id: 1,
        userId: 1,
        userName: 'User',
        date: DateTime(2024, 1, 1),
        status: AttendanceStatus.absent,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(attendance.hasCheckedIn, false);
    });

    test('hasCheckedOut should return true when both checkIn and checkOut are set', () {
      final attendance = Attendance(
        id: 1,
        userId: 1,
        userName: 'User',
        date: DateTime(2024, 1, 1),
        checkIn: DateTime(2024, 1, 1, 9, 0),
        checkOut: DateTime(2024, 1, 1, 18, 0),
        status: AttendanceStatus.present,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(attendance.hasCheckedOut, true);
    });
  });

  group('AttendanceStatus', () {
    test('should have correct values', () {
      expect(AttendanceStatus.present, 'present');
      expect(AttendanceStatus.absent, 'absent');
      expect(AttendanceStatus.late, 'late');
      expect(AttendanceStatus.halfDay, 'half_day');
      expect(AttendanceStatus.onLeave, 'on_leave');
      expect(AttendanceStatus.holiday, 'holiday');
      expect(AttendanceStatus.weekOff, 'week_off');
    });
  });

  group('AttendanceSummary', () {
    test('should support value equality', () {
      final summary1 = AttendanceSummary(
        userId: 1,
        month: 1,
        year: 2024,
        presentDays: 18,
        absentDays: 1,
        halfDays: 0,
        leaveDays: 0,
        lateDays: 1,
        totalWorkingDays: 20,
        totalWorkingMinutes: 9600,
      );

      final summary2 = AttendanceSummary(
        userId: 1,
        month: 1,
        year: 2024,
        presentDays: 18,
        absentDays: 1,
        halfDays: 0,
        leaveDays: 0,
        lateDays: 1,
        totalWorkingDays: 20,
        totalWorkingMinutes: 9600,
      );

      expect(summary1, summary2);
    });

    test('attendancePercentage should calculate correctly', () {
      final summary = AttendanceSummary(
        userId: 1,
        month: 1,
        year: 2024,
        presentDays: 18,
        absentDays: 2,
        halfDays: 0,
        leaveDays: 0,
        lateDays: 0,
        totalWorkingDays: 20,
        totalWorkingMinutes: 8640,
      );

      expect(summary.attendancePercentage, 90.0);
    });
  });
}
