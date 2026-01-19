import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/settings/domain/entities/settings.dart';
import 'package:sunrise_crm/features/settings/domain/usecases/settings_usecases.dart';
import 'package:sunrise_crm/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:sunrise_crm/features/settings/presentation/bloc/settings_event.dart';
import 'package:sunrise_crm/features/settings/presentation/bloc/settings_state.dart';

class MockGetProfile extends Mock implements GetProfile {}

class MockUpdateProfile extends Mock implements UpdateProfile {}

class MockChangePassword extends Mock implements ChangePassword {}

class MockGetAppSettings extends Mock implements GetAppSettings {}

class MockUpdateAppSettings extends Mock implements UpdateAppSettings {}

class MockUploadAvatar extends Mock implements UploadAvatar {}

class MockCheckBiometricAvailability extends Mock
    implements CheckBiometricAvailability {}

class MockSetBiometric extends Mock implements SetBiometric {}

class MockClearLocalData extends Mock implements ClearLocalData {}

void main() {
  late SettingsBloc bloc;
  late MockGetProfile mockGetProfile;
  late MockUpdateProfile mockUpdateProfile;
  late MockChangePassword mockChangePassword;
  late MockGetAppSettings mockGetAppSettings;
  late MockUpdateAppSettings mockUpdateAppSettings;
  late MockUploadAvatar mockUploadAvatar;
  late MockCheckBiometricAvailability mockCheckBiometric;
  late MockSetBiometric mockSetBiometric;
  late MockClearLocalData mockClearLocalData;

  setUp(() {
    mockGetProfile = MockGetProfile();
    mockUpdateProfile = MockUpdateProfile();
    mockChangePassword = MockChangePassword();
    mockGetAppSettings = MockGetAppSettings();
    mockUpdateAppSettings = MockUpdateAppSettings();
    mockUploadAvatar = MockUploadAvatar();
    mockCheckBiometric = MockCheckBiometricAvailability();
    mockSetBiometric = MockSetBiometric();
    mockClearLocalData = MockClearLocalData();

    bloc = SettingsBloc(
      getProfile: mockGetProfile,
      updateProfile: mockUpdateProfile,
      changePassword: mockChangePassword,
      getAppSettings: mockGetAppSettings,
      updateAppSettings: mockUpdateAppSettings,
      uploadAvatar: mockUploadAvatar,
      checkBiometricAvailability: mockCheckBiometric,
      setBiometric: mockSetBiometric,
      clearLocalData: mockClearLocalData,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final tProfile = UserProfile(
    id: 1,
    name: 'Test User',
    email: 'test@example.com',
    phone: '1234567890',
    role: 'LEVEL1',
    isActive: true,
    createdAt: DateTime(2024, 1, 1),
  );

  const tSettings = AppSettings(
    themeMode: 'system',
    language: 'en',
    biometricEnabled: false,
    autoSync: true,
    syncInterval: 15,
    offlineMode: false,
  );

  test('initial state should be SettingsInitial', () {
    expect(bloc.state, isA<SettingsInitial>());
  });

  group('LoadProfile', () {
    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsLoading, ProfileLoaded] when profile is fetched successfully',
      build: () {
        when(() => mockGetProfile()).thenAnswer((_) async => Right(tProfile));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadProfile()),
      expect: () => [
        isA<SettingsLoading>(),
        isA<ProfileLoaded>()
            .having((s) => s.profile.name, 'name', 'Test User')
            .having((s) => s.profile.email, 'email', 'test@example.com'),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsLoading, SettingsError] when fetch fails',
      build: () {
        when(() => mockGetProfile())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Server error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadProfile()),
      expect: () => [
        isA<SettingsLoading>(),
        isA<SettingsError>().having((s) => s.message, 'message', 'Server error'),
      ],
    );
  });

  group('UpdateProfileEvent', () {
    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsOperationInProgress, SettingsOperationSuccess, ProfileLoaded] when profile is updated',
      build: () {
        final updatedProfile = tProfile.copyWith(name: 'Updated Name');
        when(() => mockUpdateProfile(
              name: any(named: 'name'),
              phone: any(named: 'phone'),
              avatar: any(named: 'avatar'),
            )).thenAnswer((_) async => Right(updatedProfile));
        return bloc;
      },
      act: (bloc) => bloc.add(const UpdateProfileEvent(name: 'Updated Name')),
      expect: () => [
        isA<SettingsOperationInProgress>(),
        isA<SettingsOperationSuccess>()
            .having((s) => s.message, 'message', 'Profile updated successfully'),
        isA<ProfileLoaded>().having((s) => s.profile.name, 'name', 'Updated Name'),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsOperationInProgress, SettingsError] when update fails',
      build: () {
        when(() => mockUpdateProfile(
              name: any(named: 'name'),
              phone: any(named: 'phone'),
              avatar: any(named: 'avatar'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Update failed')));
        return bloc;
      },
      act: (bloc) => bloc.add(const UpdateProfileEvent(name: 'New Name')),
      expect: () => [
        isA<SettingsOperationInProgress>(),
        isA<SettingsError>().having((s) => s.message, 'message', 'Update failed'),
      ],
    );
  });

  group('ChangePasswordEvent', () {
    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsOperationInProgress, SettingsOperationSuccess] when password is changed',
      build: () {
        when(() => mockChangePassword(
              currentPassword: any(named: 'currentPassword'),
              newPassword: any(named: 'newPassword'),
            )).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const ChangePasswordEvent(
        currentPassword: 'old123',
        newPassword: 'new123456',
      )),
      expect: () => [
        isA<SettingsOperationInProgress>(),
        isA<SettingsOperationSuccess>()
            .having((s) => s.message, 'message', 'Password changed successfully'),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsOperationInProgress, SettingsError] when password change fails',
      build: () {
        when(() => mockChangePassword(
              currentPassword: any(named: 'currentPassword'),
              newPassword: any(named: 'newPassword'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Wrong password')));
        return bloc;
      },
      act: (bloc) => bloc.add(const ChangePasswordEvent(
        currentPassword: 'wrong',
        newPassword: 'new123456',
      )),
      expect: () => [
        isA<SettingsOperationInProgress>(),
        isA<SettingsError>().having((s) => s.message, 'message', 'Wrong password'),
      ],
    );
  });

  group('LoadAppSettings', () {
    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsLoading, AppSettingsLoaded] when settings are fetched',
      build: () {
        when(() => mockCheckBiometric()).thenAnswer((_) async => const Right(true));
        when(() => mockGetAppSettings()).thenAnswer((_) async => const Right(tSettings));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadAppSettings()),
      expect: () => [
        isA<SettingsLoading>(),
        isA<AppSettingsLoaded>()
            .having((s) => s.settings.themeMode, 'themeMode', 'system')
            .having((s) => s.biometricAvailable, 'biometricAvailable', true),
      ],
    );
  });

  group('UpdateAppSettingsEvent', () {
    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsOperationInProgress, SettingsOperationSuccess, AppSettingsLoaded] when settings are updated',
      build: () {
        final updatedSettings = tSettings.copyWith(themeMode: 'dark');
        when(() => mockUpdateAppSettings(updatedSettings))
            .thenAnswer((_) async => Right(updatedSettings));
        return bloc;
      },
      act: (bloc) => bloc.add(UpdateAppSettingsEvent(tSettings.copyWith(themeMode: 'dark'))),
      expect: () => [
        isA<SettingsOperationInProgress>(),
        isA<SettingsOperationSuccess>()
            .having((s) => s.message, 'message', 'Settings updated successfully'),
        isA<AppSettingsLoaded>()
            .having((s) => s.settings.themeMode, 'themeMode', 'dark'),
      ],
    );
  });

  group('UploadAvatarEvent', () {
    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsOperationInProgress, AvatarUploaded] when avatar is uploaded',
      build: () {
        when(() => mockUploadAvatar('/path/to/image.jpg'))
            .thenAnswer((_) async => const Right('https://example.com/avatar.jpg'));
        when(() => mockGetProfile()).thenAnswer((_) async => Right(tProfile));
        return bloc;
      },
      act: (bloc) => bloc.add(const UploadAvatarEvent('/path/to/image.jpg')),
      expect: () => [
        isA<SettingsOperationInProgress>(),
        isA<AvatarUploaded>()
            .having((s) => s.avatarUrl, 'avatarUrl', 'https://example.com/avatar.jpg'),
        isA<SettingsLoading>(),
        isA<ProfileLoaded>(),
      ],
    );
  });

  group('CheckBiometricAvailabilityEvent', () {
    blocTest<SettingsBloc, SettingsState>(
      'emits BiometricAvailabilityChecked when checked',
      build: () {
        when(() => mockCheckBiometric()).thenAnswer((_) async => const Right(true));
        return bloc;
      },
      act: (bloc) => bloc.add(const CheckBiometricAvailabilityEvent()),
      expect: () => [
        isA<BiometricAvailabilityChecked>()
            .having((s) => s.isAvailable, 'isAvailable', true),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'emits BiometricAvailabilityChecked with false when not available',
      build: () {
        when(() => mockCheckBiometric())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Not available')));
        return bloc;
      },
      act: (bloc) => bloc.add(const CheckBiometricAvailabilityEvent()),
      expect: () => [
        isA<BiometricAvailabilityChecked>()
            .having((s) => s.isAvailable, 'isAvailable', false),
      ],
    );
  });

  group('SetBiometricEvent', () {
    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsOperationInProgress, SettingsOperationSuccess] when biometric is enabled',
      build: () {
        when(() => mockSetBiometric(true)).thenAnswer((_) async => const Right(null));
        when(() => mockCheckBiometric()).thenAnswer((_) async => const Right(true));
        when(() => mockGetAppSettings()).thenAnswer((_) async => Right(tSettings.copyWith(biometricEnabled: true)));
        return bloc;
      },
      act: (bloc) => bloc.add(const SetBiometricEvent(true)),
      expect: () => [
        isA<SettingsOperationInProgress>(),
        isA<SettingsOperationSuccess>()
            .having((s) => s.message, 'message', 'Biometric enabled'),
        isA<SettingsLoading>(),
        isA<AppSettingsLoaded>(),
      ],
    );
  });

  group('ClearLocalDataEvent', () {
    blocTest<SettingsBloc, SettingsState>(
      'emits [SettingsOperationInProgress, SettingsOperationSuccess] when data is cleared',
      build: () {
        when(() => mockClearLocalData()).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const ClearLocalDataEvent()),
      expect: () => [
        isA<SettingsOperationInProgress>(),
        isA<SettingsOperationSuccess>()
            .having((s) => s.message, 'message', 'Local data cleared'),
      ],
    );
  });

  group('UserProfile entity', () {
    test('should support value equality', () {
      final profile1 = UserProfile(
        id: 1,
        name: 'Test',
        email: 'test@example.com',
        role: 'LEVEL1',
        isActive: true,
        createdAt: DateTime(2024, 1, 1),
      );

      final profile2 = UserProfile(
        id: 1,
        name: 'Test',
        email: 'test@example.com',
        role: 'LEVEL1',
        isActive: true,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(profile1, profile2);
    });

    test('initials should return correct value', () {
      final profile = UserProfile(
        id: 1,
        name: 'John Doe',
        email: 'john@example.com',
        role: 'LEVEL1',
        isActive: true,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(profile.initials, 'JD');
    });

    test('copyWith should create new instance with updated values', () {
      final updated = tProfile.copyWith(name: 'New Name');

      expect(updated.name, 'New Name');
      expect(updated.id, 1);
      expect(updated.email, 'test@example.com');
    });
  });

  group('AppSettings entity', () {
    test('should support value equality', () {
      const settings1 = AppSettings(themeMode: 'dark');
      const settings2 = AppSettings(themeMode: 'dark');

      expect(settings1, settings2);
    });

    test('copyWith should create new instance with updated values', () {
      final updated = tSettings.copyWith(themeMode: 'dark');

      expect(updated.themeMode, 'dark');
      expect(updated.language, 'en');
    });

    test('toJson should return correct map', () {
      final json = tSettings.toJson();

      expect(json['theme_mode'], 'system');
      expect(json['language'], 'en');
      expect(json['biometric_enabled'], false);
    });

    test('fromJson should create correct instance', () {
      final json = {
        'theme_mode': 'dark',
        'language': 'hi',
        'biometric_enabled': true,
      };

      final settings = AppSettings.fromJson(json);

      expect(settings.themeMode, 'dark');
      expect(settings.language, 'hi');
      expect(settings.biometricEnabled, true);
    });
  });
}
