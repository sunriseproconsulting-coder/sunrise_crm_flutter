import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/users/domain/entities/user.dart';
import 'package:sunrise_crm/features/users/domain/usecases/user_usecases.dart';
import 'package:sunrise_crm/features/users/presentation/bloc/user_bloc.dart';
import 'package:sunrise_crm/features/users/presentation/bloc/user_event.dart';
import 'package:sunrise_crm/features/users/presentation/bloc/user_state.dart';

class MockGetUsers extends Mock implements GetUsers {}

class MockGetUserById extends Mock implements GetUserById {}

class MockCreateUser extends Mock implements CreateUser {}

class MockUpdateUser extends Mock implements UpdateUser {}

class MockDeleteUser extends Mock implements DeleteUser {}

class MockActivateUser extends Mock implements ActivateUser {}

class MockDeactivateUser extends Mock implements DeactivateUser {}

class MockResetUserPassword extends Mock implements ResetUserPassword {}

class MockGetTeamMembers extends Mock implements GetTeamMembers {}

class MockGetTeamHierarchy extends Mock implements GetTeamHierarchy {}

class MockGetRoles extends Mock implements GetRoles {}

class MockGetTeamLeads extends Mock implements GetTeamLeads {}

void main() {
  late UserBloc bloc;
  late MockGetUsers mockGetUsers;
  late MockGetUserById mockGetUserById;
  late MockCreateUser mockCreateUser;
  late MockUpdateUser mockUpdateUser;
  late MockDeleteUser mockDeleteUser;
  late MockActivateUser mockActivateUser;
  late MockDeactivateUser mockDeactivateUser;
  late MockResetUserPassword mockResetUserPassword;
  late MockGetTeamMembers mockGetTeamMembers;
  late MockGetTeamHierarchy mockGetTeamHierarchy;
  late MockGetRoles mockGetRoles;
  late MockGetTeamLeads mockGetTeamLeads;

  setUp(() {
    mockGetUsers = MockGetUsers();
    mockGetUserById = MockGetUserById();
    mockCreateUser = MockCreateUser();
    mockUpdateUser = MockUpdateUser();
    mockDeleteUser = MockDeleteUser();
    mockActivateUser = MockActivateUser();
    mockDeactivateUser = MockDeactivateUser();
    mockResetUserPassword = MockResetUserPassword();
    mockGetTeamMembers = MockGetTeamMembers();
    mockGetTeamHierarchy = MockGetTeamHierarchy();
    mockGetRoles = MockGetRoles();
    mockGetTeamLeads = MockGetTeamLeads();

    bloc = UserBloc(
      getUsers: mockGetUsers,
      getUserById: mockGetUserById,
      createUser: mockCreateUser,
      updateUser: mockUpdateUser,
      deleteUser: mockDeleteUser,
      activateUser: mockActivateUser,
      deactivateUser: mockDeactivateUser,
      resetUserPassword: mockResetUserPassword,
      getTeamMembers: mockGetTeamMembers,
      getTeamHierarchy: mockGetTeamHierarchy,
      getRoles: mockGetRoles,
      getTeamLeads: mockGetTeamLeads,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final tUser = User(
    id: 1,
    name: 'Test User',
    email: 'test@example.com',
    role: 'LEVEL1',
    isActive: true,
    createdAt: DateTime(2024, 1, 1),
  );

  final tUsers = [tUser];

  const tFilter = UserFilter();

  test('initial state should be UserInitial', () {
    expect(bloc.state, isA<UserInitial>());
  });

  group('LoadUsers', () {
    blocTest<UserBloc, UserState>(
      'emits [UserLoading, UsersLoaded] when users are fetched successfully',
      build: () {
        when(() => mockGetUsers(tFilter)).thenAnswer((_) async => Right(tUsers));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadUsers()),
      expect: () => [
        isA<UserLoading>(),
        isA<UsersLoaded>().having((s) => s.users.length, 'length', 1),
      ],
    );

    blocTest<UserBloc, UserState>(
      'emits [UserLoading, UserError] when fetch fails',
      build: () {
        when(() => mockGetUsers(tFilter))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Server error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadUsers()),
      expect: () => [
        isA<UserLoading>(),
        isA<UserError>().having((s) => s.message, 'message', 'Server error'),
      ],
    );
  });

  group('LoadUserDetail', () {
    blocTest<UserBloc, UserState>(
      'emits [UserLoading, UserDetailLoaded] when user is fetched',
      build: () {
        when(() => mockGetUserById(1)).thenAnswer((_) async => Right(tUser));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadUserDetail(1)),
      expect: () => [
        isA<UserLoading>(),
        isA<UserDetailLoaded>().having((s) => s.user.name, 'name', 'Test User'),
      ],
    );

    blocTest<UserBloc, UserState>(
      'emits [UserLoading, UserError] when fetch fails',
      build: () {
        when(() => mockGetUserById(1))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Not found')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadUserDetail(1)),
      expect: () => [
        isA<UserLoading>(),
        isA<UserError>().having((s) => s.message, 'message', 'Not found'),
      ],
    );
  });

  group('CreateUserEvent', () {
    blocTest<UserBloc, UserState>(
      'emits [UserOperationInProgress, UserOperationSuccess, UsersLoaded] when user is created',
      build: () {
        when(() => mockCreateUser(
              name: any(named: 'name'),
              email: any(named: 'email'),
              password: any(named: 'password'),
              role: any(named: 'role'),
              phone: any(named: 'phone'),
              teamLeadId: any(named: 'teamLeadId'),
              designation: any(named: 'designation'),
              department: any(named: 'department'),
              dateOfJoining: any(named: 'dateOfJoining'),
            )).thenAnswer((_) async => Right(tUser));
        return bloc;
      },
      act: (bloc) => bloc.add(const CreateUserEvent(
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123',
        role: 'LEVEL1',
      )),
      expect: () => [
        isA<UserOperationInProgress>(),
        isA<UserOperationSuccess>()
            .having((s) => s.message, 'message', 'User created successfully'),
        isA<UsersLoaded>(),
      ],
    );

    blocTest<UserBloc, UserState>(
      'emits [UserOperationInProgress, UserError] when creation fails',
      build: () {
        when(() => mockCreateUser(
              name: any(named: 'name'),
              email: any(named: 'email'),
              password: any(named: 'password'),
              role: any(named: 'role'),
              phone: any(named: 'phone'),
              teamLeadId: any(named: 'teamLeadId'),
              designation: any(named: 'designation'),
              department: any(named: 'department'),
              dateOfJoining: any(named: 'dateOfJoining'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Email exists')));
        return bloc;
      },
      act: (bloc) => bloc.add(const CreateUserEvent(
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123',
        role: 'LEVEL1',
      )),
      expect: () => [
        isA<UserOperationInProgress>(),
        isA<UserError>().having((s) => s.message, 'message', 'Email exists'),
      ],
    );
  });

  group('DeleteUserEvent', () {
    blocTest<UserBloc, UserState>(
      'emits [UserOperationInProgress, UserOperationSuccess, UsersLoaded] when user is deleted',
      build: () {
        when(() => mockDeleteUser(1)).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteUserEvent(1)),
      expect: () => [
        isA<UserOperationInProgress>(),
        isA<UserOperationSuccess>()
            .having((s) => s.message, 'message', 'User deleted successfully'),
        isA<UsersLoaded>(),
      ],
    );
  });

  group('ActivateUserEvent', () {
    blocTest<UserBloc, UserState>(
      'emits [UserOperationInProgress, UserOperationSuccess, UsersLoaded] when user is activated',
      build: () {
        when(() => mockActivateUser(1)).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const ActivateUserEvent(1)),
      expect: () => [
        isA<UserOperationInProgress>(),
        isA<UserOperationSuccess>()
            .having((s) => s.message, 'message', 'User activated successfully'),
        isA<UsersLoaded>(),
      ],
    );
  });

  group('DeactivateUserEvent', () {
    blocTest<UserBloc, UserState>(
      'emits [UserOperationInProgress, UserOperationSuccess, UsersLoaded] when user is deactivated',
      build: () {
        when(() => mockDeactivateUser(1)).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeactivateUserEvent(1)),
      expect: () => [
        isA<UserOperationInProgress>(),
        isA<UserOperationSuccess>()
            .having((s) => s.message, 'message', 'User deactivated successfully'),
        isA<UsersLoaded>(),
      ],
    );
  });

  group('ResetUserPasswordEvent', () {
    blocTest<UserBloc, UserState>(
      'emits [UserOperationInProgress, UserOperationSuccess] when password is reset',
      build: () {
        when(() => mockResetUserPassword(1, 'newpassword'))
            .thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const ResetUserPasswordEvent(
        userId: 1,
        newPassword: 'newpassword',
      )),
      expect: () => [
        isA<UserOperationInProgress>(),
        isA<UserOperationSuccess>()
            .having((s) => s.message, 'message', 'Password reset successfully'),
      ],
    );
  });

  group('LoadTeamMembers', () {
    blocTest<UserBloc, UserState>(
      'emits [UserLoading, TeamMembersLoaded] when team members are fetched',
      build: () {
        when(() => mockGetTeamMembers(1)).thenAnswer((_) async => Right(tUsers));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTeamMembers(1)),
      expect: () => [
        isA<UserLoading>(),
        isA<TeamMembersLoaded>()
            .having((s) => s.members.length, 'length', 1)
            .having((s) => s.teamLeadId, 'teamLeadId', 1),
      ],
    );
  });

  group('LoadTeamHierarchy', () {
    blocTest<UserBloc, UserState>(
      'emits [UserLoading, TeamHierarchyLoaded] when hierarchy is fetched',
      build: () {
        final hierarchy = TeamHierarchy(user: tUser, teamMembers: []);
        when(() => mockGetTeamHierarchy()).thenAnswer((_) async => Right(hierarchy));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTeamHierarchy()),
      expect: () => [
        isA<UserLoading>(),
        isA<TeamHierarchyLoaded>(),
      ],
    );
  });

  group('User entity', () {
    test('should support value equality', () {
      final user1 = User(
        id: 1,
        name: 'Test',
        email: 'test@example.com',
        role: 'LEVEL1',
        isActive: true,
        createdAt: DateTime(2024, 1, 1),
      );

      final user2 = User(
        id: 1,
        name: 'Test',
        email: 'test@example.com',
        role: 'LEVEL1',
        isActive: true,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(user1, user2);
    });

    test('initials should return correct value', () {
      final user = User(
        id: 1,
        name: 'John Doe',
        email: 'john@example.com',
        role: 'LEVEL1',
        isActive: true,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(user.initials, 'JD');
    });

    test('roleName should return display name', () {
      final user = User(
        id: 1,
        name: 'Test',
        email: 'test@example.com',
        role: 'ADMIN',
        isActive: true,
        createdAt: DateTime(2024, 1, 1),
      );

      expect(user.roleName, 'Administrator');
    });

    test('copyWith should create new instance with updated values', () {
      final user = User(
        id: 1,
        name: 'Test',
        email: 'test@example.com',
        role: 'LEVEL1',
        isActive: true,
        createdAt: DateTime(2024, 1, 1),
      );

      final updated = user.copyWith(name: 'Updated Name', isActive: false);

      expect(updated.name, 'Updated Name');
      expect(updated.isActive, false);
      expect(updated.email, 'test@example.com');
    });
  });

  group('UserFilter', () {
    test('should support value equality', () {
      const filter1 = UserFilter(role: 'ADMIN', isActive: true);
      const filter2 = UserFilter(role: 'ADMIN', isActive: true);

      expect(filter1, filter2);
    });

    test('copyWith should create new instance with updated values', () {
      const filter = UserFilter(role: 'ADMIN');
      final updated = filter.copyWith(isActive: true);

      expect(updated.role, 'ADMIN');
      expect(updated.isActive, true);
    });
  });

  group('Roles', () {
    test('should have correct display names', () {
      expect(Roles.getDisplayName('ADMIN'), 'Administrator');
      expect(Roles.getDisplayName('HR'), 'HR Manager');
      expect(Roles.getDisplayName('LEVEL2'), 'Team Lead');
      expect(Roles.getDisplayName('LEVEL1'), 'Sales Executive');
    });

    test('should have all roles', () {
      expect(Roles.all.length, 4);
      expect(Roles.all, contains('ADMIN'));
      expect(Roles.all, contains('HR'));
      expect(Roles.all, contains('LEVEL2'));
      expect(Roles.all, contains('LEVEL1'));
    });
  });
}
