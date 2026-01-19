import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/activity.dart';
import '../repositories/activity_repository.dart';

/// Use case to get paginated activities
class GetActivities {
  final ActivityRepository repository;

  GetActivities(this.repository);

  Future<Either<Failure, List<Activity>>> call(GetActivitiesParams params) async {
    return await repository.getActivities(
      page: params.page,
      limit: params.limit,
      filter: params.filter,
    );
  }
}

/// Parameters for getting activities
class GetActivitiesParams extends Equatable {
  final int page;
  final int limit;
  final ActivityFilter? filter;

  const GetActivitiesParams({
    this.page = 1,
    this.limit = 20,
    this.filter,
  });

  @override
  List<Object?> get props => [page, limit, filter];
}

/// Use case to get lead activities
class GetLeadActivities {
  final ActivityRepository repository;

  GetLeadActivities(this.repository);

  Future<Either<Failure, List<Activity>>> call(int leadId) async {
    return await repository.getLeadActivities(leadId);
  }
}

/// Use case to log a phone call
class LogCall {
  final ActivityRepository repository;

  LogCall(this.repository);

  Future<Either<Failure, Activity>> call(LogCallParams params) async {
    return await repository.logCall(
      leadId: params.leadId,
      duration: params.duration,
      outcome: params.outcome,
      notes: params.notes,
    );
  }
}

/// Parameters for logging a call
class LogCallParams extends Equatable {
  final int leadId;
  final int duration;
  final String outcome;
  final String? notes;

  const LogCallParams({
    required this.leadId,
    required this.duration,
    required this.outcome,
    this.notes,
  });

  @override
  List<Object?> get props => [leadId, duration, outcome, notes];
}

/// Use case to log WhatsApp
class LogWhatsApp {
  final ActivityRepository repository;

  LogWhatsApp(this.repository);

  Future<Either<Failure, Activity>> call({
    required int leadId,
    String? notes,
  }) async {
    return await repository.logWhatsApp(leadId: leadId, notes: notes);
  }
}

/// Use case to log SMS
class LogSms {
  final ActivityRepository repository;

  LogSms(this.repository);

  Future<Either<Failure, Activity>> call({
    required int leadId,
    String? notes,
  }) async {
    return await repository.logSms(leadId: leadId, notes: notes);
  }
}

/// Use case to log email
class LogEmail {
  final ActivityRepository repository;

  LogEmail(this.repository);

  Future<Either<Failure, Activity>> call({
    required int leadId,
    String? notes,
  }) async {
    return await repository.logEmail(leadId: leadId, notes: notes);
  }
}

/// Use case to log site visit
class LogSiteVisit {
  final ActivityRepository repository;

  LogSiteVisit(this.repository);

  Future<Either<Failure, Activity>> call(LogSiteVisitParams params) async {
    return await repository.logSiteVisit(
      leadId: params.leadId,
      notes: params.notes,
      location: params.location,
      latitude: params.latitude,
      longitude: params.longitude,
      images: params.images,
    );
  }
}

/// Parameters for logging a site visit
class LogSiteVisitParams extends Equatable {
  final int leadId;
  final String? notes;
  final String? location;
  final double? latitude;
  final double? longitude;
  final List<String>? images;

  const LogSiteVisitParams({
    required this.leadId,
    this.notes,
    this.location,
    this.latitude,
    this.longitude,
    this.images,
  });

  @override
  List<Object?> get props => [leadId, notes, location, latitude, longitude, images];
}

/// Use case to log meeting
class LogMeeting {
  final ActivityRepository repository;

  LogMeeting(this.repository);

  Future<Either<Failure, Activity>> call({
    required int leadId,
    String? notes,
    String? location,
  }) async {
    return await repository.logMeeting(
      leadId: leadId,
      notes: notes,
      location: location,
    );
  }
}

/// Use case to log note
class LogNote {
  final ActivityRepository repository;

  LogNote(this.repository);

  Future<Either<Failure, Activity>> call({
    required int leadId,
    required String notes,
  }) async {
    return await repository.logNote(leadId: leadId, notes: notes);
  }
}

/// Use case to delete activity
class DeleteActivity {
  final ActivityRepository repository;

  DeleteActivity(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteActivity(id);
  }
}

/// Use case to get today's activities
class GetTodayActivities {
  final ActivityRepository repository;

  GetTodayActivities(this.repository);

  Future<Either<Failure, List<Activity>>> call() async {
    return await repository.getTodayActivities();
  }
}
