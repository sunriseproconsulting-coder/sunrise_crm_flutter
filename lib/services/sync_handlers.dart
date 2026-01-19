import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../core/constants/api_constants.dart';
import 'sync_service.dart';

/// Registers sync handlers for all entity types
class SyncHandlerRegistration {
  final ApiClient apiClient;
  final SyncService syncService;

  SyncHandlerRegistration({
    required this.apiClient,
    required this.syncService,
  });

  /// Register all sync handlers
  void registerAll() {
    // Lead sync handler
    syncService.registerSyncHandler('lead', _handleLeadSync);

    // Activity sync handler
    syncService.registerSyncHandler('activity', _handleActivitySync);

    // Followup sync handler
    syncService.registerSyncHandler('followup', _handleFollowupSync);

    // Attendance sync handler (critical - must sync ASAP)
    syncService.registerSyncHandler('attendance', _handleAttendanceSync);

    if (kDebugMode) {
      print('SyncHandlerRegistration: All sync handlers registered');
    }
  }

  /// Handle lead sync operations
  Future<bool> _handleLeadSync(SyncOperation operation) async {
    try {
      switch (operation.operationType) {
        case SyncOperationType.create:
          final response = await apiClient.post(
            ApiConstants.leads,
            data: operation.data,
          );
          return response.statusCode == 200 || response.statusCode == 201;

        case SyncOperationType.update:
          final leadId = operation.data['id'];
          if (leadId == null) return false;
          final response = await apiClient.put(
            ApiConstants.leadDetail(leadId),
            data: operation.data,
          );
          return response.statusCode == 200;

        case SyncOperationType.delete:
          final leadId = operation.data['id'];
          if (leadId == null) return false;
          final response = await apiClient.delete(
            ApiConstants.leadDetail(leadId),
          );
          return response.statusCode == 200;
      }
    } catch (e) {
      if (kDebugMode) {
        print('SyncHandlerRegistration: Lead sync failed - $e');
      }
      return false;
    }
  }

  /// Handle activity sync operations
  Future<bool> _handleActivitySync(SyncOperation operation) async {
    try {
      switch (operation.operationType) {
        case SyncOperationType.create:
          final response = await apiClient.post(
            ApiConstants.activityCreate,
            data: operation.data,
          );
          return response.statusCode == 200 || response.statusCode == 201;

        case SyncOperationType.update:
          // Activities typically don't support update
          return true;

        case SyncOperationType.delete:
          final activityId = operation.data['id'];
          if (activityId == null) return false;
          final response = await apiClient.delete(
            '${ApiConstants.activities}/$activityId',
          );
          return response.statusCode == 200;
      }
    } catch (e) {
      if (kDebugMode) {
        print('SyncHandlerRegistration: Activity sync failed - $e');
      }
      return false;
    }
  }

  /// Handle followup sync operations
  Future<bool> _handleFollowupSync(SyncOperation operation) async {
    try {
      switch (operation.operationType) {
        case SyncOperationType.create:
          final response = await apiClient.post(
            ApiConstants.followupCreate,
            data: operation.data,
          );
          return response.statusCode == 200 || response.statusCode == 201;

        case SyncOperationType.update:
          final followupId = operation.data['id'];
          if (followupId == null) return false;
          final response = await apiClient.put(
            '${ApiConstants.followups}/$followupId',
            data: operation.data,
          );
          return response.statusCode == 200;

        case SyncOperationType.delete:
          final followupId = operation.data['id'];
          if (followupId == null) return false;
          final response = await apiClient.delete(
            '${ApiConstants.followups}/$followupId',
          );
          return response.statusCode == 200;
      }
    } catch (e) {
      if (kDebugMode) {
        print('SyncHandlerRegistration: Followup sync failed - $e');
      }
      return false;
    }
  }

  /// Handle attendance sync operations (critical)
  Future<bool> _handleAttendanceSync(SyncOperation operation) async {
    try {
      switch (operation.operationType) {
        case SyncOperationType.create:
          // Check-in or check-out
          final action = operation.data['action'];
          final endpoint = action == 'check_in'
              ? ApiConstants.attendanceCheckIn
              : ApiConstants.attendanceCheckOut;
          final response = await apiClient.post(
            endpoint,
            data: operation.data,
          );
          return response.statusCode == 200 || response.statusCode == 201;

        case SyncOperationType.update:
          // Attendance updates are handled via check-in/out
          return true;

        case SyncOperationType.delete:
          // Attendance records typically can't be deleted
          return true;
      }
    } catch (e) {
      if (kDebugMode) {
        print('SyncHandlerRegistration: Attendance sync failed - $e');
      }
      return false;
    }
  }
}
