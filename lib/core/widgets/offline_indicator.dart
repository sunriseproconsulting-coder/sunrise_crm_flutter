import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../injection_container.dart';
import '../../services/sync_service.dart';
import '../../services/hive_cache_manager.dart';
import '../constants/app_colors.dart';

/// Widget to indicate offline status and pending sync operations
class OfflineIndicator extends StatefulWidget {
  const OfflineIndicator({super.key});

  @override
  State<OfflineIndicator> createState() => _OfflineIndicatorState();
}

class _OfflineIndicatorState extends State<OfflineIndicator> {
  bool _isOffline = false;
  int _pendingCount = 0;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final isConnected = results.isNotEmpty &&
          results.any((r) => r != ConnectivityResult.none);
      setState(() {
        _isOffline = !isConnected;
        _updatePendingCount();
      });
    });
  }

  Future<void> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    final isConnected = results.isNotEmpty &&
        results.any((r) => r != ConnectivityResult.none);
    if (mounted) {
      setState(() {
        _isOffline = !isConnected;
        _updatePendingCount();
      });
    }
  }

  void _updatePendingCount() {
    final syncService = sl<SyncService>();
    _pendingCount = syncService.pendingOperationCount;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isOffline && _pendingCount == 0) {
      return const SizedBox.shrink();
    }

    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _isOffline ? Colors.orange.shade100 : Colors.blue.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _isOffline ? Colors.orange : Colors.blue,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isOffline ? Icons.wifi_off : Icons.sync,
              size: 16,
              color: _isOffline ? Colors.orange.shade800 : Colors.blue.shade800,
            ),
            const SizedBox(width: 8),
            Text(
              _isOffline
                  ? 'Offline${_pendingCount > 0 ? ' - $_pendingCount pending' : ''}'
                  : 'Syncing $_pendingCount items...',
              style: TextStyle(
                fontSize: 12,
                color: _isOffline
                    ? Colors.orange.shade800
                    : Colors.blue.shade800,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (!_isOffline && _pendingCount > 0) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Banner that shows at the top of the screen when offline
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  bool _isOffline = false;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final isConnected = results.isNotEmpty &&
          results.any((r) => r != ConnectivityResult.none);
      if (mounted) {
        setState(() => _isOffline = !isConnected);
      }
    });
  }

  Future<void> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    final isConnected = results.isNotEmpty &&
        results.any((r) => r != ConnectivityResult.none);
    if (mounted) {
      setState(() => _isOffline = !isConnected);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isOffline) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.orange,
      child: const SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: 16, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'You are offline. Changes will sync when connected.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// App bar action button showing sync status
class SyncStatusButton extends StatefulWidget {
  const SyncStatusButton({super.key});

  @override
  State<SyncStatusButton> createState() => _SyncStatusButtonState();
}

class _SyncStatusButtonState extends State<SyncStatusButton> {
  bool _isOffline = false;
  int _pendingCount = 0;
  bool _isSyncing = false;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final isConnected = results.isNotEmpty &&
          results.any((r) => r != ConnectivityResult.none);
      if (mounted) {
        setState(() {
          _isOffline = !isConnected;
          _updatePendingCount();
        });
      }
    });
    // Periodically update pending count
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() => _updatePendingCount());
      }
    });
  }

  Future<void> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    final isConnected = results.isNotEmpty &&
        results.any((r) => r != ConnectivityResult.none);
    if (mounted) {
      setState(() {
        _isOffline = !isConnected;
        _updatePendingCount();
      });
    }
  }

  void _updatePendingCount() {
    final syncService = sl<SyncService>();
    _pendingCount = syncService.pendingOperationCount;
  }

  Future<void> _syncNow() async {
    if (_isOffline || _isSyncing) return;

    setState(() => _isSyncing = true);
    try {
      final syncService = sl<SyncService>();
      await syncService.syncNow();
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _updatePendingCount();
        });
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Don't show if online and no pending operations
    if (!_isOffline && _pendingCount == 0) {
      return const SizedBox.shrink();
    }

    return IconButton(
      icon: Stack(
        children: [
          Icon(
            _isOffline ? Icons.cloud_off : Icons.cloud_sync,
            color: _isOffline ? Colors.orange : Colors.blue,
          ),
          if (_pendingCount > 0)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                constraints: const BoxConstraints(
                  minWidth: 14,
                  minHeight: 14,
                ),
                child: Text(
                  _pendingCount > 9 ? '9+' : '$_pendingCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      onPressed: _syncNow,
      tooltip: _isOffline
          ? 'Offline - $_pendingCount changes pending'
          : 'Sync $_pendingCount pending changes',
    );
  }
}

/// Widget showing last sync timestamp
class LastSyncIndicator extends StatelessWidget {
  final DateTime? lastSyncTime;

  const LastSyncIndicator({super.key, this.lastSyncTime});

  @override
  Widget build(BuildContext context) {
    if (lastSyncTime == null) {
      return Text(
        'Never synced',
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 11,
        ),
      );
    }

    final now = DateTime.now();
    final difference = now.difference(lastSyncTime!);

    String timeText;
    if (difference.inMinutes < 1) {
      timeText = 'Just now';
    } else if (difference.inMinutes < 60) {
      timeText = '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      timeText = '${difference.inHours}h ago';
    } else {
      timeText = '${difference.inDays}d ago';
    }

    return Text(
      'Synced $timeText',
      style: TextStyle(
        color: Colors.grey[600],
        fontSize: 11,
      ),
    );
  }
}

/// Sync status chip for list headers
class SyncStatusChip extends StatefulWidget {
  final VoidCallback? onTap;

  const SyncStatusChip({
    super.key,
    this.onTap,
  });

  @override
  State<SyncStatusChip> createState() => _SyncStatusChipState();
}

class _SyncStatusChipState extends State<SyncStatusChip> {
  bool _isSyncing = false;
  DateTime? _lastSyncTime;
  StreamSubscription<SyncStatus>? _subscription;

  @override
  void initState() {
    super.initState();
    _loadSyncStatus();
    _listenToSyncStatus();
  }

  void _loadSyncStatus() {
    if (sl.isRegistered<HiveCacheManager>()) {
      final cacheManager = sl<HiveCacheManager>();
      if (cacheManager.isInitialized) {
        final cacheStats = cacheManager.getCacheStats();
        setState(() {
          _lastSyncTime = cacheStats.leadsLastSync;
        });
      }
    }
  }

  void _listenToSyncStatus() {
    if (sl.isRegistered<HiveCacheManager>()) {
      final cacheManager = sl<HiveCacheManager>();
      _subscription = cacheManager.syncStatusStream.listen((status) {
        if (mounted) {
          setState(() {
            _isSyncing = status.isSyncing;
            _lastSyncTime = status.leadsLastSync;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _isSyncing ? AppColors.primary.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isSyncing ? AppColors.primary.withOpacity(0.3) : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isSyncing) ...[
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Syncing...',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ] else ...[
              Icon(
                Icons.sync,
                size: 14,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 4),
              LastSyncIndicator(lastSyncTime: _lastSyncTime),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cache statistics widget
class CacheStatsWidget extends StatefulWidget {
  const CacheStatsWidget({super.key});

  @override
  State<CacheStatsWidget> createState() => _CacheStatsWidgetState();
}

class _CacheStatsWidgetState extends State<CacheStatsWidget> {
  CacheStats? _stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() {
    if (sl.isRegistered<HiveCacheManager>()) {
      final cacheManager = sl<HiveCacheManager>();
      if (cacheManager.isInitialized) {
        setState(() {
          _stats = cacheManager.getCacheStats();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_stats == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Offline Cache',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          _buildStatRow('Leads', _stats!.leadsCount, _stats!.leadsLastSync),
          _buildStatRow('Activities', _stats!.activitiesCount, _stats!.activitiesLastSync),
          _buildStatRow('Followups', _stats!.followupsCount, _stats!.followupsLastSync),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total: ${_stats!.totalRecords} records',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Refresh'),
                onPressed: _loadStats,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, int count, DateTime? lastSync) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
          Row(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                  fontSize: 13,
                ),
              ),
              if (lastSync != null) ...[
                const SizedBox(width: 8),
                LastSyncIndicator(lastSyncTime: lastSync),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Cached data badge for list headers
class CachedDataBadge extends StatelessWidget {
  final int count;
  final String? label;

  const CachedDataBadge({super.key, required this.count, this.label});

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.download_done, size: 14, color: Colors.blue[700]),
          const SizedBox(width: 4),
          Text(
            label ?? '$count cached',
            style: TextStyle(
              color: Colors.blue[700],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
