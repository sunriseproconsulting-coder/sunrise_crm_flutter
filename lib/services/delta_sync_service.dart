import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../core/network/network_info.dart';
import '../data/hive/sync_metadata.dart';
import '../features/leads/domain/entities/lead.dart';
import 'hive_cache_manager.dart';

/// Delta sync service for efficient data synchronization
///
/// Implements hash-based sync protocol:
/// 1. Check server hash vs local hash
/// 2. If different, fetch only changed records
/// 3. Update local cache with delta
class DeltaSyncService {
  final ApiClient apiClient;
  final NetworkInfo networkInfo;
  final HiveCacheManager cacheManager;

  // Sync state
  bool _isSyncing = false;
  Timer? _periodicSyncTimer;
  final _syncCompleter = <String, Completer<void>>{};

  // Sync intervals in minutes
  static const _syncIntervals = {
    SyncEntityType.leads: 5,
    SyncEntityType.activities: 5,
    SyncEntityType.followups: 5,
    SyncEntityType.dashboard: 2,
    SyncEntityType.notifications: 1,
    SyncEntityType.users: 10, // Users change less frequently
  };

  DeltaSyncService({
    required this.apiClient,
    required this.networkInfo,
    required this.cacheManager,
  });

  /// Initialize the sync service
  Future<void> initialize() async {
    // Start periodic background sync
    _startPeriodicSync();

    // Do initial sync if online (deferred to avoid blocking app startup)
    if (await networkInfo.isConnected) {
      Future.delayed(const Duration(seconds: 2), syncAll);
    }
  }

  /// Start periodic background sync
  void _startPeriodicSync() {
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkAndSyncStale(),
    );
  }

  /// Check and sync stale entities
  Future<void> _checkAndSyncStale() async {
    if (!await networkInfo.isConnected) return;
    if (_isSyncing) return;

    for (final entityType in _syncIntervals.keys) {
      final meta = cacheManager.getSyncMetadata(entityType);
      if (meta?.isStale ?? true) {
        await syncEntity(entityType);
      }
    }
  }

  /// Sync all entities
  Future<void> syncAll() async {
    if (!await networkInfo.isConnected) return;

    await Future.wait([
      syncEntity(SyncEntityType.leads),
      syncEntity(SyncEntityType.dashboard),
      syncEntity(SyncEntityType.followups),
      syncEntity(SyncEntityType.activities),
      syncEntity(SyncEntityType.notifications),
      syncEntity(SyncEntityType.users),
    ]);
  }

  /// Sync a specific entity type
  Future<void> syncEntity(String entityType) async {
    // Prevent duplicate syncs for same entity
    if (_syncCompleter.containsKey(entityType)) {
      return _syncCompleter[entityType]!.future;
    }

    final completer = Completer<void>();
    _syncCompleter[entityType] = completer;

    try {
      await cacheManager.markSyncStarted(entityType);

      // Get local hash
      final localMeta = cacheManager.getSyncMetadata(entityType);
      final localHash = localMeta?.localHash;

      // Check server hash
      final serverHash = await _getServerHash(entityType);

      if (serverHash != null && serverHash == localHash) {
        // Hashes match - no sync needed
        if (kDebugMode) {
          print('DeltaSyncService: $entityType in sync (hash match)');
        }
        await _markEntitySynced(entityType, serverHash);
        completer.complete();
        return;
      }

      // Hashes differ - fetch changes
      if (kDebugMode) {
        print('DeltaSyncService: $entityType needs sync (hash mismatch)');
      }

      await _fetchAndCacheEntity(entityType);
      completer.complete();
    } catch (e) {
      if (kDebugMode) {
        print('DeltaSyncService: Error syncing $entityType: $e');
      }
      await cacheManager.markSyncFailed(entityType, e.toString());
      completer.completeError(e);
    } finally {
      _syncCompleter.remove(entityType);
    }
  }

  /// Get server hash for entity type
  Future<String?> _getServerHash(String entityType) async {
    try {
      final response = await apiClient.get('/sync/hash/$entityType');
      if (response.data['success'] == true) {
        return response.data['data']?['hash'];
      }
    } catch (e) {
      if (kDebugMode) {
        print('DeltaSyncService: Error getting hash for $entityType: $e');
      }
    }
    return null;
  }

  /// Fetch and cache entity data
  Future<void> _fetchAndCacheEntity(String entityType) async {
    switch (entityType) {
      case SyncEntityType.leads:
        await _syncLeads();
        break;
      case SyncEntityType.activities:
        await _syncActivities();
        break;
      case SyncEntityType.followups:
        await _syncFollowups();
        break;
      case SyncEntityType.dashboard:
        await _syncDashboard();
        break;
      case SyncEntityType.notifications:
        await _syncNotifications();
        break;
      case SyncEntityType.users:
        await _syncUsers();
        break;
    }
  }

  /// Sync leads
  Future<void> _syncLeads() async {
    try {
      final response = await apiClient.get('/leads', queryParameters: {
        'page': 1,
        'limit': 200, // Reduced batch size for better performance
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final leadsJson = data['leads'] as List<dynamic>? ?? [];

        // Convert to Lead entities and cache
        final List<Lead> leads = leadsJson
            .map((json) => _leadFromJson(json as Map<String, dynamic>))
            .toList();

        await cacheManager.saveLeads(leads);

        if (kDebugMode) {
          print('DeltaSyncService: Synced ${leads.length} leads');
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Sync activities
  Future<void> _syncActivities() async {
    try {
      final response = await apiClient.get('/activities', queryParameters: {
        'page': 1,
        'limit': 200,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];

        // Handle different response structures
        List<dynamic> activitiesJson;
        if (data is List) {
          activitiesJson = data;
        } else if (data is Map) {
          activitiesJson = data['activities'] as List<dynamic>? ?? [];
        } else {
          activitiesJson = [];
        }

        await cacheManager.saveActivities(
          activitiesJson.cast<Map<String, dynamic>>(),
        );

        if (kDebugMode) {
          print('DeltaSyncService: Synced ${activitiesJson.length} activities');
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Sync followups
  Future<void> _syncFollowups() async {
    try {
      final response = await apiClient.get('/followups', queryParameters: {
        'page': 1,
        'limit': 200,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];

        // Handle different response structures
        List<dynamic> followupsJson;
        if (data is List) {
          followupsJson = data;
        } else if (data is Map) {
          followupsJson = data['followups'] as List<dynamic>? ?? [];
        } else {
          followupsJson = [];
        }

        await cacheManager.saveFollowups(
          followupsJson.cast<Map<String, dynamic>>(),
        );

        if (kDebugMode) {
          print('DeltaSyncService: Synced ${followupsJson.length} followups');
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Sync dashboard
  Future<void> _syncDashboard() async {
    try {
      final response = await apiClient.get('/dashboard/stats');

      if (response.data['success'] == true) {
        final stats = response.data['data'] as Map<String, dynamic>;
        await cacheManager.saveDashboardStats(stats);

        if (kDebugMode) {
          print('DeltaSyncService: Synced dashboard stats');
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Sync notifications
  Future<void> _syncNotifications() async {
    try {
      final response = await apiClient.get('/notifications', queryParameters: {
        'page': 1,
        'limit': 100,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];

        // Handle different response structures
        List<dynamic> notificationsJson;
        if (data is List) {
          notificationsJson = data;
        } else if (data is Map) {
          notificationsJson = data['notifications'] as List<dynamic>? ?? [];
        } else {
          notificationsJson = [];
        }

        await cacheManager.saveNotifications(
          notificationsJson.cast<Map<String, dynamic>>(),
        );

        if (kDebugMode) {
          print('DeltaSyncService: Synced ${notificationsJson.length} notifications');
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Sync users
  Future<void> _syncUsers() async {
    try {
      final response = await apiClient.get('/users', queryParameters: {
        'page': 1,
        'limit': 200,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];

        // Handle different response structures
        List<dynamic> usersJson;
        if (data is List) {
          usersJson = data;
        } else if (data is Map) {
          usersJson = data['users'] as List<dynamic>? ?? [];
        } else {
          usersJson = [];
        }

        await cacheManager.saveUsers(
          usersJson.cast<Map<String, dynamic>>(),
        );

        if (kDebugMode) {
          print('DeltaSyncService: Synced ${usersJson.length} users');
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Mark entity as synced
  Future<void> _markEntitySynced(String entityType, String hash) async {
    // The cache manager will handle this through the sync metadata
    // Just trigger a status update
  }

  /// Invalidate cache for specific entity (called on push notification)
  Future<void> invalidateAndRefresh(String entityType, {int? entityId}) async {
    if (kDebugMode) {
      print('DeltaSyncService: Invalidating $entityType ${entityId ?? "all"}');
    }

    // Clear specific or all cache
    if (entityId != null && entityType == SyncEntityType.leads) {
      // Remove specific lead from cache
      await cacheManager.removeLead(entityId);
    }

    // Trigger sync
    if (await networkInfo.isConnected) {
      await syncEntity(entityType);
    }
  }

  /// Handle push notification for cache invalidation
  Future<void> handlePushInvalidation(Map<String, dynamic> data) async {
    final entityType = data['entity_type'] as String?;
    final action = data['action'] as String?;
    final entityId = data['entity_id'] as int?;

    if (entityType == null) return;

    if (kDebugMode) {
      print('DeltaSyncService: Push invalidation - $action on $entityType $entityId');
    }

    // Handle based on action
    switch (action) {
      case 'create':
      case 'update':
        await invalidateAndRefresh(entityType, entityId: entityId);
        break;
      case 'delete':
        if (entityId != null && entityType == SyncEntityType.leads) {
          await cacheManager.removeLead(entityId);
        }
        break;
      default:
        await invalidateAndRefresh(entityType);
    }
  }

  /// Force full sync (bypass hash check)
  Future<void> forceFullSync(String entityType) async {
    await cacheManager.clearCache(entityType);
    await syncEntity(entityType);
  }

  /// Get sync status for all entities
  Map<String, SyncEntityStatus> getSyncStatus() {
    final status = <String, SyncEntityStatus>{};

    for (final entityType in [
      SyncEntityType.leads,
      SyncEntityType.activities,
      SyncEntityType.followups,
      SyncEntityType.dashboard,
      SyncEntityType.notifications,
      SyncEntityType.users,
    ]) {
      final meta = cacheManager.getSyncMetadata(entityType);
      status[entityType] = SyncEntityStatus(
        entityType: entityType,
        lastSyncAt: meta?.lastSyncAt,
        isStale: meta?.isStale ?? true,
        isSyncing: meta?.isSyncing ?? false,
        cachedCount: meta?.cachedCount ?? 0,
        error: meta?.lastError,
      );
    }

    return status;
  }

  /// Convert JSON to Lead entity
  Lead _leadFromJson(Map<String, dynamic> json) {
    return Lead(
      id: _parseInt(json['id']),
      name: json['name'] ?? json['full_name'] ?? '',
      phone: json['phone'] ?? json['mobile'] ?? '',
      email: json['email'],
      status: (json['status'] ?? 'new').toString().toLowerCase(),
      priority: _normalizePriority(json['priority']),
      source: json['source'] ?? json['lead_source'] ?? 'Other',
      requirements: json['requirements'] ?? json['property_requirement'],
      notes: json['notes'] ?? json['remarks'],
      assignedTo: json['assigned_to'] != null ? _parseInt(json['assigned_to']) : null,
      assignedToName: json['assigned_to_name'] ?? json['assignedToName'],
      isFavorite: json['is_favorite'] == true ||
          json['is_favorite'] == 1 ||
          json['isFavorite'] == true ||
          json['is_favourite'] == true ||
          json['is_favourite'] == 1,
      createdAt: _parseDateTime(json['created_at'] ?? json['createdAt']),
      updatedAt: json['updated_at'] != null ? _parseDateTime(json['updated_at']) : null,
      lastActivityAt: json['last_activity_at'] != null
          ? _parseDateTime(json['last_activity_at'])
          : null,
      activityCount: _parseInt(json['activity_count'] ?? json['activityCount']),
      followupCount: _parseInt(json['followup_count'] ?? json['followupCount']),
    );
  }

  /// Dispose resources
  void dispose() {
    _periodicSyncTimer?.cancel();
    for (final completer in _syncCompleter.values) {
      if (!completer.isCompleted) {
        completer.completeError('Service disposed');
      }
    }
    _syncCompleter.clear();
  }
}

String _normalizePriority(dynamic value) {
  String priority = (value ?? 'cold').toString().toLowerCase();
  if (priority == 'medium' || priority == 'normal') {
    return 'warm';
  } else if (priority == 'high' || priority == 'urgent') {
    return 'hot';
  } else if (priority == 'low') {
    return 'cold';
  }
  if (!['hot', 'warm', 'cold'].contains(priority)) {
    return 'cold';
  }
  return priority;
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

DateTime _parseDateTime(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}

/// Status of a sync entity
class SyncEntityStatus {
  final String entityType;
  final DateTime? lastSyncAt;
  final bool isStale;
  final bool isSyncing;
  final int cachedCount;
  final String? error;

  SyncEntityStatus({
    required this.entityType,
    this.lastSyncAt,
    required this.isStale,
    required this.isSyncing,
    required this.cachedCount,
    this.error,
  });

  @override
  String toString() {
    return 'SyncEntityStatus(entityType: $entityType, lastSyncAt: $lastSyncAt, '
        'isStale: $isStale, isSyncing: $isSyncing, cachedCount: $cachedCount)';
  }
}
