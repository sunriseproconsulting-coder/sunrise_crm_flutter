import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/attendance_model.dart';

/// Remote data source for attendance
abstract class AttendanceRemoteDataSource {
  /// Get today's attendance
  Future<AttendanceModel?> getTodayAttendance();

  /// Check in
  Future<AttendanceModel> checkIn({
    required double latitude,
    required double longitude,
    String? address,
  });

  /// Check out
  Future<AttendanceModel> checkOut({
    required double latitude,
    required double longitude,
    String? address,
  });

  /// Get attendance history
  Future<List<AttendanceModel>> getAttendanceHistory({
    required int month,
    required int year,
  });

  /// Get attendance summary
  Future<AttendanceSummaryModel> getAttendanceSummary({
    required int month,
    required int year,
  });

  /// Get team attendance
  Future<List<AttendanceModel>> getTeamAttendance({
    required DateTime date,
  });

  /// Mark attendance
  Future<AttendanceModel> markAttendance({
    required int userId,
    required DateTime date,
    required String status,
    String? notes,
  });
}

/// Implementation of AttendanceRemoteDataSource
class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  final ApiClient apiClient;

  AttendanceRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<AttendanceModel?> getTodayAttendance() async {
    try {
      final response = await apiClient.get(ApiConstants.attendanceToday);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        // No attendance record yet is not an error
        if (response.statusCode == 404 || data['data'] == null) {
          return null;
        }
        throw ServerException(
          message: data['message'] ?? 'Failed to get today attendance',
          statusCode: response.statusCode,
        );
      }

      final attendanceData = data['data'];
      if (attendanceData == null) return null;

      return AttendanceModel.fromJson(attendanceData);
    } on ServerException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AttendanceModel> checkIn({
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.attendanceCheckIn,
        data: {
          'latitude': latitude,
          'longitude': longitude,
          if (address != null) 'address': address,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to check in',
          statusCode: response.statusCode,
        );
      }

      final attendanceData = data['data'] ?? data;
      return AttendanceModel.fromJson(attendanceData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AttendanceModel> checkOut({
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.attendanceCheckOut,
        data: {
          'latitude': latitude,
          'longitude': longitude,
          if (address != null) 'address': address,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to check out',
          statusCode: response.statusCode,
        );
      }

      final attendanceData = data['data'] ?? data;
      return AttendanceModel.fromJson(attendanceData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<AttendanceModel>> getAttendanceHistory({
    required int month,
    required int year,
  }) async {
    try {
      final response = await apiClient.get(
        ApiConstants.attendanceHistory,
        queryParameters: {
          'month': month,
          'year': year,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get attendance history',
          statusCode: response.statusCode,
        );
      }

      final historyData = data['data'] ?? [];
      if (historyData is List) {
        return historyData
            .map((e) => AttendanceModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AttendanceSummaryModel> getAttendanceSummary({
    required int month,
    required int year,
  }) async {
    try {
      final response = await apiClient.get(
        ApiConstants.attendanceSummary,
        queryParameters: {
          'month': month,
          'year': year,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get attendance summary',
          statusCode: response.statusCode,
        );
      }

      final summaryData = data['data'] ?? data;
      return AttendanceSummaryModel.fromJson(summaryData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<AttendanceModel>> getTeamAttendance({
    required DateTime date,
  }) async {
    try {
      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final response = await apiClient.get(
        ApiConstants.attendanceTeam,
        queryParameters: {'date': dateStr},
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get team attendance',
          statusCode: response.statusCode,
        );
      }

      final teamData = data['data'] ?? [];
      if (teamData is List) {
        return teamData
            .map((e) => AttendanceModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AttendanceModel> markAttendance({
    required int userId,
    required DateTime date,
    required String status,
    String? notes,
  }) async {
    try {
      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final response = await apiClient.post(
        ApiConstants.attendanceMark,
        data: {
          'user_id': userId,
          'date': dateStr,
          'status': status,
          if (notes != null) 'notes': notes,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to mark attendance',
          statusCode: response.statusCode,
        );
      }

      final attendanceData = data['data'] ?? data;
      return AttendanceModel.fromJson(attendanceData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
