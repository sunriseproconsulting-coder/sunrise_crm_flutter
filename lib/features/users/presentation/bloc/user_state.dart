import 'package:equatable/equatable.dart';

import '../../domain/entities/user.dart';

abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {
  const UserInitial();
}

class UserLoading extends UserState {
  const UserLoading();
}

class UsersLoaded extends UserState {
  final List<User> users;
  final UserFilter filter;
  final bool hasMore;
  final List<UserRole> roles;
  final List<User> teamLeads;

  const UsersLoaded({
    required this.users,
    required this.filter,
    this.hasMore = true,
    this.roles = const [],
    this.teamLeads = const [],
  });

  UsersLoaded copyWith({
    List<User>? users,
    UserFilter? filter,
    bool? hasMore,
    List<UserRole>? roles,
    List<User>? teamLeads,
  }) {
    return UsersLoaded(
      users: users ?? this.users,
      filter: filter ?? this.filter,
      hasMore: hasMore ?? this.hasMore,
      roles: roles ?? this.roles,
      teamLeads: teamLeads ?? this.teamLeads,
    );
  }

  @override
  List<Object?> get props => [users, filter, hasMore, roles, teamLeads];
}

class UserDetailLoaded extends UserState {
  final User user;

  const UserDetailLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

class TeamMembersLoaded extends UserState {
  final List<User> members;
  final int teamLeadId;

  const TeamMembersLoaded({
    required this.members,
    required this.teamLeadId,
  });

  @override
  List<Object?> get props => [members, teamLeadId];
}

class TeamHierarchyLoaded extends UserState {
  final TeamHierarchy hierarchy;

  const TeamHierarchyLoaded(this.hierarchy);

  @override
  List<Object?> get props => [hierarchy];
}

class RolesLoaded extends UserState {
  final List<UserRole> roles;

  const RolesLoaded(this.roles);

  @override
  List<Object?> get props => [roles];
}

class TeamLeadsLoaded extends UserState {
  final List<User> teamLeads;

  const TeamLeadsLoaded(this.teamLeads);

  @override
  List<Object?> get props => [teamLeads];
}

class UserOperationInProgress extends UserState {
  const UserOperationInProgress();
}

class UserOperationSuccess extends UserState {
  final String message;
  final User? user;

  const UserOperationSuccess({
    required this.message,
    this.user,
  });

  @override
  List<Object?> get props => [message, user];
}

class UserError extends UserState {
  final String message;

  const UserError(this.message);

  @override
  List<Object?> get props => [message];
}
