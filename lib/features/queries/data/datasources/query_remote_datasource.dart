import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/query.dart';
import '../models/query_model.dart';

abstract class QueryRemoteDataSource {
  Future<List<LeadQueryModel>> getQueries({
    QueryFilter? filter,
    int page = 1,
    int limit = 20,
  });

  Future<List<LeadQueryModel>> getQueriesByLead(int leadId);

  Future<LeadQueryModel> getQueryById(int id);

  Future<LeadQueryModel> raiseQuery({
    required int leadId,
    required String queryText,
    String priority = 'medium',
    String? category,
  });

  Future<LeadQueryModel> replyToQuery({
    required int queryId,
    required String replyText,
    List<String>? attachments,
  });

  Future<LeadQueryModel> closeQuery(int queryId);

  Future<LeadQueryModel> assignQuery({
    required int queryId,
    required int userId,
  });

  Future<LeadQueryModel> updateQueryStatus({
    required int queryId,
    required String status,
  });
}

class QueryRemoteDataSourceImpl implements QueryRemoteDataSource {
  final ApiClient apiClient;

  QueryRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<LeadQueryModel>> getQueries({
    QueryFilter? filter,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'limit': limit,
        ...?filter?.toQueryParams(),
      };

      final response = await apiClient.get(
        ApiConstants.queries,
        queryParameters: queryParams,
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        final data = responseData['data'];
        // API returns {queries: [...], pagination: {...}}
        final List<dynamic> queries = data is Map ? (data['queries'] ?? []) : (data ?? []);
        return queries.map((json) => LeadQueryModel.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch queries',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<LeadQueryModel>> getQueriesByLead(int leadId) async {
    try {
      final response = await apiClient.get(
        ApiConstants.queries,
        queryParameters: {'lead_id': leadId},
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        final data = responseData['data'];
        // API returns {queries: [...]}
        final List<dynamic> queries = data is Map ? (data['queries'] ?? []) : (data ?? []);
        return queries.map((json) => LeadQueryModel.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch lead queries',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadQueryModel> getQueryById(int id) async {
    try {
      final response = await apiClient.get('${ApiConstants.queries}&id=$id');

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeadQueryModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Query not found',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadQueryModel> raiseQuery({
    required int leadId,
    required String queryText,
    String priority = 'medium',
    String? category,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.queryRaise,
        data: {
          'lead_id': leadId,
          'query_text': queryText,
          'priority': priority,
          if (category != null) 'category': category,
        },
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeadQueryModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to raise query',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadQueryModel> replyToQuery({
    required int queryId,
    required String replyText,
    List<String>? attachments,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.queryReply(queryId),
        data: {
          'reply_text': replyText,
          if (attachments != null) 'attachments': attachments,
        },
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeadQueryModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to reply to query',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadQueryModel> closeQuery(int queryId) async {
    try {
      final response = await apiClient.post(
        ApiConstants.queryClose(queryId),
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeadQueryModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to close query',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadQueryModel> assignQuery({
    required int queryId,
    required int userId,
  }) async {
    try {
      final response = await apiClient.post(
        '${ApiConstants.queries}&action=assign',
        data: {
          'query_id': queryId,
          'user_id': userId,
        },
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeadQueryModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to assign query',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadQueryModel> updateQueryStatus({
    required int queryId,
    required String status,
  }) async {
    try {
      final response = await apiClient.post(
        '${ApiConstants.queries}&action=update-status',
        data: {
          'query_id': queryId,
          'status': status,
        },
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeadQueryModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to update query status',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }
}
