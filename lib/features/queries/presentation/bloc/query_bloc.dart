import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/query.dart';
import '../../domain/usecases/query_usecases.dart';
import 'query_event.dart';
import 'query_state.dart';

class QueryBloc extends Bloc<QueryEvent, QueryState> {
  final GetQueries getQueries;
  final GetQueriesByLead getQueriesByLead;
  final GetQueryById getQueryById;
  final RaiseQuery raiseQuery;
  final ReplyToQuery replyToQuery;
  final CloseQuery closeQuery;
  final AssignQuery assignQuery;
  final UpdateQueryStatus updateQueryStatus;

  QueryFilter? _currentFilter;
  int _currentPage = 1;

  QueryBloc({
    required this.getQueries,
    required this.getQueriesByLead,
    required this.getQueryById,
    required this.raiseQuery,
    required this.replyToQuery,
    required this.closeQuery,
    required this.assignQuery,
    required this.updateQueryStatus,
  }) : super(QueryInitial()) {
    on<LoadQueries>(_onLoadQueries);
    on<LoadMoreQueries>(_onLoadMoreQueries);
    on<LoadQueriesByLead>(_onLoadQueriesByLead);
    on<GetQueryDetail>(_onGetQueryDetail);
    on<RaiseQueryEvent>(_onRaiseQuery);
    on<ReplyToQueryEvent>(_onReplyToQuery);
    on<CloseQueryEvent>(_onCloseQuery);
    on<AssignQueryEvent>(_onAssignQuery);
    on<UpdateQueryStatusEvent>(_onUpdateQueryStatus);
    on<RefreshQueries>(_onRefreshQueries);
  }

  Future<void> _onLoadQueries(
    LoadQueries event,
    Emitter<QueryState> emit,
  ) async {
    emit(QueryLoading());
    _currentFilter = event.filter;
    _currentPage = 1;

    final result = await getQueries(
      filter: event.filter,
      page: 1,
    );

    result.fold(
      (failure) => emit(QueryError(message: failure.message)),
      (queries) => emit(QueryLoaded(
        queries: queries,
        currentPage: 1,
        hasMore: queries.length >= 20,
        currentFilter: event.filter,
      )),
    );
  }

  Future<void> _onLoadMoreQueries(
    LoadMoreQueries event,
    Emitter<QueryState> emit,
  ) async {
    final currentState = state;
    if (currentState is! QueryLoaded || !currentState.hasMore) return;

    emit(QueryLoadingMore(currentQueries: currentState.queries));

    final nextPage = currentState.currentPage + 1;
    final result = await getQueries(
      filter: _currentFilter,
      page: nextPage,
    );

    result.fold(
      (failure) => emit(currentState),
      (newQueries) {
        if (newQueries.isEmpty) {
          emit(currentState.copyWith(hasMore: false));
        } else {
          emit(QueryLoaded(
            queries: [...currentState.queries, ...newQueries],
            currentPage: nextPage,
            hasMore: newQueries.length >= 20,
            currentFilter: _currentFilter,
          ));
        }
      },
    );
  }

  Future<void> _onLoadQueriesByLead(
    LoadQueriesByLead event,
    Emitter<QueryState> emit,
  ) async {
    emit(QueryLoading());

    final result = await getQueriesByLead(event.leadId);

    result.fold(
      (failure) => emit(QueryError(message: failure.message)),
      (queries) => emit(LeadQueriesLoaded(
        leadId: event.leadId,
        queries: queries,
      )),
    );
  }

  Future<void> _onGetQueryDetail(
    GetQueryDetail event,
    Emitter<QueryState> emit,
  ) async {
    emit(QueryDetailLoading());

    final result = await getQueryById(event.queryId);

    result.fold(
      (failure) => emit(QueryError(message: failure.message)),
      (query) => emit(QueryDetailLoaded(query: query)),
    );
  }

  Future<void> _onRaiseQuery(
    RaiseQueryEvent event,
    Emitter<QueryState> emit,
  ) async {
    emit(QueryOperationInProgress());

    final result = await raiseQuery(
      leadId: event.leadId,
      queryText: event.queryText,
      priority: event.priority,
      category: event.category,
    );

    result.fold(
      (failure) => emit(QueryError(message: failure.message)),
      (query) {
        emit(QueryOperationSuccess(
          message: 'Query raised successfully',
          query: query,
        ));
        add(LoadQueriesByLead(event.leadId));
      },
    );
  }

  Future<void> _onReplyToQuery(
    ReplyToQueryEvent event,
    Emitter<QueryState> emit,
  ) async {
    emit(QueryOperationInProgress());

    final result = await replyToQuery(
      queryId: event.queryId,
      replyText: event.replyText,
      attachments: event.attachments,
    );

    result.fold(
      (failure) => emit(QueryError(message: failure.message)),
      (query) {
        emit(QueryOperationSuccess(
          message: 'Reply added successfully',
          query: query,
        ));
        emit(QueryDetailLoaded(query: query));
      },
    );
  }

  Future<void> _onCloseQuery(
    CloseQueryEvent event,
    Emitter<QueryState> emit,
  ) async {
    emit(QueryOperationInProgress());

    final result = await closeQuery(event.queryId);

    result.fold(
      (failure) => emit(QueryError(message: failure.message)),
      (query) {
        emit(QueryOperationSuccess(
          message: 'Query closed successfully',
          query: query,
        ));
        emit(QueryDetailLoaded(query: query));
      },
    );
  }

  Future<void> _onAssignQuery(
    AssignQueryEvent event,
    Emitter<QueryState> emit,
  ) async {
    emit(QueryOperationInProgress());

    final result = await assignQuery(
      queryId: event.queryId,
      userId: event.userId,
    );

    result.fold(
      (failure) => emit(QueryError(message: failure.message)),
      (query) {
        emit(QueryOperationSuccess(
          message: 'Query assigned successfully',
          query: query,
        ));
        emit(QueryDetailLoaded(query: query));
      },
    );
  }

  Future<void> _onUpdateQueryStatus(
    UpdateQueryStatusEvent event,
    Emitter<QueryState> emit,
  ) async {
    emit(QueryOperationInProgress());

    final result = await updateQueryStatus(
      queryId: event.queryId,
      status: event.status,
    );

    result.fold(
      (failure) => emit(QueryError(message: failure.message)),
      (query) {
        emit(QueryOperationSuccess(
          message: 'Status updated successfully',
          query: query,
        ));
        emit(QueryDetailLoaded(query: query));
      },
    );
  }

  Future<void> _onRefreshQueries(
    RefreshQueries event,
    Emitter<QueryState> emit,
  ) async {
    add(LoadQueries(filter: _currentFilter));
  }
}
