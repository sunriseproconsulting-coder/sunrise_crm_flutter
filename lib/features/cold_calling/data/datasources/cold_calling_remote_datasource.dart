import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/cold_calling.dart';
import '../models/cold_calling_model.dart';

abstract class ColdCallingRemoteDataSource {
  Future<List<ColdCallingDataModel>> getColdCallingData(ColdCallingFilter filter);
  Future<ColdCallingDataModel> getColdCallingDataById(int id);
  Future<ColdCallingDataModel> createColdCallingData(Map<String, dynamic> data);
  Future<ColdCallingDataModel> updateColdCallingData(int id, Map<String, dynamic> data);
  Future<void> deleteColdCallingData(int id);
  Future<List<ColdCallingDataModel>> assignColdCallingData(Map<String, dynamic> data);
  Future<List<ColdCallingDataModel>> bulkAssign(Map<String, dynamic> data);
  Future<ColdCallingDataModel> logCall(int id, Map<String, dynamic> data);
  Future<ColdCallingDataModel> convertToLead(int id);
  Future<ColdCallingStatsModel> getStats();
  Future<List<SocietyModel>> getSocieties();
  Future<SocietyModel> getSocietyById(int id);
  Future<SocietyModel> createSociety(Map<String, dynamic> data);
  Future<SocietyModel> updateSociety(int id, Map<String, dynamic> data);
  Future<void> deleteSociety(int id);
  Future<List<FlatOwnerModel>> getFlatOwners(int societyId);
  Future<FlatOwnerModel> createFlatOwner(Map<String, dynamic> data);
  Future<FlatOwnerModel> updateFlatOwner(int id, Map<String, dynamic> data);
  Future<void> deleteFlatOwner(int id);
  Future<int> importFromSociety(int societyId);
}

class ColdCallingRemoteDataSourceImpl implements ColdCallingRemoteDataSource {
  final Dio dio;

  ColdCallingRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ColdCallingDataModel>> getColdCallingData(ColdCallingFilter filter) async {
    try {
      final response = await dio.get(
        ApiConstants.coldCalling,
        queryParameters: {
          if (filter.status != null) 'status': filter.status,
          if (filter.assignedTo != null) 'assigned_to': filter.assignedTo,
          if (filter.societyId != null) 'society_id': filter.societyId,
          if (filter.callOutcome != null) 'call_outcome': filter.callOutcome,
          if (filter.startDate != null)
            'start_date': filter.startDate!.toIso8601String().split('T')[0],
          if (filter.endDate != null)
            'end_date': filter.endDate!.toIso8601String().split('T')[0],
          if (filter.searchQuery != null) 'search': filter.searchQuery,
          'page': filter.page,
          'per_page': filter.perPage,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => ColdCallingDataModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ColdCallingDataModel> getColdCallingDataById(int id) async {
    try {
      final response = await dio.get('${ApiConstants.coldCalling}/$id');
      if (response.statusCode == 200) {
        return ColdCallingDataModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ColdCallingDataModel> createColdCallingData(Map<String, dynamic> data) async {
    try {
      final response = await dio.post(ApiConstants.coldCalling, data: data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ColdCallingDataModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ColdCallingDataModel> updateColdCallingData(int id, Map<String, dynamic> data) async {
    try {
      final response = await dio.put('${ApiConstants.coldCalling}/$id', data: data);
      if (response.statusCode == 200) {
        return ColdCallingDataModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<void> deleteColdCallingData(int id) async {
    try {
      final response = await dio.delete('${ApiConstants.coldCalling}/$id');
      if (response.statusCode != 200) {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<List<ColdCallingDataModel>> assignColdCallingData(Map<String, dynamic> data) async {
    try {
      final response = await dio.post('${ApiConstants.coldCalling}/assign', data: data);
      if (response.statusCode == 200) {
        final List<dynamic> list = response.data['data'] ?? [];
        return list.map((e) => ColdCallingDataModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<List<ColdCallingDataModel>> bulkAssign(Map<String, dynamic> data) async {
    try {
      final response = await dio.post('${ApiConstants.coldCalling}/bulk-assign', data: data);
      if (response.statusCode == 200) {
        final List<dynamic> list = response.data['data'] ?? [];
        return list.map((e) => ColdCallingDataModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ColdCallingDataModel> logCall(int id, Map<String, dynamic> data) async {
    try {
      final response = await dio.post('${ApiConstants.coldCalling}/$id/log-call', data: data);
      if (response.statusCode == 200) {
        return ColdCallingDataModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ColdCallingDataModel> convertToLead(int id) async {
    try {
      final response = await dio.post('${ApiConstants.coldCalling}/$id/convert');
      if (response.statusCode == 200) {
        return ColdCallingDataModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ColdCallingStatsModel> getStats() async {
    try {
      final response = await dio.get('${ApiConstants.coldCalling}/stats');
      if (response.statusCode == 200) {
        return ColdCallingStatsModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<List<SocietyModel>> getSocieties() async {
    try {
      final response = await dio.get(ApiConstants.societies);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => SocietyModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<SocietyModel> getSocietyById(int id) async {
    try {
      final response = await dio.get('${ApiConstants.societies}/$id');
      if (response.statusCode == 200) {
        return SocietyModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<SocietyModel> createSociety(Map<String, dynamic> data) async {
    try {
      final response = await dio.post(ApiConstants.societies, data: data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return SocietyModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<SocietyModel> updateSociety(int id, Map<String, dynamic> data) async {
    try {
      final response = await dio.put('${ApiConstants.societies}/$id', data: data);
      if (response.statusCode == 200) {
        return SocietyModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<void> deleteSociety(int id) async {
    try {
      final response = await dio.delete('${ApiConstants.societies}/$id');
      if (response.statusCode != 200) {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<List<FlatOwnerModel>> getFlatOwners(int societyId) async {
    try {
      final response = await dio.get(
        ApiConstants.flatOwners,
        queryParameters: {'society_id': societyId},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => FlatOwnerModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<FlatOwnerModel> createFlatOwner(Map<String, dynamic> data) async {
    try {
      final response = await dio.post(ApiConstants.flatOwners, data: data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return FlatOwnerModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<FlatOwnerModel> updateFlatOwner(int id, Map<String, dynamic> data) async {
    try {
      final response = await dio.put('${ApiConstants.flatOwners}/$id', data: data);
      if (response.statusCode == 200) {
        return FlatOwnerModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<void> deleteFlatOwner(int id) async {
    try {
      final response = await dio.delete('${ApiConstants.flatOwners}/$id');
      if (response.statusCode != 200) {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<int> importFromSociety(int societyId) async {
    try {
      final response = await dio.post(
        '${ApiConstants.coldCalling}/import-society',
        data: {'society_id': societyId},
      );
      if (response.statusCode == 200) {
        return response.data['data']['imported_count'] ?? 0;
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }
}
