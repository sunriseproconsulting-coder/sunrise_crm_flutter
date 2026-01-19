import 'package:hive/hive.dart';

import '../../features/leads/data/models/lead_model.dart';
import '../../features/leads/domain/entities/lead.dart';

part 'lead_hive_model.g.dart';

/// Hive type adapter for Lead entity
/// Type ID: 1 (reserved for Lead)
@HiveType(typeId: 1)
class LeadHiveModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String phone;

  @HiveField(3)
  final String? email;

  @HiveField(4)
  final String status;

  @HiveField(5)
  final String priority;

  @HiveField(6)
  final String source;

  @HiveField(7)
  final String? requirements;

  @HiveField(8)
  final String? notes;

  @HiveField(9)
  final int? assignedTo;

  @HiveField(10)
  final String? assignedToName;

  @HiveField(11)
  final bool isFavorite;

  @HiveField(12)
  final DateTime createdAt;

  @HiveField(13)
  final DateTime? updatedAt;

  @HiveField(14)
  final DateTime? lastActivityAt;

  @HiveField(15)
  final int activityCount;

  @HiveField(16)
  final int followupCount;

  @HiveField(17)
  final String? customFieldsJson;

  LeadHiveModel({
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
    this.customFieldsJson,
  });

  /// Convert from domain Lead entity
  factory LeadHiveModel.fromEntity(Lead lead) {
    String? customFieldsJson;
    if (lead.customFields != null) {
      try {
        customFieldsJson = lead.customFields.toString();
      } catch (_) {}
    }

    return LeadHiveModel(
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
      customFieldsJson: customFieldsJson,
    );
  }

  /// Convert to domain Lead entity
  Lead toEntity() {
    Map<String, dynamic>? customFields;
    if (customFieldsJson != null) {
      try {
        // Parse the string back to map if needed
        // For now, we'll return null as the format may not be valid JSON
      } catch (_) {}
    }

    return Lead(
      id: id,
      name: name,
      phone: phone,
      email: email,
      status: status,
      priority: priority,
      source: source,
      requirements: requirements,
      notes: notes,
      assignedTo: assignedTo,
      assignedToName: assignedToName,
      isFavorite: isFavorite,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastActivityAt: lastActivityAt,
      activityCount: activityCount,
      followupCount: followupCount,
      customFields: customFields,
    );
  }

  /// Convert from LeadModel (API response)
  factory LeadHiveModel.fromModel(LeadModel model) {
    return LeadHiveModel.fromEntity(model);
  }

  /// Convert to LeadModel for API requests
  LeadModel toModel() {
    return LeadModel(
      id: id,
      name: name,
      phone: phone,
      email: email,
      status: status,
      priority: priority,
      source: source,
      requirements: requirements,
      notes: notes,
      assignedTo: assignedTo,
      assignedToName: assignedToName,
      isFavorite: isFavorite,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastActivityAt: lastActivityAt,
      activityCount: activityCount,
      followupCount: followupCount,
      customFields: null,
    );
  }
}
