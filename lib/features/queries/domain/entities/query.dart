import 'package:equatable/equatable.dart';

/// Lead Query entity
class LeadQuery extends Equatable {
  final int id;
  final int leadId;
  final String? leadName;
  final String queryText;
  final String status; // open, in_progress, resolved, closed
  final String priority; // low, medium, high
  final String? category;
  final int? raisedBy;
  final String? raisedByName;
  final int? assignedTo;
  final String? assignedToName;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;
  final List<QueryReply> replies;

  const LeadQuery({
    required this.id,
    required this.leadId,
    this.leadName,
    required this.queryText,
    required this.status,
    this.priority = 'medium',
    this.category,
    this.raisedBy,
    this.raisedByName,
    this.assignedTo,
    this.assignedToName,
    required this.createdAt,
    this.updatedAt,
    this.resolvedAt,
    this.replies = const [],
  });

  bool get isOpen => status == 'open';
  bool get isResolved => status == 'resolved' || status == 'closed';

  LeadQuery copyWith({
    int? id,
    int? leadId,
    String? leadName,
    String? queryText,
    String? status,
    String? priority,
    String? category,
    int? raisedBy,
    String? raisedByName,
    int? assignedTo,
    String? assignedToName,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    List<QueryReply>? replies,
  }) {
    return LeadQuery(
      id: id ?? this.id,
      leadId: leadId ?? this.leadId,
      leadName: leadName ?? this.leadName,
      queryText: queryText ?? this.queryText,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      raisedBy: raisedBy ?? this.raisedBy,
      raisedByName: raisedByName ?? this.raisedByName,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToName: assignedToName ?? this.assignedToName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      replies: replies ?? this.replies,
    );
  }

  @override
  List<Object?> get props => [
        id,
        leadId,
        leadName,
        queryText,
        status,
        priority,
        category,
        raisedBy,
        raisedByName,
        assignedTo,
        assignedToName,
        createdAt,
        updatedAt,
        resolvedAt,
        replies,
      ];
}

/// Query Reply entity
class QueryReply extends Equatable {
  final int id;
  final int queryId;
  final String replyText;
  final int repliedBy;
  final String? repliedByName;
  final DateTime createdAt;
  final List<String>? attachments;

  const QueryReply({
    required this.id,
    required this.queryId,
    required this.replyText,
    required this.repliedBy,
    this.repliedByName,
    required this.createdAt,
    this.attachments,
  });

  QueryReply copyWith({
    int? id,
    int? queryId,
    String? replyText,
    int? repliedBy,
    String? repliedByName,
    DateTime? createdAt,
    List<String>? attachments,
  }) {
    return QueryReply(
      id: id ?? this.id,
      queryId: queryId ?? this.queryId,
      replyText: replyText ?? this.replyText,
      repliedBy: repliedBy ?? this.repliedBy,
      repliedByName: repliedByName ?? this.repliedByName,
      createdAt: createdAt ?? this.createdAt,
      attachments: attachments ?? this.attachments,
    );
  }

  @override
  List<Object?> get props => [
        id,
        queryId,
        replyText,
        repliedBy,
        repliedByName,
        createdAt,
        attachments,
      ];
}

/// Query status constants
class QueryStatus {
  static const String open = 'open';
  static const String inProgress = 'in_progress';
  static const String resolved = 'resolved';
  static const String closed = 'closed';

  static const List<String> values = [open, inProgress, resolved, closed];
}

/// Query priority constants
class QueryPriority {
  static const String low = 'low';
  static const String medium = 'medium';
  static const String high = 'high';

  static const List<String> values = [low, medium, high];
}

/// Query filter for list queries
class QueryFilter extends Equatable {
  final String? status;
  final String? priority;
  final int? leadId;
  final int? assignedTo;
  final DateTime? fromDate;
  final DateTime? toDate;

  const QueryFilter({
    this.status,
    this.priority,
    this.leadId,
    this.assignedTo,
    this.fromDate,
    this.toDate,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    if (priority != null) params['priority'] = priority;
    if (leadId != null) params['lead_id'] = leadId;
    if (assignedTo != null) params['assigned_to'] = assignedTo;
    if (fromDate != null) params['from_date'] = fromDate!.toIso8601String();
    if (toDate != null) params['to_date'] = toDate!.toIso8601String();
    return params;
  }

  @override
  List<Object?> get props => [status, priority, leadId, assignedTo, fromDate, toDate];
}
