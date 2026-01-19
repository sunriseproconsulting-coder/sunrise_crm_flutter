import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/settings_model.dart';

abstract class SettingsLocalDataSource {
  Future<AppSettingsModel> getSettings();
  Future<void> saveSettings(AppSettingsModel settings);
  Future<bool> isBiometricEnabled();
  Future<void> setBiometricEnabled(bool enabled);
  Future<void> clearAll();
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final FlutterSecureStorage secureStorage;

  static const String _settingsKey = 'app_settings';

  SettingsLocalDataSourceImpl({required this.secureStorage});

  @override
  Future<AppSettingsModel> getSettings() async {
    final jsonString = await secureStorage.read(key: _settingsKey);
    if (jsonString != null) {
      return AppSettingsModel.fromJson(json.decode(jsonString));
    }
    return const AppSettingsModel();
  }

  @override
  Future<void> saveSettings(AppSettingsModel settings) async {
    await secureStorage.write(
      key: _settingsKey,
      value: json.encode(settings.toJson()),
    );
  }

  @override
  Future<bool> isBiometricEnabled() async {
    final value = await secureStorage.read(key: StorageKeys.biometricEnabled);
    return value == 'true';
  }

  @override
  Future<void> setBiometricEnabled(bool enabled) async {
    await secureStorage.write(
      key: StorageKeys.biometricEnabled,
      value: enabled.toString(),
    );
  }

  @override
  Future<void> clearAll() async {
    await secureStorage.deleteAll();
  }
}
