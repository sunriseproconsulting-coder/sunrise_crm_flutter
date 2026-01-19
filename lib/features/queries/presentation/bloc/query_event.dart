import 'package:equatable/equatable.dart';

import '../../domain/entities/query.dart';

abstract class QueryEvent extends Equatable {
  const QueryEvent();

  @override
  List<Object?> get props => [];
}

class LoadQueries extends QueryEvent {
  final QueryFilter? filter;

  const LoadQueries({this.filter});

  @override
  List<Object?> get props => [filter];
}

class LoadMoreQueries extends QueryEvent {
  const LoadMoreQueries();
}

class LoadQueriesByLead extends QueryEvent {
  final int leadId;

  const LoadQueriesByLead(this.leadId);

  @override
  List<Object?> get props => [leadId];
}

class GetQueryDetail extends QueryEvent {
  final int queryId;

  const GetQueryDetail(this.queryId);

  @override
  List<Object?> get props => [queryId];
}

class RaiseQueryEvent extends QueryEvent {
  final int leadId;
  final String queryText;
  final String priority;
  final String? category;

  const RaiseQueryEvent({
    required this.leadId,
    required this.queryText,
    this.priority = 'medium',
    this.category,
  });

  @override
  List<Object?> get props => [leadId, queryText, priority, category];
}

class ReplyToQueryEvent extends QueryEvent {
  final int queryId;
  final String replyText;
  final List<String>? attachments;

  const ReplyToQueryEvent({
    required this.queryId,
    required this.replyText,
    this.attachments,
  });

  @override
  List<Object?> get props => [queryId, replyText, attachments];
}

class CloseQueryEvent extends QueryEvent {
  final int queryId;

  const CloseQueryEvent(this.queryId);

  @override
  List<Object?> get props => [queryId];
}

class AssignQueryEvent extends QueryEvent {
  final int queryId;
  final int userId;

  const AssignQueryEvent({
    required this.queryId,
    required this.userId,
  });

  @override
  List<Object?> get props => [queryId, userId];
}

class UpdateQueryStatusEvent extends QueryEvent {
  final int queryId;
  final String status;

  const UpdateQueryStatusEvent({
    required this.queryId,
    required this.status,
  });

  @override
  List<Object?> get props => [queryId, status];
}

class RefreshQueries extends QueryEvent {
  const RefreshQueries();
}
