import 'package:equatable/equatable.dart';

import '../../domain/entities/cold_calling.dart';

abstract class ColdCallingState extends Equatable {
  const ColdCallingState();

  @override
  List<Object?> get props => [];
}

class ColdCallingInitial extends ColdCallingState {}

// Data States
class ColdCallingDataLoading extends ColdCallingState {}

class ColdCallingDataLoaded extends ColdCallingState {
  final List<ColdCallingData> data;
  final ColdCallingFilter filter;

  const ColdCallingDataLoaded(this.data, [this.filter = const ColdCallingFilter()]);

  @override
  List<Object?> get props => [data, filter];
}

class ColdCallingDataError extends ColdCallingState {
  final String message;

  const ColdCallingDataError(this.message);

  @override
  List<Object?> get props => [message];
}

class ColdCallingDataDetailLoading extends ColdCallingState {}

class ColdCallingDataDetailLoaded extends ColdCallingState {
  final ColdCallingData data;

  const ColdCallingDataDetailLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

class ColdCallingDataDetailError extends ColdCallingState {
  final String message;

  const ColdCallingDataDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

class ColdCallingDataCreating extends ColdCallingState {}

class ColdCallingDataCreated extends ColdCallingState {
  final ColdCallingData data;

  const ColdCallingDataCreated(this.data);

  @override
  List<Object?> get props => [data];
}

class ColdCallingDataCreateError extends ColdCallingState {
  final String message;

  const ColdCallingDataCreateError(this.message);

  @override
  List<Object?> get props => [message];
}

class ColdCallingDataUpdating extends ColdCallingState {}

class ColdCallingDataUpdated extends ColdCallingState {
  final ColdCallingData data;

  const ColdCallingDataUpdated(this.data);

  @override
  List<Object?> get props => [data];
}

class ColdCallingDataUpdateError extends ColdCallingState {
  final String message;

  const ColdCallingDataUpdateError(this.message);

  @override
  List<Object?> get props => [message];
}

class ColdCallingDataDeleting extends ColdCallingState {}

class ColdCallingDataDeleted extends ColdCallingState {
  final int id;

  const ColdCallingDataDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

class ColdCallingDataDeleteError extends ColdCallingState {
  final String message;

  const ColdCallingDataDeleteError(this.message);

  @override
  List<Object?> get props => [message];
}

// Assignment States
class AssignmentLoading extends ColdCallingState {}

class AssignmentComplete extends ColdCallingState {
  final List<ColdCallingData> assigned;

  const AssignmentComplete(this.assigned);

  @override
  List<Object?> get props => [assigned];
}

class AssignmentError extends ColdCallingState {
  final String message;

  const AssignmentError(this.message);

  @override
  List<Object?> get props => [message];
}

// Call Logging States
class CallLogging extends ColdCallingState {}

class CallLogged extends ColdCallingState {
  final ColdCallingData data;

  const CallLogged(this.data);

  @override
  List<Object?> get props => [data];
}

class CallLogError extends ColdCallingState {
  final String message;

  const CallLogError(this.message);

  @override
  List<Object?> get props => [message];
}

class ConvertingToLead extends ColdCallingState {}

class ConvertedToLead extends ColdCallingState {
  final ColdCallingData data;

  const ConvertedToLead(this.data);

  @override
  List<Object?> get props => [data];
}

class ConvertToLeadError extends ColdCallingState {
  final String message;

  const ConvertToLeadError(this.message);

  @override
  List<Object?> get props => [message];
}

// Stats States
class ColdCallingStatsLoading extends ColdCallingState {}

class ColdCallingStatsLoaded extends ColdCallingState {
  final ColdCallingStats stats;

  const ColdCallingStatsLoaded(this.stats);

  @override
  List<Object?> get props => [stats];
}

class ColdCallingStatsError extends ColdCallingState {
  final String message;

  const ColdCallingStatsError(this.message);

  @override
  List<Object?> get props => [message];
}

// Society States
class SocietiesLoading extends ColdCallingState {}

class SocietiesLoaded extends ColdCallingState {
  final List<Society> societies;

  const SocietiesLoaded(this.societies);

  @override
  List<Object?> get props => [societies];
}

class SocietiesError extends ColdCallingState {
  final String message;

  const SocietiesError(this.message);

  @override
  List<Object?> get props => [message];
}

class SocietyDetailLoading extends ColdCallingState {}

class SocietyDetailLoaded extends ColdCallingState {
  final Society society;

  const SocietyDetailLoaded(this.society);

  @override
  List<Object?> get props => [society];
}

class SocietyDetailError extends ColdCallingState {
  final String message;

  const SocietyDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

class SocietyCreating extends ColdCallingState {}

class SocietyCreated extends ColdCallingState {
  final Society society;

  const SocietyCreated(this.society);

  @override
  List<Object?> get props => [society];
}

class SocietyCreateError extends ColdCallingState {
  final String message;

  const SocietyCreateError(this.message);

  @override
  List<Object?> get props => [message];
}

class SocietyDeleting extends ColdCallingState {}

class SocietyDeleted extends ColdCallingState {
  final int id;

  const SocietyDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

class SocietyDeleteError extends ColdCallingState {
  final String message;

  const SocietyDeleteError(this.message);

  @override
  List<Object?> get props => [message];
}

// Flat Owner States
class FlatOwnersLoading extends ColdCallingState {}

class FlatOwnersLoaded extends ColdCallingState {
  final List<FlatOwner> owners;
  final int societyId;

  const FlatOwnersLoaded(this.owners, this.societyId);

  @override
  List<Object?> get props => [owners, societyId];
}

class FlatOwnersError extends ColdCallingState {
  final String message;

  const FlatOwnersError(this.message);

  @override
  List<Object?> get props => [message];
}

class FlatOwnerCreating extends ColdCallingState {}

class FlatOwnerCreated extends ColdCallingState {
  final FlatOwner owner;

  const FlatOwnerCreated(this.owner);

  @override
  List<Object?> get props => [owner];
}

class FlatOwnerCreateError extends ColdCallingState {
  final String message;

  const FlatOwnerCreateError(this.message);

  @override
  List<Object?> get props => [message];
}

class FlatOwnerDeleting extends ColdCallingState {}

class FlatOwnerDeleted extends ColdCallingState {
  final int id;

  const FlatOwnerDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

class FlatOwnerDeleteError extends ColdCallingState {
  final String message;

  const FlatOwnerDeleteError(this.message);

  @override
  List<Object?> get props => [message];
}

// Import States
class ImportingFromSociety extends ColdCallingState {}

class ImportedFromSociety extends ColdCallingState {
  final int count;

  const ImportedFromSociety(this.count);

  @override
  List<Object?> get props => [count];
}

class ImportFromSocietyError extends ColdCallingState {
  final String message;

  const ImportFromSocietyError(this.message);

  @override
  List<Object?> get props => [message];
}
