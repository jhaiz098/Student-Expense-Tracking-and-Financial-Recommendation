import 'package:flutter/material.dart';
import 'utils/theme_helper.dart';
import 'services/expense_reminder_service.dart';
import 'pages/startup_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ThemeHelper.instance.loadTheme();
  await ExpenseReminderService.initialize();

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
