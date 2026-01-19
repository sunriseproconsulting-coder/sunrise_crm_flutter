import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/dashboard_models.dart';

/// Remote data source for dashboard
abstract class DashboardRemoteDataSource {
  /// Get dashboard statistics from API
  Future<DashboardStatsModel> getStats();

  /// Get recent activities from API
  Future<List<RecentActivityModel>> getRecentActivities({
    int limit = 20,
    int offset = 0,
  });
}

/// Implementation of DashboardRemoteDataSource
class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiClient apiClient;

  DashboardRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<DashboardStatsModel> getStats() async {
    try {
      final response = await apiClient.get(ApiConstants.dashboardStats);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get dashboard stats',
          statusCode: response.statusCode,
        );
      }

      final statsData = data['data'] ?? data;
      return DashboardStatsModel.fromJson(statsData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<RecentActivityModel>> getRecentActivities({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await apiClient.get(
        ApiConstants.dashboardRecent,
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get recent activities',
          statusCode: response.statusCode,
        );
      }

      final activitiesData = data['data'] ?? [];
      if (activitiesData is List) {
        return activitiesData
            .map((e) => RecentActivityModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
