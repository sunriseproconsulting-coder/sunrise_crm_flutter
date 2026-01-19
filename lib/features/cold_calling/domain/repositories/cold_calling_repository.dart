import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/cold_calling.dart';

abstract class ColdCallingRepository {
  // Cold Calling Data
  Future<Either<Failure, List<ColdCallingData>>> getColdCallingData(ColdCallingFilter filter);
  Future<Either<Failure, ColdCallingData>> getColdCallingDataById(int id);
  Future<Either<Failure, ColdCallingData>> createColdCallingData({
    required String name,
    required String phone,
    String? email,
    String? address,
    int? societyId,
    String? flatNumber,
  });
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
  });
  Future<Either<Failure, void>> deleteColdCallingData(int id);

  // Assignment
  Future<Either<Failure, List<ColdCallingData>>> assignColdCallingData({
    required List<int> dataIds,
    required int userId,
  });
  Future<Either<Failure, List<ColdCallingData>>> bulkAssign({
    required int userId,
    int? count,
    int? societyId,
    String? status,
  });

  // Call logging
  Future<Either<Failure, ColdCallingData>> logCall({
    required int id,
    required String callOutcome,
    String? remarks,
  });
  Future<Either<Failure, ColdCallingData>> convertToLead(int id);

  // Statistics
  Future<Either<Failure, ColdCallingStats>> getStats();

  // Societies
  Future<Either<Failure, List<Society>>> getSocieties();
  Future<Either<Failure, Society>> getSocietyById(int id);
  Future<Either<Failure, Society>> createSociety({
    required String name,
    String? address,
    String? city,
    String? area,
    int? totalFlats,
    String? builderName,
    int? yearBuilt,
    String? amenities,
  });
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
  });
  Future<Either<Failure, void>> deleteSociety(int id);

  // Flat Owners
  Future<Either<Failure, List<FlatOwner>>> getFlatOwners(int societyId);
  Future<Either<Failure, FlatOwner>> createFlatOwner({
    required int societyId,
    required String flatNumber,
    required String ownerName,
    required String phone,
    String? email,
    String? occupancyStatus,
  });
  Future<Either<Failure, FlatOwner>> updateFlatOwner({
    required int id,
    String? flatNumber,
    String? ownerName,
    String? phone,
    String? email,
    String? occupancyStatus,
    bool? isListed,
  });
  Future<Either<Failure, void>> deleteFlatOwner(int id);

  // Import
  Future<Either<Failure, int>> importFromSociety(int societyId);
}
