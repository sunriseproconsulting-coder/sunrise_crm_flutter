import 'dart:async';

/// Enum of all features that can be lazily loaded
enum AppFeature {
  dashboard,
  leads,
  activities,
  attendance,
  followups,
  queries,
  leaves,
  users,
  finance,
  coldCalling,
  reports,
  notifications,
  settings,
}

/// Registry to track which features have been initialized
class FeatureRegistry {
  static final FeatureRegistry _instance = FeatureRegistry._internal();
  factory FeatureRegistry() => _instance;
  FeatureRegistry._internal();

  final Set<AppFeature> _initializedFeatures = {};
  final Set<AppFeature> _initializingFeatures = {};
  final Map<AppFeature, Completer<void>> _completers = {};

  /// Check if a feature is fully initialized and ready to use
  bool isFullyInitialized(AppFeature feature) {
    return _initializedFeatures.contains(feature) &&
           !_initializingFeatures.contains(feature);
  }

  /// Check if a feature is initialized (legacy - use isFullyInitialized)
  bool isInitialized(AppFeature feature) => _initializedFeatures.contains(feature);

  /// Check if a feature is currently being initialized
  bool isInitializing(AppFeature feature) => _initializingFeatures.contains(feature);

  /// Start initializing a feature. Returns true if this call should perform the init.
  bool startInitializing(AppFeature feature) {
    if (_initializedFeatures.contains(feature)) {
      return false; // Already initialized
    }
    if (_initializingFeatures.contains(feature)) {
      return false; // Already being initialized by another call
    }
    _initializingFeatures.add(feature);
    _completers[feature] = Completer<void>();
    return true;
  }

  /// Mark a feature as fully initialized
  void markInitialized(AppFeature feature) {
    _initializingFeatures.remove(feature);
    _initializedFeatures.add(feature);

    final completer = _completers.remove(feature);
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  /// Mark a feature as failed to initialize
  void markFailed(AppFeature feature, Object error) {
    _initializingFeatures.remove(feature);
    // Don't add to initialized - allow retry

    final completer = _completers.remove(feature);
    if (completer != null && !completer.isCompleted) {
      completer.completeError(error);
    }
  }

  /// Wait for a feature to be initialized
  Future<void> waitForFeature(AppFeature feature) async {
    if (_initializedFeatures.contains(feature)) return;

    final completer = _completers[feature];
    if (completer != null) {
      await completer.future;
    } else if (!_initializedFeatures.contains(feature)) {
      // Completer doesn't exist and feature isn't initialized
      // This shouldn't happen, but handle it gracefully
      throw StateError('Feature ${feature.name} is not being initialized and has no completer');
    }
  }

  /// Reset registry (for testing)
  void reset() {
    _initializedFeatures.clear();
    _initializingFeatures.clear();
    _completers.clear();
  }

  /// Get list of initialized features (for debugging)
  List<AppFeature> get initializedFeatures => _initializedFeatures.toList();
}
