import 'package:equatable/equatable.dart';

import '../../domain/entities/query.dart';

abstract class QueryState extends Equatable {
  const QueryState();

  @override
  List<Object?> get props => [];
}

class QueryInitial extends QueryState {}

class QueryLoading extends QueryState {}

class QueryLoaded extends QueryState {
  final List<LeadQuery> queries;
  final int currentPage;
  final bool hasMore;
  final QueryFilter? currentFilter;

  const QueryLoaded({
    required this.queries,
    this.currentPage = 1,
    this.hasMore = true,
    this.currentFilter,
  });

  @override
  List<Object?> get props => [queries, currentPage, hasMore, currentFilter];

  QueryLoaded copyWith({
    List<LeadQuery>? queries,
    int? currentPage,
    bool? hasMore,
    QueryFilter? currentFilter,
  }) {
    return QueryLoaded(
      queries: queries ?? this.queries,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      currentFilter: currentFilter ?? this.currentFilter,
    );
  }
}

class QueryLoadingMore extends QueryState {
  final List<LeadQuery> currentQueries;

  const QueryLoadingMore({required this.currentQueries});

  @override
  List<Object?> get props => [currentQueries];
}

class LeadQueriesLoaded extends QueryState {
  final int leadId;
  final List<LeadQuery> queries;

  const LeadQueriesLoaded({
    required this.leadId,
    required this.queries,
  });

  @override
  List<Object?> get props => [leadId, queries];
}

class QueryDetailLoading extends QueryState {}

class QueryDetailLoaded extends QueryState {
  final LeadQuery query;

  const QueryDetailLoaded({required this.query});

  @override
  List<Object?> get props => [query];
}

class QueryOperationInProgress extends QueryState {}

class QueryOperationSuccess extends QueryState {
  final String message;
  final LeadQuery? query;

  const QueryOperationSuccess({
    required this.message,
    this.query,
  });

  @override
  List<Object?> get props => [message, query];
}

class QueryError extends QueryState {
  final String message;

  const QueryError({required this.message});

  @override
  List<Object?> get props => [message];
}
