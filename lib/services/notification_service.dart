import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import '../features/notifications/data/datasources/notification_remote_datasource.dart';
import '../routes/app_router.dart';
import 'in_app_notification_service.dart';
import 'local_notification_service.dart';
import 'delta_sync_service.dart';

/// Service to handle push notifications (OneSignal) and in-app notifications
/// OneSignal is only initialized on Android (iOS requires paid Apple Developer account)
class NotificationService {
  // OneSignal App ID for Sunrise CRM
  static const String _oneSignalAppId = '60cd2d4d-e8ab-4c65-b13a-d7bb76d56fd8';

  final NotificationRemoteDataSource? _remoteDataSource;
  final LocalNotificationService _localNotificationService = LocalNotificationService();
  final InAppNotificationService _inAppNotificationService = InAppNotificationService();

  /// Delta sync service for cache invalidation handling
  DeltaSyncService? _deltaSyncService;

  /// Global navigator key for navigation from notifications
  static GlobalKey<NavigatorState>? navigatorKey;

  NotificationService({
    NotificationRemoteDataSource? remoteDataSource,
    DeltaSyncService? deltaSyncService,
  }) : _remoteDataSource = remoteDataSource,
       _deltaSyncService = deltaSyncService;

  /// Set the delta sync service (for late binding)
  void setDeltaSyncService(DeltaSyncService service) {
    _deltaSyncService = service;
  }

  /// Initialize all notification services
  Future<void> initialize() async {
    // Initialize local notifications (works on both platforms)
    await _localNotificationService.initialize();

    // Set up local notification tap handler
    LocalNotificationService.onNotificationTap = _handleLocalNotificationTap;

    // Set up in-app notification tap handler
    InAppNotificationService.onNotificationTap = _handleInAppNotificationTap;

    // Initialize OneSignal only on Android
    if (Platform.isAndroid) {
      await _initializeOneSignal();
    } else {
      if (kDebugMode) {
        print('Skipping OneSignal on iOS (no paid Apple Developer account)');
      }
    }
  }

  /// Initialize OneSignal for Android push notifications
  Future<void> _initializeOneSignal() async {
    try {
      // Enable verbose logging for debugging (only in debug mode)
      if (kDebugMode) {
        OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
      }

      // Initialize OneSignal
      OneSignal.initialize(_oneSignalAppId);

      // Request permission for notifications
      await OneSignal.Notifications.requestPermission(true);

      // Set up notification handlers
      _setupOneSignalHandlers();

      // Register push token with backend
      await _registerPushToken();

      if (kDebugMode) {
        print('OneSignal initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('OneSignal initialization error: $e');
      }
    }
  }

  /// Setup OneSignal notification handlers
  void _setupOneSignalHandlers() {
    // Handle notification opened (user tapped on notification)
    OneSignal.Notifications.addClickListener((event) {
      if (kDebugMode) {
        print('Push notification clicked: ${event.notification.title}');
      }
      _handlePushNotificationClick(event.notification);
    });

    // Handle notification received in foreground
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      final notification = event.notification;
      final data = notification.additionalData;

      if (kDebugMode) {
        print('Push notification received in foreground: ${notification.title}');
        print('Notification data: $data');
      }

      // Check if this is a silent cache invalidation push
      if (_isCacheInvalidationPush(data)) {
        _handleCacheInvalidation(data!);
        // Don't show anything for silent push
        event.preventDefault();
        return;
      }

      // Show in-app banner instead of system notification
      _inAppNotificationService.show(
        id: notification.notificationId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: notification.title ?? 'Notification',
        message: notification.body ?? '',
        type: data?['type'] as String? ?? 'system',
        data: data,
      );

      // Prevent system notification from showing (we showed in-app instead)
      event.preventDefault();
    });
  }

  /// Check if push notification is for cache invalidation
  bool _isCacheInvalidationPush(Map<String, dynamic>? data) {
    if (data == null) return false;
    return data['type'] == 'cache_invalidate';
  }

  /// Handle cache invalidation push notification
  void _handleCacheInvalidation(Map<String, dynamic> data) {
    if (kDebugMode) {
      print('NotificationService: Handling cache invalidation push');
      print('  Entity type: ${data['entity_type']}');
      print('  Action: ${data['action']}');
      print('  Entity ID: ${data['entity_id']}');
    }

    // Forward to delta sync service for handling
    _deltaSyncService?.handlePushInvalidation(data);
  }

  /// Handle push notification click for navigation
  void _handlePushNotificationClick(OSNotification notification) {
    final data = notification.additionalData;
    if (data == null) {
      _navigateTo(AppRoutes.notifications);
      return;
    }

    final type = data['type'] as String?;
    final id = data['id'];

    _navigateToNotificationTarget(type, id);
  }

  /// Handle local notification tap
  void _handleLocalNotificationTap(String? payload) {
    if (payload == null) {
      _navigateTo(AppRoutes.notifications);
      return;
    }

    // Parse payload format: "type:id"
    final parts = payload.split(':');
    if (parts.length >= 2) {
      final type = parts[0];
      final id = int.tryParse(parts[1]);
      _navigateToNotificationTarget(type, id);
    } else {
      _navigateTo(AppRoutes.notifications);
    }
  }

  /// Handle in-app notification tap
  void _handleInAppNotificationTap(InAppNotification notification) {
    final type = notification.type;
    final id = notification.data?['id'];
    _navigateToNotificationTarget(type, id);
  }

  /// Navigate to the appropriate screen based on notification type
  void _navigateToNotificationTarget(String? type, dynamic id) {
    switch (type) {
      case 'lead':
        if (id != null) {
          _navigateTo('${AppRoutes.leads}/$id');
        } else {
          _navigateTo(AppRoutes.leads);
        }
        break;
      case 'followup':
        if (id != null) {
          _navigateTo('${AppRoutes.followups}/$id');
        } else {
          _navigateTo(AppRoutes.followups);
        }
        break;
      case 'activity':
        _navigateTo(AppRoutes.activities);
        break;
      case 'leave':
        if (id != null) {
          _navigateTo('${AppRoutes.leaves}/$id');
        } else {
          _navigateTo(AppRoutes.leaves);
        }
        break;
      case 'query':
        if (id != null) {
          _navigateTo('${AppRoutes.queries}/$id');
        } else {
          _navigateTo(AppRoutes.queries);
        }
        break;
      case 'attendance':
        _navigateTo(AppRoutes.attendance);
        break;
      default:
        _navigateTo(AppRoutes.notifications);
        break;
    }
  }

  /// Navigate to a route
  void _navigateTo(String route) {
    final context = navigatorKey?.currentContext;
    if (context != null) {
      GoRouter.of(context).push(route);
    }
  }

  /// Register push token with backend
  Future<void> _registerPushToken() async {
    if (!Platform.isAndroid) return;

    try {
      final pushSubscription = OneSignal.User.pushSubscription;
      final token = pushSubscription.id;

      if (token != null && _remoteDataSource != null) {
        await _remoteDataSource!.registerPushToken(token);
        if (kDebugMode) {
          print('Push token registered: $token');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to register push token: $e');
      }
    }
  }

  /// Set external user ID for targeted notifications (Android only)
  Future<void> setExternalUserId(String userId) async {
    if (!Platform.isAndroid) return;

    try {
      OneSignal.login(userId);
      if (kDebugMode) {
        print('External user ID set: $userId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to set external user ID: $e');
      }
    }
  }

  /// Remove external user ID on logout (Android only)
  Future<void> removeExternalUserId() async {
    if (!Platform.isAndroid) return;

    try {
      OneSignal.logout();
      if (kDebugMode) {
        print('External user ID removed');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to remove external user ID: $e');
      }
    }
  }

  /// Show an in-app notification banner
  void showInAppNotification({
    required String title,
    required String message,
    required String type,
    Map<String, dynamic>? data,
  }) {
    _inAppNotificationService.show(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      type: type,
      data: data,
    );
  }

  /// Schedule a follow-up reminder
  Future<void> scheduleFollowupReminder({
    required int followupId,
    required String leadName,
    required DateTime followupTime,
  }) async {
    await _localNotificationService.scheduleFollowupReminder(
      followupId: followupId,
      leadName: leadName,
      followupTime: followupTime,
    );
  }

  /// Cancel a follow-up reminder
  Future<void> cancelFollowupReminder(int followupId) async {
    await _localNotificationService.cancelFollowupReminder(followupId);
  }

  /// Schedule daily attendance reminder
  Future<void> scheduleDailyAttendanceReminder({
    int hour = 9,
    int minute = 0,
  }) async {
    await _localNotificationService.scheduleDailyAttendanceReminder(
      hour: hour,
      minute: minute,
    );
  }

  /// Request notification permission
  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      return await OneSignal.Notifications.requestPermission(true);
    }
    return true; // iOS permission is handled by local notifications
  }

  /// Check if push notifications are enabled (Android only)
  bool get arePushNotificationsEnabled {
    if (Platform.isAndroid) {
      return OneSignal.Notifications.permission;
    }
    return false; // iOS doesn't have push notifications
  }

  /// Get the push subscription ID (Android only)
  String? get pushSubscriptionId {
    if (Platform.isAndroid) {
      return OneSignal.User.pushSubscription.id;
    }
    return null;
  }

  /// Get local notification service for direct access
  LocalNotificationService get localNotifications => _localNotificationService;

  /// Get in-app notification service for direct access
  InAppNotificationService get inAppNotifications => _inAppNotificationService;
}
