import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// Service for handling biometric authentication
class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _storedEmailKey = 'biometric_email';
  static const String _storedPasswordKey = 'biometric_password';

  /// Check if biometric authentication is available on this device
  Future<bool> isAvailable() async {
    try {
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return canCheckBiometrics && isDeviceSupported;
    } catch (e) {
      if (kDebugMode) {
        print('Biometric availability check failed: $e');
      }
      return false;
    }
  }

  /// Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  /// Check if biometric login is enabled by user
  Future<bool> isEnabled() async {
    final value = await _secureStorage.read(key: _biometricEnabledKey);
    return value == 'true';
  }

  /// Check if we have stored credentials for biometric login
  Future<bool> hasStoredCredentials() async {
    final email = await _secureStorage.read(key: _storedEmailKey);
    final password = await _secureStorage.read(key: _storedPasswordKey);
    return email != null && password != null;
  }

  /// Store credentials for biometric login
  Future<void> storeCredentials(String email, String password) async {
    await _secureStorage.write(key: _storedEmailKey, value: email);
    await _secureStorage.write(key: _storedPasswordKey, value: password);
  }

  /// Get stored credentials
  Future<Map<String, String>?> getStoredCredentials() async {
    final email = await _secureStorage.read(key: _storedEmailKey);
    final password = await _secureStorage.read(key: _storedPasswordKey);

    if (email != null && password != null) {
      return {'email': email, 'password': password};
    }
    return null;
  }

  /// Clear stored credentials
  Future<void> clearCredentials() async {
    await _secureStorage.delete(key: _storedEmailKey);
    await _secureStorage.delete(key: _storedPasswordKey);
  }

  /// Enable biometric login (requires authentication first)
  Future<bool> enable(String email, String password) async {
    try {
      final authenticated = await authenticate(
        reason: 'Authenticate to enable biometric login',
      );

      if (authenticated) {
        await storeCredentials(email, password);
        await _secureStorage.write(key: _biometricEnabledKey, value: 'true');
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Failed to enable biometric: $e');
      }
      return false;
    }
  }

  /// Disable biometric login
  Future<void> disable() async {
    await _secureStorage.write(key: _biometricEnabledKey, value: 'false');
    await clearCredentials();
  }

  /// Authenticate using biometrics
  Future<bool> authenticate({String reason = 'Please authenticate to login'}) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Biometric authentication failed: $e');
      }
      return false;
    }
  }

  /// Perform biometric login - authenticates and returns stored credentials
  Future<Map<String, String>?> authenticateAndGetCredentials() async {
    final isEnabled = await this.isEnabled();
    if (!isEnabled) return null;

    final hasCredentials = await hasStoredCredentials();
    if (!hasCredentials) return null;

    final authenticated = await authenticate();
    if (!authenticated) return null;

    return await getStoredCredentials();
  }
}
