import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive/hive.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../features/task/data/models/task_hive_model.dart';
import '../../features/task/domain/entities/task_entity.dart';
import '../models/notification_model.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();

    String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    if (currentTimeZone == "Asia/Calcutta") {
      currentTimeZone = "Asia/Kolkata";
    }

    try {
      tz.setLocalLocation(tz.getLocation(currentTimeZone));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (kDebugMode) {
          print("[NOTIFICATION_DEBUG] Notification tapped payload: ${response.payload}");
        }
      },
    );

    final androidImplementation = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.requestNotificationsPermission();

    _isInitialized = true;
  }

  /// Schedules a notification for a task entity based on requirement specs:
  /// Title: ⏰ Task Reminder
  /// Body: Task title
  /// Payload: taskId
  /// Uses task.notificationId ?? task.id as stable notification ID.
  Future<void> scheduleTaskNotification(TaskEntity task) async {
    if (task.dueDate == null) return;
    if (task.isCompleted) return;
    final now = DateTime.now();
    if (task.dueDate!.isBefore(now)) return;

    final int notificationId = task.notificationId ?? task.id;

    final scheduledDate = task.dueDate!;
    final scheduledTzDate = tz.TZDateTime.from(scheduledDate, tz.local);

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'task_channel',
      'Task Reminder',
      channelDescription: 'Notifications for upcoming task reminders',
      importance: Importance.max,
      priority: Priority.high,
    );

    const DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    try {
      await _plugin.zonedSchedule(
        id: notificationId,
        title: '⏰ Task Reminder',
        body: task.title,
        scheduledDate: scheduledTzDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: task.id.toString(),
      );
    } catch (_) {
      // Fallback if exact schedule fails or permission is missing
      await _plugin.zonedSchedule(
        id: notificationId,
        title: '⏰ Task Reminder',
        body: task.title,
        scheduledDate: scheduledTzDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: task.id.toString(),
      );
    }
  }

  /// Cancels scheduled notification for a notification ID.
  Future<void> cancelNotification(int notificationId) async {
    await _plugin.cancel(id: notificationId);
  }

  /// Alias for cancelNotification for backwards compatibility with legacy callers.
  Future<void> cancel(int id) async {
    await cancelNotification(id);
  }

  /// Cancels all scheduled notifications.
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  /// Reads all local tasks from Hive box and reschedules every valid notification.
  /// Skips:
  /// - completed tasks
  /// - deleted tasks
  /// - tasks without dueDate
  /// - past due dates
  Future<void> rescheduleAllTasksFromHive(Box<TaskHiveModel> box) async {
    final now = DateTime.now();
    final tasks = box.values.toList();

    for (final taskModel in tasks) {
      final task = taskModel.toEntity();
      final notificationId = task.notificationId ?? task.id;

      // Always cancel existing notification to clear old schedules
      await cancelNotification(notificationId);

      // Validation filters
      if (taskModel.isDeleted) continue;
      if (task.isCompleted) continue;
      if (task.dueDate == null) continue;
      if (task.dueDate!.isBefore(now)) continue;

      await scheduleTaskNotification(task);
    }
  }

  // Legacy helper methods for backwards compatibility with existing callers/models
  Future<void> show(NotificationModel notification) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'task_channel',
      'Task Reminder',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );
    await _plugin.show(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      notificationDetails: notificationDetails,
    );
  }

  Future<void> schedule(NotificationModel notification) async {
    if (notification.scheduledDate == null) return;
    final scheduledTzDate = tz.TZDateTime.from(notification.scheduledDate!, tz.local);
    await _plugin.zonedSchedule(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      scheduledDate: scheduledTzDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_channel',
          'Task Reminder',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: notification.payload,
    );
  }

  Future<void> printPendingNotifications() async {
    final pending = await _plugin.pendingNotificationRequests();
    if (kDebugMode) {
      print("Pending Notifications Count: ${pending.length}");
      for (final item in pending) {
        print("ID: ${item.id} | Title: ${item.title} | Body: ${item.body}");
      }
    }
  }
}
