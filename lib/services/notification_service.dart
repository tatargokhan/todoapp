import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import '../providers/notification_provider.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = 
      FlutterLocalNotificationsPlugin();
  NotificationProvider? _notificationProvider;

  Future<void> initialize([NotificationProvider? notificationProvider]) async {
    _notificationProvider = notificationProvider;
    
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    } catch (e) {
      // Fallback to UTC if Istanbul timezone is not available
      debugPrint('Failed to set Istanbul timezone, using UTC: $e');
      tz.initializeTimeZones();
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  }

  void _onNotificationTapped(NotificationResponse notificationResponse) {
    debugPrint('Notification tapped: ${notificationResponse.payload}');
  }

  Future<void> scheduleTaskReminder({
    required String taskId,
    required String taskTitle,
    required TimeOfDay reminderTime,
    DateTime? specificDate,
  }) async {
    // Check if notifications are enabled
    if (_notificationProvider != null && !_notificationProvider!.notificationsEnabled) {
      return;
    }
    if (_notificationProvider != null && !_notificationProvider!.taskRemindersEnabled) {
      return;
    }

    final now = DateTime.now();
    final scheduledDate = specificDate ?? now;
    
    final scheduledDateTime = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      reminderTime.hour,
      reminderTime.minute,
    );

    // Don't schedule if the time has already passed today
    if (scheduledDateTime.isBefore(now) && specificDate == null) {
      return;
    }

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'task_reminders',
      'Görev Hatırlatmaları',
      channelDescription: 'Görevleriniz için hatırlatma bildirimleri',
      importance: Importance.defaultImportance, // Reduced from max
      priority: Priority.defaultPriority, // Reduced from high
      ticker: 'Görev Hatırlatması',
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      taskId.hashCode,
      'Görev Hatırlatması',
      'Görevinizi yapmayı unutmayın: $taskTitle',
      tz.TZDateTime.from(scheduledDateTime, tz.local),
      platformChannelSpecifics,
      payload: taskId,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleEndOfDayReminder({
    required String taskId,
    required String taskTitle,
  }) async {
    // Check if notifications are enabled
    if (_notificationProvider != null && !_notificationProvider!.notificationsEnabled) {
      return;
    }
    if (_notificationProvider != null && !_notificationProvider!.endOfDayRemindersEnabled) {
      return;
    }

    final now = DateTime.now();
    final endOfDay = DateTime(now.year, now.month, now.day, 21, 0); // 9 PM

    // Don't schedule if it's already past 9 PM
    if (endOfDay.isBefore(now)) {
      return;
    }

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'end_of_day_reminders',
      'Gün Sonu Hatırlatmaları',
      channelDescription: 'Tamamlanmamış görevler için gün sonu hatırlatmaları',
      importance: Importance.defaultImportance, // Reduced from max
      priority: Priority.defaultPriority, // Reduced from high
      ticker: 'Gün Sonu Hatırlatması',
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      '${taskId}_end_of_day'.hashCode,
      'Görev Tamamlanmadı',
      'Bugün yapılacak göreviniz henüz tamamlanmadı: $taskTitle',
      tz.TZDateTime.from(endOfDay, tz.local),
      platformChannelSpecifics,
      payload: taskId,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelTaskNotifications(String taskId) async {
    await _flutterLocalNotificationsPlugin.cancel(taskId.hashCode);
    await _flutterLocalNotificationsPlugin.cancel('${taskId}_end_of_day'.hashCode);
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    // Check if notifications are enabled
    if (_notificationProvider != null && !_notificationProvider!.notificationsEnabled) {
      return;
    }
    if (_notificationProvider != null && !_notificationProvider!.completionNotificationsEnabled) {
      return;
    }

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'instant_notifications',
      'Anlık Bildirimler',
      channelDescription: 'Anlık bildirimler',
      importance: Importance.defaultImportance, // Reduced from max
      priority: Priority.defaultPriority, // Reduced from high
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }
}