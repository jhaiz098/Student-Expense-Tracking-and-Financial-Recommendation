import 'package:flutter/material.dart';

const Color _helpPurple = Color(0xFF5B45B5);
const Color _helpDarkPurple = Color(0xFFB9A8FF);

class HelpGuidePage extends StatelessWidget {
  const HelpGuidePage({super.key});

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _background(BuildContext context) =>
      _isDark(context) ? const Color(0xFF15131E) : const Color(0xFFF7F7FB);

  Color _card(BuildContext context) =>
      _isDark(context) ? const Color(0xFF211D2D) : Colors.white;

  Color _border(BuildContext context) =>
      _isDark(context) ? const Color(0xFF393246) : const Color(0xFFE7E4F0);

  Color _text(BuildContext context) =>
      _isDark(context) ? const Color(0xFFF5F2FF) : const Color(0xFF29263A);

  Color _muted(BuildContext context) =>
      _isDark(context) ? const Color(0xFFB7B2C8) : const Color(0xFF6F6B82);

  Color _accent(BuildContext context) =>
      _isDark(context) ? _helpDarkPurple : _helpPurple;

  Color _surface(BuildContext context) =>
      _isDark(context) ? const Color(0xFF2A2538) : const Color(0xFFFAFAFD);

  @override
  Widget build(BuildContext context) {
    final background = _background(context);
    final card = _card(context);
    final border = _border(context);
    final text = _text(context);
    final muted = _muted(context);
    final accent = _accent(context);
    final surface = _surface(context);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          'Help & Guide',
          style: TextStyle(
            color: text,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        foregroundColor: text,
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // INTRODUCTION
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(
                      alpha: _isDark(context) ? 0.18 : 0.10,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.menu_book_rounded, color: accent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How can we help?',
                        style: TextStyle(
                          color: text,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Find explanations and step-by-step guidance for using the app features.',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _buildSection(
            context,
            category: 'Home and budget summary',
            icon: Icons.home_outlined,
            items: const [
              _HelpQuestion(
                'What does the Home summary show?',
                'It summarizes the budgets and expenses recorded for the selected time period. The remaining amount is calculated by subtracting expenses from the budget.',
              ),
              _HelpQuestion(
                'What is the difference between Daily, Weekly, and Monthly?',
                'Daily covers the current day. Weekly covers Monday through Sunday. Monthly covers the current calendar month. The selection filters the Home summary; it does not change the dates of existing records.',
              ),
              _HelpQuestion(
                'What does Budget Usage mean?',
                'It shows the portion of the selected-period budget used by expenses. A warning may appear when spending reaches your reminder threshold. An overspending notice appears when expenses exceed the budget.',
              ),
            ],
          ),

          _buildSection(
            context,
            category: 'Expenses and transactions',
            icon: Icons.receipt_long_outlined,
            items: const [
              _HelpQuestion(
                'How do I find a transaction?',
                'Open Transactions to view your transaction history. Use the available filters or search field to narrow the list.',
              ),
              _HelpQuestion(
                'Can I edit or delete a transaction?',
                'Open a transaction to view its details. Use the available edit or delete action on the details screen. Deleting a record removes it from your transaction history.',
              ),
              _HelpQuestion(
                'What do the Expenses and Budgets filters do?',
                'They filter the displayed transaction list by record type. Select a filter again to return to showing all transaction types.',
              ),
            ],
          ),

          _buildSection(
            context,
            category: 'Budgets',
            icon: Icons.account_balance_wallet_outlined,
            items: const [
              _HelpQuestion(
                'What is a budget used for?',
                'A budget lets you set an amount to guide and monitor your spending. Compare your expenses with the budget to see how much remains or whether you have exceeded it.',
              ),
              _HelpQuestion(
                'Why is my budget reminder appearing?',
                'The reminder appears when your spending reaches the reminder percentage configured in Settings. An excess-spending notice appears when expenses are greater than the budget.',
              ),
            ],
          ),

          _buildSection(
            context,
            category: 'Reminders',
            icon: Icons.notifications_active_outlined,
            items: const [
              _HelpQuestion(
                'What is the Budget Reminder?',
                'The Budget Reminder notifies you when your spending reaches the percentage of your budget selected in Settings. For example, if your reminder is set to 80%, you will receive a notification when your expenses reach 80% of your budget.',
              ),
              _HelpQuestion(
                'How do I change the Budget Reminder threshold?',
                'Open Settings and find Budget Reminder under Preferences. Select your preferred percentage. The available thresholds range from 50% to 100%.',
              ),
              _HelpQuestion(
                'What is the Daily Expense Reminder?',
                'The Daily Expense Reminder reminds you to record your expenses for the day. You can enable or disable it and choose your preferred reminder time in Settings.',
              ),
              _HelpQuestion(
                'When will I receive the Daily Expense Reminder?',
                'You will receive a reminder at your selected time if you have not recorded any expenses for the current day. If you have already recorded an expense that day, the reminder will not be sent that evening.',
              ),
              _HelpQuestion(
                'How do I change the Daily Expense Reminder time?',
                'Open Settings and find Daily Expense Reminder under Preferences. Make sure the reminder is enabled, then tap the displayed time to select your preferred reminder time.',
              ),
              _HelpQuestion(
                'Will the Daily Expense Reminder appear every day?',
                'Yes. When enabled, the reminder is scheduled to repeat daily at your selected time. However, it will be skipped on days when you have already recorded an expense.',
              ),
            ],
          ),

          _buildSection(
            context,
            category: 'Analytics',
            icon: Icons.analytics_outlined,
            items: const [
              _HelpQuestion(
                'What is the Analytics page for?',
                'Analytics organizes your recorded financial activity into summaries and comparisons to help you review spending patterns and budget performance.',
              ),
              _HelpQuestion(
                'Why can analytics totals differ from the Home page?',
                'Check that both pages are set to the same date range and that you are comparing the same type of records. Home uses its Daily, Weekly, or Monthly selection for its summary.',
              ),
            ],
          ),

          _buildSection(
            context,
            category: 'AI recommendations',
            icon: Icons.auto_awesome_outlined,
            items: const [
              _HelpQuestion(
                'What are AI recommendations?',
                'They provide suggestions based on your recorded spending information and the app’s spending analysis. Use them as guidance when reviewing your financial decisions.',
              ),
              _HelpQuestion(
                'Why do I need an internet connection?',
                'Generating AI recommendations requires an internet connection because the app sends the relevant request to its online recommendation service.',
              ),
            ],
          ),

          _buildSection(
            context,
            category: 'Settings and data',
            icon: Icons.settings_outlined,
            items: const [
              _HelpQuestion(
                'Can I change the app appearance?',
                'Open Settings and use the Theme option to choose the available appearance preference.',
              ),
              _HelpQuestion(
                'Where are my transactions stored?',
                'Your expense and budget records are stored locally on your device. Keep this in mind when managing or clearing app data.',
              ),
            ],
          ),

          const SizedBox(height: 20),

          Center(
            child: Text(
              'Need help with a specific screen? Look for the ? icon on that screen.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 11, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String category,
    required IconData icon,
    required List<_HelpQuestion> items,
  }) {
    final text = _text(context);
    final muted = _muted(context);
    final accent = _accent(context);
    final card = _card(context);
    final border = _border(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 9),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 9),
              Icon(icon, color: accent, size: 17),
              const SizedBox(width: 7),
              Text(
                category,
                style: TextStyle(
                  color: text,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),

        Container(
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                      splashColor: accent.withValues(alpha: 0.06),
                      highlightColor: accent.withValues(alpha: 0.04),
                    ),
                    child: ExpansionTile(
                      key: PageStorageKey('${category}_${items[i].question}'),
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 3,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(15, 0, 15, 16),
                      iconColor: accent,
                      collapsedIconColor: muted,
                      title: Text(
                        items[i].question,
                        style: TextStyle(
                          color: text,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            items[i].answer,
                            style: TextStyle(
                              color: muted,
                              fontSize: 13,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (i != items.length - 1) Divider(height: 1, color: border),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HelpQuestion {
  final String question;
  final String answer;

  const _HelpQuestion(this.question, this.answer);
}
