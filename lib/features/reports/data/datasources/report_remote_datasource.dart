import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/report.dart';
import '../models/report_model.dart';

abstract class ReportRemoteDataSource {
  Future<LeadReportModel> getLeadReport(ReportFilter filter);
  Future<PerformanceReportModel> getPerformanceReport(ReportFilter filter);
  Future<List<TeamPerformanceModel>> getTeamPerformance(ReportFilter filter);
  Future<AttendanceReportModel> getAttendanceReport(ReportFilter filter);
  Future<List<AttendanceReportModel>> getTeamAttendanceReport(ReportFilter filter);
  Future<ExportResultModel> exportLeadReport(ReportFilter filter, ExportFormat format);
  Future<ExportResultModel> exportPerformanceReport(
      ReportFilter filter, ExportFormat format);
  Future<ExportResultModel> exportAttendanceReport(
      ReportFilter filter, ExportFormat format);
}

class ReportRemoteDataSourceImpl implements ReportRemoteDataSource {
  final Dio dio;

  ReportRemoteDataSourceImpl({required this.dio});

  Map<String, dynamic> _filterToParams(ReportFilter filter) {
    return {
      'start_date': filter.startDate.toIso8601String().split('T')[0],
      'end_date': filter.endDate.toIso8601String().split('T')[0],
      if (filter.userId != null) 'user_id': filter.userId,
      if (filter.teamId != null) 'team_id': filter.teamId,
      if (filter.status != null) 'status': filter.status,
    };
  }

  @override
  Future<LeadReportModel> getLeadReport(ReportFilter filter) async {
    try {
      final response = await dio.get(
        ApiConstants.reportLeads,
        queryParameters: _filterToParams(filter),
      );

      if (response.statusCode == 200) {
        return LeadReportModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch lead report',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<PerformanceReportModel> getPerformanceReport(ReportFilter filter) async {
    try {
      final response = await dio.get(
        ApiConstants.reportPerformance,
        queryParameters: _filterToParams(filter),
      );

      if (response.statusCode == 200) {
        return PerformanceReportModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch performance report',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<List<TeamPerformanceModel>> getTeamPerformance(ReportFilter filter) async {
    try {
      final response = await dio.get(
        ApiConstants.reportTeamPerformance,
        queryParameters: _filterToParams(filter),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => TeamPerformanceModel.fromJson(e)).toList();
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch team performance',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<AttendanceReportModel> getAttendanceReport(ReportFilter filter) async {
    try {
      final response = await dio.get(
        ApiConstants.reportAttendance,
        queryParameters: _filterToParams(filter),
      );

      if (response.statusCode == 200) {
        return AttendanceReportModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch attendance report',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<List<AttendanceReportModel>> getTeamAttendanceReport(
      ReportFilter filter) async {
    try {
      final response = await dio.get(
        ApiConstants.reportTeamAttendance,
        queryParameters: _filterToParams(filter),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => AttendanceReportModel.fromJson(e)).toList();
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to fetch team attendance report',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<ExportResultModel> exportLeadReport(
    ReportFilter filter,
    ExportFormat format,
  ) async {
    try {
      final params = _filterToParams(filter);
      params['format'] = format.name;

      final response = await dio.post(
        ApiConstants.reportExportLeads,
        data: params,
      );

      if (response.statusCode == 200) {
        return ExportResultModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to export lead report',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<ExportResultModel> exportPerformanceReport(
    ReportFilter filter,
    ExportFormat format,
  ) async {
    try {
      final params = _filterToParams(filter);
      params['format'] = format.name;

      final response = await dio.post(
        ApiConstants.reportExportPerformance,
        data: params,
      );

      if (response.statusCode == 200) {
        return ExportResultModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to export performance report',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }

  @override
  Future<ExportResultModel> exportAttendanceReport(
    ReportFilter filter,
    ExportFormat format,
  ) async {
    try {
      final params = _filterToParams(filter);
      params['format'] = format.name;

      final response = await dio.post(
        ApiConstants.reportExportAttendance,
        data: params,
      );

      if (response.statusCode == 200) {
        return ExportResultModel.fromJson(response.data['data']);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to export attendance report',
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? 'Network error occurred',
      );
    }
  }
}
