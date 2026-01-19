import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/queries/domain/entities/query.dart';
import 'package:sunrise_crm/features/queries/domain/usecases/query_usecases.dart';
import 'package:sunrise_crm/features/queries/presentation/bloc/query_bloc.dart';
import 'package:sunrise_crm/features/queries/presentation/bloc/query_event.dart';
import 'package:sunrise_crm/features/queries/presentation/bloc/query_state.dart';

class MockGetQueries extends Mock implements GetQueries {}

class MockGetQueriesByLead extends Mock implements GetQueriesByLead {}

class MockGetQueryById extends Mock implements GetQueryById {}

class MockRaiseQuery extends Mock implements RaiseQuery {}

class MockReplyToQuery extends Mock implements ReplyToQuery {}

class MockCloseQuery extends Mock implements CloseQuery {}

class MockAssignQuery extends Mock implements AssignQuery {}

class MockUpdateQueryStatus extends Mock implements UpdateQueryStatus {}

void main() {
  late QueryBloc bloc;
  late MockGetQueries mockGetQueries;
  late MockGetQueriesByLead mockGetQueriesByLead;
  late MockGetQueryById mockGetQueryById;
  late MockRaiseQuery mockRaiseQuery;
  late MockReplyToQuery mockReplyToQuery;
  late MockCloseQuery mockCloseQuery;
  late MockAssignQuery mockAssignQuery;
  late MockUpdateQueryStatus mockUpdateQueryStatus;

  setUp(() {
    mockGetQueries = MockGetQueries();
    mockGetQueriesByLead = MockGetQueriesByLead();
    mockGetQueryById = MockGetQueryById();
    mockRaiseQuery = MockRaiseQuery();
    mockReplyToQuery = MockReplyToQuery();
    mockCloseQuery = MockCloseQuery();
    mockAssignQuery = MockAssignQuery();
    mockUpdateQueryStatus = MockUpdateQueryStatus();

    bloc = QueryBloc(
      getQueries: mockGetQueries,
      getQueriesByLead: mockGetQueriesByLead,
      getQueryById: mockGetQueryById,
      raiseQuery: mockRaiseQuery,
      replyToQuery: mockReplyToQuery,
      closeQuery: mockCloseQuery,
      assignQuery: mockAssignQuery,
      updateQueryStatus: mockUpdateQueryStatus,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final tQuery = LeadQuery(
    id: 1,
    leadId: 1,
    leadName: 'Test Lead',
    queryText: 'Test query text',
    status: 'open',
    priority: 'medium',
    raisedBy: 1,
    raisedByName: 'Test User',
    createdAt: DateTime(2024, 1, 1),
    replies: const [],
  );

  final tQueryList = [tQuery];

  final tReply = QueryReply(
    id: 1,
    queryId: 1,
    replyText: 'Test reply',
    repliedBy: 1,
    repliedByName: 'Test User',
    createdAt: DateTime(2024, 1, 1),
  );

  setUpAll(() {
    registerFallbackValue(const QueryFilter());
  });

  test('initial state should be QueryInitial', () {
    expect(bloc.state, isA<QueryInitial>());
  });

  group('LoadQueries', () {
    blocTest<QueryBloc, QueryState>(
      'emits [QueryLoading, QueryLoaded] when queries are fetched successfully',
      build: () {
        when(() => mockGetQueries(filter: any(named: 'filter'), page: any(named: 'page'), limit: any(named: 'limit')))
            .thenAnswer((_) async => Right(tQueryList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadQueries()),
      expect: () => [
        isA<QueryLoading>(),
        isA<QueryLoaded>()
            .having((s) => s.queries.length, 'queries length', 1)
            .having((s) => s.queries[0].queryText, 'query text', 'Test query text'),
      ],
    );

    blocTest<QueryBloc, QueryState>(
      'emits [QueryLoading, QueryError] when fetch fails',
      build: () {
        when(() => mockGetQueries(filter: any(named: 'filter'), page: any(named: 'page'), limit: any(named: 'limit')))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Server error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadQueries()),
      expect: () => [
        isA<QueryLoading>(),
        isA<QueryError>().having((s) => s.message, 'message', 'Server error'),
      ],
    );

    blocTest<QueryBloc, QueryState>(
      'emits [QueryLoading, QueryLoaded] with filter',
      build: () {
        when(() => mockGetQueries(filter: any(named: 'filter'), page: any(named: 'page'), limit: any(named: 'limit')))
            .thenAnswer((_) async => Right(tQueryList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadQueries(filter: QueryFilter(status: 'open'))),
      expect: () => [
        isA<QueryLoading>(),
        isA<QueryLoaded>()
            .having((s) => s.currentFilter?.status, 'filter status', 'open'),
      ],
    );
  });

  group('LoadQueriesByLead', () {
    blocTest<QueryBloc, QueryState>(
      'emits [QueryLoading, LeadQueriesLoaded] when lead queries are fetched',
      build: () {
        when(() => mockGetQueriesByLead(1))
            .thenAnswer((_) async => Right(tQueryList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadQueriesByLead(1)),
      expect: () => [
        isA<QueryLoading>(),
        isA<LeadQueriesLoaded>()
            .having((s) => s.leadId, 'lead id', 1)
            .having((s) => s.queries.length, 'queries length', 1),
      ],
    );

    blocTest<QueryBloc, QueryState>(
      'emits [QueryLoading, QueryError] when lead queries fetch fails',
      build: () {
        when(() => mockGetQueriesByLead(1))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Failed to fetch')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadQueriesByLead(1)),
      expect: () => [
        isA<QueryLoading>(),
        isA<QueryError>().having((s) => s.message, 'message', 'Failed to fetch'),
      ],
    );
  });

  group('GetQueryDetail', () {
    blocTest<QueryBloc, QueryState>(
      'emits [QueryDetailLoading, QueryDetailLoaded] when query is fetched',
      build: () {
        when(() => mockGetQueryById(1)).thenAnswer((_) async => Right(tQuery));
        return bloc;
      },
      act: (bloc) => bloc.add(const GetQueryDetail(1)),
      expect: () => [
        isA<QueryDetailLoading>(),
        isA<QueryDetailLoaded>().having((s) => s.query.id, 'query id', 1),
      ],
    );

    blocTest<QueryBloc, QueryState>(
      'emits [QueryDetailLoading, QueryError] when fetch fails',
      build: () {
        when(() => mockGetQueryById(1))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Query not found')));
        return bloc;
      },
      act: (bloc) => bloc.add(const GetQueryDetail(1)),
      expect: () => [
        isA<QueryDetailLoading>(),
        isA<QueryError>().having((s) => s.message, 'message', 'Query not found'),
      ],
    );
  });

  group('RaiseQueryEvent', () {
    blocTest<QueryBloc, QueryState>(
      'emits [QueryOperationInProgress, QueryOperationSuccess] when query is raised',
      build: () {
        when(() => mockRaiseQuery(
              leadId: any(named: 'leadId'),
              queryText: any(named: 'queryText'),
              priority: any(named: 'priority'),
              category: any(named: 'category'),
            )).thenAnswer((_) async => Right(tQuery));
        when(() => mockGetQueriesByLead(1))
            .thenAnswer((_) async => Right(tQueryList));
        return bloc;
      },
      act: (bloc) => bloc.add(const RaiseQueryEvent(
        leadId: 1,
        queryText: 'Test query',
        priority: 'high',
      )),
      expect: () => [
        isA<QueryOperationInProgress>(),
        isA<QueryOperationSuccess>()
            .having((s) => s.message, 'message', 'Query raised successfully'),
        isA<QueryLoading>(),
        isA<LeadQueriesLoaded>(),
      ],
    );

    blocTest<QueryBloc, QueryState>(
      'emits [QueryOperationInProgress, QueryError] when raise fails',
      build: () {
        when(() => mockRaiseQuery(
              leadId: any(named: 'leadId'),
              queryText: any(named: 'queryText'),
              priority: any(named: 'priority'),
              category: any(named: 'category'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Failed to raise')));
        return bloc;
      },
      act: (bloc) => bloc.add(const RaiseQueryEvent(
        leadId: 1,
        queryText: 'Test query',
      )),
      expect: () => [
        isA<QueryOperationInProgress>(),
        isA<QueryError>().having((s) => s.message, 'message', 'Failed to raise'),
      ],
    );
  });

  group('ReplyToQueryEvent', () {
    blocTest<QueryBloc, QueryState>(
      'emits [QueryOperationInProgress, QueryOperationSuccess, QueryDetailLoaded] when reply is added',
      build: () {
        final queryWithReply = tQuery.copyWith(replies: [tReply]);
        when(() => mockReplyToQuery(
              queryId: any(named: 'queryId'),
              replyText: any(named: 'replyText'),
              attachments: any(named: 'attachments'),
            )).thenAnswer((_) async => Right(queryWithReply));
        return bloc;
      },
      act: (bloc) => bloc.add(const ReplyToQueryEvent(
        queryId: 1,
        replyText: 'Test reply',
      )),
      expect: () => [
        isA<QueryOperationInProgress>(),
        isA<QueryOperationSuccess>()
            .having((s) => s.message, 'message', 'Reply added successfully'),
        isA<QueryDetailLoaded>()
            .having((s) => s.query.replies.length, 'replies length', 1),
      ],
    );
  });

  group('CloseQueryEvent', () {
    blocTest<QueryBloc, QueryState>(
      'emits [QueryOperationInProgress, QueryOperationSuccess, QueryDetailLoaded] when query is closed',
      build: () {
        final closedQuery = tQuery.copyWith(status: 'closed');
        when(() => mockCloseQuery(1)).thenAnswer((_) async => Right(closedQuery));
        return bloc;
      },
      act: (bloc) => bloc.add(const CloseQueryEvent(1)),
      expect: () => [
        isA<QueryOperationInProgress>(),
        isA<QueryOperationSuccess>()
            .having((s) => s.message, 'message', 'Query closed successfully'),
        isA<QueryDetailLoaded>()
            .having((s) => s.query.status, 'status', 'closed'),
      ],
    );

    blocTest<QueryBloc, QueryState>(
      'emits [QueryOperationInProgress, QueryError] when close fails',
      build: () {
        when(() => mockCloseQuery(1))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Failed to close')));
        return bloc;
      },
      act: (bloc) => bloc.add(const CloseQueryEvent(1)),
      expect: () => [
        isA<QueryOperationInProgress>(),
        isA<QueryError>().having((s) => s.message, 'message', 'Failed to close'),
      ],
    );
  });

  group('UpdateQueryStatusEvent', () {
    blocTest<QueryBloc, QueryState>(
      'emits [QueryOperationInProgress, QueryOperationSuccess, QueryDetailLoaded] when status is updated',
      build: () {
        final updatedQuery = tQuery.copyWith(status: 'in_progress');
        when(() => mockUpdateQueryStatus(queryId: 1, status: 'in_progress'))
            .thenAnswer((_) async => Right(updatedQuery));
        return bloc;
      },
      act: (bloc) => bloc.add(const UpdateQueryStatusEvent(
        queryId: 1,
        status: 'in_progress',
      )),
      expect: () => [
        isA<QueryOperationInProgress>(),
        isA<QueryOperationSuccess>()
            .having((s) => s.message, 'message', 'Status updated successfully'),
        isA<QueryDetailLoaded>()
            .having((s) => s.query.status, 'status', 'in_progress'),
      ],
    );
  });

  group('AssignQueryEvent', () {
    blocTest<QueryBloc, QueryState>(
      'emits [QueryOperationInProgress, QueryOperationSuccess, QueryDetailLoaded] when query is assigned',
      build: () {
        final assignedQuery = tQuery.copyWith(assignedTo: 2, assignedToName: 'New User');
        when(() => mockAssignQuery(queryId: 1, userId: 2))
            .thenAnswer((_) async => Right(assignedQuery));
        return bloc;
      },
      act: (bloc) => bloc.add(const AssignQueryEvent(queryId: 1, userId: 2)),
      expect: () => [
        isA<QueryOperationInProgress>(),
        isA<QueryOperationSuccess>()
            .having((s) => s.message, 'message', 'Query assigned successfully'),
        isA<QueryDetailLoaded>()
            .having((s) => s.query.assignedTo, 'assignedTo', 2),
      ],
    );
  });

  group('LoadMoreQueries', () {
    blocTest<QueryBloc, QueryState>(
      'loads more queries and appends to existing list',
      seed: () => QueryLoaded(
        queries: tQueryList,
        currentPage: 1,
        hasMore: true,
      ),
      build: () {
        when(() => mockGetQueries(filter: any(named: 'filter'), page: 2, limit: any(named: 'limit')))
            .thenAnswer((_) async => Right([
                  tQuery.copyWith(id: 2, queryText: 'Another query'),
                ]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadMoreQueries()),
      expect: () => [
        isA<QueryLoadingMore>()
            .having((s) => s.currentQueries.length, 'currentQueries length', 1),
        isA<QueryLoaded>()
            .having((s) => s.queries.length, 'queries length', 2)
            .having((s) => s.currentPage, 'currentPage', 2),
      ],
    );

    blocTest<QueryBloc, QueryState>(
      'does not load more when hasMore is false',
      seed: () => QueryLoaded(
        queries: tQueryList,
        currentPage: 1,
        hasMore: false,
      ),
      build: () => bloc,
      act: (bloc) => bloc.add(const LoadMoreQueries()),
      expect: () => [],
    );
  });

  group('LeadQuery entity', () {
    test('should support value equality', () {
      final query1 = LeadQuery(
        id: 1,
        leadId: 1,
        queryText: 'Test',
        status: 'open',
        createdAt: DateTime(2024, 1, 1),
      );

      final query2 = LeadQuery(
        id: 1,
        leadId: 1,
        queryText: 'Test',
        status: 'open',
        createdAt: DateTime(2024, 1, 1),
      );

      expect(query1, query2);
    });

    test('copyWith should create new instance with updated values', () {
      final query = LeadQuery(
        id: 1,
        leadId: 1,
        queryText: 'Original',
        status: 'open',
        createdAt: DateTime(2024, 1, 1),
      );

      final updated = query.copyWith(status: 'closed');

      expect(updated.status, 'closed');
      expect(updated.id, 1);
      expect(updated.queryText, 'Original');
    });

    test('isOpen should return true for open status', () {
      final query = LeadQuery(
        id: 1,
        leadId: 1,
        queryText: 'Test',
        status: 'open',
        createdAt: DateTime(2024, 1, 1),
      );

      expect(query.isOpen, true);
      expect(query.isResolved, false);
    });

    test('isResolved should return true for resolved/closed status', () {
      final resolvedQuery = LeadQuery(
        id: 1,
        leadId: 1,
        queryText: 'Test',
        status: 'resolved',
        createdAt: DateTime(2024, 1, 1),
      );

      final closedQuery = LeadQuery(
        id: 2,
        leadId: 1,
        queryText: 'Test',
        status: 'closed',
        createdAt: DateTime(2024, 1, 1),
      );

      expect(resolvedQuery.isResolved, true);
      expect(closedQuery.isResolved, true);
    });
  });

  group('QueryFilter', () {
    test('toQueryParams should return correct map', () {
      final filter = QueryFilter(
        status: 'open',
        priority: 'high',
        leadId: 1,
        assignedTo: 2,
      );

      final params = filter.toQueryParams();

      expect(params['status'], 'open');
      expect(params['priority'], 'high');
      expect(params['lead_id'], 1);
      expect(params['assigned_to'], 2);
    });

    test('toQueryParams should exclude null values', () {
      const filter = QueryFilter(status: 'open');

      final params = filter.toQueryParams();

      expect(params.containsKey('status'), true);
      expect(params.containsKey('priority'), false);
      expect(params.containsKey('lead_id'), false);
    });
  });
}
