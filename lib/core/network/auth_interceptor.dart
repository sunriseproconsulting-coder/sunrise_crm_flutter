import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';

/// Token storage interface - will be implemented by SecureStorage
abstract class TokenStorage {
  Future<String?> getToken();
  Future<void> saveToken(String token);
  Future<void> deleteToken();
  Future<String?> getRefreshToken();
  Future<void> saveRefreshToken(String token);
  Future<void> deleteRefreshToken();
}

/// Callback for when token refresh fails and user needs to re-login
typedef OnAuthenticationFailed = void Function();

/// Auth Interceptor for JWT token handling
///
/// Features:
/// - Adds Bearer token to all requests
/// - Handles X-New-Token header for token refresh
/// - Handles 401 errors and triggers re-authentication
class AuthInterceptor extends Interceptor {
  final TokenStorage _tokenStorage;
  final OnAuthenticationFailed? onAuthenticationFailed;

  bool _isRefreshing = false;

  AuthInterceptor({
    required TokenStorage tokenStorage,
    this.onAuthenticationFailed,
  }) : _tokenStorage = tokenStorage;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth for login/register endpoints
    final skipAuthPaths = [
      ApiConstants.login,
      ApiConstants.register,
      ApiConstants.forgotPassword,
      ApiConstants.resetPassword,
      ApiConstants.health,
    ];

    final shouldSkipAuth = skipAuthPaths.any(
      (path) => options.path.contains(path),
    );

    if (!shouldSkipAuth) {
      final token = await _tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    // Check for new token in response headers
    // The PHP API sends refreshed tokens via X-New-Token header
    final newToken = response.headers.value('X-New-Token') ??
        response.headers.value('x-new-token');

    if (newToken != null && newToken.isNotEmpty) {
      if (kDebugMode) {
        print('🔄 Token refreshed via X-New-Token header');
      }
      await _tokenStorage.saveToken(newToken);
    }

    // Also check response body for token (some APIs include it there)
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final bodyToken = data['token'] ?? data['access_token'];
      if (bodyToken != null && bodyToken is String && bodyToken.isNotEmpty) {
        // Only save if this is an auth response
        if (response.requestOptions.path.contains('auth')) {
          await _tokenStorage.saveToken(bodyToken);
        }
      }
    }

    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Handle 401 Unauthorized
    if (err.response?.statusCode == 401) {
      if (kDebugMode) {
        print('⚠️ 401 Unauthorized - Session expired');
      }

      // Clear stored tokens
      await _tokenStorage.deleteToken();
      await _tokenStorage.deleteRefreshToken();

      // Notify the app to redirect to login
      onAuthenticationFailed?.call();
    }

    handler.next(err);
  }

  /// Manually refresh token (if needed)
  Future<bool> refreshToken() async {
    if (_isRefreshing) return false;

    _isRefreshing = true;
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null) return false;

      // Create a new Dio instance to avoid interceptor loop
      final dio = Dio(BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $refreshToken',
        },
      ));

      final response = await dio.post(ApiConstants.refreshToken);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final newToken = data['token'] ?? data['access_token'];

        if (newToken != null) {
          await _tokenStorage.saveToken(newToken);
          return true;
        }
      }

      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Token refresh failed: $e');
      }
      return false;
    } finally {
      _isRefreshing = false;
    }
  }
}
