import 'package:equatable/equatable.dart';

import '../../domain/entities/activity.dart';

abstract class ActivityState extends Equatable {
  const ActivityState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ActivityInitial extends ActivityState {
  const ActivityInitial();
}

/// Loading activities
class ActivityLoading extends ActivityState {
  const ActivityLoading();
}

/// Loading more activities (pagination)
class ActivityLoadingMore extends ActivityState {
  final List<Activity> currentActivities;
  final ActivityFilter? filter;

  const ActivityLoadingMore({
    required this.currentActivities,
    this.filter,
  });

  @override
  List<Object?> get props => [currentActivities, filter];
}

/// Activities loaded successfully
class ActivityLoaded extends ActivityState {
  final List<Activity> activities;
  final int currentPage;
  final bool hasMore;
  final ActivityFilter? filter;
  final bool isRefreshing; // NEW: Show data while refreshing in background

  const ActivityLoaded({
    required this.activities,
    this.currentPage = 1,
    this.hasMore = true,
    this.filter,
    this.isRefreshing = false,
  });

  ActivityLoaded copyWith({
    List<Activity>? activities,
    int? currentPage,
    bool? hasMore,
    ActivityFilter? filter,
    bool? isRefreshing,
  }) {
    return ActivityLoaded(
      activities: activities ?? this.activities,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      filter: filter ?? this.filter,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [activities, currentPage, hasMore, filter, isRefreshing];
}

/// Lead activities loaded
class LeadActivityLoaded extends ActivityState {
  final int leadId;
  final List<Activity> activities;

  const LeadActivityLoaded({
    required this.leadId,
    required this.activities,
  });

  @override
  List<Object?> get props => [leadId, activities];
}

/// Today's activities loaded
class TodayActivityLoaded extends ActivityState {
  final List<Activity> activities;

  const TodayActivityLoaded(this.activities);

  @override
  List<Object?> get props => [activities];
}

/// Activity operation in progress
class ActivityOperationInProgress extends ActivityState {
  final String operation;

  const ActivityOperationInProgress(this.operation);

  @override
  List<Object?> get props => [operation];
}

/// Activity operation success
class ActivityOperationSuccess extends ActivityState {
  final String message;
  final Activity? activity;

  const ActivityOperationSuccess({
    required this.message,
    this.activity,
  });

  @override
  List<Object?> get props => [message, activity];
}

/// Activity error state
class ActivityError extends ActivityState {
  final String message;
  final List<Activity>? previousActivities;

  const ActivityError({
    required this.message,
    this.previousActivities,
  });

  @override
  List<Object?> get props => [message, previousActivities];
}
