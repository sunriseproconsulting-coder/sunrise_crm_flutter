import 'package:equatable/equatable.dart';

/// Activity types
class ActivityType {
  static const String call = 'call';
  static const String whatsapp = 'whatsapp';
  static const String sms = 'sms';
  static const String email = 'email';
  static const String siteVisit = 'site_visit';
  static const String meeting = 'meeting';
  static const String note = 'note';
  static const String other = 'other';

  // System/lifecycle activity types
  static const String leadCreated = 'lead_created';
  static const String leadAssigned = 'lead_assigned';
  static const String statusChange = 'status_change';
  static const String priorityChange = 'priority_change';

  static const List<String> values = [
    call,
    whatsapp,
    sms,
    email,
    siteVisit,
    meeting,
    note,
    other,
  ];

  /// System activity types (shown with different styling in timeline)
  static const List<String> systemTypes = [
    leadCreated,
    leadAssigned,
    statusChange,
    priorityChange,
  ];

  /// Check if an activity type is a system/lifecycle event
  static bool isSystemType(String type) => systemTypes.contains(type);
}

/// Call outcomes
class CallOutcome {
  static const String connected = 'connected';
  static const String noAnswer = 'no_answer';
  static const String busy = 'busy';
  static const String wrongNumber = 'wrong_number';
  static const String callbackRequested = 'callback_requested';
  static const String notInterested = 'not_interested';
  static const String interested = 'interested';
  static const String other = 'other';

  static const List<String> values = [
    connected,
    noAnswer,
    busy,
    wrongNumber,
    callbackRequested,
    notInterested,
    interested,
    other,
  ];
}

/// Activity entity representing a CRM activity
class Activity extends Equatable {
  final int id;
  final int leadId;
  final String leadName;
  final String type;
  final String? notes;
  final int? duration; // Duration in seconds for calls
  final String? outcome;
  final String? location; // For site visits
  final double? latitude;
  final double? longitude;
  final List<String>? images; // For site visit photos
  final int createdBy;
  final String? createdByName;
  final DateTime createdAt;

  const Activity({
    required this.id,
    required this.leadId,
    required this.leadName,
    required this.type,
    this.notes,
    this.duration,
    this.outcome,
    this.location,
    this.latitude,
    this.longitude,
    this.images,
    required this.createdBy,
    this.createdByName,
    required this.createdAt,
  });

  /// Get display name for activity type
  String get displayType {
    switch (type) {
      case ActivityType.call:
        return 'Phone Call';
      case ActivityType.whatsapp:
        return 'WhatsApp';
      case ActivityType.sms:
        return 'SMS';
      case ActivityType.email:
        return 'Email';
      case ActivityType.siteVisit:
        return 'Site Visit';
      case ActivityType.meeting:
        return 'Meeting';
      case ActivityType.note:
        return 'Note';
      case ActivityType.leadCreated:
        return 'Lead Created';
      case ActivityType.leadAssigned:
        return 'Assignment';
      case ActivityType.statusChange:
        return 'Status Change';
      case ActivityType.priorityChange:
        return 'Priority Change';
      default:
        return 'Other';
    }
  }

  /// Check if this activity is a system/lifecycle event
  bool get isSystemActivity => ActivityType.isSystemType(type);

  /// Get display duration in human readable format
  String? get displayDuration {
    if (duration == null) return null;
    final minutes = duration! ~/ 60;
    final seconds = duration! % 60;
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }

  /// Get display outcome
  String? get displayOutcome {
    if (outcome == null) return null;
    return outcome!.replaceAll('_', ' ').toUpperCase();
  }

  /// Check if activity has location data
  bool get hasLocation => latitude != null && longitude != null;

  /// Check if activity has images
  bool get hasImages => images != null && images!.isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        leadId,
        leadName,
        type,
        notes,
        duration,
        outcome,
        location,
        latitude,
        longitude,
        images,
        createdBy,
        createdByName,
        createdAt,
      ];
}

/// Filter for activities
class ActivityFilter extends Equatable {
  final int? leadId;
  final String? type;
  final String? outcome;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? userId;

  const ActivityFilter({
    this.leadId,
    this.type,
    this.outcome,
    this.startDate,
    this.endDate,
    this.userId,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (leadId != null) params['lead_id'] = leadId;
    if (type != null) params['type'] = type;
    if (outcome != null) params['outcome'] = outcome;
    if (startDate != null) params['start_date'] = startDate!.toIso8601String();
    if (endDate != null) params['end_date'] = endDate!.toIso8601String();
    if (userId != null) params['user_id'] = userId;
    return params;
  }

  @override
  List<Object?> get props => [leadId, type, outcome, startDate, endDate, userId];
}
