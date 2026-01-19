import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/user_model.dart';
import '../entities/user.dart';

/// Auth repository interface (domain layer)
abstract class AuthRepository {
  /// Login with email and password
  /// Returns User on success, Failure on error
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  /// Logout the current user
  Future<Either<Failure, void>> logout();

  /// Get the currently logged in user
  Future<Either<Failure, User>> getCurrentUser();

  /// Check if user is logged in
  Future<bool> isLoggedIn();

  /// Request password reset
  Future<Either<Failure, void>> forgotPassword({required String email});

  /// Reset password with token
  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  });

  /// Update user profile
  Future<Either<Failure, User>> updateProfile({
    String? name,
    String? phone,
    String? avatar,
  });

  /// Change password
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Get stored user data (cached)
  Future<User?> getCachedUser();

  /// Clear cached user data
  Future<void> clearCachedUser();

  /// Get startup data (user + dashboard + notifications in one call)
  /// Returns StartupResponseModel on success for faster app startup
  Future<Either<Failure, StartupResponseModel>> getStartupData();
}
