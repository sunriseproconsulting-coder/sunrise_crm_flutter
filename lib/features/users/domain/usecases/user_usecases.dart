import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/user_repository.dart';

class GetUsers {
  final UserRepository repository;

  GetUsers(this.repository);

  Future<Either<Failure, List<User>>> call(UserFilter filter) {
    return repository.getUsers(filter);
  }
}

class GetUserById {
  final UserRepository repository;

  GetUserById(this.repository);

  Future<Either<Failure, User>> call(int id) {
    return repository.getUserById(id);
  }
}

class CreateUser {
  final UserRepository repository;

  CreateUser(this.repository);

  Future<Either<Failure, User>> call({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
    int? teamLeadId,
    String? designation,
    String? department,
    DateTime? dateOfJoining,
  }) {
    return repository.createUser(
      name: name,
      email: email,
      password: password,
      role: role,
      phone: phone,
      teamLeadId: teamLeadId,
      designation: designation,
      department: department,
      dateOfJoining: dateOfJoining,
    );
  }
}

class UpdateUser {
  final UserRepository repository;

  UpdateUser(this.repository);

  Future<Either<Failure, User>> call({
    required int id,
    String? name,
    String? email,
    String? phone,
    String? role,
    int? teamLeadId,
    String? designation,
    String? department,
    DateTime? dateOfJoining,
  }) {
    return repository.updateUser(
      id: id,
      name: name,
      email: email,
      phone: phone,
      role: role,
      teamLeadId: teamLeadId,
      designation: designation,
      department: department,
      dateOfJoining: dateOfJoining,
    );
  }
}

class DeleteUser {
  final UserRepository repository;

  DeleteUser(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.deleteUser(id);
  }
}

class ActivateUser {
  final UserRepository repository;

  ActivateUser(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.activateUser(id);
  }
}

class DeactivateUser {
  final UserRepository repository;

  DeactivateUser(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.deactivateUser(id);
  }
}

class ResetUserPassword {
  final UserRepository repository;

  ResetUserPassword(this.repository);

  Future<Either<Failure, void>> call(int userId, String newPassword) {
    return repository.resetUserPassword(userId, newPassword);
  }
}

class GetTeamMembers {
  final UserRepository repository;

  GetTeamMembers(this.repository);

  Future<Either<Failure, List<User>>> call(int teamLeadId) {
    return repository.getTeamMembers(teamLeadId);
  }
}

class GetTeamHierarchy {
  final UserRepository repository;

  GetTeamHierarchy(this.repository);

  Future<Either<Failure, TeamHierarchy>> call() {
    return repository.getTeamHierarchy();
  }
}

class GetRoles {
  final UserRepository repository;

  GetRoles(this.repository);

  Future<Either<Failure, List<UserRole>>> call() {
    return repository.getRoles();
  }
}

class GetTeamLeads {
  final UserRepository repository;

  GetTeamLeads(this.repository);

  Future<Either<Failure, List<User>>> call() {
    return repository.getTeamLeads();
  }
}
