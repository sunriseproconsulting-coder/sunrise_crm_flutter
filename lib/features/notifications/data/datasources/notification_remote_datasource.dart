import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/notification.dart';
import '../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<AppNotificationModel>> getNotifications({
    int page = 1,
    int limit = 20,
    bool? unreadOnly,
  });

  Future<int> getUnreadCount();

  Future<AppNotificationModel> markAsRead(int notificationId);

  Future<void> markAllAsRead();

  Future<void> deleteNotification(int notificationId);

  Future<NotificationSettingsModel> getSettings();

  Future<NotificationSettingsModel> updateSettings(NotificationSettings settings);

  Future<void> registerPushToken(String token);
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final ApiClient apiClient;

  NotificationRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<AppNotificationModel>> getNotifications({
    int page = 1,
    int limit = 20,
    bool? unreadOnly,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (unreadOnly != null) {
        queryParams['unread_only'] = unreadOnly ? 1 : 0;
      }

      final response = await apiClient.get(
        ApiConstants.notifications,
        queryParameters: queryParams,
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        // API returns {notifications: [...], unread_count: N} or just a list
        final rawData = responseData['data'];
        List<dynamic> data;
        if (rawData is List) {
          data = rawData;
        } else if (rawData is Map) {
          data = rawData['notifications'] ?? [];
        } else {
          data = [];
        }
        return data.map((json) => AppNotificationModel.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch notifications',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<int> getUnreadCount() async {
    try {
      final response = await apiClient.get(
        ApiConstants.notifications,
        queryParameters: {'count_only': 1, 'unread_only': 1},
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return responseData['data']?['count'] ?? responseData['count'] ?? 0;
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch unread count',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AppNotificationModel> markAsRead(int notificationId) async {
    try {
      final response = await apiClient.post(
        ApiConstants.notificationMarkRead(notificationId),
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return AppNotificationModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to mark as read',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      final response = await apiClient.post(
        ApiConstants.notificationsReadAll,
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to mark all as read',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteNotification(int notificationId) async {
    try {
      final response = await apiClient.delete(
        '${ApiConstants.notifications}&id=$notificationId',
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to delete notification',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<NotificationSettingsModel> getSettings() async {
    try {
      final response = await apiClient.get(ApiConstants.notificationSettings);

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return NotificationSettingsModel.fromJson(responseData['data'] ?? {});
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch settings',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<NotificationSettingsModel> updateSettings(
      NotificationSettings settings) async {
    try {
      final settingsModel = NotificationSettingsModel.fromEntity(settings);
      final response = await apiClient.post(
        ApiConstants.notificationSettings,
        data: settingsModel.toJson(),
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return NotificationSettingsModel.fromJson(responseData['data'] ?? {});
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to update settings',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> registerPushToken(String token) async {
    try {
      final response = await apiClient.post(
        '${ApiConstants.notifications}&action=register-token',
        data: {'token': token, 'platform': 'flutter'},
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to register push token',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }
}
