import '../../domain/entities/lead.dart';

/// Lead model for serialization/deserialization
class LeadModel extends Lead {
  const LeadModel({
    required super.id,
    required super.name,
    required super.phone,
    super.email,
    required super.status,
    required super.priority,
    required super.source,
    super.requirements,
    super.notes,
    super.assignedTo,
    super.assignedToName,
    super.isFavorite,
    required super.createdAt,
    super.updatedAt,
    super.lastActivityAt,
    super.activityCount,
    super.followupCount,
    super.customFields,
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    // Normalize priority - API might return 'medium' which maps to 'warm'
    String priority = (json['priority'] ?? 'cold').toString().toLowerCase();
    if (priority == 'medium' || priority == 'normal') {
      priority = 'warm';
    } else if (priority == 'high' || priority == 'urgent') {
      priority = 'hot';
    } else if (priority == 'low') {
      priority = 'cold';
    }
    // Ensure priority is one of the valid values
    if (!['hot', 'warm', 'cold'].contains(priority)) {
      priority = 'cold';
    }

    return LeadModel(
      id: _parseInt(json['id']),
      name: json['name'] ?? json['full_name'] ?? '',
      phone: json['phone'] ?? json['mobile'] ?? '',
      email: json['email'],
      status: (json['status'] ?? 'new').toString().toLowerCase(),
      priority: priority,
      source: json['source'] ?? json['lead_source'] ?? 'Other',
      requirements: json['requirements'] ?? json['property_requirement'],
      notes: json['notes'] ?? json['remarks'],
      assignedTo: json['assigned_to'] != null
          ? _parseInt(json['assigned_to'])
          : null,
      assignedToName: json['assigned_to_name'] ?? json['assignedToName'],
      isFavorite: json['is_favorite'] == true ||
          json['is_favorite'] == 1 ||
          json['isFavorite'] == true ||
          json['is_favourite'] == true ||
          json['is_favourite'] == 1,
      createdAt: _parseDateTime(json['created_at'] ?? json['createdAt']),
      updatedAt: json['updated_at'] != null
          ? _parseDateTime(json['updated_at'])
          : null,
      lastActivityAt: json['last_activity_at'] != null
          ? _parseDateTime(json['last_activity_at'])
          : null,
      activityCount: _parseInt(json['activity_count'] ?? json['activityCount']),
      followupCount: _parseInt(json['followup_count'] ?? json['followupCount']),
      customFields: json['custom_fields'] ?? json['customFields'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'status': status,
      'priority': priority,
      'source': source,
      'requirements': requirements,
      'notes': notes,
      'assigned_to': assignedTo,
      'assigned_to_name': assignedToName,
      'is_favorite': isFavorite,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'last_activity_at': lastActivityAt?.toIso8601String(),
      'activity_count': activityCount,
      'followup_count': followupCount,
      'custom_fields': customFields,
    };
  }

  /// Convert to request body for create/update
  Map<String, dynamic> toRequestBody() {
    final body = <String, dynamic>{
      'name': name,
      'phone': phone,
      'status': status,
      'priority': priority,
      'source': source,
    };

    if (email != null && email!.isNotEmpty) body['email'] = email;
    if (requirements != null) body['requirements'] = requirements;
    if (notes != null) body['notes'] = notes;
    if (assignedTo != null) body['assigned_to'] = assignedTo;
    if (customFields != null) body['custom_fields'] = customFields;

    return body;
  }

  factory LeadModel.fromEntity(Lead lead) {
    return LeadModel(
      id: lead.id,
      name: lead.name,
      phone: lead.phone,
      email: lead.email,
      status: lead.status,
      priority: lead.priority,
      source: lead.source,
      requirements: lead.requirements,
      notes: lead.notes,
      assignedTo: lead.assignedTo,
      assignedToName: lead.assignedToName,
      isFavorite: lead.isFavorite,
      createdAt: lead.createdAt,
      updatedAt: lead.updatedAt,
      lastActivityAt: lead.lastActivityAt,
      activityCount: lead.activityCount,
      followupCount: lead.followupCount,
      customFields: lead.customFields,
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

double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

DateTime _parseDateTime(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
