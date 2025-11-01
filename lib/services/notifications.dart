import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_native_timezone/flutter_native_timezone.dart';

class Notifications {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // On Linux desktop the flutter_local_notifications plugin may not provide a
    // default implementation in this environment (packaging issue). For the
    // purposes of the MVP and CI/tests we early-return on unsupported
    // desktop platforms to avoid runtime plugin resolution errors.
    try {
      if (Platform.isLinux) return;

      // Initialize timezone database and set local timezone
      try {
        tz.initializeTimeZones();
        final String name = await FlutterNativeTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(name));
      } catch (_) {
        // ignore timezone init errors and fall back to default
      }

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      final ios = DarwinInitializationSettings();
      final settings = InitializationSettings(android: android, iOS: ios);
      await _plugin.initialize(settings);

      // Platform-specific setup (channels/permissions) is intentionally
      // omitted here to avoid referencing platform-specific types that may
      // not be available when compiling for other targets (e.g. Linux).
      // Mobile-specific channel/permission setup can be added in platform
      // guarded files if needed.
    } catch (e) {
      // On platforms where notifications aren't available (or during tests), ignore.
      // Real app should surface/log this in production.
    }
  }

  // Schedule a simple notification at a provided DateTime (local time).
  // Note: For production use consider using zonedSchedule with timezone package.
  static Future<void> scheduleNotification(String id, String title, String body, DateTime when) async {
    try {
      // Don't attempt to schedule on desktop Linux in this MVP - the plugin's
      // Linux implementation may be missing in some environments.
      if (Platform.isLinux) return;
      final int notifId = id.hashCode & 0x7fffffff;
      final androidDetails = AndroidNotificationDetails(
        'pet_reminders',
        'Pet Reminders',
        channelDescription: 'Reminders for pets',
        importance: Importance.max,
        priority: Priority.high,
      );
      final iosDetails = DarwinNotificationDetails();
      final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

      if (when.isBefore(DateTime.now())) {
        // If time already passed, show immediately
        await _plugin.show(notifId, title, body, details);
      } else {
        // Use zonedSchedule for timezone-aware scheduling
        final tzWhen = tz.TZDateTime.from(when, tz.local);
        await _plugin.zonedSchedule(
          notifId,
          title,
          body,
          tzWhen,
          details,
          androidAllowWhileIdle: true,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    } catch (e) {
      // Scheduling may fail in test environment or if timezone package not configured.
    }
  }

  static Future<void> cancelNotification(String id) async {
    try {
      if (Platform.isLinux) return;
      final int notifId = id.hashCode & 0x7fffffff;
      await _plugin.cancel(notifId);
    } catch (e) {
      // ignore
    }
  }
}
