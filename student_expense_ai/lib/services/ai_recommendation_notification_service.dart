import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

import '../database/database_helper.dart';

const int _aiRecommendationAlarmId = 1002;

const AndroidNotificationDetails
_aiNotificationDetails = AndroidNotificationDetails(
  'ai_recommendation_channel',
  'AI Recommendation Notifications',
  channelDescription:
      'Notifications when a new AI spending recommendation becomes available.',
  importance: Importance.high,
  priority: Priority.high,
);

final FlutterLocalNotificationsPlugin _notifications =
    FlutterLocalNotificationsPlugin();

bool _notificationsInitialized = false;

Future<void> _initializeNotifications() async {
  if (_notificationsInitialized) return;

  const settings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );

  await _notifications.initialize(settings: settings);
  _notificationsInitialized = true;
}

Future<bool> _canScheduleExactAlarms() async {
  final android = _notifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  return await android?.canScheduleExactNotifications() ?? false;
}

class AIRecommendationNotificationService {
  /// Schedules a one-time notification for the saved cooldown expiration.
  static Future<void> scheduleNotification(DateTime nextAvailableAt) async {
    await _initializeNotifications();

    // Replace any previously scheduled AI notification alarm.
    await AndroidAlarmManager.cancel(_aiRecommendationAlarmId);

    // Do not schedule an alarm for an expiration that has already passed.
    if (!nextAvailableAt.isAfter(DateTime.now())) {
      debugPrint('AI recommendation cooldown has already expired.');
      return;
    }

    final exact = await _canScheduleExactAlarms();

    final scheduled = await AndroidAlarmManager.oneShotAt(
      nextAvailableAt.toLocal(),
      _aiRecommendationAlarmId,
      aiRecommendationNotificationCallback,
      exact: exact,
      allowWhileIdle: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );

    debugPrint('AI recommendation alarm scheduled: $scheduled');
    debugPrint('AI recommendation available at: $nextAvailableAt');
  }

  /// Runs in the background when the AI recommendation alarm fires.
  static Future<void> handleAlarmCallback() async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      await _initializeNotifications();

      // Read the latest saved recommendation and cooldown timestamp.
      final saved = await DatabaseHelper.instance.getSavedAIRecommendation(
        userId: 1,
      );

      if (saved == null) {
        debugPrint('No saved AI recommendation found.');
        return;
      }

      final nextAvailableAt = DateTime.tryParse(
        saved['next_available_at']?.toString() ?? '',
      );

      if (nextAvailableAt == null) {
        debugPrint('No valid AI recommendation expiration timestamp.');
        return;
      }

      // If the alarm fires early, schedule it again for the correct time.
      if (DateTime.now().isBefore(nextAvailableAt)) {
        await scheduleNotification(nextAvailableAt);
        return;
      }

      // Always display the notification, including when the app is open.
      await _notifications.show(
        id: _aiRecommendationAlarmId,
        title: 'New AI Recommendation Available!',
        body:
            'Your 7-day cooldown has ended. You can now generate a new AI recommendation.',
        notificationDetails: const NotificationDetails(
          android: _aiNotificationDetails,
        ),
      );

      debugPrint('AI recommendation notification displayed.');
    } catch (e, stackTrace) {
      debugPrint('AI recommendation notification error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}

@pragma('vm:entry-point')
Future<void> aiRecommendationNotificationCallback() async {
  await AIRecommendationNotificationService.handleAlarmCallback();
}
