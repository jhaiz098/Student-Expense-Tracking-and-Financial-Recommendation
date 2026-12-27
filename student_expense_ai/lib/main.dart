import 'package:flutter/material.dart';
import 'utils/theme_helper.dart';
import 'services/expense_reminder_service.dart';
import 'pages/startup_page.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ThemeHelper.instance.loadTheme();

  await AndroidAlarmManager.initialize();
  await ExpenseReminderService.initialize();
  await ExpenseReminderService.requestPermissions();
  await ExpenseReminderService.refreshSchedule();

  runApp(const StudentExpenseAI());
}

class StudentExpenseAI extends StatelessWidget {
  const StudentExpenseAI({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeHelper.instance,

      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,

          title: "Student Expense AI",

          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFECEAF3),
            ),
            fontFamily: 'NotoSans',
          ),

          darkTheme: ThemeData.dark(),

          themeMode: ThemeHelper.instance.themeMode,

          home: const StartupPage(),
        );
      },
    );
  }
}
