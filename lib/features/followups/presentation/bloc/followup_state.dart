import 'package:equatable/equatable.dart';

import '../../domain/entities/followup.dart';

abstract class FollowupState extends Equatable {
  const FollowupState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class FollowupInitial extends FollowupState {
  const FollowupInitial();
}

/// Loading state
class FollowupLoading extends FollowupState {
  const FollowupLoading();
}

/// Follow-ups loaded successfully
class FollowupsLoaded extends FollowupState {
  final List<Followup> followups;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final Map<String, int>? counts;
  final bool isRefreshing; // NEW: Show data while refreshing in background

  const FollowupsLoaded({
    required this.followups,
    this.currentPage = 1,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.counts,
    this.isRefreshing = false,
  });

  FollowupsLoaded copyWith({
    List<Followup>? followups,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    Map<String, int>? counts,
    bool? isRefreshing,
  }) {
    return FollowupsLoaded(
      followups: followups ?? this.followups,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      counts: counts ?? this.counts,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [followups, currentPage, hasMore, isLoadingMore, counts, isRefreshing];
}

/// Today's follow-ups loaded
class TodayFollowupsLoaded extends FollowupState {
  final List<Followup> followups;
  final Map<String, int>? counts;

  const TodayFollowupsLoaded({
    required this.followups,
    this.counts,
  });

  @override
  List<Object?> get props => [followups, counts];
}

/// Overdue follow-ups loaded
class OverdueFollowupsLoaded extends FollowupState {
  final List<Followup> followups;
  final Map<String, int>? counts;

  const OverdueFollowupsLoaded({
    required this.followups,
    this.counts,
  });

  @override
  List<Object?> get props => [followups, counts];
}

/// Upcoming follow-ups loaded
class UpcomingFollowupsLoaded extends FollowupState {
  final List<Followup> followups;
  final Map<String, int>? counts;

  const UpcomingFollowupsLoaded({
    required this.followups,
    this.counts,
  });

  @override
  List<Object?> get props => [followups, counts];
}

/// Lead follow-ups loaded
class LeadFollowupsLoaded extends FollowupState {
  final int leadId;
  final List<Followup> followups;

  const LeadFollowupsLoaded({
    required this.leadId,
    required this.followups,
  });

  @override
  List<Object?> get props => [leadId, followups];
}

/// Follow-up created successfully
class FollowupCreated extends FollowupState {
  final Followup followup;

  const FollowupCreated(this.followup);

  @override
  List<Object?> get props => [followup];
}

/// Follow-up updated successfully
class FollowupUpdated extends FollowupState {
  final Followup followup;

  const FollowupUpdated(this.followup);

  @override
  List<Object?> get props => [followup];
}

/// Follow-up completed successfully
class FollowupCompleted extends FollowupState {
  final Followup followup;

  const FollowupCompleted(this.followup);

  @override
  List<Object?> get props => [followup];
}

/// Follow-up cancelled successfully
class FollowupCancelled extends FollowupState {
  final Followup followup;

  const FollowupCancelled(this.followup);

  @override
  List<Object?> get props => [followup];
}

/// Follow-up snoozed successfully
class FollowupSnoozed extends FollowupState {
  final Followup followup;

  const FollowupSnoozed(this.followup);

  @override
  List<Object?> get props => [followup];
}

/// Follow-up deleted successfully
class FollowupDeleted extends FollowupState {
  final int followupId;

  const FollowupDeleted(this.followupId);

  @override
  List<Object?> get props => [followupId];
}

/// Follow-up counts loaded
class FollowupCountsLoaded extends FollowupState {
  final Map<String, int> counts;

  const FollowupCountsLoaded(this.counts);

  int get todayCount => counts['today'] ?? 0;
  int get overdueCount => counts['overdue'] ?? 0;
  int get upcomingCount => counts['upcoming'] ?? 0;
  int get totalCount => counts['total'] ?? 0;

  @override
  List<Object?> get props => [counts];
}

/// Error state
class FollowupError extends FollowupState {
  final String message;

  const FollowupError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Operation in progress (creating, updating, etc.)
class FollowupOperationInProgress extends FollowupState {
  final String operation;

  const FollowupOperationInProgress(this.operation);

  @override
  List<Object?> get props => [operation];
}
