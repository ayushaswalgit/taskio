import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/notification_model.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    print("========== STEP 1: INITIALIZE START ==========");
    tz.initializeTimeZones();

    String currentTimeZone = await FlutterTimezone.getLocalTimezone();

    if (currentTimeZone == "Asia/Calcutta") {
      currentTimeZone = "Asia/Kolkata";
    }

    tz.setLocalLocation(
      tz.getLocation(currentTimeZone),
    );

    print("Timezone = ${tz.local.name}");
    print(currentTimeZone);
    print("Timezone: $currentTimeZone");
    print("Local TZ: ${tz.local.name}");

    print("Local TZ: ${tz.local.name}");
    print("TZ Now: ${tz.TZDateTime.now(tz.local)}");
    print("DateTime Now: ${DateTime.now()}");

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );
    final bool? initSuccess = await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        print("[NOTIFICATION_DEBUG] Notification tapped payload: ${response.payload}");
      },
    );
    print("[NOTIFICATION_DEBUG] _plugin.initialize returned: $initSuccess");

    final androidImplementation = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final bool? permissionGranted = await androidImplementation?.requestNotificationsPermission();
    print("[NOTIFICATION_DEBUG] requestNotificationsPermission returned: $permissionGranted");
    print("========== STEP 1: INITIALIZE END ==========");
    print(
      "[NOTIFICATION_DEBUG] Notifications Enabled: "
          "${await androidImplementation?.areNotificationsEnabled()}",
    );

    print(
      "[NOTIFICATION_DEBUG] Can Schedule Exact: "
          "${await androidImplementation?.canScheduleExactNotifications()}",
    );
  }

  Future<void> show(NotificationModel notification) async {
    print("SHOW CALLED");
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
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
    try {
      print("========== SCHEDULE START ==========");
      print("Now: ${DateTime.now()}");
      print("Reminder: ${notification.scheduledDate}");

      final scheduledDate = notification.scheduledDate!;

      final scheduledTzDate = tz.TZDateTime(
        tz.local,
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        scheduledDate.hour,
        scheduledDate.minute,
        scheduledDate.second,
      );

      print("TZ Date: $scheduledTzDate");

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

      print("✅ Scheduled Successfully");
      await  printPendingNotifications();
    } catch (e, s) {
      print("❌ ERROR");
      print(e);
      print(s);
    }
  }
  Future<void> printPendingNotifications() async {
    final pending = await _plugin.pendingNotificationRequests();

    print("Pending Notifications:");
    for (final item in pending) {
      print("ID: ${item.id}");
      print("Title: ${item.title}");
      print("Body: ${item.body}");
      print("----------------");
    }
  }

  Future<void> cancel(int id) async {
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
