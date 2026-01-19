import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/followup.dart';
import '../models/followup_model.dart';

/// Remote data source for follow-ups
abstract class FollowupRemoteDataSource {
  /// Get paginated follow-ups
  Future<List<FollowupModel>> getFollowups({
    required int page,
    int limit = 20,
    FollowupFilter? filter,
  });

  /// Get follow-up by ID
  Future<FollowupModel> getFollowupById(int id);

  /// Get today's follow-ups
  Future<List<FollowupModel>> getTodayFollowups();

  /// Get overdue follow-ups
  Future<List<FollowupModel>> getOverdueFollowups();

  /// Get upcoming follow-ups
  Future<List<FollowupModel>> getUpcomingFollowups();

  /// Get lead follow-ups
  Future<List<FollowupModel>> getLeadFollowups(int leadId);

  /// Create a follow-up
  Future<FollowupModel> createFollowup(Map<String, dynamic> data);

  /// Update a follow-up
  Future<FollowupModel> updateFollowup(int id, Map<String, dynamic> data);

  /// Complete a follow-up
  Future<FollowupModel> completeFollowup(int id, String? completionNotes);

  /// Cancel a follow-up
  Future<FollowupModel> cancelFollowup(int id);

  /// Snooze a follow-up
  Future<FollowupModel> snoozeFollowup(int id, DateTime snoozeUntil);

  /// Delete a follow-up
  Future<void> deleteFollowup(int id);

  /// Get follow-up counts
  Future<Map<String, int>> getFollowupCounts();
}

/// Implementation of FollowupRemoteDataSource
class FollowupRemoteDataSourceImpl implements FollowupRemoteDataSource {
  final ApiClient apiClient;

  FollowupRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<FollowupModel>> getFollowups({
    required int page,
    int limit = 20,
    FollowupFilter? filter,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (filter != null) {
        queryParams.addAll(filter.toQueryParams());
      }

      final response = await apiClient.get(
        ApiConstants.followups,
        queryParameters: queryParams,
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get follow-ups',
          statusCode: response.statusCode,
        );
      }

      final followupsData = data['data'] ?? [];
      if (followupsData is List) {
        return followupsData
            .map((e) => FollowupModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      if (followupsData is Map && followupsData['items'] != null) {
        return (followupsData['items'] as List)
            .map((e) => FollowupModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<FollowupModel> getFollowupById(int id) async {
    try {
      final response = await apiClient.get('${ApiConstants.followups}/$id');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get follow-up',
          statusCode: response.statusCode,
        );
      }

      final followupData = data['data'] ?? data;
      return FollowupModel.fromJson(followupData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<FollowupModel>> getTodayFollowups() async {
    try {
      final response = await apiClient.get(ApiConstants.followupsToday);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get today follow-ups',
          statusCode: response.statusCode,
        );
      }

      final followupsData = data['data'] ?? [];
      if (followupsData is List) {
        return followupsData
            .map((e) => FollowupModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<FollowupModel>> getOverdueFollowups() async {
    try {
      final response = await apiClient.get(ApiConstants.followupsOverdue);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get overdue follow-ups',
          statusCode: response.statusCode,
        );
      }

      final followupsData = data['data'] ?? [];
      if (followupsData is List) {
        return followupsData
            .map((e) => FollowupModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<FollowupModel>> getUpcomingFollowups() async {
    try {
      final response = await apiClient.get(ApiConstants.followupsUpcoming);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get upcoming follow-ups',
          statusCode: response.statusCode,
        );
      }

      final followupsData = data['data'] ?? [];
      if (followupsData is List) {
        return followupsData
            .map((e) => FollowupModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<FollowupModel>> getLeadFollowups(int leadId) async {
    try {
      final response = await apiClient.get(
        ApiConstants.followups,
        queryParameters: {'lead_id': leadId, 'limit': 100},
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get lead follow-ups',
          statusCode: response.statusCode,
        );
      }

      final followupsData = data['data'] ?? [];
      if (followupsData is List) {
        return followupsData
            .map((e) => FollowupModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<FollowupModel> createFollowup(Map<String, dynamic> data) async {
    try {
      final response = await apiClient.post(
        ApiConstants.followupCreate,
        data: data,
      );

      final responseData = response.data as Map<String, dynamic>;

      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to create follow-up',
          statusCode: response.statusCode,
        );
      }

      final followupData = responseData['data'] ?? responseData;
      return FollowupModel.fromJson(followupData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<FollowupModel> updateFollowup(int id, Map<String, dynamic> data) async {
    try {
      final response = await apiClient.put(
        '${ApiConstants.followups}/$id',
        data: data,
      );

      final responseData = response.data as Map<String, dynamic>;

      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to update follow-up',
          statusCode: response.statusCode,
        );
      }

      final followupData = responseData['data'] ?? responseData;
      return FollowupModel.fromJson(followupData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<FollowupModel> completeFollowup(int id, String? completionNotes) async {
    try {
      final response = await apiClient.post(
        '${ApiConstants.followups}/$id/complete',
        data: completionNotes != null ? {'completion_notes': completionNotes} : null,
      );

      final responseData = response.data as Map<String, dynamic>;

      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to complete follow-up',
          statusCode: response.statusCode,
        );
      }

      final followupData = responseData['data'] ?? responseData;
      return FollowupModel.fromJson(followupData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<FollowupModel> cancelFollowup(int id) async {
    try {
      final response = await apiClient.post(
        '${ApiConstants.followups}/$id/cancel',
      );

      final responseData = response.data as Map<String, dynamic>;

      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to cancel follow-up',
          statusCode: response.statusCode,
        );
      }

      final followupData = responseData['data'] ?? responseData;
      return FollowupModel.fromJson(followupData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<FollowupModel> snoozeFollowup(int id, DateTime snoozeUntil) async {
    try {
      final response = await apiClient.post(
        '${ApiConstants.followups}/$id/snooze',
        data: {'snooze_until': snoozeUntil.toIso8601String()},
      );

      final responseData = response.data as Map<String, dynamic>;

      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to snooze follow-up',
          statusCode: response.statusCode,
        );
      }

      final followupData = responseData['data'] ?? responseData;
      return FollowupModel.fromJson(followupData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteFollowup(int id) async {
    try {
      final response = await apiClient.delete('${ApiConstants.followups}/$id');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to delete follow-up',
          statusCode: response.statusCode,
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<Map<String, int>> getFollowupCounts() async {
    try {
      final response = await apiClient.get('${ApiConstants.followups}/counts');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get follow-up counts',
          statusCode: response.statusCode,
        );
      }

      final countsData = data['data'] ?? {};
      if (countsData is Map) {
        return countsData.map((key, value) => MapEntry(key.toString(), _parseInt(value)));
      }

      return {};
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
