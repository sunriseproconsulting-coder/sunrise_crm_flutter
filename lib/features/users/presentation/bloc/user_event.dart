import 'package:equatable/equatable.dart';

import '../../domain/entities/user.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class LoadUsers extends UserEvent {
  final UserFilter filter;

  const LoadUsers([this.filter = const UserFilter()]);

  @override
  List<Object?> get props => [filter];
}

class LoadMoreUsers extends UserEvent {
  const LoadMoreUsers();
}

class SearchUsers extends UserEvent {
  final String query;

  const SearchUsers(this.query);

  @override
  List<Object?> get props => [query];
}

class LoadUserDetail extends UserEvent {
  final int userId;

  const LoadUserDetail(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CreateUserEvent extends UserEvent {
  final String name;
  final String email;
  final String password;
  final String role;
  final String? phone;
  final int? teamLeadId;
  final String? designation;
  final String? department;
  final DateTime? dateOfJoining;

  const CreateUserEvent({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone,
    this.teamLeadId,
    this.designation,
    this.department,
    this.dateOfJoining,
  });

  @override
  List<Object?> get props => [
        name,
        email,
        password,
        role,
        phone,
        teamLeadId,
        designation,
        department,
        dateOfJoining,
      ];
}

class UpdateUserEvent extends UserEvent {
  final int id;
  final String? name;
  final String? email;
  final String? phone;
  final String? role;
  final int? teamLeadId;
  final String? designation;
  final String? department;
  final DateTime? dateOfJoining;

  const UpdateUserEvent({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.role,
    this.teamLeadId,
    this.designation,
    this.department,
    this.dateOfJoining,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        role,
        teamLeadId,
        designation,
        department,
        dateOfJoining,
      ];
}

class DeleteUserEvent extends UserEvent {
  final int userId;

  const DeleteUserEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ActivateUserEvent extends UserEvent {
  final int userId;

  const ActivateUserEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class DeactivateUserEvent extends UserEvent {
  final int userId;

  const DeactivateUserEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ResetUserPasswordEvent extends UserEvent {
  final int userId;
  final String newPassword;

  const ResetUserPasswordEvent({
    required this.userId,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [userId, newPassword];
}

class LoadTeamMembers extends UserEvent {
  final int teamLeadId;

  const LoadTeamMembers(this.teamLeadId);

  @override
  List<Object?> get props => [teamLeadId];
}

class LoadTeamHierarchy extends UserEvent {
  const LoadTeamHierarchy();
}

class LoadRoles extends UserEvent {
  const LoadRoles();
}

class LoadTeamLeads extends UserEvent {
  const LoadTeamLeads();
}

class FilterUsers extends UserEvent {
  final String? role;
  final bool? isActive;

  const FilterUsers({this.role, this.isActive});

  @override
  List<Object?> get props => [role, isActive];
}
