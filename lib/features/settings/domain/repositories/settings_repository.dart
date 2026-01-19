import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/settings.dart';

abstract class SettingsRepository {
  /// Get user profile
  Future<Either<Failure, UserProfile>> getProfile();

  /// Update user profile
  Future<Either<Failure, UserProfile>> updateProfile({
    String? name,
    String? phone,
    String? avatar,
  });

  /// Change password
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Get app settings
  Future<Either<Failure, AppSettings>> getSettings();

  /// Update app settings
  Future<Either<Failure, AppSettings>> updateSettings(AppSettings settings);

  /// Upload avatar
  Future<Either<Failure, String>> uploadAvatar(String filePath);

  /// Check if biometric is available
  Future<Either<Failure, bool>> isBiometricAvailable();

  /// Enable/disable biometric
  Future<Either<Failure, void>> setBiometric(bool enabled);

  /// Clear all local data
  Future<Either<Failure, void>> clearLocalData();
}
