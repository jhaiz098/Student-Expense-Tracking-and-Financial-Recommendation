import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

import '../database/database_helper.dart';

const int _alarmId = 1001;

const int _reminderHour = 20; // 8:00 PM
const int _reminderMinute = 0;

const AndroidNotificationDetails _androidDetails = AndroidNotificationDetails(
  'expense_reminder_channel',
  'Expense Reminders',
  channelDescription: 'Daily reminders to record your expenses.',
  importance: Importance.high,
  priority: Priority.high,
);

final FlutterLocalNotificationsPlugin _notifications =
    FlutterLocalNotificationsPlugin();

bool _notificationsInitialized = false;
bool _permissionsRequested = false;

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

DateTime _nextReminderTime({required bool skipToday}) {
  final now = DateTime.now();

  var scheduled = DateTime(
    now.year,
    now.month,
    now.day,
    _reminderHour,
    _reminderMinute,
  );

  if (skipToday || !scheduled.isAfter(now)) {
    scheduled = DateTime(
      now.year,
      now.month,
      now.day + 1,
      _reminderHour,
      _reminderMinute,
    );
  }

  return scheduled;
}

Future<void> _scheduleAlarm(DateTime scheduledDate) async {
  final exact = await _canScheduleExactAlarms();

  final scheduled = await AndroidAlarmManager.oneShotAt(
    scheduledDate,
    _alarmId,
    expenseReminderAlarmCallback,
    exact: exact,
    allowWhileIdle: true,
    wakeup: true,
    rescheduleOnReboot: true,
  );

  debugPrint('Expense reminder alarm scheduled: $scheduled');
  debugPrint('Scheduled time: $scheduledDate');
  debugPrint('Exact alarm: $exact');
}

bool _hasExpenseToday(List<Map<String, dynamic>> expenses) {
  final now = DateTime.now();

  final startOfDay = DateTime(now.year, now.month, now.day);
  final startOfTomorrow = startOfDay.add(const Duration(days: 1));

  return expenses.any((expense) {
    final createdAt = DateTime.tryParse(expense['createdAt']?.toString() ?? '');

    return createdAt != null &&
        !createdAt.isBefore(startOfDay) &&
        createdAt.isBefore(startOfTomorrow);
  });
}

class ExpenseReminderService {
  static Future<void> initialize() async {
    await _initializeNotifications();
  }

  static Future<void> requestPermissions() async {
    if (_permissionsRequested) return;

    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (android == null) return;

    final notificationPermission = await android
        .requestNotificationsPermission();

    if (notificationPermission != false) {
      await android.requestExactAlarmsPermission();
    }

    _permissionsRequested = true;
  }

  static Future<void> refreshSchedule() async {
    await _initializeNotifications();

    // Cancel the previous alarm and existing reminder notification.
    await AndroidAlarmManager.cancel(_alarmId);
    await _notifications.cancel(id: _alarmId);

    final expenses = await DatabaseHelper.instance.getExpenses();
    final hasExpenseToday = _hasExpenseToday(expenses);

    final scheduledDate = _nextReminderTime(skipToday: hasExpenseToday);

    await _scheduleAlarm(scheduledDate);

    debugPrint('Daily expense reminder is active.');
    debugPrint('Reminder time: 8:00 PM');
    debugPrint('Has expense today: $hasExpenseToday');
  }

  // Called by Android when the scheduled alarm fires.
  static Future<void> handleAlarmCallback() async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      await AndroidAlarmManager.initialize();
      await _initializeNotifications();

      // Schedule the next day's reminder first.
      final nextDay = _nextReminderTime(skipToday: true);
      await _scheduleAlarm(nextDay);

      // Check SQLite again when the alarm actually fires.
      final expenses = await DatabaseHelper.instance.getExpenses();
      final hasExpenseToday = _hasExpenseToday(expenses);

      if (hasExpenseToday) {
        debugPrint('Expense already recorded today. Reminder skipped.');
        return;
      }

      await _notifications.show(
        id: _alarmId,
        title: 'Daily Expense Reminder',
        body:
            "You haven’t recorded any expenses today. Just a little reminder in case you have expenses to log.",
        notificationDetails: const NotificationDetails(
          android: _androidDetails,
        ),
      );

      debugPrint('Expense reminder notification displayed.');
    } catch (e, stackTrace) {
      debugPrint('Background expense reminder error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}

@pragma('vm:entry-point')
Future<void> expenseReminderAlarmCallback() async {
  await ExpenseReminderService.handleAlarmCallback();
}
