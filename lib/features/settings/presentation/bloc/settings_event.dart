import 'package:equatable/equatable.dart';

import '../../domain/entities/settings.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfile extends SettingsEvent {
  const LoadProfile();
}

class UpdateProfileEvent extends SettingsEvent {
  final String? name;
  final String? phone;
  final String? avatar;

  const UpdateProfileEvent({
    this.name,
    this.phone,
    this.avatar,
  });

  @override
  List<Object?> get props => [name, phone, avatar];
}

class ChangePasswordEvent extends SettingsEvent {
  final String currentPassword;
  final String newPassword;

  const ChangePasswordEvent({
    required this.currentPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class LoadAppSettings extends SettingsEvent {
  const LoadAppSettings();
}

class UpdateAppSettingsEvent extends SettingsEvent {
  final AppSettings settings;

  const UpdateAppSettingsEvent(this.settings);

  @override
  List<Object?> get props => [settings];
}

class UploadAvatarEvent extends SettingsEvent {
  final String filePath;

  const UploadAvatarEvent(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class CheckBiometricAvailabilityEvent extends SettingsEvent {
  const CheckBiometricAvailabilityEvent();
}

class SetBiometricEvent extends SettingsEvent {
  final bool enabled;

  const SetBiometricEvent(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class ClearLocalDataEvent extends SettingsEvent {
  const ClearLocalDataEvent();
}
