part of 'auth_bloc.dart';

/// Base class for auth events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Check authentication status on app start
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// User initiated login
class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  final bool rememberMe;

  const AuthLoginRequested({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  @override
  List<Object?> get props => [email, password, rememberMe];
}

/// User initiated logout
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// User data was updated (e.g., profile update)
class AuthUserUpdated extends AuthEvent {
  final User user;

  const AuthUserUpdated({required this.user});

  @override
  List<Object?> get props => [user];
}

/// User initiated biometric login
class AuthBiometricLoginRequested extends AuthEvent {
  const AuthBiometricLoginRequested();
}
