import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const _channelId   = 'signforge_reminders';
  static const _channelName = 'Reminders';
  static const _notifId     = 1;

  Future<void> init() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios     = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<void> scheduleDailyReminder({bool enabled = true}) async {
    if (!enabled) {
      await _plugin.cancel(_notifId);
      return;
    }
    await _plugin.periodicallyShow(
      _notifId,
      'SignForge',
      'Tap to sign or review your pending documents.',
      RepeatInterval.daily,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance:  Importance.defaultImportance,
          priority:    Priority.defaultPriority,
          largeIcon:   const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancel() => _plugin.cancel(_notifId);
}
