import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

/// Service for handling local/scheduled notifications
/// Works on both Android and iOS without requiring paid services
class LocalNotificationService {
  static final LocalNotificationService _instance = LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Callback for when notification is tapped
  static Function(String? payload)? onNotificationTap;

  /// Initialize the local notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize timezone
    tz_data.initializeTimeZones();

    // Android settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // Request permissions on iOS
    if (Platform.isIOS) {
      await _notifications
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }

    // Request permissions on Android 13+
    if (Platform.isAndroid) {
      await _notifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    _isInitialized = true;
    if (kDebugMode) {
      print('LocalNotificationService initialized');
    }
  }

  /// Handle notification tap
  void _onNotificationResponse(NotificationResponse response) {
    if (kDebugMode) {
      print('Notification tapped: ${response.payload}');
    }
    onNotificationTap?.call(response.payload);
  }

  /// Show an immediate notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'sunrise_crm_channel',
      'Sunrise CRM Notifications',
      channelDescription: 'Notifications for Sunrise CRM app',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);
  }

  /// Schedule a notification for a specific time
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'sunrise_crm_reminders',
      'Reminders',
      channelDescription: 'Scheduled reminders for follow-ups and tasks',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );

    if (kDebugMode) {
      print('Scheduled notification $id for $scheduledTime');
    }
  }

  /// Schedule a follow-up reminder (1 hour before)
  Future<void> scheduleFollowupReminder({
    required int followupId,
    required String leadName,
    required DateTime followupTime,
  }) async {
    final reminderTime = followupTime.subtract(const Duration(hours: 1));

    // Don't schedule if reminder time is in the past
    if (reminderTime.isBefore(DateTime.now())) return;

    await scheduleNotification(
      id: 10000 + followupId, // Offset to avoid ID conflicts
      title: 'Follow-up Reminder',
      body: 'Follow-up with $leadName in 1 hour',
      scheduledTime: reminderTime,
      payload: 'followup:$followupId',
    );
  }

  /// Schedule daily attendance reminder
  Future<void> scheduleDailyAttendanceReminder({
    required int hour,
    required int minute,
  }) async {
    // Cancel existing attendance reminders
    await cancelNotification(1001);

    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);

    // If time has passed today, schedule for tomorrow
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await scheduleNotification(
      id: 1001,
      title: 'Attendance Reminder',
      body: 'Don\'t forget to mark your attendance!',
      scheduledTime: scheduledTime,
      payload: 'attendance:checkin',
    );
  }

  /// Schedule a task due notification
  Future<void> scheduleTaskDueNotification({
    required int taskId,
    required String taskTitle,
    required DateTime dueTime,
  }) async {
    // Don't schedule if due time is in the past
    if (dueTime.isBefore(DateTime.now())) return;

    await scheduleNotification(
      id: 20000 + taskId,
      title: 'Task Due',
      body: taskTitle,
      scheduledTime: dueTime,
      payload: 'task:$taskId',
    );
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Cancel follow-up reminder
  Future<void> cancelFollowupReminder(int followupId) async {
    await cancelNotification(10000 + followupId);
  }

  /// Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}
