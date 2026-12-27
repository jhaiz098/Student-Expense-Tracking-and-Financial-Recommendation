import 'dart:math';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Sends recurring expense check-ins.
///
/// Call [scheduleAfterExpense] after an expense has been successfully saved.
/// Each new expense cancels/replaces the pending check-in and starts a fresh
/// random 5–8 hour interval. When a check-in fires, another interval is
/// scheduled automatically.
class ExpenseCheckInNotificationService {
  ExpenseCheckInNotificationService._();

  static const int _alarmId = 1003;
  static const int _notificationId = 1003;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        'expense_checkin_channel',
        'Expense Check-ins',
        channelDescription:
            'Gentle reminders to record any expenses you may have missed.',
        importance: Importance.high,
        priority: Priority.high,
      );

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _notificationsInitialized = false;

  static const List<String> _messages = [
    'Any expenses to add? You can record them whenever you’re ready.',
    'Have you made any recent purchases? You can add them to your records.',
    'Just a quick expense check-in. Anything new to record?',
    'Is there anything you would like to add to your expense records?',
    'You can take a moment to update your expense records if needed.',
    'Have you had any expenses since your last check-in?',
    'A little reminder to keep your expense records up to date.',
    'Anything new to log? Your expense tracker is ready when you are.',
    'If you have any recent expenses, you can add them whenever it suits you.',
    'Quick check-in: are there any expenses you haven’t recorded yet?',
  ];

  /// Call this after an expense is successfully inserted into the database.
  ///
  /// Cancels the previous pending check-in and schedules a new one 5–8 hours
  /// from now.
  static Future<void> scheduleAfterExpense() async {
    await _initializeNotifications();

    // Replacing the same alarm ID resets the pending check-in.
    await AndroidAlarmManager.cancel(_alarmId);

    final delay = _randomDelay();
    final scheduledAt = DateTime.now().add(delay);
    final exact = await _canScheduleExactAlarms();

    final scheduled = await AndroidAlarmManager.oneShotAt(
      scheduledAt,
      _alarmId,
      expenseCheckInNotificationCallback,
      exact: exact,
      allowWhileIdle: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );

    debugPrint(
      'Expense check-in scheduled: $scheduled; '
      'fires at $scheduledAt (${delay.inMinutes} minutes from now).',
    );
  }

  /// Cancels the pending expense check-in, for example when the user disables
  /// this notification in Settings.
  static Future<void> cancelNotification() async {
    await AndroidAlarmManager.cancel(_alarmId);
    debugPrint('Expense check-in alarm cancelled.');
  }

  /// Called by AndroidAlarmManager when the check-in alarm fires.
  static Future<void> handleAlarmCallback() async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      await AndroidAlarmManager.initialize();
      await _initializeNotifications();

      final message = _randomMessage();

      await _notifications.show(
        id: _notificationId,
        title: 'Expense Reminder',
        body: message,
        notificationDetails: const NotificationDetails(
          android: _androidDetails,
        ),
      );

      debugPrint('Expense check-in notification displayed.');

      // Keep checking in until a newly recorded expense resets the timer.
      // A new expense calls scheduleAfterExpense(), replacing this alarm.
      await _scheduleNextCheckIn();
    } catch (e, stackTrace) {
      debugPrint('Expense check-in notification error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  static Future<void> _scheduleNextCheckIn() async {
    final delay = _randomDelay();
    final scheduledAt = DateTime.now().add(delay);
    final exact = await _canScheduleExactAlarms();

    final scheduled = await AndroidAlarmManager.oneShotAt(
      scheduledAt,
      _alarmId,
      expenseCheckInNotificationCallback,
      exact: exact,
      allowWhileIdle: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );

    debugPrint(
      'Next expense check-in scheduled: $scheduled; '
      'fires at $scheduledAt (${delay.inMinutes} minutes from now).',
    );
  }

  static Duration _randomDelay() {
    // Random whole-minute interval from 5 hours through 8 hours, inclusive.
    const minMinutes = 5 * 60;
    const maxMinutes = 8 * 60;
    // const minMinutes = 1;
    // const maxMinutes = 1;
    final minutes = minMinutes + Random().nextInt(maxMinutes - minMinutes + 1);
    return Duration(minutes: minutes);
  }

  static String _randomMessage() {
    return _messages[Random().nextInt(_messages.length)];
  }

  static Future<void> _initializeNotifications() async {
    if (_notificationsInitialized) return;

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _notifications.initialize(settings: settings);
    _notificationsInitialized = true;
  }

  static Future<bool> _canScheduleExactAlarms() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    return await android?.canScheduleExactNotifications() ?? false;
  }
}

@pragma('vm:entry-point')
Future<void> expenseCheckInNotificationCallback() async {
  await ExpenseCheckInNotificationService.handleAlarmCallback();
}
