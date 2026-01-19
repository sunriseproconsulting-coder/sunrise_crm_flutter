import 'package:equatable/equatable.dart';

/// Follow-up status types
class FollowupStatus {
  static const String pending = 'pending';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
  static const String snoozed = 'snoozed';

  static const List<String> values = [pending, completed, cancelled, snoozed];
}

/// Follow-up priority types
class FollowupPriority {
  static const String low = 'low';
  static const String medium = 'medium';
  static const String high = 'high';
  static const String urgent = 'urgent';

  static const List<String> values = [low, medium, high, urgent];
}

/// Follow-up type
class FollowupType {
  static const String call = 'call';
  static const String meeting = 'meeting';
  static const String siteVisit = 'site_visit';
  static const String email = 'email';
  static const String whatsapp = 'whatsapp';
  static const String other = 'other';

  static const List<String> values = [call, meeting, siteVisit, email, whatsapp, other];
}

/// Follow-up entity
class Followup extends Equatable {
  final int id;
  final int leadId;
  final String leadName;
  final String? leadPhone;
  final DateTime scheduledAt;
  final String type;
  final String priority;
  final String status;
  final String? notes;
  final String? completionNotes;
  final DateTime? completedAt;
  final DateTime? snoozedUntil;
  final int createdBy;
  final String? createdByName;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Followup({
    required this.id,
    required this.leadId,
    required this.leadName,
    this.leadPhone,
    required this.scheduledAt,
    required this.type,
    required this.priority,
    required this.status,
    this.notes,
    this.completionNotes,
    this.completedAt,
    this.snoozedUntil,
    required this.createdBy,
    this.createdByName,
    required this.createdAt,
    this.updatedAt,
  });

  /// Check if follow-up is overdue
  bool get isOverdue {
    if (status != FollowupStatus.pending) return false;
    return scheduledAt.isBefore(DateTime.now());
  }

  /// Check if follow-up is today
  bool get isToday {
    final now = DateTime.now();
    return scheduledAt.year == now.year &&
        scheduledAt.month == now.month &&
        scheduledAt.day == now.day;
  }

  /// Check if follow-up is upcoming (within next 7 days)
  bool get isUpcoming {
    if (status != FollowupStatus.pending) return false;
    final now = DateTime.now();
    final weekLater = now.add(const Duration(days: 7));
    return scheduledAt.isAfter(now) && scheduledAt.isBefore(weekLater);
  }

  /// Get display type
  String get displayType {
    switch (type) {
      case FollowupType.call:
        return 'Phone Call';
      case FollowupType.meeting:
        return 'Meeting';
      case FollowupType.siteVisit:
        return 'Site Visit';
      case FollowupType.email:
        return 'Email';
      case FollowupType.whatsapp:
        return 'WhatsApp';
      default:
        return 'Other';
    }
  }

  /// Get display status
  String get displayStatus {
    switch (status) {
      case FollowupStatus.pending:
        return 'Pending';
      case FollowupStatus.completed:
        return 'Completed';
      case FollowupStatus.cancelled:
        return 'Cancelled';
      case FollowupStatus.snoozed:
        return 'Snoozed';
      default:
        return status;
    }
  }

  /// Get display priority
  String get displayPriority {
    switch (priority) {
      case FollowupPriority.low:
        return 'Low';
      case FollowupPriority.medium:
        return 'Medium';
      case FollowupPriority.high:
        return 'High';
      case FollowupPriority.urgent:
        return 'Urgent';
      default:
        return priority;
    }
  }

  /// Get formatted scheduled time
  String get formattedScheduledTime {
    return '${scheduledAt.hour.toString().padLeft(2, '0')}:${scheduledAt.minute.toString().padLeft(2, '0')}';
  }

  /// Get formatted scheduled date
  String get formattedScheduledDate {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${scheduledAt.day} ${months[scheduledAt.month - 1]} ${scheduledAt.year}';
  }

  /// Priority level for sorting (higher = more urgent)
  int get priorityLevel {
    switch (priority) {
      case FollowupPriority.urgent:
        return 4;
      case FollowupPriority.high:
        return 3;
      case FollowupPriority.medium:
        return 2;
      case FollowupPriority.low:
        return 1;
      default:
        return 0;
    }
  }

  @override
  List<Object?> get props => [
        id,
        leadId,
        leadName,
        leadPhone,
        scheduledAt,
        type,
        priority,
        status,
        notes,
        completionNotes,
        completedAt,
        snoozedUntil,
        createdBy,
        createdByName,
        createdAt,
        updatedAt,
      ];
}

/// Filter for follow-ups
class FollowupFilter extends Equatable {
  final int? leadId;
  final String? status;
  final String? priority;
  final String? type;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isOverdue;
  final bool? isToday;

  const FollowupFilter({
    this.leadId,
    this.status,
    this.priority,
    this.type,
    this.startDate,
    this.endDate,
    this.isOverdue,
    this.isToday,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (leadId != null) params['lead_id'] = leadId;
    if (status != null) params['status'] = status;
    if (priority != null) params['priority'] = priority;
    if (type != null) params['type'] = type;
    if (startDate != null) params['start_date'] = startDate!.toIso8601String();
    if (endDate != null) params['end_date'] = endDate!.toIso8601String();
    if (isOverdue == true) params['is_overdue'] = true;
    if (isToday == true) params['is_today'] = true;
    return params;
  }

  @override
  List<Object?> get props => [leadId, status, priority, type, startDate, endDate, isOverdue, isToday];
}
