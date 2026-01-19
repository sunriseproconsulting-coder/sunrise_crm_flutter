import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';

abstract class UserRepository {
  Future<Either<Failure, List<User>>> getUsers(UserFilter filter);

  Future<Either<Failure, User>> getUserById(int id);

  Future<Either<Failure, User>> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
    int? teamLeadId,
    String? designation,
    String? department,
    DateTime? dateOfJoining,
  });

  Future<Either<Failure, User>> updateUser({
    required int id,
    String? name,
    String? email,
    String? phone,
    String? role,
    int? teamLeadId,
    String? designation,
    String? department,
    DateTime? dateOfJoining,
  });

  Future<Either<Failure, void>> deleteUser(int id);

  Future<Either<Failure, void>> activateUser(int id);

  Future<Either<Failure, void>> deactivateUser(int id);

  Future<Either<Failure, void>> resetUserPassword(int userId, String newPassword);

  Future<Either<Failure, List<User>>> getTeamMembers(int teamLeadId);

  Future<Either<Failure, TeamHierarchy>> getTeamHierarchy();

  Future<Either<Failure, List<UserRole>>> getRoles();

  Future<Either<Failure, List<User>>> getTeamLeads();
}
