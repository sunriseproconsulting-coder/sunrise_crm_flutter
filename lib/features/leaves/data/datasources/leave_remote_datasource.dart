import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/leave.dart';
import '../models/leave_model.dart';

abstract class LeaveRemoteDataSource {
  Future<List<LeaveModel>> getLeaves({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  });

  Future<List<LeaveModel>> getTeamLeaves({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  });

  Future<LeaveModel> getLeaveById(int id);

  Future<LeaveModel> applyLeave({
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  });

  Future<LeaveModel> approveLeave(int leaveId);

  Future<LeaveModel> rejectLeave({
    required int leaveId,
    required String reason,
  });

  Future<LeaveModel> cancelLeave(int leaveId);

  Future<List<LeaveBalanceModel>> getLeaveBalance();

  Future<List<LeaveTypeModel>> getLeaveTypes();
}

class LeaveRemoteDataSourceImpl implements LeaveRemoteDataSource {
  final ApiClient apiClient;

  LeaveRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<LeaveModel>> getLeaves({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'limit': limit,
        ...?filter?.toQueryParams(),
      };

      final response = await apiClient.get(
        ApiConstants.leaves,
        queryParameters: queryParams,
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        final List<dynamic> data = responseData['data'] ?? [];
        return data.map((json) => LeaveModel.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch leaves',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<LeaveModel>> getTeamLeaves({
    LeaveFilter? filter,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'limit': limit,
        'team': true,
        ...?filter?.toQueryParams(),
      };

      final response = await apiClient.get(
        ApiConstants.leaves,
        queryParameters: queryParams,
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        final List<dynamic> data = responseData['data'] ?? [];
        return data.map((json) => LeaveModel.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch team leaves',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeaveModel> getLeaveById(int id) async {
    try {
      final response = await apiClient.get('${ApiConstants.leaves}&id=$id');

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeaveModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Leave not found',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeaveModel> applyLeave({
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.leaveApply,
        data: {
          'leave_type': leaveType,
          'start_date': startDate.toIso8601String().split('T')[0],
          'end_date': endDate.toIso8601String().split('T')[0],
          'reason': reason,
        },
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeaveModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to apply leave',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeaveModel> approveLeave(int leaveId) async {
    try {
      final response = await apiClient.post(
        ApiConstants.leaveApprove(leaveId),
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeaveModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to approve leave',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeaveModel> rejectLeave({
    required int leaveId,
    required String reason,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.leaveReject(leaveId),
        data: {
          'rejection_reason': reason,
        },
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeaveModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to reject leave',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeaveModel> cancelLeave(int leaveId) async {
    try {
      final response = await apiClient.post(
        '${ApiConstants.leaves}&action=cancel',
        data: {'leave_id': leaveId},
      );

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return LeaveModel.fromJson(responseData['data']);
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to cancel leave',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<LeaveBalanceModel>> getLeaveBalance() async {
    try {
      final response = await apiClient.get(ApiConstants.leaveBalance);

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        final List<dynamic> data = responseData['data'] ?? [];
        return data.map((json) => LeaveBalanceModel.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch leave balance',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<LeaveTypeModel>> getLeaveTypes() async {
    try {
      final response = await apiClient.get(ApiConstants.leaveTypes);

      final responseData = response.data as Map<String, dynamic>;
      if (responseData['success'] == true) {
        final List<dynamic> data = responseData['data'] ?? [];
        return data.map((json) => LeaveTypeModel.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: responseData['message'] ?? 'Failed to fetch leave types',
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }
}
