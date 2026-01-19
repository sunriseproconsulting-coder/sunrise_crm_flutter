import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../services/biometric_service.dart';
import '../../../../services/startup_data_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/get_startup_data.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Authentication BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUser loginUser;
  final LogoutUser logoutUser;
  final GetCurrentUser getCurrentUser;
  final GetStartupData getStartupData;
  final BiometricService biometricService;

  AuthBloc({
    required this.loginUser,
    required this.logoutUser,
    required this.getCurrentUser,
    required this.getStartupData,
    required this.biometricService,
  }) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthUserUpdated>(_onUserUpdated);
    on<AuthBiometricLoginRequested>(_onBiometricLoginRequested);
  }

  /// Check if user is already logged in
  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    // First check if we have a cached user
    final cachedUser = await getCurrentUser.getCachedUser();

    if (cachedUser != null) {
      // We have cached data, show it while we verify with server
      emit(AuthAuthenticated(user: cachedUser));

      // Try to get fresh data from server using combined startup endpoint
      final result = await getStartupData();
      result.fold(
        (failure) {
          // If it's an auth failure, logout
          if (failure.message.contains('Not logged in') ||
              failure.message.contains('expired')) {
            emit(AuthUnauthenticated());
          }
          // For other failures, keep showing cached user
        },
        (startupData) {
          // Cache dashboard/notification data for other BLoCs
          final startupService = StartupDataService();
          startupService.setDashboardStats(startupData.dashboardStats);
          startupService.setRecentActivities(startupData.recentActivities);
          startupService.setUnreadNotifications(startupData.unreadNotifications);

          emit(AuthAuthenticated(user: startupData.user.toEntity()));
        },
      );
    } else {
      // No cached user, check with server
      final isLoggedIn = await getCurrentUser.isLoggedIn();

      if (isLoggedIn) {
        // Use combined startup endpoint for faster loading
        final result = await getStartupData();
        result.fold(
          (failure) => emit(AuthUnauthenticated()),
          (startupData) {
            // Cache dashboard/notification data for other BLoCs
            final startupService = StartupDataService();
            startupService.setDashboardStats(startupData.dashboardStats);
            startupService.setRecentActivities(startupData.recentActivities);
            startupService.setUnreadNotifications(startupData.unreadNotifications);

            emit(AuthAuthenticated(user: startupData.user.toEntity()));
          },
        );
      } else {
        emit(AuthUnauthenticated());
      }
    }
  }

  /// Handle login request
  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await loginUser(LoginParams(
      email: event.email,
      password: event.password,
      rememberMe: event.rememberMe,
    ));

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  /// Handle logout request
  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    await logoutUser();

    emit(AuthUnauthenticated());
  }

  /// Handle user update (e.g., profile update)
  void _onUserUpdated(
    AuthUserUpdated event,
    Emitter<AuthState> emit,
  ) {
    emit(AuthAuthenticated(user: event.user));
  }

  /// Handle biometric login request
  Future<void> _onBiometricLoginRequested(
    AuthBiometricLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    // Authenticate and get stored credentials
    final credentials = await biometricService.authenticateAndGetCredentials();

    if (credentials == null) {
      emit(const AuthError(message: 'Biometric authentication failed'));
      return;
    }

    // Login with stored credentials
    final result = await loginUser(LoginParams(
      email: credentials['email']!,
      password: credentials['password']!,
      rememberMe: true,
    ));

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }
}
