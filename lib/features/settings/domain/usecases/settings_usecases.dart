import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/settings.dart';
import '../repositories/settings_repository.dart';

/// Get profile use case
class GetProfile {
  final SettingsRepository repository;

  GetProfile(this.repository);

  Future<Either<Failure, UserProfile>> call() {
    return repository.getProfile();
  }
}

/// Update profile use case
class UpdateProfile {
  final SettingsRepository repository;

  UpdateProfile(this.repository);

  Future<Either<Failure, UserProfile>> call({
    String? name,
    String? phone,
    String? avatar,
  }) {
    return repository.updateProfile(
      name: name,
      phone: phone,
      avatar: avatar,
    );
  }
}

/// Change password use case
class ChangePassword {
  final SettingsRepository repository;

  ChangePassword(this.repository);

  Future<Either<Failure, void>> call({
    required String currentPassword,
    required String newPassword,
  }) {
    return repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}

/// Get app settings use case
class GetAppSettings {
  final SettingsRepository repository;

  GetAppSettings(this.repository);

  Future<Either<Failure, AppSettings>> call() {
    return repository.getSettings();
  }
}

/// Update app settings use case
class UpdateAppSettings {
  final SettingsRepository repository;

  UpdateAppSettings(this.repository);

  Future<Either<Failure, AppSettings>> call(AppSettings settings) {
    return repository.updateSettings(settings);
  }
}

/// Upload avatar use case
class UploadAvatar {
  final SettingsRepository repository;

  UploadAvatar(this.repository);

  Future<Either<Failure, String>> call(String filePath) {
    return repository.uploadAvatar(filePath);
  }
}

/// Check biometric availability use case
class CheckBiometricAvailability {
  final SettingsRepository repository;

  CheckBiometricAvailability(this.repository);

  Future<Either<Failure, bool>> call() {
    return repository.isBiometricAvailable();
  }
}

/// Set biometric use case
class SetBiometric {
  final SettingsRepository repository;

  SetBiometric(this.repository);

  Future<Either<Failure, void>> call(bool enabled) {
    return repository.setBiometric(enabled);
  }
}

/// Clear local data use case
class ClearLocalData {
  final SettingsRepository repository;

  ClearLocalData(this.repository);

  Future<Either<Failure, void>> call() {
    return repository.clearLocalData();
  }
}
