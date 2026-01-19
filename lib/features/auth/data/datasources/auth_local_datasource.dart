import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../services/secure_storage_service.dart';
import '../models/user_model.dart';

/// Local data source for authentication (caching)
abstract class AuthLocalDataSource {
  /// Get cached user data
  Future<UserModel?> getCachedUser();

  /// Cache user data
  Future<void> cacheUser(UserModel user);

  /// Clear cached user data
  Future<void> clearCachedUser();

  /// Save auth token
  Future<void> saveToken(String token);

  /// Get auth token
  Future<String?> getToken();

  /// Clear auth token
  Future<void> clearToken();

  /// Check if user is logged in (has valid token)
  Future<bool> isLoggedIn();

  /// Save remember me preference
  Future<void> setRememberMe(bool value);

  /// Get remember me preference
  Future<bool> getRememberMe();

  /// Get saved email for remember me
  Future<String?> getSavedEmail();

  /// Save email for remember me
  Future<void> saveEmail(String email);

  /// Clear saved email
  Future<void> clearSavedEmail();
}

/// Implementation of AuthLocalDataSource
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorageService secureStorage;
  final SharedPreferences sharedPreferences;

  static const String _rememberMeKey = 'REMEMBER_ME';
  static const String _savedEmailKey = 'SAVED_EMAIL';

  AuthLocalDataSourceImpl({
    required this.secureStorage,
    required this.sharedPreferences,
  });

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final jsonString = await secureStorage.getUserData();
      if (jsonString != null && jsonString.isNotEmpty) {
        final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
        return UserModel.fromJson(jsonMap);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      final jsonString = json.encode(user.toJson());
      await secureStorage.saveUserData(jsonString);
      await secureStorage.saveUserId(user.id.toString());
    } catch (e) {
      throw CacheException(message: 'Failed to cache user: $e');
    }
  }

  @override
  Future<void> clearCachedUser() async {
    try {
      await secureStorage.deleteUserData();
      await secureStorage.deleteUserId();
    } catch (e) {
      throw CacheException(message: 'Failed to clear cached user: $e');
    }
  }

  @override
  Future<void> saveToken(String token) async {
    try {
      await secureStorage.saveToken(token);
    } catch (e) {
      throw CacheException(message: 'Failed to save token: $e');
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return await secureStorage.getToken();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> clearToken() async {
    try {
      await secureStorage.clearAuthData();
    } catch (e) {
      throw CacheException(message: 'Failed to clear token: $e');
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> setRememberMe(bool value) async {
    await sharedPreferences.setBool(_rememberMeKey, value);
  }

  @override
  Future<bool> getRememberMe() async {
    return sharedPreferences.getBool(_rememberMeKey) ?? false;
  }

  @override
  Future<String?> getSavedEmail() async {
    return sharedPreferences.getString(_savedEmailKey);
  }

  @override
  Future<void> saveEmail(String email) async {
    await sharedPreferences.setString(_savedEmailKey, email);
  }

  @override
  Future<void> clearSavedEmail() async {
    await sharedPreferences.remove(_savedEmailKey);
  }
}
