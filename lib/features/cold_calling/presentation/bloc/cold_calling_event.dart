import 'package:equatable/equatable.dart';

import '../../domain/entities/cold_calling.dart';

abstract class ColdCallingEvent extends Equatable {
  const ColdCallingEvent();

  @override
  List<Object?> get props => [];
}

// Data Events
class LoadColdCallingData extends ColdCallingEvent {
  final ColdCallingFilter filter;

  const LoadColdCallingData([this.filter = const ColdCallingFilter()]);

  @override
  List<Object?> get props => [filter];
}

class LoadColdCallingDataById extends ColdCallingEvent {
  final int id;

  const LoadColdCallingDataById(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateColdCallingDataEvent extends ColdCallingEvent {
  final String name;
  final String phone;
  final String? email;
  final String? address;
  final int? societyId;
  final String? flatNumber;

  const CreateColdCallingDataEvent({
    required this.name,
    required this.phone,
    this.email,
    this.address,
    this.societyId,
    this.flatNumber,
  });

  @override
  List<Object?> get props => [name, phone, email, address, societyId, flatNumber];
}

class UpdateColdCallingDataEvent extends ColdCallingEvent {
  final int id;
  final String? name;
  final String? phone;
  final String? email;
  final String? address;
  final int? societyId;
  final String? flatNumber;
  final String? status;
  final String? remarks;

  const UpdateColdCallingDataEvent({
    required this.id,
    this.name,
    this.phone,
    this.email,
    this.address,
    this.societyId,
    this.flatNumber,
    this.status,
    this.remarks,
  });

  @override
  List<Object?> get props => [id, name, phone, email, address, societyId, flatNumber, status, remarks];
}

class DeleteColdCallingDataEvent extends ColdCallingEvent {
  final int id;

  const DeleteColdCallingDataEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// Assignment Events
class AssignColdCallingDataEvent extends ColdCallingEvent {
  final List<int> dataIds;
  final int userId;

  const AssignColdCallingDataEvent({
    required this.dataIds,
    required this.userId,
  });

  @override
  List<Object?> get props => [dataIds, userId];
}

class BulkAssignEvent extends ColdCallingEvent {
  final int userId;
  final int? count;
  final int? societyId;
  final String? status;

  const BulkAssignEvent({
    required this.userId,
    this.count,
    this.societyId,
    this.status,
  });

  @override
  List<Object?> get props => [userId, count, societyId, status];
}

// Call Events
class LogCallEvent extends ColdCallingEvent {
  final int id;
  final String callOutcome;
  final String? remarks;

  const LogCallEvent({
    required this.id,
    required this.callOutcome,
    this.remarks,
  });

  @override
  List<Object?> get props => [id, callOutcome, remarks];
}

class ConvertToLeadEvent extends ColdCallingEvent {
  final int id;

  const ConvertToLeadEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// Stats Event
class LoadColdCallingStats extends ColdCallingEvent {
  const LoadColdCallingStats();
}

// Society Events
class LoadSocieties extends ColdCallingEvent {
  const LoadSocieties();
}

class LoadSocietyById extends ColdCallingEvent {
  final int id;

  const LoadSocietyById(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateSocietyEvent extends ColdCallingEvent {
  final String name;
  final String? address;
  final String? city;
  final String? area;
  final int? totalFlats;
  final String? builderName;
  final int? yearBuilt;
  final String? amenities;

  const CreateSocietyEvent({
    required this.name,
    this.address,
    this.city,
    this.area,
    this.totalFlats,
    this.builderName,
    this.yearBuilt,
    this.amenities,
  });

  @override
  List<Object?> get props => [name, address, city, area, totalFlats, builderName, yearBuilt, amenities];
}

class DeleteSocietyEvent extends ColdCallingEvent {
  final int id;

  const DeleteSocietyEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// Flat Owner Events
class LoadFlatOwners extends ColdCallingEvent {
  final int societyId;

  const LoadFlatOwners(this.societyId);

  @override
  List<Object?> get props => [societyId];
}

class CreateFlatOwnerEvent extends ColdCallingEvent {
  final int societyId;
  final String flatNumber;
  final String ownerName;
  final String phone;
  final String? email;
  final String? occupancyStatus;

  const CreateFlatOwnerEvent({
    required this.societyId,
    required this.flatNumber,
    required this.ownerName,
    required this.phone,
    this.email,
    this.occupancyStatus,
  });

  @override
  List<Object?> get props => [societyId, flatNumber, ownerName, phone, email, occupancyStatus];
}

class DeleteFlatOwnerEvent extends ColdCallingEvent {
  final int id;

  const DeleteFlatOwnerEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// Import Event
class ImportFromSocietyEvent extends ColdCallingEvent {
  final int societyId;

  const ImportFromSocietyEvent(this.societyId);

  @override
  List<Object?> get props => [societyId];
}
