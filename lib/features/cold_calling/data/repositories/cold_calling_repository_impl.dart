import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/cold_calling.dart';
import '../../domain/repositories/cold_calling_repository.dart';
import '../datasources/cold_calling_remote_datasource.dart';

class ColdCallingRepositoryImpl implements ColdCallingRepository {
  final ColdCallingRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ColdCallingRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<ColdCallingData>>> getColdCallingData(
      ColdCallingFilter filter) async {
    if (await networkInfo.isConnected) {
      try {
        final data = await remoteDataSource.getColdCallingData(filter);
        return Right(data);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ColdCallingData>> getColdCallingDataById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final data = await remoteDataSource.getColdCallingDataById(id);
        return Right(data);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ColdCallingData>> createColdCallingData({
    required String name,
    required String phone,
    String? email,
    String? address,
    int? societyId,
    String? flatNumber,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final data = await remoteDataSource.createColdCallingData({
          'name': name,
          'phone': phone,
          if (email != null) 'email': email,
          if (address != null) 'address': address,
          if (societyId != null) 'society_id': societyId,
          if (flatNumber != null) 'flat_number': flatNumber,
        });
        return Right(data);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ColdCallingData>> updateColdCallingData({
    required int id,
    String? name,
    String? phone,
    String? email,
    String? address,
    int? societyId,
    String? flatNumber,
    String? status,
    String? remarks,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final data = await remoteDataSource.updateColdCallingData(id, {
          if (name != null) 'name': name,
          if (phone != null) 'phone': phone,
          if (email != null) 'email': email,
          if (address != null) 'address': address,
          if (societyId != null) 'society_id': societyId,
          if (flatNumber != null) 'flat_number': flatNumber,
          if (status != null) 'status': status,
          if (remarks != null) 'remarks': remarks,
        });
        return Right(data);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteColdCallingData(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteColdCallingData(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<ColdCallingData>>> assignColdCallingData({
    required List<int> dataIds,
    required int userId,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final data = await remoteDataSource.assignColdCallingData({
          'data_ids': dataIds,
          'user_id': userId,
        });
        return Right(data);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<ColdCallingData>>> bulkAssign({
    required int userId,
    int? count,
    int? societyId,
    String? status,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final data = await remoteDataSource.bulkAssign({
          'user_id': userId,
          if (count != null) 'count': count,
          if (societyId != null) 'society_id': societyId,
          if (status != null) 'status': status,
        });
        return Right(data);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ColdCallingData>> logCall({
    required int id,
    required String callOutcome,
    String? remarks,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final data = await remoteDataSource.logCall(id, {
          'call_outcome': callOutcome,
          if (remarks != null) 'remarks': remarks,
        });
        return Right(data);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ColdCallingData>> convertToLead(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final data = await remoteDataSource.convertToLead(id);
        return Right(data);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ColdCallingStats>> getStats() async {
    if (await networkInfo.isConnected) {
      try {
        final stats = await remoteDataSource.getStats();
        return Right(stats);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<Society>>> getSocieties() async {
    if (await networkInfo.isConnected) {
      try {
        final societies = await remoteDataSource.getSocieties();
        return Right(societies);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Society>> getSocietyById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final society = await remoteDataSource.getSocietyById(id);
        return Right(society);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Society>> createSociety({
    required String name,
    String? address,
    String? city,
    String? area,
    int? totalFlats,
    String? builderName,
    int? yearBuilt,
    String? amenities,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final society = await remoteDataSource.createSociety({
          'name': name,
          if (address != null) 'address': address,
          if (city != null) 'city': city,
          if (area != null) 'area': area,
          if (totalFlats != null) 'total_flats': totalFlats,
          if (builderName != null) 'builder_name': builderName,
          if (yearBuilt != null) 'year_built': yearBuilt,
          if (amenities != null) 'amenities': amenities,
        });
        return Right(society);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Society>> updateSociety({
    required int id,
    String? name,
    String? address,
    String? city,
    String? area,
    int? totalFlats,
    int? occupiedFlats,
    String? builderName,
    int? yearBuilt,
    String? amenities,
    bool? isActive,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final society = await remoteDataSource.updateSociety(id, {
          if (name != null) 'name': name,
          if (address != null) 'address': address,
          if (city != null) 'city': city,
          if (area != null) 'area': area,
          if (totalFlats != null) 'total_flats': totalFlats,
          if (occupiedFlats != null) 'occupied_flats': occupiedFlats,
          if (builderName != null) 'builder_name': builderName,
          if (yearBuilt != null) 'year_built': yearBuilt,
          if (amenities != null) 'amenities': amenities,
          if (isActive != null) 'is_active': isActive ? 1 : 0,
        });
        return Right(society);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSociety(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteSociety(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<FlatOwner>>> getFlatOwners(int societyId) async {
    if (await networkInfo.isConnected) {
      try {
        final owners = await remoteDataSource.getFlatOwners(societyId);
        return Right(owners);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, FlatOwner>> createFlatOwner({
    required int societyId,
    required String flatNumber,
    required String ownerName,
    required String phone,
    String? email,
    String? occupancyStatus,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final owner = await remoteDataSource.createFlatOwner({
          'society_id': societyId,
          'flat_number': flatNumber,
          'owner_name': ownerName,
          'phone': phone,
          if (email != null) 'email': email,
          if (occupancyStatus != null) 'occupancy_status': occupancyStatus,
        });
        return Right(owner);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, FlatOwner>> updateFlatOwner({
    required int id,
    String? flatNumber,
    String? ownerName,
    String? phone,
    String? email,
    String? occupancyStatus,
    bool? isListed,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final owner = await remoteDataSource.updateFlatOwner(id, {
          if (flatNumber != null) 'flat_number': flatNumber,
          if (ownerName != null) 'owner_name': ownerName,
          if (phone != null) 'phone': phone,
          if (email != null) 'email': email,
          if (occupancyStatus != null) 'occupancy_status': occupancyStatus,
          if (isListed != null) 'is_listed': isListed ? 1 : 0,
        });
        return Right(owner);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteFlatOwner(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteFlatOwner(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, int>> importFromSociety(int societyId) async {
    if (await networkInfo.isConnected) {
      try {
        final count = await remoteDataSource.importFromSociety(societyId);
        return Right(count);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
