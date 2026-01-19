import 'package:equatable/equatable.dart';

import '../../domain/entities/settings.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class ProfileLoaded extends SettingsState {
  final UserProfile profile;

  const ProfileLoaded({required this.profile});

  @override
  List<Object?> get props => [profile];
}

class AppSettingsLoaded extends SettingsState {
  final AppSettings settings;
  final bool biometricAvailable;

  const AppSettingsLoaded({
    required this.settings,
    this.biometricAvailable = false,
  });

  @override
  List<Object?> get props => [settings, biometricAvailable];
}

class SettingsOperationInProgress extends SettingsState {}

class SettingsOperationSuccess extends SettingsState {
  final String message;

  const SettingsOperationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class AvatarUploaded extends SettingsState {
  final String avatarUrl;

  const AvatarUploaded({required this.avatarUrl});

  @override
  List<Object?> get props => [avatarUrl];
}

class BiometricAvailabilityChecked extends SettingsState {
  final bool isAvailable;

  const BiometricAvailabilityChecked({required this.isAvailable});

  @override
  List<Object?> get props => [isAvailable];
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError({required this.message});

  @override
  List<Object?> get props => [message];
}
