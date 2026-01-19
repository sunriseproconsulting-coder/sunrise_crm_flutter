import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';

/// Model for in-app notification data
class InAppNotification {
  final String id;
  final String title;
  final String message;
  final String type;
  final Map<String, dynamic>? data;
  final DateTime timestamp;

  InAppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// Service to show in-app notification banners/toasts
/// Works on both Android and iOS
class InAppNotificationService {
  static final InAppNotificationService _instance = InAppNotificationService._internal();
  factory InAppNotificationService() => _instance;
  InAppNotificationService._internal();

  /// Queue of pending notifications
  final Queue<InAppNotification> _notificationQueue = Queue();

  /// Whether a notification is currently being shown
  bool _isShowing = false;

  /// Global navigator key for showing overlays
  static GlobalKey<NavigatorState>? navigatorKey;

  /// Callback when notification is tapped
  static Function(InAppNotification notification)? onNotificationTap;

  /// Current overlay entry
  OverlayEntry? _currentOverlay;

  /// Animation controller for the current notification
  AnimationController? _animationController;

  /// Show an in-app notification banner
  void show({
    required String id,
    required String title,
    required String message,
    required String type,
    Map<String, dynamic>? data,
    Duration duration = const Duration(seconds: 4),
  }) {
    final notification = InAppNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      data: data,
    );

    _notificationQueue.add(notification);
    _processQueue(duration);
  }

  /// Process the notification queue
  void _processQueue(Duration duration) {
    if (_isShowing || _notificationQueue.isEmpty) return;
    if (navigatorKey?.currentContext == null) return;

    _isShowing = true;
    final notification = _notificationQueue.removeFirst();
    _showOverlay(notification, duration);
  }

  /// Show the overlay notification
  void _showOverlay(InAppNotification notification, Duration duration) {
    final context = navigatorKey?.currentContext;
    if (context == null) {
      _isShowing = false;
      return;
    }

    final overlay = Overlay.of(context);

    _currentOverlay = OverlayEntry(
      builder: (context) => _NotificationOverlay(
        notification: notification,
        onDismiss: () => _dismissCurrent(),
        onTap: () {
          _dismissCurrent();
          onNotificationTap?.call(notification);
        },
      ),
    );

    overlay.insert(_currentOverlay!);

    // Auto-dismiss after duration
    Future.delayed(duration, () {
      _dismissCurrent();
    });
  }

  /// Dismiss the current notification
  void _dismissCurrent() {
    _currentOverlay?.remove();
    _currentOverlay = null;
    _isShowing = false;

    // Process next notification in queue
    if (_notificationQueue.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _processQueue(const Duration(seconds: 4));
      });
    }
  }

  /// Dismiss all notifications
  void dismissAll() {
    _notificationQueue.clear();
    _dismissCurrent();
  }

  /// Get icon for notification type
  static IconData getIconForType(String type) {
    switch (type) {
      case 'lead':
        return Icons.person_add;
      case 'followup':
        return Icons.schedule;
      case 'activity':
        return Icons.phone;
      case 'query':
        return Icons.help_outline;
      case 'leave':
        return Icons.event_busy;
      case 'attendance':
        return Icons.access_time;
      case 'system':
        return Icons.info_outline;
      default:
        return Icons.notifications;
    }
  }

  /// Get color for notification type
  static Color getColorForType(String type) {
    switch (type) {
      case 'lead':
        return Colors.blue;
      case 'followup':
        return Colors.orange;
      case 'activity':
        return Colors.green;
      case 'query':
        return Colors.purple;
      case 'leave':
        return Colors.teal;
      case 'attendance':
        return Colors.indigo;
      case 'system':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }
}

/// The overlay widget that displays the notification
class _NotificationOverlay extends StatefulWidget {
  final InAppNotification notification;
  final VoidCallback onDismiss;
  final VoidCallback onTap;

  const _NotificationOverlay({
    required this.notification,
    required this.onDismiss,
    required this.onTap,
  });

  @override
  State<_NotificationOverlay> createState() => _NotificationOverlayState();
}

class _NotificationOverlayState extends State<_NotificationOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _dismiss() {
    _controller.reverse().then((_) {
      widget.onDismiss();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;

    return Positioned(
      top: topPadding + 8,
      left: 12,
      right: 12,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Dismissible(
            key: Key(widget.notification.id),
            direction: DismissDirection.up,
            onDismissed: (_) => widget.onDismiss(),
            child: GestureDetector(
              onTap: widget.onTap,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                color: isDark ? Colors.grey[850] : Colors.white,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: InAppNotificationService.getColorForType(
                        widget.notification.type,
                      ).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: InAppNotificationService.getColorForType(
                            widget.notification.type,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          InAppNotificationService.getIconForType(
                            widget.notification.type,
                          ),
                          color: InAppNotificationService.getColorForType(
                            widget.notification.type,
                          ),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.notification.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.notification.message,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: _dismiss,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
