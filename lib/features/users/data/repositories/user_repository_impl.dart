import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  UserRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<User>>> getUsers(UserFilter filter) async {
    if (await networkInfo.isConnected) {
      try {
        final users = await remoteDataSource.getUsers(filter);
        return Right(users);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, User>> getUserById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDataSource.getUserById(id);
        return Right(user);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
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
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDataSource.createUser(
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
        return Right(user);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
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
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDataSource.updateUser(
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
        return Right(user);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUser(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteUser(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> activateUser(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.activateUser(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deactivateUser(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deactivateUser(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> resetUserPassword(
      int userId, String newPassword) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.resetUserPassword(userId, newPassword);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<User>>> getTeamMembers(int teamLeadId) async {
    if (await networkInfo.isConnected) {
      try {
        final members = await remoteDataSource.getTeamMembers(teamLeadId);
        return Right(members);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, TeamHierarchy>> getTeamHierarchy() async {
    if (await networkInfo.isConnected) {
      try {
        final hierarchy = await remoteDataSource.getTeamHierarchy();
        return Right(hierarchy);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<UserRole>>> getRoles() async {
    if (await networkInfo.isConnected) {
      try {
        final roles = await remoteDataSource.getRoles();
        return Right(roles);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<User>>> getTeamLeads() async {
    if (await networkInfo.isConnected) {
      try {
        final leads = await remoteDataSource.getTeamLeads();
        return Right(leads);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
