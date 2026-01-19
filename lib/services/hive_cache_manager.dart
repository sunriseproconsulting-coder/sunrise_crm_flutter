import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:crypto/crypto.dart';

import '../data/hive/lead_hive_model.dart';
import '../data/hive/activity_hive_model.dart';
import '../data/hive/sync_metadata.dart';
import '../features/leads/domain/entities/lead.dart';
import '../features/leads/data/models/lead_model.dart';

/// Central cache manager for offline-first architecture
///
/// Provides:
/// - Instant data access from local Hive storage
/// - Hash-based change detection
/// - TTL-based cache invalidation
/// - Background sync coordination
/// - LRU eviction when cache exceeds limits
class HiveCacheManager {
  // Box names
  static const String _leadsBox = 'leads_cache';
  static const String _activitiesBox = 'activities_cache';
  static const String _followupsBox = 'followups_cache';
  static const String _dashboardBox = 'dashboard_cache';
  static const String _usersBox = 'users_cache';
  static const String _notificationsBox = 'notifications_cache';
  static const String _syncMetaBox = 'sync_metadata';
  static const String _staticDataBox = 'static_data_cache';

  // Cache size limits (LRU eviction thresholds)
  static const int maxLeadsCache = 500;
  static const int maxActivitiesCache = 200;
  static const int maxFollowupsCache = 200;
  static const int maxNotificationsCache = 100;

  // Box instances
  late Box<LeadHiveModel> _leadsBoxInstance;
  late Box<ActivityHiveModel> _activitiesBoxInstance;
  late Box<FollowupHiveModel> _followupsBoxInstance;
  late Box<DashboardStatsHiveModel> _dashboardBoxInstance;
  late Box<UserHiveModel> _usersBoxInstance;
  late Box<NotificationHiveModel> _notificationsBoxInstance;
  late Box<SyncMetadata> _syncMetaBoxInstance;
  late Box<String> _staticDataBoxInstance;

  bool _isInitialized = false;
  final _initCompleter = Completer<void>();

  /// Stream controllers for real-time updates
  final _leadsController = StreamController<List<Lead>>.broadcast();
  final _syncStatusController = StreamController<SyncStatus>.broadcast();

  /// Get leads stream for reactive UI updates
  Stream<List<Lead>> get leadsStream => _leadsController.stream;

  /// Get sync status stream
  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;

  /// Check if cache is initialized
  bool get isInitialized => _isInitialized;

  /// Wait for initialization to complete
  Future<void> get ready => _initCompleter.future;

  /// Initialize Hive and open all boxes
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Register type adapters
      _registerAdapters();

      // Open all boxes in parallel
      await Future.wait([
        Hive.openBox<LeadHiveModel>(_leadsBox).then((box) => _leadsBoxInstance = box),
        Hive.openBox<ActivityHiveModel>(_activitiesBox).then((box) => _activitiesBoxInstance = box),
        Hive.openBox<FollowupHiveModel>(_followupsBox).then((box) => _followupsBoxInstance = box),
        Hive.openBox<DashboardStatsHiveModel>(_dashboardBox).then((box) => _dashboardBoxInstance = box),
        Hive.openBox<UserHiveModel>(_usersBox).then((box) => _usersBoxInstance = box),
        Hive.openBox<NotificationHiveModel>(_notificationsBox).then((box) => _notificationsBoxInstance = box),
        Hive.openBox<SyncMetadata>(_syncMetaBox).then((box) => _syncMetaBoxInstance = box),
        Hive.openBox<String>(_staticDataBox).then((box) => _staticDataBoxInstance = box),
      ]);

      // Initialize sync metadata for each entity type
      _initSyncMetadata();

      _isInitialized = true;
      _initCompleter.complete();

      if (kDebugMode) {
        print('HiveCacheManager: Initialized successfully');
        print('  - Leads: ${_leadsBoxInstance.length} cached');
        print('  - Activities: ${_activitiesBoxInstance.length} cached');
        print('  - Followups: ${_followupsBoxInstance.length} cached');
      }
    } catch (e) {
      if (kDebugMode) {
        print('HiveCacheManager: Initialization failed: $e');
      }
      _initCompleter.completeError(e);
      rethrow;
    }
  }

  /// Register Hive type adapters
  void _registerAdapters() {
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(LeadHiveModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ActivityHiveModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(FollowupHiveModelAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(DashboardStatsHiveModelAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(UserHiveModelAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(NotificationHiveModelAdapter());
    }
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(SyncMetadataAdapter());
    }
  }

  /// Initialize sync metadata entries
  void _initSyncMetadata() {
    for (final entityType in [
      SyncEntityType.leads,
      SyncEntityType.activities,
      SyncEntityType.followups,
      SyncEntityType.dashboard,
      SyncEntityType.notifications,
      SyncEntityType.users,
    ]) {
      if (!_syncMetaBoxInstance.containsKey(entityType)) {
        _syncMetaBoxInstance.put(
          entityType,
          SyncMetadata(
            entityType: entityType,
            ttlMinutes: _getTTLForEntity(entityType),
          ),
        );
      }
    }
  }

  int _getTTLForEntity(String entityType) {
    switch (entityType) {
      case SyncEntityType.leads:
        return EntityTTL.leads;
      case SyncEntityType.activities:
        return EntityTTL.activities;
      case SyncEntityType.followups:
        return EntityTTL.followups;
      case SyncEntityType.dashboard:
        return EntityTTL.dashboard;
      case SyncEntityType.notifications:
        return EntityTTL.notifications;
      case SyncEntityType.users:
        return EntityTTL.users;
      default:
        return 30;
    }
  }

  // ==================== LEADS ====================

  /// Get all cached leads instantly
  List<Lead> getLeads() {
    if (!_isInitialized) return [];
    return _leadsBoxInstance.values.map((model) => model.toEntity()).toList();
  }

  /// Get cached lead by ID
  Lead? getLeadById(int id) {
    if (!_isInitialized) return null;
    final model = _leadsBoxInstance.get(id);
    return model?.toEntity();
  }

  /// Save leads to cache with LRU eviction
  Future<void> saveLeads(List<Lead> leads) async {
    await ready;

    final entries = <int, LeadHiveModel>{};
    for (final lead in leads) {
      entries[lead.id] = LeadHiveModel.fromEntity(lead);
    }

    await _leadsBoxInstance.putAll(entries);

    // Apply LRU eviction if cache exceeds limit
    await _evictLeadsIfNeeded();

    // Update sync metadata
    final hash = _computeHash(leads.map((l) => l.id).toList());
    await _updateSyncMeta(SyncEntityType.leads, hash, _leadsBoxInstance.length);

    // Notify listeners
    _leadsController.add(getLeads());

    if (kDebugMode) {
      print('HiveCacheManager: Saved ${leads.length} leads to cache (total: ${_leadsBoxInstance.length})');
    }
  }

  /// Evict oldest leads if cache exceeds limit (LRU eviction)
  Future<void> _evictLeadsIfNeeded() async {
    if (_leadsBoxInstance.length <= maxLeadsCache) return;

    // Get all leads sorted by updatedAt (oldest first)
    final allLeads = _leadsBoxInstance.values.toList();
    allLeads.sort((a, b) {
      final aTime = a.updatedAt ?? a.createdAt;
      final bTime = b.updatedAt ?? b.createdAt;
      return aTime.compareTo(bTime);
    });

    // Calculate how many to remove
    final toRemove = _leadsBoxInstance.length - maxLeadsCache;
    final keysToRemove = allLeads.take(toRemove).map((l) => l.id).toList();

    // Remove oldest entries
    for (final key in keysToRemove) {
      await _leadsBoxInstance.delete(key);
    }

    if (kDebugMode) {
      print('HiveCacheManager: Evicted $toRemove oldest leads (LRU)');
    }
  }

  /// Save single lead to cache
  Future<void> saveLead(Lead lead) async {
    await ready;
    await _leadsBoxInstance.put(lead.id, LeadHiveModel.fromEntity(lead));
    _leadsController.add(getLeads());
  }

  /// Remove lead from cache
  Future<void> removeLead(int id) async {
    await ready;
    await _leadsBoxInstance.delete(id);
    _leadsController.add(getLeads());
  }

  /// Check if leads cache is stale
  bool isLeadsCacheStale() {
    final meta = _syncMetaBoxInstance.get(SyncEntityType.leads);
    return meta?.isStale ?? true;
  }

  /// Get leads cache hash
  String? getLeadsCacheHash() {
    final meta = _syncMetaBoxInstance.get(SyncEntityType.leads);
    return meta?.localHash;
  }

  // ==================== ACTIVITIES ====================

  /// Get all cached activities
  List<Map<String, dynamic>> getActivities() {
    if (!_isInitialized) return [];
    return _activitiesBoxInstance.values.map((model) => model.toJson()).toList();
  }

  /// Get activities for a specific lead
  List<Map<String, dynamic>> getActivitiesForLead(int leadId) {
    if (!_isInitialized) return [];
    return _activitiesBoxInstance.values
        .where((model) => model.leadId == leadId)
        .map((model) => model.toJson())
        .toList();
  }

  /// Save activities to cache with LRU eviction
  Future<void> saveActivities(List<Map<String, dynamic>> activities) async {
    await ready;

    final entries = <int, ActivityHiveModel>{};
    for (final activity in activities) {
      final model = ActivityHiveModel.fromJson(activity);
      entries[model.id] = model;
    }

    await _activitiesBoxInstance.putAll(entries);

    // Apply LRU eviction if cache exceeds limit
    await _evictActivitiesIfNeeded();

    final hash = _computeHash(activities.map((a) => a['id']).toList());
    await _updateSyncMeta(SyncEntityType.activities, hash, _activitiesBoxInstance.length);
  }

  /// Evict oldest activities if cache exceeds limit (LRU eviction)
  Future<void> _evictActivitiesIfNeeded() async {
    if (_activitiesBoxInstance.length <= maxActivitiesCache) return;

    final allActivities = _activitiesBoxInstance.values.toList();
    allActivities.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final toRemove = _activitiesBoxInstance.length - maxActivitiesCache;
    final keysToRemove = allActivities.take(toRemove).map((a) => a.id).toList();

    for (final key in keysToRemove) {
      await _activitiesBoxInstance.delete(key);
    }

    if (kDebugMode) {
      print('HiveCacheManager: Evicted $toRemove oldest activities (LRU)');
    }
  }

  // ==================== FOLLOWUPS ====================

  /// Get all cached followups
  List<Map<String, dynamic>> getFollowups() {
    if (!_isInitialized) return [];
    return _followupsBoxInstance.values.map((model) => model.toJson()).toList();
  }

  /// Get followups for a specific lead
  List<Map<String, dynamic>> getFollowupsForLead(int leadId) {
    if (!_isInitialized) return [];
    return _followupsBoxInstance.values
        .where((model) => model.leadId == leadId)
        .map((model) => model.toJson())
        .toList();
  }

  /// Get today's followups
  List<Map<String, dynamic>> getTodayFollowups() {
    if (!_isInitialized) return [];
    return _followupsBoxInstance.values
        .where((model) => model.isToday && model.status == 'pending')
        .map((model) => model.toJson())
        .toList();
  }

  /// Get overdue followups
  List<Map<String, dynamic>> getOverdueFollowups() {
    if (!_isInitialized) return [];
    return _followupsBoxInstance.values
        .where((model) => model.isOverdue)
        .map((model) => model.toJson())
        .toList();
  }

  /// Save followups to cache
  Future<void> saveFollowups(List<Map<String, dynamic>> followups) async {
    await ready;

    final entries = <int, FollowupHiveModel>{};
    for (final followup in followups) {
      final model = FollowupHiveModel.fromJson(followup);
      entries[model.id] = model;
    }

    await _followupsBoxInstance.putAll(entries);

    final hash = _computeHash(followups.map((f) => f['id']).toList());
    await _updateSyncMeta(SyncEntityType.followups, hash, followups.length);
  }

  // ==================== DASHBOARD ====================

  /// Get cached dashboard stats
  Map<String, dynamic>? getDashboardStats() {
    if (!_isInitialized) return null;
    final model = _dashboardBoxInstance.get('stats');
    return model?.toJson();
  }

  /// Save dashboard stats to cache
  Future<void> saveDashboardStats(Map<String, dynamic> stats) async {
    await ready;
    final model = DashboardStatsHiveModel.fromJson(stats);
    await _dashboardBoxInstance.put('stats', model);

    // Use actual field names from API response
    final hash = _computeHash([
      stats['total_leads'] ?? 0,
      stats['new_leads_this_month'] ?? 0,
      stats['converted_this_month'] ?? 0,
    ]);
    await _updateSyncMeta(SyncEntityType.dashboard, hash, 1);
  }

  /// Check if dashboard cache is stale
  bool isDashboardCacheStale() {
    final meta = _syncMetaBoxInstance.get(SyncEntityType.dashboard);
    return meta?.isStale ?? true;
  }

  // ==================== USERS ====================

  /// Get all cached users
  List<Map<String, dynamic>> getUsers() {
    if (!_isInitialized) return [];
    return _usersBoxInstance.values.map((model) => model.toJson()).toList();
  }

  /// Get cached user by ID
  Map<String, dynamic>? getUserById(int id) {
    if (!_isInitialized) return null;
    return _usersBoxInstance.get(id)?.toJson();
  }

  /// Save users to cache
  Future<void> saveUsers(List<Map<String, dynamic>> users) async {
    await ready;

    final entries = <int, UserHiveModel>{};
    for (final user in users) {
      final model = UserHiveModel.fromJson(user);
      entries[model.id] = model;
    }

    await _usersBoxInstance.putAll(entries);

    final hash = _computeHash(users.map((u) => u['id']).toList());
    await _updateSyncMeta(SyncEntityType.users, hash, users.length);
  }

  // ==================== NOTIFICATIONS ====================

  /// Get all cached notifications
  List<Map<String, dynamic>> getNotifications() {
    if (!_isInitialized) return [];
    return _notificationsBoxInstance.values
        .map((model) => model.toJson())
        .toList()
      ..sort((a, b) => DateTime.parse(b['created_at'])
          .compareTo(DateTime.parse(a['created_at'])));
  }

  /// Get unread notification count
  int getUnreadNotificationCount() {
    if (!_isInitialized) return 0;
    return _notificationsBoxInstance.values
        .where((model) => !model.isRead)
        .length;
  }

  /// Save notifications to cache
  Future<void> saveNotifications(List<Map<String, dynamic>> notifications) async {
    await ready;

    final entries = <int, NotificationHiveModel>{};
    for (final notification in notifications) {
      final model = NotificationHiveModel.fromJson(notification);
      entries[model.id] = model;
    }

    await _notificationsBoxInstance.putAll(entries);

    final hash = _computeHash(notifications.map((n) => n['id']).toList());
    await _updateSyncMeta(SyncEntityType.notifications, hash, notifications.length);
  }

  // ==================== STATIC DATA ====================

  /// Get cached lead sources
  List<String> getLeadSources() {
    if (!_isInitialized) return [];
    final json = _staticDataBoxInstance.get('lead_sources');
    if (json == null) return [];
    try {
      return List<String>.from(jsonDecode(json));
    } catch (_) {
      return [];
    }
  }

  /// Save lead sources to cache
  Future<void> saveLeadSources(List<String> sources) async {
    await ready;
    await _staticDataBoxInstance.put('lead_sources', jsonEncode(sources));
  }

  /// Get cached lead statuses
  List<String> getLeadStatuses() {
    if (!_isInitialized) return [];
    final json = _staticDataBoxInstance.get('lead_statuses');
    if (json == null) return [];
    try {
      return List<String>.from(jsonDecode(json));
    } catch (_) {
      return [];
    }
  }

  /// Save lead statuses to cache
  Future<void> saveLeadStatuses(List<String> statuses) async {
    await ready;
    await _staticDataBoxInstance.put('lead_statuses', jsonEncode(statuses));
  }

  // ==================== SYNC METADATA ====================

  /// Get sync metadata for entity type
  SyncMetadata? getSyncMetadata(String entityType) {
    if (!_isInitialized) return null;
    return _syncMetaBoxInstance.get(entityType);
  }

  /// Update sync metadata
  Future<void> _updateSyncMeta(String entityType, String hash, int count) async {
    final meta = _syncMetaBoxInstance.get(entityType) ??
        SyncMetadata(entityType: entityType);

    meta.completeSync(hash: hash, count: count);
    await _syncMetaBoxInstance.put(entityType, meta);

    _emitSyncStatus();
  }

  /// Mark sync as started for entity
  Future<void> markSyncStarted(String entityType) async {
    await ready;
    final meta = _syncMetaBoxInstance.get(entityType);
    if (meta != null) {
      meta.startSync();
      await _syncMetaBoxInstance.put(entityType, meta);
      _emitSyncStatus();
    }
  }

  /// Mark sync as failed for entity
  Future<void> markSyncFailed(String entityType, String error) async {
    await ready;
    final meta = _syncMetaBoxInstance.get(entityType);
    if (meta != null) {
      meta.failSync(error);
      await _syncMetaBoxInstance.put(entityType, meta);
      _emitSyncStatus();
    }
  }

  void _emitSyncStatus() {
    final status = SyncStatus(
      leadsLastSync: _syncMetaBoxInstance.get(SyncEntityType.leads)?.lastSyncAt,
      activitiesLastSync: _syncMetaBoxInstance.get(SyncEntityType.activities)?.lastSyncAt,
      followupsLastSync: _syncMetaBoxInstance.get(SyncEntityType.followups)?.lastSyncAt,
      dashboardLastSync: _syncMetaBoxInstance.get(SyncEntityType.dashboard)?.lastSyncAt,
      isSyncing: _syncMetaBoxInstance.values.any((m) => m.isSyncing),
    );
    _syncStatusController.add(status);
  }

  // ==================== UTILITIES ====================

  /// Compute hash from list of IDs
  String _computeHash(List<dynamic> ids) {
    // Filter out nulls and convert to strings before sorting
    final nonNullIds = ids.where((id) => id != null).map((id) => id.toString()).toList();
    nonNullIds.sort();
    final content = nonNullIds.join(',');
    return md5.convert(utf8.encode(content)).toString();
  }

  /// Clear all caches
  Future<void> clearAll() async {
    await ready;
    await Future.wait([
      _leadsBoxInstance.clear(),
      _activitiesBoxInstance.clear(),
      _followupsBoxInstance.clear(),
      _dashboardBoxInstance.clear(),
      _usersBoxInstance.clear(),
      _notificationsBoxInstance.clear(),
      _staticDataBoxInstance.clear(),
    ]);

    // Reset sync metadata
    for (final entityType in _syncMetaBoxInstance.keys) {
      final meta = _syncMetaBoxInstance.get(entityType);
      meta?.reset();
      if (meta != null) {
        await _syncMetaBoxInstance.put(entityType, meta);
      }
    }

    _leadsController.add([]);
    _emitSyncStatus();

    if (kDebugMode) {
      print('HiveCacheManager: All caches cleared');
    }
  }

  /// Clear cache for specific entity type
  Future<void> clearCache(String entityType) async {
    await ready;

    switch (entityType) {
      case SyncEntityType.leads:
        await _leadsBoxInstance.clear();
        _leadsController.add([]);
        break;
      case SyncEntityType.activities:
        await _activitiesBoxInstance.clear();
        break;
      case SyncEntityType.followups:
        await _followupsBoxInstance.clear();
        break;
      case SyncEntityType.dashboard:
        await _dashboardBoxInstance.clear();
        break;
      case SyncEntityType.users:
        await _usersBoxInstance.clear();
        break;
      case SyncEntityType.notifications:
        await _notificationsBoxInstance.clear();
        break;
    }

    // Reset sync metadata for this entity
    final meta = _syncMetaBoxInstance.get(entityType);
    meta?.reset();
    if (meta != null) {
      await _syncMetaBoxInstance.put(entityType, meta);
    }

    _emitSyncStatus();
  }

  /// Get cache statistics
  CacheStats getCacheStats() {
    if (!_isInitialized) {
      return CacheStats.empty();
    }

    return CacheStats(
      leadsCount: _leadsBoxInstance.length,
      activitiesCount: _activitiesBoxInstance.length,
      followupsCount: _followupsBoxInstance.length,
      usersCount: _usersBoxInstance.length,
      notificationsCount: _notificationsBoxInstance.length,
      leadsLastSync: _syncMetaBoxInstance.get(SyncEntityType.leads)?.lastSyncAt,
      activitiesLastSync: _syncMetaBoxInstance.get(SyncEntityType.activities)?.lastSyncAt,
      followupsLastSync: _syncMetaBoxInstance.get(SyncEntityType.followups)?.lastSyncAt,
    );
  }

  /// Dispose resources
  void dispose() {
    _leadsController.close();
    _syncStatusController.close();
  }
}

/// Sync status information
class SyncStatus {
  final DateTime? leadsLastSync;
  final DateTime? activitiesLastSync;
  final DateTime? followupsLastSync;
  final DateTime? dashboardLastSync;
  final bool isSyncing;

  SyncStatus({
    this.leadsLastSync,
    this.activitiesLastSync,
    this.followupsLastSync,
    this.dashboardLastSync,
    this.isSyncing = false,
  });
}

/// Cache statistics
class CacheStats {
  final int leadsCount;
  final int activitiesCount;
  final int followupsCount;
  final int usersCount;
  final int notificationsCount;
  final DateTime? leadsLastSync;
  final DateTime? activitiesLastSync;
  final DateTime? followupsLastSync;

  CacheStats({
    required this.leadsCount,
    required this.activitiesCount,
    required this.followupsCount,
    required this.usersCount,
    required this.notificationsCount,
    this.leadsLastSync,
    this.activitiesLastSync,
    this.followupsLastSync,
  });

  factory CacheStats.empty() => CacheStats(
        leadsCount: 0,
        activitiesCount: 0,
        followupsCount: 0,
        usersCount: 0,
        notificationsCount: 0,
      );

  int get totalRecords =>
      leadsCount + activitiesCount + followupsCount + usersCount + notificationsCount;
}
