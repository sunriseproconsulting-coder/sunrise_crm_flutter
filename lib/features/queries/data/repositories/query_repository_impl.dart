import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/query.dart';
import '../../domain/repositories/query_repository.dart';
import '../datasources/query_remote_datasource.dart';

class QueryRepositoryImpl implements QueryRepository {
  final QueryRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  QueryRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<LeadQuery>>> getQueries({
    QueryFilter? filter,
    int page = 1,
    int limit = 20,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final queries = await remoteDataSource.getQueries(
          filter: filter,
          page: page,
          limit: limit,
        );
        return Right(queries);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<LeadQuery>>> getQueriesByLead(int leadId) async {
    if (await networkInfo.isConnected) {
      try {
        final queries = await remoteDataSource.getQueriesByLead(leadId);
        return Right(queries);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, LeadQuery>> getQueryById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final query = await remoteDataSource.getQueryById(id);
        return Right(query);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, LeadQuery>> raiseQuery({
    required int leadId,
    required String queryText,
    String priority = 'medium',
    String? category,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final query = await remoteDataSource.raiseQuery(
          leadId: leadId,
          queryText: queryText,
          priority: priority,
          category: category,
        );
        return Right(query);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, LeadQuery>> replyToQuery({
    required int queryId,
    required String replyText,
    List<String>? attachments,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final query = await remoteDataSource.replyToQuery(
          queryId: queryId,
          replyText: replyText,
          attachments: attachments,
        );
        return Right(query);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, LeadQuery>> closeQuery(int queryId) async {
    if (await networkInfo.isConnected) {
      try {
        final query = await remoteDataSource.closeQuery(queryId);
        return Right(query);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, LeadQuery>> assignQuery({
    required int queryId,
    required int userId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final query = await remoteDataSource.assignQuery(
          queryId: queryId,
          userId: userId,
        );
        return Right(query);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, LeadQuery>> updateQueryStatus({
    required int queryId,
    required String status,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final query = await remoteDataSource.updateQueryStatus(
          queryId: queryId,
          status: status,
        );
        return Right(query);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
