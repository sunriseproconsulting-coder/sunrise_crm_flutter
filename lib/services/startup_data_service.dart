import '../features/dashboard/data/models/dashboard_models.dart';

/// Service to cache startup data for use across features
/// This allows the combined /auth/startup endpoint to provide data
/// that multiple features can use without additional API calls
class StartupDataService {
  static final StartupDataService _instance = StartupDataService._internal();
  factory StartupDataService() => _instance;
  StartupDataService._internal();

  DashboardStatsModel? _dashboardStats;
  List<RecentActivityModel>? _recentActivities;
  int? _unreadNotifications;
  DateTime? _cacheTime;

  /// Cache duration - data is considered fresh for 30 seconds
  static const Duration _cacheDuration = Duration(seconds: 30);

  /// Store dashboard stats from startup response
  void setDashboardStats(DashboardStatsModel? stats) {
    _dashboardStats = stats;
    _cacheTime = DateTime.now();
  }

  /// Store recent activities from startup response
  void setRecentActivities(List<RecentActivityModel>? activities) {
    _recentActivities = activities;
    _cacheTime = DateTime.now();
  }

  /// Store unread notifications count from startup response
  void setUnreadNotifications(int? count) {
    _unreadNotifications = count;
    _cacheTime = DateTime.now();
  }

  /// Get cached dashboard stats if still fresh
  DashboardStatsModel? getDashboardStats() {
    if (_isCacheValid && _dashboardStats != null) {
      final stats = _dashboardStats;
      _dashboardStats = null; // Clear after first use
      return stats;
    }
    return null;
  }

  /// Get cached recent activities if still fresh
  List<RecentActivityModel>? getRecentActivities() {
    if (_isCacheValid && _recentActivities != null) {
      final activities = _recentActivities;
      _recentActivities = null; // Clear after first use
      return activities;
    }
    return null;
  }

  /// Get cached unread notifications count if still fresh
  int? getUnreadNotifications() {
    if (_isCacheValid && _unreadNotifications != null) {
      final count = _unreadNotifications;
      _unreadNotifications = null; // Clear after first use
      return count;
    }
    return null;
  }

  /// Check if cache is still valid
  bool get _isCacheValid {
    if (_cacheTime == null) return false;
    return DateTime.now().difference(_cacheTime!) < _cacheDuration;
  }

  /// Check if dashboard data is available
  bool get hasDashboardData => _isCacheValid && _dashboardStats != null;

  /// Check if notification count is available
  bool get hasNotificationCount => _isCacheValid && _unreadNotifications != null;

  /// Clear all cached data
  void clear() {
    _dashboardStats = null;
    _recentActivities = null;
    _unreadNotifications = null;
    _cacheTime = null;
  }
}
