import 'package:equatable/equatable.dart';

import '../../domain/entities/lead.dart';

abstract class LeadState extends Equatable {
  const LeadState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class LeadInitial extends LeadState {
  const LeadInitial();
}

/// Loading leads
class LeadLoading extends LeadState {
  const LeadLoading();
}

/// Loading more leads (pagination)
class LeadLoadingMore extends LeadState {
  final List<Lead> currentLeads;
  final LeadFilter? filter;

  const LeadLoadingMore({
    required this.currentLeads,
    this.filter,
  });

  @override
  List<Object?> get props => [currentLeads, filter];
}

/// Leads loaded successfully
class LeadLoaded extends LeadState {
  final List<Lead> leads;
  final int currentPage;
  final bool hasMore;
  final LeadFilter? filter;
  final String? searchQuery;
  final bool isRefreshing; // NEW: Show data while refreshing in background

  const LeadLoaded({
    required this.leads,
    this.currentPage = 1,
    this.hasMore = true,
    this.filter,
    this.searchQuery,
    this.isRefreshing = false,
  });

  LeadLoaded copyWith({
    List<Lead>? leads,
    int? currentPage,
    bool? hasMore,
    LeadFilter? filter,
    String? searchQuery,
    bool? isRefreshing,
  }) {
    return LeadLoaded(
      leads: leads ?? this.leads,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [leads, currentPage, hasMore, filter, searchQuery, isRefreshing];
}

/// Lead detail loading
class LeadDetailLoading extends LeadState {
  const LeadDetailLoading();
}

/// Lead detail loaded
class LeadDetailLoaded extends LeadState {
  final Lead lead;

  const LeadDetailLoaded(this.lead);

  @override
  List<Object?> get props => [lead];
}

/// Lead operation in progress (create/update/delete)
class LeadOperationInProgress extends LeadState {
  final String operation;

  const LeadOperationInProgress(this.operation);

  @override
  List<Object?> get props => [operation];
}

/// Lead operation success
class LeadOperationSuccess extends LeadState {
  final String message;
  final Lead? lead;

  const LeadOperationSuccess({
    required this.message,
    this.lead,
  });

  @override
  List<Object?> get props => [message, lead];
}

/// Lead error state
class LeadError extends LeadState {
  final String message;
  final List<Lead>? previousLeads;

  const LeadError({
    required this.message,
    this.previousLeads,
  });

  @override
  List<Object?> get props => [message, previousLeads];
}

/// Favorites loaded
class FavoritesLoaded extends LeadState {
  final List<Lead> favorites;

  const FavoritesLoaded(this.favorites);

  @override
  List<Object?> get props => [favorites];
}
