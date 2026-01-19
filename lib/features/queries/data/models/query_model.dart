import '../../domain/entities/query.dart';

class LeadQueryModel extends LeadQuery {
  const LeadQueryModel({
    required super.id,
    required super.leadId,
    super.leadName,
    required super.queryText,
    required super.status,
    super.priority,
    super.category,
    super.raisedBy,
    super.raisedByName,
    super.assignedTo,
    super.assignedToName,
    required super.createdAt,
    super.updatedAt,
    super.resolvedAt,
    super.replies,
  });

  factory LeadQueryModel.fromJson(Map<String, dynamic> json) {
    return LeadQueryModel(
      id: json['id'] != null
          ? (json['id'] is String ? int.parse(json['id']) : json['id'] as int)
          : 0,
      leadId: json['lead_id'] != null
          ? (json['lead_id'] is String ? int.parse(json['lead_id']) : json['lead_id'] as int)
          : 0,
      leadName: json['lead_name'],
      queryText: json['query_text'] ?? json['query'] ?? '',
      status: json['status'] ?? 'open',
      priority: json['priority'] ?? 'medium',
      category: json['category'],
      raisedBy: json['raised_by'] != null
          ? (json['raised_by'] is String ? int.parse(json['raised_by']) : json['raised_by'])
          : null,
      raisedByName: json['raised_by_name'],
      assignedTo: json['assigned_to'] != null
          ? (json['assigned_to'] is String ? int.parse(json['assigned_to']) : json['assigned_to'])
          : null,
      assignedToName: json['assigned_to_name'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at']) : null,
      replies: json['replies'] != null
          ? (json['replies'] as List)
              .map((r) => QueryReplyModel.fromJson(r))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'lead_name': leadName,
      'query_text': queryText,
      'status': status,
      'priority': priority,
      'category': category,
      'raised_by': raisedBy,
      'raised_by_name': raisedByName,
      'assigned_to': assignedTo,
      'assigned_to_name': assignedToName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
      'replies': replies.map((r) => (r as QueryReplyModel).toJson()).toList(),
    };
  }

  static LeadQuery toEntity(LeadQueryModel model) => model;
}

class QueryReplyModel extends QueryReply {
  const QueryReplyModel({
    required super.id,
    required super.queryId,
    required super.replyText,
    required super.repliedBy,
    super.repliedByName,
    required super.createdAt,
    super.attachments,
  });

  factory QueryReplyModel.fromJson(Map<String, dynamic> json) {
    // API returns user_id/user_name, Flutter expects replied_by/replied_by_name
    final repliedById = json['replied_by'] ?? json['user_id'];
    return QueryReplyModel(
      id: json['id'] != null
          ? (json['id'] is String ? int.parse(json['id']) : json['id'] as int)
          : 0,
      queryId: json['query_id'] != null
          ? (json['query_id'] is String ? int.parse(json['query_id']) : json['query_id'] as int)
          : 0,
      replyText: json['reply_text'] ?? json['reply'] ?? '',
      repliedBy: repliedById != null
          ? (repliedById is String ? int.parse(repliedById) : repliedById as int)
          : 0,
      repliedByName: json['replied_by_name'] ?? json['user_name'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      attachments: json['attachments'] != null
          ? List<String>.from(json['attachments'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'query_id': queryId,
      'reply_text': replyText,
      'replied_by': repliedBy,
      'replied_by_name': repliedByName,
      'created_at': createdAt.toIso8601String(),
      'attachments': attachments,
    };
  }
}
