import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../database/database_helper.dart';

class ExpenseReminderService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const int _notificationId = 1001;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        'expense_reminder_channel',
        'Expense Reminders',
        channelDescription: 'Daily reminders to record your expenses.',
        importance: Importance.high,
        priority: Priority.high,
      );

  static bool _initialized = false;
  static bool _permissionsRequested = false;
  static AndroidScheduleMode _scheduleMode =
      AndroidScheduleMode.inexactAllowWhileIdle;

  static Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _notifications.initialize(settings: settings);

    _initialized = true;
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
      final exactAlarmPermission = await android.requestExactAlarmsPermission();

      _scheduleMode = exactAlarmPermission == true
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
    }

    _permissionsRequested = true;
  }

  static Future<void> refreshSchedule() async {
    if (!_initialized) {
      await initialize();
    }

    // Read the user's reminder preferences.
    final settings = await DatabaseHelper.instance.getSettings();

    final reminderEnabled =
        (settings['expenseReminderEnabled'] as int? ?? 1) == 1;

    final reminderHour = settings['expenseReminderHour'] as int? ?? 20;

    final reminderMinute = settings['expenseReminderMinute'] as int? ?? 0;

    // Remove the previous reminder before updating its schedule.
    await _notifications.cancel(id: _notificationId);

    // Do not schedule anything if the user disabled the reminder.
    if (!reminderEnabled) return;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfTomorrow = startOfDay.add(const Duration(days: 1));

    final expenses = await DatabaseHelper.instance.getExpenses();

    final hasExpenseToday = expenses.any((expense) {
      final createdAt = DateTime.tryParse(
        expense['createdAt']?.toString() ?? '',
      );

      return createdAt != null &&
          !createdAt.isBefore(startOfDay) &&
          createdAt.isBefore(startOfTomorrow);
    });

    // If an expense already exists today, do not remind the user.
    if (hasExpenseToday) return;

    // Use the reminder time saved in Settings.
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      reminderHour,
      reminderMinute,
    );

    // If the selected time has already passed, schedule tomorrow.
    if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      id: _notificationId,
      title: 'Expense Reminder',
      body: "Don't forget to record your expenses for today.",
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(android: _androidDetails),
      androidScheduleMode: _scheduleMode,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
