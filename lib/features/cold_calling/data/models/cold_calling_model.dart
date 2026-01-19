import '../../domain/entities/cold_calling.dart';

class ColdCallingDataModel extends ColdCallingData {
  const ColdCallingDataModel({
    required super.id,
    required super.name,
    required super.phone,
    super.email,
    super.address,
    super.societyId,
    super.societyName,
    super.flatNumber,
    required super.status,
    super.assignedTo,
    super.assignedToName,
    super.remarks,
    super.calledAt,
    super.callOutcome,
    required super.createdAt,
    super.updatedAt,
  });

  factory ColdCallingDataModel.fromJson(Map<String, dynamic> json) {
    return ColdCallingDataModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      address: json['address'],
      societyId: json['society_id'],
      societyName: json['society_name'],
      flatNumber: json['flat_number'],
      status: json['status'] ?? 'pending',
      assignedTo: json['assigned_to'],
      assignedToName: json['assigned_to_name'],
      remarks: json['remarks'],
      calledAt: json['called_at'] != null
          ? DateTime.tryParse(json['called_at'])
          : null,
      callOutcome: json['call_outcome'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'society_id': societyId,
      'society_name': societyName,
      'flat_number': flatNumber,
      'status': status,
      'assigned_to': assignedTo,
      'assigned_to_name': assignedToName,
      'remarks': remarks,
      'called_at': calledAt?.toIso8601String(),
      'call_outcome': callOutcome,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class SocietyModel extends Society {
  const SocietyModel({
    required super.id,
    required super.name,
    super.address,
    super.city,
    super.area,
    super.totalFlats,
    super.occupiedFlats,
    super.builderName,
    super.yearBuilt,
    super.amenities,
    super.isActive,
    required super.createdAt,
  });

  factory SocietyModel.fromJson(Map<String, dynamic> json) {
    return SocietyModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'],
      city: json['city'],
      area: json['area'],
      totalFlats: json['total_flats'],
      occupiedFlats: json['occupied_flats'],
      builderName: json['builder_name'],
      yearBuilt: json['year_built'],
      amenities: json['amenities'],
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'area': area,
      'total_flats': totalFlats,
      'occupied_flats': occupiedFlats,
      'builder_name': builderName,
      'year_built': yearBuilt,
      'amenities': amenities,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class FlatOwnerModel extends FlatOwner {
  const FlatOwnerModel({
    required super.id,
    required super.societyId,
    required super.societyName,
    required super.flatNumber,
    required super.ownerName,
    required super.phone,
    super.email,
    super.occupancyStatus,
    super.isListed,
    required super.createdAt,
  });

  factory FlatOwnerModel.fromJson(Map<String, dynamic> json) {
    return FlatOwnerModel(
      id: json['id'] ?? 0,
      societyId: json['society_id'] ?? 0,
      societyName: json['society_name'] ?? '',
      flatNumber: json['flat_number'] ?? '',
      ownerName: json['owner_name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      occupancyStatus: json['occupancy_status'],
      isListed: json['is_listed'] == 1 || json['is_listed'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'society_id': societyId,
      'society_name': societyName,
      'flat_number': flatNumber,
      'owner_name': ownerName,
      'phone': phone,
      'email': email,
      'occupancy_status': occupancyStatus,
      'is_listed': isListed ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ColdCallingStatsModel extends ColdCallingStats {
  const ColdCallingStatsModel({
    required super.totalRecords,
    required super.pendingCalls,
    required super.completedCalls,
    required super.interestedLeads,
    required super.notInterestedLeads,
    required super.assignedToday,
    required super.calledToday,
  });

  factory ColdCallingStatsModel.fromJson(Map<String, dynamic> json) {
    return ColdCallingStatsModel(
      totalRecords: json['total_records'] ?? 0,
      pendingCalls: json['pending_calls'] ?? 0,
      completedCalls: json['completed_calls'] ?? 0,
      interestedLeads: json['interested_leads'] ?? 0,
      notInterestedLeads: json['not_interested_leads'] ?? 0,
      assignedToday: json['assigned_today'] ?? 0,
      calledToday: json['called_today'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_records': totalRecords,
      'pending_calls': pendingCalls,
      'completed_calls': completedCalls,
      'interested_leads': interestedLeads,
      'not_interested_leads': notInterestedLeads,
      'assigned_today': assignedToday,
      'called_today': calledToday,
    };
  }
}
