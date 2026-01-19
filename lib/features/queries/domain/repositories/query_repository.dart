import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/query.dart';

abstract class QueryRepository {
  /// Get all queries with optional filters
  Future<Either<Failure, List<LeadQuery>>> getQueries({
    QueryFilter? filter,
    int page = 1,
    int limit = 20,
  });

  /// Get queries for a specific lead
  Future<Either<Failure, List<LeadQuery>>> getQueriesByLead(int leadId);

  /// Get a single query by ID
  Future<Either<Failure, LeadQuery>> getQueryById(int id);

  /// Raise a new query
  Future<Either<Failure, LeadQuery>> raiseQuery({
    required int leadId,
    required String queryText,
    String priority = 'medium',
    String? category,
  });

  /// Reply to a query
  Future<Either<Failure, LeadQuery>> replyToQuery({
    required int queryId,
    required String replyText,
    List<String>? attachments,
  });

  /// Close a query
  Future<Either<Failure, LeadQuery>> closeQuery(int queryId);

  /// Assign query to a user
  Future<Either<Failure, LeadQuery>> assignQuery({
    required int queryId,
    required int userId,
  });

  /// Update query status
  Future<Either<Failure, LeadQuery>> updateQueryStatus({
    required int queryId,
    required String status,
  });
}
