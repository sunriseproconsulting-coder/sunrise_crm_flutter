import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/query.dart';
import '../repositories/query_repository.dart';

/// Get queries use case
class GetQueries {
  final QueryRepository repository;

  GetQueries(this.repository);

  Future<Either<Failure, List<LeadQuery>>> call({
    QueryFilter? filter,
    int page = 1,
    int limit = 20,
  }) {
    return repository.getQueries(filter: filter, page: page, limit: limit);
  }
}

/// Get queries by lead use case
class GetQueriesByLead {
  final QueryRepository repository;

  GetQueriesByLead(this.repository);

  Future<Either<Failure, List<LeadQuery>>> call(int leadId) {
    return repository.getQueriesByLead(leadId);
  }
}

/// Get query by ID use case
class GetQueryById {
  final QueryRepository repository;

  GetQueryById(this.repository);

  Future<Either<Failure, LeadQuery>> call(int id) {
    return repository.getQueryById(id);
  }
}

/// Raise query use case
class RaiseQuery {
  final QueryRepository repository;

  RaiseQuery(this.repository);

  Future<Either<Failure, LeadQuery>> call({
    required int leadId,
    required String queryText,
    String priority = 'medium',
    String? category,
  }) {
    return repository.raiseQuery(
      leadId: leadId,
      queryText: queryText,
      priority: priority,
      category: category,
    );
  }
}

/// Reply to query use case
class ReplyToQuery {
  final QueryRepository repository;

  ReplyToQuery(this.repository);

  Future<Either<Failure, LeadQuery>> call({
    required int queryId,
    required String replyText,
    List<String>? attachments,
  }) {
    return repository.replyToQuery(
      queryId: queryId,
      replyText: replyText,
      attachments: attachments,
    );
  }
}

/// Close query use case
class CloseQuery {
  final QueryRepository repository;

  CloseQuery(this.repository);

  Future<Either<Failure, LeadQuery>> call(int queryId) {
    return repository.closeQuery(queryId);
  }
}

/// Assign query use case
class AssignQuery {
  final QueryRepository repository;

  AssignQuery(this.repository);

  Future<Either<Failure, LeadQuery>> call({
    required int queryId,
    required int userId,
  }) {
    return repository.assignQuery(queryId: queryId, userId: userId);
  }
}

/// Update query status use case
class UpdateQueryStatus {
  final QueryRepository repository;

  UpdateQueryStatus(this.repository);

  Future<Either<Failure, LeadQuery>> call({
    required int queryId,
    required String status,
  }) {
    return repository.updateQueryStatus(queryId: queryId, status: status);
  }
}
