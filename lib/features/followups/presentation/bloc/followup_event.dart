import 'package:equatable/equatable.dart';

abstract class FollowupEvent extends Equatable {
  const FollowupEvent();

  @override
  List<Object?> get props => [];
}

/// Load all follow-ups with optional filter
class LoadFollowups extends FollowupEvent {
  final int page;
  final String? status;
  final String? type;
  final String? priority;
  final bool refresh;

  const LoadFollowups({
    this.page = 1,
    this.status,
    this.type,
    this.priority,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [page, status, type, priority, refresh];
}

/// Load more follow-ups for pagination
class LoadMoreFollowups extends FollowupEvent {
  const LoadMoreFollowups();
}

/// Load today's follow-ups
class LoadTodayFollowups extends FollowupEvent {
  const LoadTodayFollowups();
}

/// Load overdue follow-ups
class LoadOverdueFollowups extends FollowupEvent {
  const LoadOverdueFollowups();
}

/// Load upcoming follow-ups
class LoadUpcomingFollowups extends FollowupEvent {
  const LoadUpcomingFollowups();
}

/// Load follow-ups for a specific lead
class LoadLeadFollowups extends FollowupEvent {
  final int leadId;

  const LoadLeadFollowups(this.leadId);

  @override
  List<Object?> get props => [leadId];
}

/// Load follow-up counts
class LoadFollowupCounts extends FollowupEvent {
  const LoadFollowupCounts();
}

/// Create a new follow-up
class CreateFollowupEvent extends FollowupEvent {
  final int leadId;
  final DateTime scheduledAt;
  final String type;
  final String priority;
  final String? notes;

  const CreateFollowupEvent({
    required this.leadId,
    required this.scheduledAt,
    required this.type,
    required this.priority,
    this.notes,
  });

  @override
  List<Object?> get props => [leadId, scheduledAt, type, priority, notes];
}

/// Update a follow-up
class UpdateFollowupEvent extends FollowupEvent {
  final int id;
  final DateTime? scheduledAt;
  final String? type;
  final String? priority;
  final String? notes;

  const UpdateFollowupEvent({
    required this.id,
    this.scheduledAt,
    this.type,
    this.priority,
    this.notes,
  });

  @override
  List<Object?> get props => [id, scheduledAt, type, priority, notes];
}

/// Complete a follow-up
class CompleteFollowupEvent extends FollowupEvent {
  final int id;
  final String? completionNotes;

  const CompleteFollowupEvent({
    required this.id,
    this.completionNotes,
  });

  @override
  List<Object?> get props => [id, completionNotes];
}

/// Cancel a follow-up
class CancelFollowupEvent extends FollowupEvent {
  final int id;

  const CancelFollowupEvent(this.id);

  @override
  List<Object?> get props => [id];
}

/// Snooze a follow-up
class SnoozeFollowupEvent extends FollowupEvent {
  final int id;
  final DateTime snoozeUntil;

  const SnoozeFollowupEvent({
    required this.id,
    required this.snoozeUntil,
  });

  @override
  List<Object?> get props => [id, snoozeUntil];
}

/// Delete a follow-up
class DeleteFollowupEvent extends FollowupEvent {
  final int id;

  const DeleteFollowupEvent(this.id);

  @override
  List<Object?> get props => [id];
}

/// Refresh follow-ups
class RefreshFollowups extends FollowupEvent {
  const RefreshFollowups();
}

/// Clear any error message
class ClearFollowupError extends FollowupEvent {
  const ClearFollowupError();
}
