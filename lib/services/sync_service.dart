import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/network/network_info.dart';

/// Operation types for sync queue
enum SyncOperationType {
  create,
  update,
  delete,
}

/// A pending sync operation
class SyncOperation {
  final String id;
  final String entityType;
  final SyncOperationType operationType;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final int retryCount;

  SyncOperation({
    required this.id,
    required this.entityType,
    required this.operationType,
    required this.data,
    required this.createdAt,
    this.retryCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'entityType': entityType,
        'operationType': operationType.name,
        'data': data,
        'createdAt': createdAt.toIso8601String(),
        'retryCount': retryCount,
      };

  factory SyncOperation.fromJson(Map<String, dynamic> json) => SyncOperation(
        id: json['id'],
        entityType: json['entityType'],
        operationType: SyncOperationType.values.byName(json['operationType']),
        data: json['data'],
        createdAt: DateTime.parse(json['createdAt']),
        retryCount: json['retryCount'] ?? 0,
      );

  SyncOperation copyWith({int? retryCount}) => SyncOperation(
        id: id,
        entityType: entityType,
        operationType: operationType,
        data: data,
        createdAt: createdAt,
        retryCount: retryCount ?? this.retryCount,
      );
}

/// Service to manage offline data synchronization
class SyncService {
  static const String _syncQueueBox = 'sync_queue';
  static const String _cacheBox = 'cache_data';
  static const String _lastSyncKey = 'last_sync_time';
  static const int _maxRetries = 5;

  /// Base delay for exponential backoff (in seconds)
  static const int _baseDelaySeconds = 1;

  /// Maximum delay cap (in seconds)
  static const int _maxDelaySeconds = 32;

  final NetworkInfo networkInfo;

  late Box<String> _syncQueueBoxInstance;
  late Box<String> _cacheBoxInstance;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isSyncing = false;

  // Callbacks for sync operations
  final Map<String, Future<bool> Function(SyncOperation)> _syncHandlers = {};

  SyncService({required this.networkInfo});

  /// Initialize the sync service
  Future<void> initialize() async {
    await Hive.initFlutter();
    _syncQueueBoxInstance = await Hive.openBox<String>(_syncQueueBox);
    _cacheBoxInstance = await Hive.openBox<String>(_cacheBox);

    // Listen for connectivity changes
    _connectivitySubscription = Connectivity()
        .onConnectivityChanged
        .listen(_onConnectivityChanged);

    // Try syncing on initialization if connected
    if (await networkInfo.isConnected) {
      _syncPendingOperations();
    }
  }

  /// Register a sync handler for an entity type
  void registerSyncHandler(
    String entityType,
    Future<bool> Function(SyncOperation) handler,
  ) {
    _syncHandlers[entityType] = handler;
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final isConnected = results.isNotEmpty &&
        results.any((r) => r != ConnectivityResult.none);
    if (isConnected) {
      _syncPendingOperations();
    }
  }

  /// Add an operation to the sync queue
  Future<void> queueOperation(SyncOperation operation) async {
    await _syncQueueBoxInstance.put(operation.id, jsonEncode(operation.toJson()));
    if (kDebugMode) {
      print('SyncService: Queued operation ${operation.id} for ${operation.entityType}');
    }

    // Try to sync immediately if connected
    if (await networkInfo.isConnected) {
      _syncPendingOperations();
    }
  }

  /// Get all pending operations
  List<SyncOperation> getPendingOperations() {
    return _syncQueueBoxInstance.values
        .map((json) => SyncOperation.fromJson(jsonDecode(json)))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// Get pending operation count
  int get pendingOperationCount => _syncQueueBoxInstance.length;

  /// Sync all pending operations
  Future<void> _syncPendingOperations() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final operations = getPendingOperations();
      if (kDebugMode) {
        print('SyncService: Syncing ${operations.length} pending operations');
      }

      for (final operation in operations) {
        if (!await networkInfo.isConnected) break;

        final handler = _syncHandlers[operation.entityType];
        if (handler == null) {
          if (kDebugMode) {
            print('SyncService: No handler for ${operation.entityType}');
          }
          continue;
        }

        try {
          final success = await handler(operation);
          if (success) {
            await _syncQueueBoxInstance.delete(operation.id);
            if (kDebugMode) {
              print('SyncService: Successfully synced ${operation.id}');
            }
          } else {
            await _handleSyncFailure(operation);
          }
        } catch (e) {
          if (kDebugMode) {
            print('SyncService: Error syncing ${operation.id}: $e');
          }
          await _handleSyncFailure(operation);
        }
      }

      // Update last sync time
      await _cacheBoxInstance.put(_lastSyncKey, DateTime.now().toIso8601String());
    } finally {
      _isSyncing = false;
    }
  }

  /// Handle sync failure with exponential backoff retry logic
  /// Retry delays: 1s, 2s, 4s, 8s, 16s (capped at 32s)
  Future<void> _handleSyncFailure(SyncOperation operation) async {
    if (operation.retryCount >= _maxRetries) {
      // Remove from queue after max retries
      await _syncQueueBoxInstance.delete(operation.id);
      if (kDebugMode) {
        print('SyncService: Removed ${operation.id} after max retries ($operation.retryCount)');
      }
    } else {
      // Calculate exponential backoff delay
      final delaySeconds = _calculateBackoffDelay(operation.retryCount);

      if (kDebugMode) {
        print('SyncService: Retry ${operation.retryCount + 1} for ${operation.id} after ${delaySeconds}s (exponential backoff)');
      }

      // Update retry count
      final updated = operation.copyWith(retryCount: operation.retryCount + 1);
      await _syncQueueBoxInstance.put(
        operation.id,
        jsonEncode(updated.toJson()),
      );

      // Schedule delayed retry
      Future.delayed(Duration(seconds: delaySeconds), () async {
        if (await networkInfo.isConnected && !_isSyncing) {
          _syncPendingOperations();
        }
      });
    }
  }

  /// Calculate backoff delay with exponential growth
  /// Formula: min(base * 2^retryCount, maxDelay)
  int _calculateBackoffDelay(int retryCount) {
    final delay = _baseDelaySeconds * (1 << retryCount); // 2^retryCount
    return delay > _maxDelaySeconds ? _maxDelaySeconds : delay;
  }

  /// Force sync now
  Future<void> syncNow() async {
    if (await networkInfo.isConnected) {
      await _syncPendingOperations();
    }
  }

  /// Cache data locally
  Future<void> cacheData(String key, dynamic data) async {
    await _cacheBoxInstance.put(key, jsonEncode(data));
  }

  /// Get cached data
  T? getCachedData<T>(String key) {
    final json = _cacheBoxInstance.get(key);
    if (json == null) return null;
    return jsonDecode(json) as T;
  }

  /// Clear cached data
  Future<void> clearCache([String? key]) async {
    if (key != null) {
      await _cacheBoxInstance.delete(key);
    } else {
      await _cacheBoxInstance.clear();
    }
  }

  /// Get last sync time
  DateTime? get lastSyncTime {
    final time = _cacheBoxInstance.get(_lastSyncKey);
    return time != null ? DateTime.parse(time) : null;
  }

  /// Check if data is stale (older than specified duration)
  bool isDataStale(String key, Duration maxAge) {
    final cacheKey = '${key}_timestamp';
    final timestamp = _cacheBoxInstance.get(cacheKey);
    if (timestamp == null) return true;

    final cachedTime = DateTime.parse(timestamp);
    return DateTime.now().difference(cachedTime) > maxAge;
  }

  /// Cache data with timestamp
  Future<void> cacheDataWithTimestamp(String key, dynamic data) async {
    await _cacheBoxInstance.put(key, jsonEncode(data));
    await _cacheBoxInstance.put('${key}_timestamp', DateTime.now().toIso8601String());
  }

  /// Dispose the service
  void dispose() {
    _connectivitySubscription?.cancel();
  }
}

/// Cache keys for different entity types
class CacheKeys {
  static const String leads = 'cached_leads';
  static const String activities = 'cached_activities';
  static const String followups = 'cached_followups';
  static const String attendance = 'cached_attendance';
  static const String dashboardStats = 'cached_dashboard_stats';
  static const String notifications = 'cached_notifications';
  static const String userProfile = 'cached_user_profile';

  static String leadDetail(int id) => 'cached_lead_$id';
  static String leadActivities(int id) => 'cached_lead_activities_$id';
}
