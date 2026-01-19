import 'package:equatable/equatable.dart';

import '../../domain/entities/lead.dart';

abstract class LeadEvent extends Equatable {
  const LeadEvent();

  @override
  List<Object?> get props => [];
}

/// Load leads with optional filter
class LoadLeads extends LeadEvent {
  final int page;
  final LeadFilter? filter;
  final bool refresh;
  final bool forceNetwork;

  const LoadLeads({
    this.page = 1,
    this.filter,
    this.refresh = false,
    this.forceNetwork = false,
  });

  @override
  List<Object?> get props => [page, filter, refresh, forceNetwork];
}

/// Load more leads (pagination)
class LoadMoreLeads extends LeadEvent {
  const LoadMoreLeads();
}

/// Refresh leads list
class RefreshLeads extends LeadEvent {
  final bool forceNetwork;

  const RefreshLeads({this.forceNetwork = false});

  @override
  List<Object?> get props => [forceNetwork];
}

/// Search leads
class SearchLeads extends LeadEvent {
  final String query;

  const SearchLeads(this.query);

  @override
  List<Object?> get props => [query];
}

/// Apply filter
class ApplyFilter extends LeadEvent {
  final LeadFilter filter;

  const ApplyFilter(this.filter);

  @override
  List<Object?> get props => [filter];
}

/// Clear filter
class ClearFilter extends LeadEvent {
  const ClearFilter();
}

/// Get single lead by ID
class GetLeadDetail extends LeadEvent {
  final int id;
  final bool forceNetwork;

  const GetLeadDetail(this.id, {this.forceNetwork = false});

  @override
  List<Object?> get props => [id, forceNetwork];
}

/// Create new lead
class CreateLeadEvent extends LeadEvent {
  final Lead lead;

  const CreateLeadEvent(this.lead);

  @override
  List<Object?> get props => [lead];
}

/// Update existing lead
class UpdateLeadEvent extends LeadEvent {
  final Lead lead;

  const UpdateLeadEvent(this.lead);

  @override
  List<Object?> get props => [lead];
}

/// Update a single lead in the current list (no network call)
class UpdateLeadInList extends LeadEvent {
  final Lead lead;
  const UpdateLeadInList(this.lead);

  @override
  List<Object?> get props => [lead];
}

/// Delete lead
class DeleteLeadEvent extends LeadEvent {
  final int id;

  const DeleteLeadEvent(this.id);

  @override
  List<Object?> get props => [id];
}

/// Toggle lead favorite
class ToggleFavorite extends LeadEvent {
  final int id;

  const ToggleFavorite(this.id);

  @override
  List<Object?> get props => [id];
}

/// Update lead status
class UpdateLeadStatusEvent extends LeadEvent {
  final int id;
  final String status;

  const UpdateLeadStatusEvent({
    required this.id,
    required this.status,
  });

  @override
  List<Object?> get props => [id, status];
}

/// Assign lead to user
class AssignLeadEvent extends LeadEvent {
  final int leadId;
  final int userId;

  const AssignLeadEvent({
    required this.leadId,
    required this.userId,
  });

  @override
  List<Object?> get props => [leadId, userId];
}

/// Load favorites
class LoadFavorites extends LeadEvent {
  const LoadFavorites();
}
