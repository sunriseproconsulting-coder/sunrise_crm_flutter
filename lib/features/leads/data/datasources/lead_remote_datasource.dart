import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/lead.dart';
import '../models/lead_model.dart';

/// Remote data source for leads
abstract class LeadRemoteDataSource {
  /// Get paginated leads
  Future<List<LeadModel>> getLeads({
    required int page,
    int limit = 20,
    LeadFilter? filter,
  });

  /// Get lead by ID
  Future<LeadModel> getLeadById(int id);

  /// Create a new lead
  Future<LeadModel> createLead(LeadModel lead);

  /// Update an existing lead
  Future<LeadModel> updateLead(LeadModel lead);

  /// Delete a lead
  Future<void> deleteLead(int id);

  /// Toggle favorite
  Future<LeadModel> toggleFavorite(int id);

  /// Assign lead to user
  Future<LeadModel> assignLead({required int leadId, required int userId});

  /// Bulk assign leads
  Future<void> bulkAssignLeads({
    required List<int> leadIds,
    required int userId,
  });

  /// Update lead status
  Future<LeadModel> updateStatus({required int id, required String status});

  /// Get lead sources
  Future<List<String>> getSources();

  /// Search leads
  Future<List<LeadModel>> searchLeads(String query);

  /// Get lead timeline
  Future<List<Map<String, dynamic>>> getLeadTimeline(int leadId);
}

/// Implementation of LeadRemoteDataSource
class LeadRemoteDataSourceImpl implements LeadRemoteDataSource {
  final ApiClient apiClient;

  LeadRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<LeadModel>> getLeads({
    required int page,
    int limit = 20,
    LeadFilter? filter,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (filter != null) {
        queryParams.addAll(filter.toQueryParams());
      }

      final response = await apiClient.get(
        ApiConstants.leads,
        queryParameters: queryParams,
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get leads',
          statusCode: response.statusCode,
        );
      }

      final leadsData = data['data'];

      // Handle direct list response
      if (leadsData is List) {
        return leadsData
            .map((e) => LeadModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      // Handle paginated response with 'leads' key (API format)
      if (leadsData is Map) {
        final leads = leadsData['leads'] ?? leadsData['items'] ?? [];
        if (leads is List) {
          return leads
              .map((e) => LeadModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadModel> getLeadById(int id) async {
    try {
      final response = await apiClient.get(ApiConstants.leadDetail(id));
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get lead',
          statusCode: response.statusCode,
        );
      }

      final leadData = data['data'] ?? data;
      return LeadModel.fromJson(leadData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadModel> createLead(LeadModel lead) async {
    try {
      final response = await apiClient.post(
        ApiConstants.leads,
        data: lead.toRequestBody(),
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to create lead',
          statusCode: response.statusCode,
        );
      }

      final leadData = data['data'] ?? data;
      return LeadModel.fromJson(leadData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadModel> updateLead(LeadModel lead) async {
    try {
      final response = await apiClient.put(
        ApiConstants.leadDetail(lead.id),
        data: lead.toRequestBody(),
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to update lead',
          statusCode: response.statusCode,
        );
      }

      final leadData = data['data'] ?? data;
      return LeadModel.fromJson(leadData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteLead(int id) async {
    try {
      final response = await apiClient.delete(ApiConstants.leadDetail(id));
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to delete lead',
          statusCode: response.statusCode,
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadModel> toggleFavorite(int id) async {
    try {
      final response = await apiClient.post(
        ApiConstants.leadFavourite(id),
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to toggle favorite',
          statusCode: response.statusCode,
        );
      }

      final leadData = data['data'] ?? data;

      // Check if response contains full lead data or just is_favourite
      // If only is_favourite is returned, fetch the full lead
      if (leadData is Map<String, dynamic> &&
          (leadData['name'] == null || leadData['name'] == '')) {
        // Old API format - only returns is_favourite, fetch full lead
        return await getLeadById(id);
      }

      return LeadModel.fromJson(leadData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadModel> assignLead({
    required int leadId,
    required int userId,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.leadAssign(leadId),
        data: {'user_id': userId},
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to assign lead',
          statusCode: response.statusCode,
        );
      }

      final leadData = data['data'] ?? data;
      return LeadModel.fromJson(leadData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> bulkAssignLeads({
    required List<int> leadIds,
    required int userId,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.leadsBulkAssign,
        data: {
          'lead_ids': leadIds,
          'user_id': userId,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to bulk assign leads',
          statusCode: response.statusCode,
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LeadModel> updateStatus({
    required int id,
    required String status,
  }) async {
    try {
      // Use PUT to update the lead with new status
      final response = await apiClient.put(
        ApiConstants.leadDetail(id),
        data: {'status': status},
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to update status',
          statusCode: response.statusCode,
        );
      }

      final leadData = data['data'] ?? data;
      return LeadModel.fromJson(leadData);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<String>> getSources() async {
    try {
      // Sources are typically static or fetched from leads endpoint with distinct
      // For now, return common sources - backend can provide endpoint if needed
      return [
        'Website',
        'Referral',
        'Walk-in',
        'Social Media',
        'Cold Call',
        'WhatsApp',
        'Email Campaign',
        'Property Portal',
        'Other',
      ];
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<LeadModel>> searchLeads(String query) async {
    try {
      final response = await apiClient.get(
        ApiConstants.leadsSearch,
        queryParameters: {'q': query, 'limit': 50},
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to search leads',
          statusCode: response.statusCode,
        );
      }

      final leadsData = data['data'] ?? [];
      if (leadsData is List) {
        return leadsData
            .map((e) => LeadModel.fromJson(e as Map<String, dynamic>))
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
  Future<List<Map<String, dynamic>>> getLeadTimeline(int leadId) async {
    try {
      final response = await apiClient.get(ApiConstants.leadTimeline(leadId));
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get lead timeline',
          statusCode: response.statusCode,
        );
      }

      final timelineData = data['data'] ?? [];
      if (timelineData is List) {
        return timelineData.cast<Map<String, dynamic>>();
      }

      return [];
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
