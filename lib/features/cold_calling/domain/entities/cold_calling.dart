import 'package:equatable/equatable.dart';

class ColdCallingData extends Equatable {
  final int id;
  final String name;
  final String phone;
  final String? email;
  final String? address;
  final int? societyId;
  final String? societyName;
  final String? flatNumber;
  final String status;
  final int? assignedTo;
  final String? assignedToName;
  final String? remarks;
  final DateTime? calledAt;
  final String? callOutcome;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const ColdCallingData({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    this.societyId,
    this.societyName,
    this.flatNumber,
    required this.status,
    this.assignedTo,
    this.assignedToName,
    this.remarks,
    this.calledAt,
    this.callOutcome,
    required this.createdAt,
    this.updatedAt,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  bool get isAssigned => assignedTo != null;
  bool get isCalled => calledAt != null;

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        email,
        address,
        societyId,
        societyName,
        flatNumber,
        status,
        assignedTo,
        assignedToName,
        remarks,
        calledAt,
        callOutcome,
        createdAt,
        updatedAt,
      ];
}

class Society extends Equatable {
  final int id;
  final String name;
  final String? address;
  final String? city;
  final String? area;
  final int? totalFlats;
  final int? occupiedFlats;
  final String? builderName;
  final int? yearBuilt;
  final String? amenities;
  final bool isActive;
  final DateTime createdAt;

  const Society({
    required this.id,
    required this.name,
    this.address,
    this.city,
    this.area,
    this.totalFlats,
    this.occupiedFlats,
    this.builderName,
    this.yearBuilt,
    this.amenities,
    this.isActive = true,
    required this.createdAt,
  });

  int get vacantFlats => (totalFlats ?? 0) - (occupiedFlats ?? 0);

  @override
  List<Object?> get props => [
        id,
        name,
        address,
        city,
        area,
        totalFlats,
        occupiedFlats,
        builderName,
        yearBuilt,
        amenities,
        isActive,
        createdAt,
      ];
}

class FlatOwner extends Equatable {
  final int id;
  final int societyId;
  final String societyName;
  final String flatNumber;
  final String ownerName;
  final String phone;
  final String? email;
  final String? occupancyStatus;
  final bool isListed;
  final DateTime createdAt;

  const FlatOwner({
    required this.id,
    required this.societyId,
    required this.societyName,
    required this.flatNumber,
    required this.ownerName,
    required this.phone,
    this.email,
    this.occupancyStatus,
    this.isListed = false,
    required this.createdAt,
  });

  String get initials {
    final parts = ownerName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return ownerName.isNotEmpty ? ownerName[0].toUpperCase() : '?';
  }

  @override
  List<Object?> get props => [
        id,
        societyId,
        societyName,
        flatNumber,
        ownerName,
        phone,
        email,
        occupancyStatus,
        isListed,
        createdAt,
      ];
}

class ColdCallingStats extends Equatable {
  final int totalRecords;
  final int pendingCalls;
  final int completedCalls;
  final int interestedLeads;
  final int notInterestedLeads;
  final int assignedToday;
  final int calledToday;

  const ColdCallingStats({
    required this.totalRecords,
    required this.pendingCalls,
    required this.completedCalls,
    required this.interestedLeads,
    required this.notInterestedLeads,
    required this.assignedToday,
    required this.calledToday,
  });

  double get conversionRate =>
      completedCalls > 0 ? (interestedLeads / completedCalls) * 100 : 0;

  @override
  List<Object?> get props => [
        totalRecords,
        pendingCalls,
        completedCalls,
        interestedLeads,
        notInterestedLeads,
        assignedToday,
        calledToday,
      ];
}

class ColdCallingFilter extends Equatable {
  final String? status;
  final int? assignedTo;
  final int? societyId;
  final String? callOutcome;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? searchQuery;
  final int page;
  final int perPage;

  const ColdCallingFilter({
    this.status,
    this.assignedTo,
    this.societyId,
    this.callOutcome,
    this.startDate,
    this.endDate,
    this.searchQuery,
    this.page = 1,
    this.perPage = 20,
  });

  ColdCallingFilter copyWith({
    String? status,
    int? assignedTo,
    int? societyId,
    String? callOutcome,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
    int? page,
    int? perPage,
  }) {
    return ColdCallingFilter(
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      societyId: societyId ?? this.societyId,
      callOutcome: callOutcome ?? this.callOutcome,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        assignedTo,
        societyId,
        callOutcome,
        startDate,
        endDate,
        searchQuery,
        page,
        perPage,
      ];
}

class CallOutcome {
  static const String interested = 'interested';
  static const String notInterested = 'not_interested';
  static const String callback = 'callback';
  static const String noAnswer = 'no_answer';
  static const String wrongNumber = 'wrong_number';
  static const String doNotCall = 'do_not_call';

  static String getDisplayName(String outcome) {
    switch (outcome) {
      case interested:
        return 'Interested';
      case notInterested:
        return 'Not Interested';
      case callback:
        return 'Callback';
      case noAnswer:
        return 'No Answer';
      case wrongNumber:
        return 'Wrong Number';
      case doNotCall:
        return 'Do Not Call';
      default:
        return outcome;
    }
  }

  static List<String> get all => [
        interested,
        notInterested,
        callback,
        noAnswer,
        wrongNumber,
        doNotCall,
      ];
}
