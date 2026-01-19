import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/followup.dart';
import '../repositories/followup_repository.dart';

/// Use case to get paginated follow-ups
class GetFollowups {
  final FollowupRepository repository;

  GetFollowups(this.repository);

  Future<Either<Failure, List<Followup>>> call(GetFollowupsParams params) async {
    return await repository.getFollowups(
      page: params.page,
      limit: params.limit,
      filter: params.filter,
    );
  }
}

/// Parameters for getting follow-ups
class GetFollowupsParams extends Equatable {
  final int page;
  final int limit;
  final FollowupFilter? filter;

  const GetFollowupsParams({
    this.page = 1,
    this.limit = 20,
    this.filter,
  });

  @override
  List<Object?> get props => [page, limit, filter];
}

/// Use case to get follow-up by ID
class GetFollowupById {
  final FollowupRepository repository;

  GetFollowupById(this.repository);

  Future<Either<Failure, Followup>> call(int id) async {
    return await repository.getFollowupById(id);
  }
}

/// Use case to get today's follow-ups
class GetTodayFollowups {
  final FollowupRepository repository;

  GetTodayFollowups(this.repository);

  Future<Either<Failure, List<Followup>>> call() async {
    return await repository.getTodayFollowups();
  }
}

/// Use case to get overdue follow-ups
class GetOverdueFollowups {
  final FollowupRepository repository;

  GetOverdueFollowups(this.repository);

  Future<Either<Failure, List<Followup>>> call() async {
    return await repository.getOverdueFollowups();
  }
}

/// Use case to get upcoming follow-ups
class GetUpcomingFollowups {
  final FollowupRepository repository;

  GetUpcomingFollowups(this.repository);

  Future<Either<Failure, List<Followup>>> call() async {
    return await repository.getUpcomingFollowups();
  }
}

/// Use case to get lead follow-ups
class GetLeadFollowups {
  final FollowupRepository repository;

  GetLeadFollowups(this.repository);

  Future<Either<Failure, List<Followup>>> call(int leadId) async {
    return await repository.getLeadFollowups(leadId);
  }
}

/// Use case to create a follow-up
class CreateFollowup {
  final FollowupRepository repository;

  CreateFollowup(this.repository);

  Future<Either<Failure, Followup>> call(CreateFollowupParams params) async {
    return await repository.createFollowup(
      leadId: params.leadId,
      scheduledAt: params.scheduledAt,
      type: params.type,
      priority: params.priority,
      notes: params.notes,
    );
  }
}

/// Parameters for creating a follow-up
class CreateFollowupParams extends Equatable {
  final int leadId;
  final DateTime scheduledAt;
  final String type;
  final String priority;
  final String? notes;

  const CreateFollowupParams({
    required this.leadId,
    required this.scheduledAt,
    required this.type,
    required this.priority,
    this.notes,
  });

  @override
  List<Object?> get props => [leadId, scheduledAt, type, priority, notes];
}

/// Use case to update a follow-up
class UpdateFollowup {
  final FollowupRepository repository;

  UpdateFollowup(this.repository);

  Future<Either<Failure, Followup>> call(UpdateFollowupParams params) async {
    return await repository.updateFollowup(
      id: params.id,
      scheduledAt: params.scheduledAt,
      type: params.type,
      priority: params.priority,
      notes: params.notes,
    );
  }
}

/// Parameters for updating a follow-up
class UpdateFollowupParams extends Equatable {
  final int id;
  final DateTime? scheduledAt;
  final String? type;
  final String? priority;
  final String? notes;

  const UpdateFollowupParams({
    required this.id,
    this.scheduledAt,
    this.type,
    this.priority,
    this.notes,
  });

  @override
  List<Object?> get props => [id, scheduledAt, type, priority, notes];
}

/// Use case to complete a follow-up
class CompleteFollowup {
  final FollowupRepository repository;

  CompleteFollowup(this.repository);

  Future<Either<Failure, Followup>> call({
    required int id,
    String? completionNotes,
  }) async {
    return await repository.completeFollowup(
      id: id,
      completionNotes: completionNotes,
    );
  }
}

/// Use case to cancel a follow-up
class CancelFollowup {
  final FollowupRepository repository;

  CancelFollowup(this.repository);

  Future<Either<Failure, Followup>> call(int id) async {
    return await repository.cancelFollowup(id);
  }
}

/// Use case to snooze a follow-up
class SnoozeFollowup {
  final FollowupRepository repository;

  SnoozeFollowup(this.repository);

  Future<Either<Failure, Followup>> call({
    required int id,
    required DateTime snoozeUntil,
  }) async {
    return await repository.snoozeFollowup(id: id, snoozeUntil: snoozeUntil);
  }
}

/// Use case to delete a follow-up
class DeleteFollowup {
  final FollowupRepository repository;

  DeleteFollowup(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteFollowup(id);
  }
}

/// Use case to get follow-up counts
class GetFollowupCounts {
  final FollowupRepository repository;

  GetFollowupCounts(this.repository);

  Future<Either<Failure, Map<String, int>>> call() async {
    return await repository.getFollowupCounts();
  }
}
