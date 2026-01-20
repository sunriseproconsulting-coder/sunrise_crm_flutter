import 'package:equatable/equatable.dart';

/// Lead entity - core domain model
class Lead extends Equatable {
  final int id;
  final String name;
  final String phone;
  final String? email;
  final String status;
  final String priority;
  final String source;
  final String? requirements;
  final String? notes;
  final int? assignedTo;
  final String? assignedToName;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? lastActivityAt;
  final int activityCount;
  final int followupCount;
  final Map<String, dynamic>? customFields;

  const Lead({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.status,
    required this.priority,
    required this.source,
    this.requirements,
    this.notes,
    this.assignedTo,
    this.assignedToName,
    this.isFavorite = false,
    required this.createdAt,
    this.updatedAt,
    this.lastActivityAt,
    this.activityCount = 0,
    this.followupCount = 0,
    this.customFields,
  });

  /// Get display status - aligned with LeadStatus.displayNames
  String get displayStatus {
    return LeadStatus.displayNames[status.toLowerCase()] ?? status;
  }

  /// Get priority level (1-3)
  int get priorityLevel {
    switch (priority.toLowerCase()) {
      case 'hot':
        return 3;
      case 'warm':
        return 2;
      case 'cold':
      default:
        return 1;
    }
  }

  /// Get display priority
  String get displayPriority {
    switch (priority.toLowerCase()) {
      case 'hot':
        return 'Hot';
      case 'warm':
        return 'Warm';
      case 'cold':
      default:
        return 'Cold';
    }
  }

  /// Get initials for avatar
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  /// Check if lead is hot
  bool get isHot => priority.toLowerCase() == 'hot';

  /// Check if lead is won
  bool get isWon => status.toLowerCase() == 'won';

  /// Check if lead is lost
  bool get isLost => status.toLowerCase() == 'lost';

  /// Check if lead is active (not won/lost)
  bool get isActive => !isWon && !isLost;

  Lead copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    String? status,
    String? priority,
    String? source,
    String? requirements,
    String? notes,
    int? assignedTo,
    String? assignedToName,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastActivityAt,
    int? activityCount,
    int? followupCount,
    Map<String, dynamic>? customFields,
  }) {
    return Lead(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      source: source ?? this.source,
      requirements: requirements ?? this.requirements,
      notes: notes ?? this.notes,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToName: assignedToName ?? this.assignedToName,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      activityCount: activityCount ?? this.activityCount,
      followupCount: followupCount ?? this.followupCount,
      customFields: customFields ?? this.customFields,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        email,
        status,
        priority,
        source,
        requirements,
        notes,
        assignedTo,
        assignedToName,
        isFavorite,
        createdAt,
        updatedAt,
        lastActivityAt,
        activityCount,
        followupCount,
        customFields,
      ];
}

/// Lead filter parameters
class LeadFilter extends Equatable {
  final String? search;
  final String? status;
  final String? priority;
  final String? source;
  final int? assignedTo;
  final bool? isFavorite;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String sortBy;
  final bool sortDesc;
  final List<String>? excludeStatuses;

  const LeadFilter({
    this.search,
    this.status,
    this.priority,
    this.source,
    this.assignedTo,
    this.isFavorite,
    this.dateFrom,
    this.dateTo,
    this.sortBy = 'created_at',
    this.sortDesc = true,
    this.excludeStatuses,
  });

  LeadFilter copyWith({
    String? search,
    String? status,
    String? priority,
    String? source,
    int? assignedTo,
    bool? isFavorite,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? sortBy,
    bool? sortDesc,
    List<String>? excludeStatuses,
  }) {
    return LeadFilter(
      search: search ?? this.search,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      source: source ?? this.source,
      assignedTo: assignedTo ?? this.assignedTo,
      isFavorite: isFavorite ?? this.isFavorite,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      sortBy: sortBy ?? this.sortBy,
      sortDesc: sortDesc ?? this.sortDesc,
      excludeStatuses: excludeStatuses ?? this.excludeStatuses,
    );
  }

  /// Check if any filter is active
  bool get hasActiveFilters =>
      status != null ||
      priority != null ||
      source != null ||
      assignedTo != null ||
      isFavorite != null ||
      dateFrom != null ||
      dateTo != null ||
      (excludeStatuses != null && excludeStatuses!.isNotEmpty);

  /// Convert to query parameters
  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (search != null && search!.isNotEmpty) params['search'] = search;
    if (status != null) params['status'] = status;
    if (priority != null) params['priority'] = priority;
    if (source != null) params['source'] = source;
    if (assignedTo != null) params['assigned_to'] = assignedTo;
    if (isFavorite != null) params['is_favorite'] = isFavorite! ? 1 : 0;
    if (dateFrom != null) params['date_from'] = dateFrom!.toIso8601String().split('T')[0];
    if (dateTo != null) params['date_to'] = dateTo!.toIso8601String().split('T')[0];
    if (excludeStatuses != null && excludeStatuses!.isNotEmpty) {
      params['exclude_status'] = excludeStatuses!.join(',');
    }
    params['sort_by'] = sortBy;
    params['sort_order'] = sortDesc ? 'desc' : 'asc';
    return params;
  }

  @override
  List<Object?> get props => [
        search,
        status,
        priority,
        source,
        assignedTo,
        isFavorite,
        dateFrom,
        dateTo,
        sortBy,
        sortDesc,
        excludeStatuses,
      ];
}

/// Lead source options
class LeadSource {
  static const List<String> values = [
    'Website',
    'Referral',
    'Walk-in',
    'Social Media',
    'MagicBricks',
    '99acres',
    'Housing.com',
    'Facebook',
    'Instagram',
    'Google Ads',
    'Cold Call',
    'Other',
  ];
}

/// Lead status options - matches API valid statuses
class LeadStatus {
  static const List<String> values = [
    'new',
    'contacted',
    'interested',
    'site_visit_planned',
    'site_visit_done',
    'negotiation',
    'converted',
    'lost',
  ];

  static const Map<String, String> displayNames = {
    'new': 'New',
    'contacted': 'Contacted',
    'interested': 'Interested',
    'site_visit_planned': 'Visit Planned',
    'site_visit_done': 'Visit Done',
    'negotiation': 'Negotiation',
    'converted': 'Converted',
    'lost': 'Lost',
  };

  /// Status colors for UI - cached static values
  static const Map<String, int> colorCodes = {
    'new': 0xFF3B82F6,        // Blue
    'contacted': 0xFFF97316,  // Orange (primary)
    'interested': 0xFF14B8A6, // Teal
    'site_visit_planned': 0xFF8B5CF6, // Purple
    'site_visit_done': 0xFF7C3AED,    // Deep Purple
    'negotiation': 0xFFEAB308, // Yellow/Warning
    'converted': 0xFF22C55E,   // Green/Success
    'lost': 0xFFEF4444,        // Red/Error
  };

  /// Status background colors (lighter) for UI - cached static values
  static const Map<String, int> bgColorCodes = {
    'new': 0x1A3B82F6,        // Blue 10%
    'contacted': 0x1AF97316,  // Orange 10%
    'interested': 0x1A14B8A6, // Teal 10%
    'site_visit_planned': 0x1A8B5CF6, // Purple 10%
    'site_visit_done': 0x1A7C3AED,    // Deep Purple 10%
    'negotiation': 0x1AEAB308, // Yellow 10%
    'converted': 0x1A22C55E,   // Green 10%
    'lost': 0x1AEF4444,        // Red 10%
  };

  /// Get display name for status
  static String getDisplayName(String status) {
    return displayNames[status.toLowerCase()] ?? status;
  }

  /// Get color code for status
  static int getColorCode(String status) {
    return colorCodes[status.toLowerCase()] ?? 0xFF9CA3AF; // Grey default
  }

  /// Get background color code for status
  static int getBgColorCode(String status) {
    return bgColorCodes[status.toLowerCase()] ?? 0x1A9CA3AF; // Grey 10% default
  }
}

/// Lead priority options
class LeadPriority {
  static const List<String> values = ['hot', 'warm', 'cold'];

  static const Map<String, String> displayNames = {
    'hot': 'Hot',
    'warm': 'Warm',
    'cold': 'Cold',
  };
}

