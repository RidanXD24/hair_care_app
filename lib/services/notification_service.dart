import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static const String remindersChannelId = 'aura_reminders';

  Future<void> init() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(settings);
  }

  Future<void> requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> scheduleProductExpiryReminder({
    required int id,
    required String productName,
    required DateTime expiryDate,
  }) async {
    final reminderDate = expiryDate.subtract(const Duration(days: 30));
    if (reminderDate.isBefore(DateTime.now())) return;

    await _plugin.zonedSchedule(
      id,
      'AURA Product Expiry Alert',
      '$productName expires in about 1 month.',
      tz.TZDateTime.from(reminderDate, tz.local),
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> scheduleDysonMaintenanceReminder({
    required int id,
    required String dysonDevice,
  }) async {
    final when = DateTime.now().add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id,
      'Dyson Maintenance Reminder',
      'Time to clean your $dysonDevice filter for optimal performance.',
      tz.TZDateTime.from(when, tz.local),
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> showNow({required String title, required String body}) async {
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch % 1000000,
      title,
      body,
      _details(),
    );
  }

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        remindersChannelId,
        'Aura Reminders',
        channelDescription: 'Routine, expiry, and Dyson reminders',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }
}
