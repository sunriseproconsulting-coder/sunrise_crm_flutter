import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/activity.dart';
import '../models/activity_model.dart';

/// Remote data source for activities
abstract class ActivityRemoteDataSource {
  /// Get paginated activities
  Future<List<ActivityModel>> getActivities({
    required int page,
    int limit = 20,
    ActivityFilter? filter,
  });

  /// Get activity by ID
  Future<ActivityModel> getActivityById(int id);

  /// Get activities for a specific lead
  Future<List<ActivityModel>> getLeadActivities(int leadId);

  /// Log an activity
  Future<ActivityModel> logActivity(Map<String, dynamic> data);

  /// Delete an activity
  Future<void> deleteActivity(int id);

  /// Get today's activities
  Future<List<ActivityModel>> getTodayActivities();

  /// Get activity statistics
  Future<Map<String, int>> getActivityStats({
    DateTime? startDate,
    DateTime? endDate,
  });
}

/// Implementation of ActivityRemoteDataSource
class ActivityRemoteDataSourceImpl implements ActivityRemoteDataSource {
  final ApiClient apiClient;

  ActivityRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<ActivityModel>> getActivities({
    required int page,
    int limit = 20,
    ActivityFilter? filter,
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
        ApiConstants.activities,
        queryParameters: queryParams,
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get activities',
          statusCode: response.statusCode,
        );
      }

      final activitiesData = data['data'] ?? [];
      if (activitiesData is List) {
        return activitiesData
            .map((e) => ActivityModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      // Handle paginated response
      if (activitiesData is Map && activitiesData['items'] != null) {
        return (activitiesData['items'] as List)
            .map((e) => ActivityModel.fromJson(e as Map<String, dynamic>))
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
  Future<ActivityModel> getActivityById(int id) async {
    try {
      final response = await apiClient.get('${ApiConstants.activities}/$id');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get activity',
          statusCode: response.statusCode,
        );
      }

      final activityData = data['data'] ?? data;
      return ActivityModel.fromJson(activityData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<ActivityModel>> getLeadActivities(int leadId) async {
    try {
      final response = await apiClient.get(
        ApiConstants.activities,
        queryParameters: {'lead_id': leadId, 'limit': 100},
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get lead activities',
          statusCode: response.statusCode,
        );
      }

      final activitiesData = data['data'] ?? [];
      if (activitiesData is List) {
        return activitiesData
            .map((e) => ActivityModel.fromJson(e as Map<String, dynamic>))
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
  Future<ActivityModel> logActivity(Map<String, dynamic> data) async {
    try {
      final response = await apiClient.post(
        ApiConstants.activityCreate,
        data: data,
      );

      final responseData = response.data as Map<String, dynamic>;

      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to log activity',
          statusCode: response.statusCode,
        );
      }

      final activityData = responseData['data'] ?? responseData;
      return ActivityModel.fromJson(activityData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteActivity(int id) async {
    try {
      final response = await apiClient.delete('${ApiConstants.activities}/$id');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to delete activity',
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
  Future<List<ActivityModel>> getTodayActivities() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);

      final response = await apiClient.get(
        ApiConstants.activities,
        queryParameters: {
          'start_date': startOfDay.toIso8601String(),
          'limit': 100,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get today activities',
          statusCode: response.statusCode,
        );
      }

      final activitiesData = data['data'] ?? [];
      if (activitiesData is List) {
        return activitiesData
            .map((e) => ActivityModel.fromJson(e as Map<String, dynamic>))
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
  Future<Map<String, int>> getActivityStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String();
      }

      final response = await apiClient.get(
        '${ApiConstants.activities}/stats',
        queryParameters: queryParams,
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get activity stats',
          statusCode: response.statusCode,
        );
      }

      final statsData = data['data'] ?? {};
      if (statsData is Map) {
        return statsData.map((key, value) => MapEntry(key.toString(), _parseInt(value)));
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
