import '../../domain/entities/followup.dart';

/// Follow-up model for serialization/deserialization
class FollowupModel extends Followup {
  const FollowupModel({
    required super.id,
    required super.leadId,
    required super.leadName,
    super.leadPhone,
    required super.scheduledAt,
    required super.type,
    required super.priority,
    required super.status,
    super.notes,
    super.completionNotes,
    super.completedAt,
    super.snoozedUntil,
    required super.createdBy,
    super.createdByName,
    required super.createdAt,
    super.updatedAt,
  });

  factory FollowupModel.fromJson(Map<String, dynamic> json) {
    return FollowupModel(
      id: _parseInt(json['id']),
      leadId: _parseInt(json['lead_id'] ?? json['leadId']),
      leadName: json['lead_name'] ?? json['leadName'] ?? '',
      leadPhone: json['lead_phone'] ?? json['leadPhone'],
      scheduledAt: _parseDateTime(json['scheduled_at'] ?? json['scheduledAt']),
      type: json['type'] ?? json['followup_type'] ?? FollowupType.call,
      priority: json['priority'] ?? FollowupPriority.medium,
      status: json['status'] ?? FollowupStatus.pending,
      notes: json['notes'] ?? json['description'],
      completionNotes: json['completion_notes'] ?? json['completionNotes'],
      completedAt: json['completed_at'] != null
          ? _parseDateTime(json['completed_at'])
          : json['completedAt'] != null
              ? _parseDateTime(json['completedAt'])
              : null,
      snoozedUntil: json['snoozed_until'] != null
          ? _parseDateTime(json['snoozed_until'])
          : json['snoozedUntil'] != null
              ? _parseDateTime(json['snoozedUntil'])
              : null,
      createdBy: _parseInt(json['created_by'] ?? json['user_id']),
      createdByName: json['created_by_name'] ?? json['user_name'],
      createdAt: _parseDateTime(json['created_at'] ?? json['createdAt']),
      updatedAt: json['updated_at'] != null
          ? _parseDateTime(json['updated_at'])
          : json['updatedAt'] != null
              ? _parseDateTime(json['updatedAt'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'lead_name': leadName,
      'lead_phone': leadPhone,
      'scheduled_at': scheduledAt.toIso8601String(),
      'type': type,
      'priority': priority,
      'status': status,
      'notes': notes,
      'completion_notes': completionNotes,
      'completed_at': completedAt?.toIso8601String(),
      'snoozed_until': snoozedUntil?.toIso8601String(),
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create request body for creating a follow-up
  static Map<String, dynamic> createRequestBody({
    required int leadId,
    required DateTime scheduledAt,
    required String type,
    required String priority,
    String? notes,
  }) {
    final body = <String, dynamic>{
      'lead_id': leadId,
      'scheduled_at': scheduledAt.toIso8601String(),
      'type': type,
      'priority': priority,
    };

    if (notes != null && notes.isNotEmpty) body['notes'] = notes;

    return body;
  }

  /// Create request body for updating a follow-up
  static Map<String, dynamic> updateRequestBody({
    DateTime? scheduledAt,
    String? type,
    String? priority,
    String? notes,
  }) {
    final body = <String, dynamic>{};

    if (scheduledAt != null) body['scheduled_at'] = scheduledAt.toIso8601String();
    if (type != null) body['type'] = type;
    if (priority != null) body['priority'] = priority;
    if (notes != null) body['notes'] = notes;

    return body;
  }

  factory FollowupModel.fromEntity(Followup followup) {
    return FollowupModel(
      id: followup.id,
      leadId: followup.leadId,
      leadName: followup.leadName,
      leadPhone: followup.leadPhone,
      scheduledAt: followup.scheduledAt,
      type: followup.type,
      priority: followup.priority,
      status: followup.status,
      notes: followup.notes,
      completionNotes: followup.completionNotes,
      completedAt: followup.completedAt,
      snoozedUntil: followup.snoozedUntil,
      createdBy: followup.createdBy,
      createdByName: followup.createdByName,
      createdAt: followup.createdAt,
      updatedAt: followup.updatedAt,
    );
  }
}

// Helper functions
int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

DateTime _parseDateTime(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
