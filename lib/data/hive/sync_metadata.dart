import 'package:hive/hive.dart';

part 'sync_metadata.g.dart';

/// Tracks sync state for each entity type
/// Type ID: 10 (reserved for sync metadata)
@HiveType(typeId: 10)
class SyncMetadata extends HiveObject {
  /// Entity type (leads, activities, followups, etc.)
  @HiveField(0)
  final String entityType;

  /// Hash of the current data (from server)
  @HiveField(1)
  String? serverHash;

  /// Local hash of cached data
  @HiveField(2)
  String? localHash;

  /// Last successful sync timestamp
  @HiveField(3)
  DateTime? lastSyncAt;

  /// Last sync attempt timestamp (success or failure)
  @HiveField(4)
  DateTime? lastAttemptAt;

  /// Whether a sync is currently in progress
  @HiveField(5)
  bool isSyncing;

  /// Number of records cached locally
  @HiveField(6)
  int cachedCount;

  /// Total records on server (if known)
  @HiveField(7)
  int? serverCount;

  /// Last error message if sync failed
  @HiveField(8)
  String? lastError;

  /// Consecutive failure count
  @HiveField(9)
  int failureCount;

  /// Time-to-live in minutes for this entity type
  @HiveField(10)
  int ttlMinutes;

  SyncMetadata({
    required this.entityType,
    this.serverHash,
    this.localHash,
    this.lastSyncAt,
    this.lastAttemptAt,
    this.isSyncing = false,
    this.cachedCount = 0,
    this.serverCount,
    this.lastError,
    this.failureCount = 0,
    this.ttlMinutes = 30,
  });

  /// Check if cache is stale based on TTL
  bool get isStale {
    if (lastSyncAt == null) return true;
    final age = DateTime.now().difference(lastSyncAt!);
    return age.inMinutes >= ttlMinutes;
  }

  /// Check if hashes match (no sync needed)
  bool get isInSync => serverHash != null && serverHash == localHash;

  /// Check if cache has data
  bool get hasCache => cachedCount > 0;

  /// Mark sync as started
  void startSync() {
    isSyncing = true;
    lastAttemptAt = DateTime.now();
    lastError = null;
  }

  /// Mark sync as completed successfully
  void completeSync({
    required String hash,
    required int count,
    int? total,
  }) {
    isSyncing = false;
    serverHash = hash;
    localHash = hash;
    lastSyncAt = DateTime.now();
    cachedCount = count;
    serverCount = total;
    failureCount = 0;
    lastError = null;
  }

  /// Mark sync as failed
  void failSync(String error) {
    isSyncing = false;
    failureCount++;
    lastError = error;
  }

  /// Reset sync state
  void reset() {
    serverHash = null;
    localHash = null;
    lastSyncAt = null;
    lastAttemptAt = null;
    isSyncing = false;
    cachedCount = 0;
    serverCount = null;
    lastError = null;
    failureCount = 0;
  }

  @override
  String toString() {
    return 'SyncMetadata('
        'entityType: $entityType, '
        'isStale: $isStale, '
        'isInSync: $isInSync, '
        'cachedCount: $cachedCount, '
        'lastSyncAt: $lastSyncAt'
        ')';
  }
}

/// Default TTL values for different entity types
class EntityTTL {
  static const int leads = 30; // 30 minutes
  static const int activities = 10; // 10 minutes
  static const int followups = 10; // 10 minutes
  static const int dashboard = 5; // 5 minutes
  static const int notifications = 5; // 5 minutes
  static const int users = 120; // 2 hours
  static const int staticData = 1440; // 24 hours (sources, statuses, cities)
}

/// Entity types for sync tracking
class SyncEntityType {
  static const String leads = 'leads';
  static const String activities = 'activities';
  static const String followups = 'followups';
  static const String dashboard = 'dashboard';
  static const String notifications = 'notifications';
  static const String users = 'users';
  static const String leadSources = 'lead_sources';
  static const String leadStatuses = 'lead_statuses';
  static const String attendance = 'attendance';
}
