import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/settings_model.dart';

abstract class SettingsRemoteDataSource {
  Future<UserProfileModel> getProfile();

  Future<UserProfileModel> updateProfile({
    String? name,
    String? phone,
    String? avatar,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<String> uploadAvatar(String filePath);
}

class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  final ApiClient apiClient;

  SettingsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<UserProfileModel> getProfile() async {
    try {
      final response = await apiClient.get(ApiConstants.me);

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return UserProfileModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch profile',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserProfileModel> updateProfile({
    String? name,
    String? phone,
    String? avatar,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (phone != null) data['phone'] = phone;
      if (avatar != null) data['avatar'] = avatar;

      final response = await apiClient.post(
        '${ApiConstants.me}&action=update',
        data: data,
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return UserProfileModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to update profile',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await apiClient.post(
        '${ApiConstants.me}&action=change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] != true) {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to change password',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<String> uploadAvatar(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(filePath, filename: 'avatar.jpg'),
      });

      final response = await apiClient.uploadFile(
        ApiConstants.uploadImage,
        formData: formData,
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return responseData['data']['url'] ?? responseData['url'];
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to upload avatar',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }
}
