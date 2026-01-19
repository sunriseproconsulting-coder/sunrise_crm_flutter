import '../../domain/entities/activity.dart';

/// Activity model for serialization/deserialization
class ActivityModel extends Activity {
  const ActivityModel({
    required super.id,
    required super.leadId,
    required super.leadName,
    required super.type,
    super.notes,
    super.duration,
    super.outcome,
    super.location,
    super.latitude,
    super.longitude,
    super.images,
    required super.createdBy,
    super.createdByName,
    required super.createdAt,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: _parseInt(json['id']),
      leadId: _parseInt(json['lead_id'] ?? json['leadId']),
      leadName: json['lead_name'] ?? json['leadName'] ?? '',
      type: json['type'] ?? json['activity_type'] ?? 'other',
      notes: json['notes'] ?? json['description'],
      duration: json['duration'] != null ? _parseInt(json['duration']) : null,
      outcome: json['outcome'] ?? json['call_outcome'],
      location: json['location'] ?? json['address'],
      latitude: _parseDouble(json['latitude'] ?? json['lat']),
      longitude: _parseDouble(json['longitude'] ?? json['lng']),
      images: json['images'] != null
          ? List<String>.from(json['images'])
          : json['photos'] != null
              ? List<String>.from(json['photos'])
              : null,
      createdBy: _parseInt(json['created_by'] ?? json['user_id']),
      createdByName: json['created_by_name'] ?? json['user_name'],
      createdAt: _parseDateTime(json['created_at'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'lead_name': leadName,
      'type': type,
      'notes': notes,
      'duration': duration,
      'outcome': outcome,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'images': images,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create request body for logging activity
  static Map<String, dynamic> createRequestBody({
    required int leadId,
    required String type,
    String? notes,
    int? duration,
    String? outcome,
    String? location,
    double? latitude,
    double? longitude,
    List<String>? images,
  }) {
    final body = <String, dynamic>{
      'lead_id': leadId,
      'type': type,
    };

    if (notes != null && notes.isNotEmpty) body['notes'] = notes;
    if (duration != null) body['duration'] = duration;
    if (outcome != null) body['outcome'] = outcome;
    if (location != null) body['location'] = location;
    if (latitude != null) body['latitude'] = latitude;
    if (longitude != null) body['longitude'] = longitude;
    if (images != null && images.isNotEmpty) body['images'] = images;

    return body;
  }

  factory ActivityModel.fromEntity(Activity activity) {
    return ActivityModel(
      id: activity.id,
      leadId: activity.leadId,
      leadName: activity.leadName,
      type: activity.type,
      notes: activity.notes,
      duration: activity.duration,
      outcome: activity.outcome,
      location: activity.location,
      latitude: activity.latitude,
      longitude: activity.longitude,
      images: activity.images,
      createdBy: activity.createdBy,
      createdByName: activity.createdByName,
      createdAt: activity.createdAt,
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
