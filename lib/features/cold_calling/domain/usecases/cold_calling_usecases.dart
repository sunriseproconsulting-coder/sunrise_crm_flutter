import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/cold_calling.dart';
import '../repositories/cold_calling_repository.dart';

// Cold Calling Data Use Cases
class GetColdCallingData {
  final ColdCallingRepository repository;
  GetColdCallingData(this.repository);

  Future<Either<Failure, List<ColdCallingData>>> call(ColdCallingFilter filter) {
    return repository.getColdCallingData(filter);
  }
}

class GetColdCallingDataById {
  final ColdCallingRepository repository;
  GetColdCallingDataById(this.repository);

  Future<Either<Failure, ColdCallingData>> call(int id) {
    return repository.getColdCallingDataById(id);
  }
}

class CreateColdCallingData {
  final ColdCallingRepository repository;
  CreateColdCallingData(this.repository);

  Future<Either<Failure, ColdCallingData>> call({
    required String name,
    required String phone,
    String? email,
    String? address,
    int? societyId,
    String? flatNumber,
  }) {
    return repository.createColdCallingData(
      name: name,
      phone: phone,
      email: email,
      address: address,
      societyId: societyId,
      flatNumber: flatNumber,
    );
  }
}

class UpdateColdCallingData {
  final ColdCallingRepository repository;
  UpdateColdCallingData(this.repository);

  Future<Either<Failure, ColdCallingData>> call({
    required int id,
    String? name,
    String? phone,
    String? email,
    String? address,
    int? societyId,
    String? flatNumber,
    String? status,
    String? remarks,
  }) {
    return repository.updateColdCallingData(
      id: id,
      name: name,
      phone: phone,
      email: email,
      address: address,
      societyId: societyId,
      flatNumber: flatNumber,
      status: status,
      remarks: remarks,
    );
  }
}

class DeleteColdCallingData {
  final ColdCallingRepository repository;
  DeleteColdCallingData(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.deleteColdCallingData(id);
  }
}

// Assignment Use Cases
class AssignColdCallingData {
  final ColdCallingRepository repository;
  AssignColdCallingData(this.repository);

  Future<Either<Failure, List<ColdCallingData>>> call({
    required List<int> dataIds,
    required int userId,
  }) {
    return repository.assignColdCallingData(dataIds: dataIds, userId: userId);
  }
}

class BulkAssignColdCallingData {
  final ColdCallingRepository repository;
  BulkAssignColdCallingData(this.repository);

  Future<Either<Failure, List<ColdCallingData>>> call({
    required int userId,
    int? count,
    int? societyId,
    String? status,
  }) {
    return repository.bulkAssign(
      userId: userId,
      count: count,
      societyId: societyId,
      status: status,
    );
  }
}

// Call Logging Use Cases
class LogColdCall {
  final ColdCallingRepository repository;
  LogColdCall(this.repository);

  Future<Either<Failure, ColdCallingData>> call({
    required int id,
    required String callOutcome,
    String? remarks,
  }) {
    return repository.logCall(
      id: id,
      callOutcome: callOutcome,
      remarks: remarks,
    );
  }
}

class ConvertToLead {
  final ColdCallingRepository repository;
  ConvertToLead(this.repository);

  Future<Either<Failure, ColdCallingData>> call(int id) {
    return repository.convertToLead(id);
  }
}

// Statistics Use Case
class GetColdCallingStats {
  final ColdCallingRepository repository;
  GetColdCallingStats(this.repository);

  Future<Either<Failure, ColdCallingStats>> call() {
    return repository.getStats();
  }
}

// Society Use Cases
class GetSocieties {
  final ColdCallingRepository repository;
  GetSocieties(this.repository);

  Future<Either<Failure, List<Society>>> call() {
    return repository.getSocieties();
  }
}

class GetSocietyById {
  final ColdCallingRepository repository;
  GetSocietyById(this.repository);

  Future<Either<Failure, Society>> call(int id) {
    return repository.getSocietyById(id);
  }
}

class CreateSociety {
  final ColdCallingRepository repository;
  CreateSociety(this.repository);

  Future<Either<Failure, Society>> call({
    required String name,
    String? address,
    String? city,
    String? area,
    int? totalFlats,
    String? builderName,
    int? yearBuilt,
    String? amenities,
  }) {
    return repository.createSociety(
      name: name,
      address: address,
      city: city,
      area: area,
      totalFlats: totalFlats,
      builderName: builderName,
      yearBuilt: yearBuilt,
      amenities: amenities,
    );
  }
}

class UpdateSociety {
  final ColdCallingRepository repository;
  UpdateSociety(this.repository);

  Future<Either<Failure, Society>> call({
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
  }) {
    return repository.updateSociety(
      id: id,
      name: name,
      address: address,
      city: city,
      area: area,
      totalFlats: totalFlats,
      occupiedFlats: occupiedFlats,
      builderName: builderName,
      yearBuilt: yearBuilt,
      amenities: amenities,
      isActive: isActive,
    );
  }
}

class DeleteSociety {
  final ColdCallingRepository repository;
  DeleteSociety(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.deleteSociety(id);
  }
}

// Flat Owner Use Cases
class GetFlatOwners {
  final ColdCallingRepository repository;
  GetFlatOwners(this.repository);

  Future<Either<Failure, List<FlatOwner>>> call(int societyId) {
    return repository.getFlatOwners(societyId);
  }
}

class CreateFlatOwner {
  final ColdCallingRepository repository;
  CreateFlatOwner(this.repository);

  Future<Either<Failure, FlatOwner>> call({
    required int societyId,
    required String flatNumber,
    required String ownerName,
    required String phone,
    String? email,
    String? occupancyStatus,
  }) {
    return repository.createFlatOwner(
      societyId: societyId,
      flatNumber: flatNumber,
      ownerName: ownerName,
      phone: phone,
      email: email,
      occupancyStatus: occupancyStatus,
    );
  }
}

class UpdateFlatOwner {
  final ColdCallingRepository repository;
  UpdateFlatOwner(this.repository);

  Future<Either<Failure, FlatOwner>> call({
    required int id,
    String? flatNumber,
    String? ownerName,
    String? phone,
    String? email,
    String? occupancyStatus,
    bool? isListed,
  }) {
    return repository.updateFlatOwner(
      id: id,
      flatNumber: flatNumber,
      ownerName: ownerName,
      phone: phone,
      email: email,
      occupancyStatus: occupancyStatus,
      isListed: isListed,
    );
  }
}

class DeleteFlatOwner {
  final ColdCallingRepository repository;
  DeleteFlatOwner(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.deleteFlatOwner(id);
  }
}

// Import Use Case
class ImportFromSociety {
  final ColdCallingRepository repository;
  ImportFromSociety(this.repository);

  Future<Either<Failure, int>> call(int societyId) {
    return repository.importFromSociety(societyId);
  }
}
