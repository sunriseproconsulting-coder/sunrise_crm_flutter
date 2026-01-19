import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants/api_constants.dart';
import '../core/network/auth_interceptor.dart';

/// Secure storage service for sensitive data
/// Implements TokenStorage interface for auth interceptor
class SecureStorageService implements TokenStorage {
  final FlutterSecureStorage _storage;

  // In-memory cache to avoid slow reads from secure storage
  String? _cachedToken;
  String? _cachedRefreshToken;
  bool _tokenLoaded = false;
  bool _refreshTokenLoaded = false;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  /// Expose the underlying FlutterSecureStorage for direct access
  FlutterSecureStorage get storage => _storage;

  /// Pre-load tokens into memory cache (call this at app startup)
  Future<void> initialize() async {
    _cachedToken = await _storage.read(key: StorageKeys.authToken);
    _cachedRefreshToken = await _storage.read(key: StorageKeys.refreshToken);
    _tokenLoaded = true;
    _refreshTokenLoaded = true;
  }

  // ============== TOKEN STORAGE ==============

  @override
  Future<String?> getToken() async {
    // Return cached token if available
    if (_tokenLoaded) {
      return _cachedToken;
    }
    // First access - read from storage and cache
    _cachedToken = await _storage.read(key: StorageKeys.authToken);
    _tokenLoaded = true;
    return _cachedToken;
  }

  @override
  Future<void> saveToken(String token) async {
    _cachedToken = token;
    _tokenLoaded = true;
    await _storage.write(key: StorageKeys.authToken, value: token);
  }

  @override
  Future<void> deleteToken() async {
    _cachedToken = null;
    _tokenLoaded = true;
    await _storage.delete(key: StorageKeys.authToken);
  }

  @override
  Future<String?> getRefreshToken() async {
    // Return cached token if available
    if (_refreshTokenLoaded) {
      return _cachedRefreshToken;
    }
    // First access - read from storage and cache
    _cachedRefreshToken = await _storage.read(key: StorageKeys.refreshToken);
    _refreshTokenLoaded = true;
    return _cachedRefreshToken;
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    _cachedRefreshToken = token;
    _refreshTokenLoaded = true;
    await _storage.write(key: StorageKeys.refreshToken, value: token);
  }

  @override
  Future<void> deleteRefreshToken() async {
    _cachedRefreshToken = null;
    _refreshTokenLoaded = true;
    await _storage.delete(key: StorageKeys.refreshToken);
  }

  // ============== USER DATA ==============

  Future<String?> getUserId() async {
    return await _storage.read(key: StorageKeys.userId);
  }

  Future<void> saveUserId(String userId) async {
    await _storage.write(key: StorageKeys.userId, value: userId);
  }

  Future<void> deleteUserId() async {
    await _storage.delete(key: StorageKeys.userId);
  }

  Future<String?> getUserData() async {
    return await _storage.read(key: StorageKeys.userData);
  }

  Future<void> saveUserData(String userData) async {
    await _storage.write(key: StorageKeys.userData, value: userData);
  }

  Future<void> deleteUserData() async {
    await _storage.delete(key: StorageKeys.userData);
  }

  // ============== BIOMETRIC ==============

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: StorageKeys.biometricEnabled);
    return value == 'true';
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
      key: StorageKeys.biometricEnabled,
      value: enabled.toString(),
    );
  }

  // ============== CLEAR ALL ==============

  Future<void> clearAll() async {
    _cachedToken = null;
    _cachedRefreshToken = null;
    _tokenLoaded = false;
    _refreshTokenLoaded = false;
    await _storage.deleteAll();
  }

  /// Clear only auth-related data (on logout)
  Future<void> clearAuthData() async {
    await deleteToken();
    await deleteRefreshToken();
    await deleteUserId();
    await deleteUserData();
  }
}
