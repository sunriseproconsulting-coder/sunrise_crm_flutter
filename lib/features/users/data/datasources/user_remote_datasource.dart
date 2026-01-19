import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/user.dart';
import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<List<UserModel>> getUsers(UserFilter filter);
  Future<UserModel> getUserById(int id);
  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
    int? teamLeadId,
    String? designation,
    String? department,
    DateTime? dateOfJoining,
  });
  Future<UserModel> updateUser({
    required int id,
    String? name,
    String? email,
    String? phone,
    String? role,
    int? teamLeadId,
    String? designation,
    String? department,
    DateTime? dateOfJoining,
  });
  Future<void> deleteUser(int id);
  Future<void> activateUser(int id);
  Future<void> deactivateUser(int id);
  Future<void> resetUserPassword(int userId, String newPassword);
  Future<List<UserModel>> getTeamMembers(int teamLeadId);
  Future<TeamHierarchyModel> getTeamHierarchy();
  Future<List<UserRoleModel>> getRoles();
  Future<List<UserModel>> getTeamLeads();
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final Dio dio;

  UserRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<UserModel>> getUsers(UserFilter filter) async {
    try {
      print('DEBUG getUsers: Calling API with filter: page=${filter.page}, role=${filter.role}');
      final response = await dio.get(
        ApiConstants.users,
        queryParameters: {
          if (filter.searchQuery != null) 'search': filter.searchQuery,
          if (filter.role != null) 'role': filter.role,
          if (filter.isActive != null) 'is_active': filter.isActive! ? 1 : 0,
          if (filter.teamLeadId != null) 'team_lead_id': filter.teamLeadId,
          'page': filter.page,
          'per_page': filter.perPage,
        },
      );

      print('DEBUG getUsers: Response status: ${response.statusCode}');
      print('DEBUG getUsers: Response data type: ${response.data.runtimeType}');

      if (response.statusCode == 200) {
        final responseData = response.data;
        List<dynamic> data = [];

        // Handle different API response formats
        if (responseData is Map) {
          print('DEBUG getUsers: Response keys: ${responseData.keys.toList()}');
          // Check for nested structure: { data: { users: [...] } }
          if (responseData['data'] is Map && responseData['data']['users'] is List) {
            data = responseData['data']['users'];
            print('DEBUG getUsers: Found nested data.users with ${data.length} items');
          } else if (responseData['data'] is List) {
            data = responseData['data'];
            print('DEBUG getUsers: Found data key with ${data.length} items');
          } else if (responseData['users'] is List) {
            data = responseData['users'];
            print('DEBUG getUsers: Found users key with ${data.length} items');
          }
        } else if (responseData is List) {
          data = responseData;
          print('DEBUG getUsers: Response is List with ${data.length} items');
        }

        print('DEBUG getUsers: Parsing ${data.length} users');
        final users = data.map((e) => UserModel.fromJson(e)).toList();
        print('DEBUG getUsers: Parsed ${users.length} users successfully');
        return users;
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch users',
        );
      }
    } on DioException catch (e) {
      print('DEBUG getUsers: DioException: ${e.message}');
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    } catch (e) {
      print('DEBUG getUsers: Exception: $e');
      rethrow;
    }
  }

  @override
  Future<UserModel> getUserById(int id) async {
    try {
      final response = await dio.get('${ApiConstants.users}/$id');

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch user',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
    int? teamLeadId,
    String? designation,
    String? department,
    DateTime? dateOfJoining,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.userCreate,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': role,
          if (phone != null) 'phone': phone,
          if (teamLeadId != null) 'team_lead_id': teamLeadId,
          if (designation != null) 'designation': designation,
          if (department != null) 'department': department,
          if (dateOfJoining != null)
            'date_of_joining': dateOfJoining.toIso8601String().split('T')[0],
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return UserModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to create user',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<UserModel> updateUser({
    required int id,
    String? name,
    String? email,
    String? phone,
    String? role,
    int? teamLeadId,
    String? designation,
    String? department,
    DateTime? dateOfJoining,
  }) async {
    try {
      final response = await dio.put(
        '${ApiConstants.userUpdate}/$id',
        data: {
          if (name != null) 'name': name,
          if (email != null) 'email': email,
          if (phone != null) 'phone': phone,
          if (role != null) 'role': role,
          if (teamLeadId != null) 'team_lead_id': teamLeadId,
          if (designation != null) 'designation': designation,
          if (department != null) 'department': department,
          if (dateOfJoining != null)
            'date_of_joining': dateOfJoining.toIso8601String().split('T')[0],
        },
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to update user',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<void> deleteUser(int id) async {
    try {
      final response = await dio.delete('${ApiConstants.userDelete}/$id');

      if (response.statusCode != 200) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to delete user',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<void> activateUser(int id) async {
    try {
      final response = await dio.post('${ApiConstants.users}/$id/activate');

      if (response.statusCode != 200) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to activate user',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<void> deactivateUser(int id) async {
    try {
      final response = await dio.post('${ApiConstants.users}/$id/deactivate');

      if (response.statusCode != 200) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to deactivate user',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<void> resetUserPassword(int userId, String newPassword) async {
    try {
      final response = await dio.post(
        '${ApiConstants.users}/$userId/reset-password',
        data: {'password': newPassword},
      );

      if (response.statusCode != 200) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to reset password',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<List<UserModel>> getTeamMembers(int teamLeadId) async {
    try {
      final response = await dio.get(
        ApiConstants.userTeam(teamLeadId),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        List<dynamic> data = [];

        // Handle different API response formats
        if (responseData is Map) {
          // Check for nested structure: { data: { users: [...] } } or { data: { team: [...] } }
          if (responseData['data'] is Map) {
            if (responseData['data']['users'] is List) {
              data = responseData['data']['users'];
            } else if (responseData['data']['team'] is List) {
              data = responseData['data']['team'];
            }
          } else if (responseData['data'] is List) {
            data = responseData['data'];
          } else if (responseData['team'] is List) {
            data = responseData['team'];
          } else if (responseData['users'] is List) {
            data = responseData['users'];
          }
        } else if (responseData is List) {
          data = responseData;
        }

        return data.map((e) => UserModel.fromJson(e)).toList();
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch team members',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<TeamHierarchyModel> getTeamHierarchy() async {
    try {
      final response = await dio.get('${ApiConstants.users}/hierarchy');

      if (response.statusCode == 200) {
        return TeamHierarchyModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch team hierarchy',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<List<UserRoleModel>> getRoles() async {
    try {
      final response = await dio.get(ApiConstants.userRoles);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => UserRoleModel.fromJson(e)).toList();
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch roles',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<List<UserModel>> getTeamLeads() async {
    try {
      // Fetch all active users who can be potential managers (ADMIN, HR, LEVEL2)
      final response = await dio.get(
        ApiConstants.users,
        queryParameters: {'status': 'active', 'limit': 100},
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        List<dynamic> data = [];

        // Handle different API response formats
        if (responseData is Map) {
          // Check for nested structure: { data: { users: [...] } }
          if (responseData['data'] is Map && responseData['data']['users'] is List) {
            data = responseData['data']['users'];
          } else if (responseData['data'] is List) {
            data = responseData['data'];
          } else if (responseData['users'] is List) {
            data = responseData['users'];
          }
        } else if (responseData is List) {
          data = responseData;
        }

        // Filter to only include users who can be managers (ADMIN, HR, LEVEL2)
        final managerRoles = ['ADMIN', 'HR', 'LEVEL2'];
        return data
            .map((e) => UserModel.fromJson(e))
            .where((user) => managerRoles.contains(user.role))
            .toList();
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch team leads',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }
}
