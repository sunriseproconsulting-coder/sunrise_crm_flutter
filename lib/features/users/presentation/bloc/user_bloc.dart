import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user.dart';
import '../../domain/usecases/user_usecases.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUsers getUsers;
  final GetUserById getUserById;
  final CreateUser createUser;
  final UpdateUser updateUser;
  final DeleteUser deleteUser;
  final ActivateUser activateUser;
  final DeactivateUser deactivateUser;
  final ResetUserPassword resetUserPassword;
  final GetTeamMembers getTeamMembers;
  final GetTeamHierarchy getTeamHierarchy;
  final GetRoles getRoles;
  final GetTeamLeads getTeamLeads;

  List<User> _currentUsers = [];
  UserFilter _currentFilter = const UserFilter();
  List<UserRole> _roles = [];
  List<User> _teamLeads = [];

  UserBloc({
    required this.getUsers,
    required this.getUserById,
    required this.createUser,
    required this.updateUser,
    required this.deleteUser,
    required this.activateUser,
    required this.deactivateUser,
    required this.resetUserPassword,
    required this.getTeamMembers,
    required this.getTeamHierarchy,
    required this.getRoles,
    required this.getTeamLeads,
  }) : super(const UserInitial()) {
    on<LoadUsers>(_onLoadUsers);
    on<LoadMoreUsers>(_onLoadMoreUsers);
    on<SearchUsers>(_onSearchUsers);
    on<LoadUserDetail>(_onLoadUserDetail);
    on<CreateUserEvent>(_onCreateUser);
    on<UpdateUserEvent>(_onUpdateUser);
    on<DeleteUserEvent>(_onDeleteUser);
    on<ActivateUserEvent>(_onActivateUser);
    on<DeactivateUserEvent>(_onDeactivateUser);
    on<ResetUserPasswordEvent>(_onResetUserPassword);
    on<LoadTeamMembers>(_onLoadTeamMembers);
    on<LoadTeamHierarchy>(_onLoadTeamHierarchy);
    on<LoadRoles>(_onLoadRoles);
    on<LoadTeamLeads>(_onLoadTeamLeads);
    on<FilterUsers>(_onFilterUsers);
  }

  Future<void> _onLoadUsers(
    LoadUsers event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());

    _currentFilter = event.filter;

    final result = await getUsers(_currentFilter);

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (users) {
        _currentUsers = users;
        emit(UsersLoaded(
          users: users,
          filter: _currentFilter,
          hasMore: users.length >= _currentFilter.perPage,
          roles: _roles,
          teamLeads: _teamLeads,
        ));
      },
    );
  }

  Future<void> _onLoadMoreUsers(
    LoadMoreUsers event,
    Emitter<UserState> emit,
  ) async {
    if (state is UsersLoaded) {
      final currentState = state as UsersLoaded;
      if (!currentState.hasMore) return;

      _currentFilter = _currentFilter.copyWith(
        page: _currentFilter.page + 1,
      );

      final result = await getUsers(_currentFilter);

      result.fold(
        (failure) => emit(UserError(failure.message)),
        (users) {
          _currentUsers = [..._currentUsers, ...users];
          emit(currentState.copyWith(
            users: _currentUsers,
            filter: _currentFilter,
            hasMore: users.length >= _currentFilter.perPage,
          ));
        },
      );
    }
  }

  Future<void> _onSearchUsers(
    SearchUsers event,
    Emitter<UserState> emit,
  ) async {
    _currentFilter = _currentFilter.copyWith(
      searchQuery: event.query.isEmpty ? null : event.query,
      page: 1,
    );

    final result = await getUsers(_currentFilter);

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (users) {
        _currentUsers = users;
        emit(UsersLoaded(
          users: users,
          filter: _currentFilter,
          hasMore: users.length >= _currentFilter.perPage,
          roles: _roles,
          teamLeads: _teamLeads,
        ));
      },
    );
  }

  Future<void> _onLoadUserDetail(
    LoadUserDetail event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());

    final result = await getUserById(event.userId);

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (user) => emit(UserDetailLoaded(user)),
    );
  }

  Future<void> _onCreateUser(
    CreateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserOperationInProgress());

    final result = await createUser(
      name: event.name,
      email: event.email,
      password: event.password,
      role: event.role,
      phone: event.phone,
      teamLeadId: event.teamLeadId,
      designation: event.designation,
      department: event.department,
      dateOfJoining: event.dateOfJoining,
    );

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (user) {
        _currentUsers = [user, ..._currentUsers];
        emit(UserOperationSuccess(message: 'User created successfully', user: user));
        emit(UsersLoaded(
          users: _currentUsers,
          filter: _currentFilter,
          hasMore: true,
          roles: _roles,
          teamLeads: _teamLeads,
        ));
      },
    );
  }

  Future<void> _onUpdateUser(
    UpdateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserOperationInProgress());

    final result = await updateUser(
      id: event.id,
      name: event.name,
      email: event.email,
      phone: event.phone,
      role: event.role,
      teamLeadId: event.teamLeadId,
      designation: event.designation,
      department: event.department,
      dateOfJoining: event.dateOfJoining,
    );

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (user) {
        final index = _currentUsers.indexWhere((u) => u.id == event.id);
        if (index != -1) {
          _currentUsers[index] = user;
        }
        emit(UserOperationSuccess(message: 'User updated successfully', user: user));
        emit(UsersLoaded(
          users: _currentUsers,
          filter: _currentFilter,
          hasMore: true,
          roles: _roles,
          teamLeads: _teamLeads,
        ));
      },
    );
  }

  Future<void> _onDeleteUser(
    DeleteUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserOperationInProgress());

    final result = await deleteUser(event.userId);

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (_) {
        _currentUsers.removeWhere((u) => u.id == event.userId);
        emit(const UserOperationSuccess(message: 'User deleted successfully'));
        emit(UsersLoaded(
          users: _currentUsers,
          filter: _currentFilter,
          hasMore: true,
          roles: _roles,
          teamLeads: _teamLeads,
        ));
      },
    );
  }

  Future<void> _onActivateUser(
    ActivateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserOperationInProgress());

    final result = await activateUser(event.userId);

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (_) {
        final index = _currentUsers.indexWhere((u) => u.id == event.userId);
        if (index != -1) {
          _currentUsers[index] = _currentUsers[index].copyWith(isActive: true);
        }
        emit(const UserOperationSuccess(message: 'User activated successfully'));
        emit(UsersLoaded(
          users: _currentUsers,
          filter: _currentFilter,
          hasMore: true,
          roles: _roles,
          teamLeads: _teamLeads,
        ));
      },
    );
  }

  Future<void> _onDeactivateUser(
    DeactivateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserOperationInProgress());

    final result = await deactivateUser(event.userId);

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (_) {
        final index = _currentUsers.indexWhere((u) => u.id == event.userId);
        if (index != -1) {
          _currentUsers[index] = _currentUsers[index].copyWith(isActive: false);
        }
        emit(const UserOperationSuccess(message: 'User deactivated successfully'));
        emit(UsersLoaded(
          users: _currentUsers,
          filter: _currentFilter,
          hasMore: true,
          roles: _roles,
          teamLeads: _teamLeads,
        ));
      },
    );
  }

  Future<void> _onResetUserPassword(
    ResetUserPasswordEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserOperationInProgress());

    final result = await resetUserPassword(event.userId, event.newPassword);

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (_) => emit(const UserOperationSuccess(message: 'Password reset successfully')),
    );
  }

  Future<void> _onLoadTeamMembers(
    LoadTeamMembers event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());

    final result = await getTeamMembers(event.teamLeadId);

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (members) => emit(TeamMembersLoaded(
        members: members,
        teamLeadId: event.teamLeadId,
      )),
    );
  }

  Future<void> _onLoadTeamHierarchy(
    LoadTeamHierarchy event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());

    final result = await getTeamHierarchy();

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (hierarchy) => emit(TeamHierarchyLoaded(hierarchy)),
    );
  }

  Future<void> _onLoadRoles(
    LoadRoles event,
    Emitter<UserState> emit,
  ) async {
    final result = await getRoles();

    result.fold(
      (failure) => null,
      (roles) {
        _roles = roles;
        if (state is UsersLoaded) {
          emit((state as UsersLoaded).copyWith(roles: roles));
        } else {
          emit(RolesLoaded(roles));
        }
      },
    );
  }

  Future<void> _onLoadTeamLeads(
    LoadTeamLeads event,
    Emitter<UserState> emit,
  ) async {
    final result = await getTeamLeads();

    result.fold(
      (failure) => null,
      (leads) {
        _teamLeads = leads;
        if (state is UsersLoaded) {
          emit((state as UsersLoaded).copyWith(teamLeads: leads));
        } else {
          emit(TeamLeadsLoaded(leads));
        }
      },
    );
  }

  Future<void> _onFilterUsers(
    FilterUsers event,
    Emitter<UserState> emit,
  ) async {
    _currentFilter = UserFilter(
      role: event.role,
      isActive: event.isActive,
      page: 1,
    );

    add(LoadUsers(_currentFilter));
  }
}
