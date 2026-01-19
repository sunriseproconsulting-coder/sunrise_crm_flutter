part of 'dashboard_bloc.dart';

/// Base class for dashboard states
abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class DashboardInitial extends DashboardState {}

/// Loading state
class DashboardLoading extends DashboardState {}

/// Loaded state with data
class DashboardLoaded extends DashboardState {
  final DashboardStats stats;
  final List<RecentActivity> recentActivities;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool hasReachedMax;

  const DashboardLoaded({
    required this.stats,
    this.recentActivities = const [],
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.hasReachedMax = false,
  });

  DashboardLoaded copyWith({
    DashboardStats? stats,
    List<RecentActivity>? recentActivities,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? hasReachedMax,
  }) {
    return DashboardLoaded(
      stats: stats ?? this.stats,
      recentActivities: recentActivities ?? this.recentActivities,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [
        stats,
        recentActivities,
        isRefreshing,
        isLoadingMore,
        hasReachedMax,
      ];
}

/// Error state
class DashboardError extends DashboardState {
  final String message;

  const DashboardError({required this.message});

  @override
  List<Object?> get props => [message];
}
