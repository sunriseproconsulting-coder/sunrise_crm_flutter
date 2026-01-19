import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/attendance_usecases.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final GetTodayAttendance getTodayAttendance;
  final CheckIn checkIn;
  final CheckOut checkOut;
  final GetAttendanceHistory getAttendanceHistory;
  final GetAttendanceSummary getAttendanceSummary;
  final GetTeamAttendance getTeamAttendance;
  final MarkAttendance markAttendance;

  AttendanceBloc({
    required this.getTodayAttendance,
    required this.checkIn,
    required this.checkOut,
    required this.getAttendanceHistory,
    required this.getAttendanceSummary,
    required this.getTeamAttendance,
    required this.markAttendance,
  }) : super(const AttendanceInitial()) {
    on<LoadTodayAttendance>(_onLoadTodayAttendance);
    on<CheckInEvent>(_onCheckIn);
    on<CheckOutEvent>(_onCheckOut);
    on<LoadAttendanceHistory>(_onLoadAttendanceHistory);
    on<LoadAttendanceSummary>(_onLoadAttendanceSummary);
    on<LoadTeamAttendance>(_onLoadTeamAttendance);
    on<MarkAttendanceEvent>(_onMarkAttendance);
  }

  Future<void> _onLoadTodayAttendance(
    LoadTodayAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceLoading());

    final result = await getTodayAttendance();

    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (attendance) => emit(TodayAttendanceLoaded(attendance)),
    );
  }

  Future<void> _onCheckIn(
    CheckInEvent event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceOperationInProgress('Checking in...'));

    final result = await checkIn(CheckInParams(
      latitude: event.latitude,
      longitude: event.longitude,
      address: event.address,
    ));

    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (attendance) => emit(AttendanceOperationSuccess(
        message: 'Checked in successfully',
        attendance: attendance,
      )),
    );
  }

  Future<void> _onCheckOut(
    CheckOutEvent event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceOperationInProgress('Checking out...'));

    final result = await checkOut(CheckOutParams(
      latitude: event.latitude,
      longitude: event.longitude,
      address: event.address,
    ));

    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (attendance) => emit(AttendanceOperationSuccess(
        message: 'Checked out successfully',
        attendance: attendance,
      )),
    );
  }

  Future<void> _onLoadAttendanceHistory(
    LoadAttendanceHistory event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceLoading());

    final result = await getAttendanceHistory(AttendanceHistoryParams(
      month: event.month,
      year: event.year,
    ));

    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (history) => emit(AttendanceHistoryLoaded(
        history: history,
        month: event.month,
        year: event.year,
      )),
    );
  }

  Future<void> _onLoadAttendanceSummary(
    LoadAttendanceSummary event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceLoading());

    final result = await getAttendanceSummary(AttendanceSummaryParams(
      month: event.month,
      year: event.year,
    ));

    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (summary) => emit(AttendanceSummaryLoaded(summary)),
    );
  }

  Future<void> _onLoadTeamAttendance(
    LoadTeamAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceLoading());

    final result = await getTeamAttendance(event.date);

    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (teamAttendance) => emit(TeamAttendanceLoaded(
        teamAttendance: teamAttendance,
        date: event.date,
      )),
    );
  }

  Future<void> _onMarkAttendance(
    MarkAttendanceEvent event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceOperationInProgress('Marking attendance...'));

    final result = await markAttendance(MarkAttendanceParams(
      userId: event.userId,
      date: event.date,
      status: event.status,
      notes: event.notes,
    ));

    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (attendance) => emit(AttendanceOperationSuccess(
        message: 'Attendance marked successfully',
        attendance: attendance,
      )),
    );
  }
}
