import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case to get the current logged in user
class GetCurrentUser {
  final AuthRepository repository;

  GetCurrentUser(this.repository);

  Future<Either<Failure, User>> call() async {
    return await repository.getCurrentUser();
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await repository.isLoggedIn();
  }

  /// Get cached user (for offline access)
  Future<User?> getCachedUser() async {
    return await repository.getCachedUser();
  }
}
