import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../features/leads/domain/entities/lead.dart';
import '../features/leads/data/models/lead_model.dart';

/// Service for caching lead data locally
class LeadCacheService {
  final SharedPreferences _prefs;

  LeadCacheService(this._prefs);

  // TTL constants in milliseconds
  static const int leadTtlMinutes = 5;
  static const int timelineTtlMinutes = 5;
  static const int activitiesTtlMinutes = 30; // Activities are immutable, cache longer
  static const int userListTtlMinutes = 30;
  static const int staticDataTtlMinutes = 60 * 24; // 1 day

  // Keys
  String _leadKey(int id) => 'lead_$id';
  String _leadTimestampKey(int id) => 'lead_${id}_ts';
  String _timelineKey(int id) => 'lead_timeline_$id';
  String _timelineTimestampKey(int id) => 'lead_timeline_${id}_ts';
  String _activitiesKey(int id) => 'activities_lead_$id';
  String _activitiesTimestampKey(int id) => 'activities_lead_${id}_ts';
  static const String _userListKey = 'users_list';
  static const String _userListTimestampKey = 'users_list_ts';
  static const String _leadSourcesKey = 'lead_sources';
  static const String _leadSourcesTimestampKey = 'lead_sources_ts';
  static const String _leadStatusesKey = 'lead_statuses';
  static const String _leadStatusesTimestampKey = 'lead_statuses_ts';

  /// Check if cached data is expired
  bool _isExpired(int? timestamp, int ttlMinutes) {
    if (timestamp == null) return true;
    final age = DateTime.now().millisecondsSinceEpoch - timestamp;
    return age > ttlMinutes * 60 * 1000;
  }

  // ===== Lead Caching =====

  /// Cache a lead
  Future<void> cacheLead(Lead lead) async {
    final model = LeadModel.fromEntity(lead);
    await _prefs.setString(_leadKey(lead.id), jsonEncode(model.toJson()));
    await _prefs.setInt(
        _leadTimestampKey(lead.id), DateTime.now().millisecondsSinceEpoch);
  }

  /// Get cached lead (returns null if expired or not found)
  Lead? getCachedLead(int leadId) {
    final json = _prefs.getString(_leadKey(leadId));
    final timestamp = _prefs.getInt(_leadTimestampKey(leadId));

    if (json == null || _isExpired(timestamp, leadTtlMinutes)) {
      return null;
    }

    try {
      return LeadModel.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  /// Invalidate lead cache
  Future<void> invalidateLeadCache(int leadId) async {
    await _prefs.remove(_leadKey(leadId));
    await _prefs.remove(_leadTimestampKey(leadId));
    await _prefs.remove(_timelineKey(leadId));
    await _prefs.remove(_timelineTimestampKey(leadId));
  }

  // ===== Timeline Caching =====

  /// Cache timeline activities
  Future<void> cacheTimeline(int leadId, List<Map<String, dynamic>> activities) async {
    await _prefs.setString(_timelineKey(leadId), jsonEncode(activities));
    await _prefs.setInt(
        _timelineTimestampKey(leadId), DateTime.now().millisecondsSinceEpoch);
  }

  /// Get cached timeline (returns null if expired or not found)
  List<Map<String, dynamic>>? getCachedTimeline(int leadId) {
    final json = _prefs.getString(_timelineKey(leadId));
    final timestamp = _prefs.getInt(_timelineTimestampKey(leadId));

    if (json == null || _isExpired(timestamp, timelineTtlMinutes)) {
      return null;
    }

    try {
      final decoded = jsonDecode(json) as List;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      return null;
    }
  }

  /// Clear timeline when lead is marked as "Lost"
  Future<void> clearTimelineForLostLead(int leadId) async {
    await _prefs.remove(_timelineKey(leadId));
    await _prefs.remove(_timelineTimestampKey(leadId));
  }

  // ===== Activity Caching =====
  // Activities are immutable (never edited), so cache aggressively

  /// Cache activities for a lead
  Future<void> cacheActivities(int leadId, List<Map<String, dynamic>> activities) async {
    await _prefs.setString(_activitiesKey(leadId), jsonEncode(activities));
    await _prefs.setInt(
        _activitiesTimestampKey(leadId), DateTime.now().millisecondsSinceEpoch);
  }

  /// Get cached activities (returns null if expired or not found)
  List<Map<String, dynamic>>? getCachedActivities(int leadId) {
    final json = _prefs.getString(_activitiesKey(leadId));
    final timestamp = _prefs.getInt(_activitiesTimestampKey(leadId));

    if (json == null || _isExpired(timestamp, activitiesTtlMinutes)) {
      return null;
    }

    try {
      final decoded = jsonDecode(json) as List;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      return null;
    }
  }

  /// Invalidate activities cache (call when new activity is added)
  Future<void> invalidateActivitiesCache(int leadId) async {
    await _prefs.remove(_activitiesKey(leadId));
    await _prefs.remove(_activitiesTimestampKey(leadId));
  }

  // ===== User List Caching =====

  /// Cache user list for assignment
  Future<void> cacheUserList(List<Map<String, dynamic>> users) async {
    await _prefs.setString(_userListKey, jsonEncode(users));
    await _prefs.setInt(
        _userListTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Get cached user list
  List<Map<String, dynamic>>? getCachedUserList() {
    final json = _prefs.getString(_userListKey);
    final timestamp = _prefs.getInt(_userListTimestampKey);

    if (json == null || _isExpired(timestamp, userListTtlMinutes)) {
      return null;
    }

    try {
      final decoded = jsonDecode(json) as List;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      return null;
    }
  }

  // ===== Static Data Caching =====

  /// Cache lead sources
  Future<void> cacheLeadSources(List<String> sources) async {
    await _prefs.setStringList(_leadSourcesKey, sources);
    await _prefs.setInt(
        _leadSourcesTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Get cached lead sources
  List<String>? getCachedLeadSources() {
    final sources = _prefs.getStringList(_leadSourcesKey);
    final timestamp = _prefs.getInt(_leadSourcesTimestampKey);

    if (sources == null || _isExpired(timestamp, staticDataTtlMinutes)) {
      return null;
    }

    return sources;
  }

  /// Cache lead statuses
  Future<void> cacheLeadStatuses(List<String> statuses) async {
    await _prefs.setStringList(_leadStatusesKey, statuses);
    await _prefs.setInt(
        _leadStatusesTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Get cached lead statuses
  List<String>? getCachedLeadStatuses() {
    final statuses = _prefs.getStringList(_leadStatusesKey);
    final timestamp = _prefs.getInt(_leadStatusesTimestampKey);

    if (statuses == null || _isExpired(timestamp, staticDataTtlMinutes)) {
      return null;
    }

    return statuses;
  }

  // ===== Utility Methods =====

  /// Clear all lead caches
  Future<void> clearAllLeadCaches() async {
    final keys = _prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith('lead_') ||
          key.startsWith('lead_timeline_') ||
          key.startsWith('activities_lead_')) {
        await _prefs.remove(key);
      }
    }
  }
}
