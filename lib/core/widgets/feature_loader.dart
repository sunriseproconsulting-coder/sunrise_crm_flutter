import 'package:flutter/material.dart';

import '../../injection_container.dart';
import '../di/feature_registry.dart';

/// Widget that ensures a feature is initialized before building the child
class FeatureLoader extends StatefulWidget {
  final AppFeature feature;
  final Widget Function() builder;
  final Widget? loadingWidget;

  const FeatureLoader({
    super.key,
    required this.feature,
    required this.builder,
    this.loadingWidget,
  });

  @override
  State<FeatureLoader> createState() => _FeatureLoaderState();
}

class _FeatureLoaderState extends State<FeatureLoader>
    with AutomaticKeepAliveClientMixin {
  late Future<void> _initFuture;
  bool _isInitialized = false;
  Widget? _cachedChild;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _checkAndInitialize();
  }

  void _checkAndInitialize() {
    // Check if already initialized to avoid unnecessary reloads
    if (_isInitialized) return;
    _initFuture = _initializeFeature();
  }

  Future<void> _initializeFeature() async {
    await ensureFeatureInitialized(widget.feature);
    if (mounted) {
      setState(() {
        _isInitialized = true;
        _cachedChild = widget.builder();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    // Return cached child if already initialized
    if (_isInitialized && _cachedChild != null) {
      return _cachedChild!;
    }

    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load ${widget.feature.name}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isInitialized = false;
                          _cachedChild = null;
                          _initFuture = _initializeFeature();
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          // Initialization completed successfully - cache and return
          _cachedChild ??= widget.builder();
          return _cachedChild!;
        }

        // Show loading widget while initializing
        return widget.loadingWidget ??
            const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
      },
    );
  }
}

/// Extension to easily wrap widgets with feature loading
extension FeatureLoaderExtension on Widget {
  Widget withFeature(AppFeature feature) {
    return FeatureLoader(
      feature: feature,
      builder: () => this,
    );
  }
}
