import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/settings_usecases.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final GetProfile getProfile;
  final UpdateProfile updateProfile;
  final ChangePassword changePassword;
  final GetAppSettings getAppSettings;
  final UpdateAppSettings updateAppSettings;
  final UploadAvatar uploadAvatar;
  final CheckBiometricAvailability checkBiometricAvailability;
  final SetBiometric setBiometric;
  final ClearLocalData clearLocalData;

  bool _biometricAvailable = false;

  SettingsBloc({
    required this.getProfile,
    required this.updateProfile,
    required this.changePassword,
    required this.getAppSettings,
    required this.updateAppSettings,
    required this.uploadAvatar,
    required this.checkBiometricAvailability,
    required this.setBiometric,
    required this.clearLocalData,
  }) : super(SettingsInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<ChangePasswordEvent>(_onChangePassword);
    on<LoadAppSettings>(_onLoadAppSettings);
    on<UpdateAppSettingsEvent>(_onUpdateAppSettings);
    on<UploadAvatarEvent>(_onUploadAvatar);
    on<CheckBiometricAvailabilityEvent>(_onCheckBiometricAvailability);
    on<SetBiometricEvent>(_onSetBiometric);
    on<ClearLocalDataEvent>(_onClearLocalData);
  }

  Future<void> _onLoadProfile(
    LoadProfile event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());

    final result = await getProfile();

    result.fold(
      (failure) => emit(SettingsError(message: failure.message)),
      (profile) => emit(ProfileLoaded(profile: profile)),
    );
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsOperationInProgress());

    final result = await updateProfile(
      name: event.name,
      phone: event.phone,
      avatar: event.avatar,
    );

    result.fold(
      (failure) => emit(SettingsError(message: failure.message)),
      (profile) {
        emit(const SettingsOperationSuccess(
            message: 'Profile updated successfully'));
        emit(ProfileLoaded(profile: profile));
      },
    );
  }

  Future<void> _onChangePassword(
    ChangePasswordEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsOperationInProgress());

    final result = await changePassword(
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
    );

    result.fold(
      (failure) => emit(SettingsError(message: failure.message)),
      (_) => emit(const SettingsOperationSuccess(
          message: 'Password changed successfully')),
    );
  }

  Future<void> _onLoadAppSettings(
    LoadAppSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());

    // Check biometric availability first
    final biometricResult = await checkBiometricAvailability();
    biometricResult.fold(
      (_) => _biometricAvailable = false,
      (available) => _biometricAvailable = available,
    );

    final result = await getAppSettings();

    result.fold(
      (failure) => emit(SettingsError(message: failure.message)),
      (settings) => emit(AppSettingsLoaded(
        settings: settings,
        biometricAvailable: _biometricAvailable,
      )),
    );
  }

  Future<void> _onUpdateAppSettings(
    UpdateAppSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsOperationInProgress());

    final result = await updateAppSettings(event.settings);

    result.fold(
      (failure) => emit(SettingsError(message: failure.message)),
      (settings) {
        emit(const SettingsOperationSuccess(
            message: 'Settings updated successfully'));
        emit(AppSettingsLoaded(
          settings: settings,
          biometricAvailable: _biometricAvailable,
        ));
      },
    );
  }

  Future<void> _onUploadAvatar(
    UploadAvatarEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsOperationInProgress());

    final result = await uploadAvatar(event.filePath);

    result.fold(
      (failure) => emit(SettingsError(message: failure.message)),
      (avatarUrl) {
        emit(AvatarUploaded(avatarUrl: avatarUrl));
        add(const LoadProfile());
      },
    );
  }

  Future<void> _onCheckBiometricAvailability(
    CheckBiometricAvailabilityEvent event,
    Emitter<SettingsState> emit,
  ) async {
    final result = await checkBiometricAvailability();

    result.fold(
      (failure) => emit(const BiometricAvailabilityChecked(isAvailable: false)),
      (available) {
        _biometricAvailable = available;
        emit(BiometricAvailabilityChecked(isAvailable: available));
      },
    );
  }

  Future<void> _onSetBiometric(
    SetBiometricEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsOperationInProgress());

    final result = await setBiometric(event.enabled);

    result.fold(
      (failure) => emit(SettingsError(message: failure.message)),
      (_) {
        final message =
            event.enabled ? 'Biometric enabled' : 'Biometric disabled';
        emit(SettingsOperationSuccess(message: message));
        add(const LoadAppSettings());
      },
    );
  }

  Future<void> _onClearLocalData(
    ClearLocalDataEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsOperationInProgress());

    final result = await clearLocalData();

    result.fold(
      (failure) => emit(SettingsError(message: failure.message)),
      (_) => emit(
          const SettingsOperationSuccess(message: 'Local data cleared')),
    );
  }
}
