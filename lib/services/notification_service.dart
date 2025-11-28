import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'contest_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();
  
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _isInitialized = true;
  }

  Future<bool> requestPermissions() async {
    if (await Permission.notification.isDenied) {
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    return true;
  }

  void _onNotificationTap(NotificationResponse response) {
    // Handle notification tap - navigate to contest screen
    print('Notification tapped: ${response.payload}');
  }

  Future<void> scheduleContestNotification(Contest contest, {
    Duration beforeStart = const Duration(hours: 1),
  }) async {
    await initialize();
    
    final notificationTime = contest.startTime.subtract(beforeStart);
    final now = DateTime.now();

    if (notificationTime.isBefore(now)) {
      return; // Don't schedule past notifications
    }

    final id = contest.id.hashCode + beforeStart.inMinutes;

    await _notifications.zonedSchedule(
      id,
      'Contest Starting Soon! 🏆',
      '${contest.title} on ${contest.resource} starts in ${_formatDuration(beforeStart)}',
      tz.TZDateTime.from(notificationTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'contest_channel',
          'Contest Notifications',
          channelDescription: 'Notifications for upcoming coding contests',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          autoCancel: false, // Keep notification in panel after tap
          ongoing: false, // Allow user to dismiss manually
          timeoutAfter: const Duration(hours: 24).inMilliseconds, // Keep for 24 hours
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: contest.url,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleMultipleNotifications(Contest contest) async {
    // Schedule notifications at different intervals
    await scheduleContestNotification(contest, beforeStart: const Duration(hours: 24));
    await scheduleContestNotification(contest, beforeStart: const Duration(hours: 1));
    await scheduleContestNotification(contest, beforeStart: const Duration(minutes: 15));
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  String _formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays} day${duration.inDays > 1 ? 's' : ''}';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hour${duration.inHours > 1 ? 's' : ''}';
    } else {
      return '${duration.inMinutes} minute${duration.inMinutes > 1 ? 's' : ''}';
    }
  }
}
