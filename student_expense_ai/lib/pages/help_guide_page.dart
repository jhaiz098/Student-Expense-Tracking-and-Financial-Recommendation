import 'package:flutter/material.dart';

class HelpGuidePage extends StatelessWidget {
  const HelpGuidePage({super.key});

  static const Color _primary = Color(0xFF5B45B5);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF15131E)
        : const Color(0xFFF7F7FB);
    final card = isDark ? const Color(0xFF211D2D) : Colors.white;
    final text = isDark ? const Color(0xFFF5F2FF) : const Color(0xFF29263A);
    final muted = isDark ? const Color(0xFFB7B2C8) : const Color(0xFF6F6B82);
    final border = isDark ? const Color(0xFF393246) : const Color(0xFFE7E4F0);
    final accent = isDark ? const Color(0xFFB9A8FF) : _primary;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          'Help & Guide',
          style: TextStyle(fontWeight: FontWeight.w800, color: text),
        ),
        backgroundColor: background,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? const [Color(0xFF7560D5), Color(0xFF49368F)]
                    : const [Color(0xFF6B54C7), Color(0xFF4B359D)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.menu_book_rounded, color: Colors.white, size: 34),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How can we help?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Find quick explanations for the app features and common questions.',
                        style: TextStyle(
                          color: Colors.white,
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
          const SizedBox(height: 22),
          _sectionTitle('Using the app', text),
          _helpCard(
            context,
            title: 'Home and budget summary',
            icon: Icons.home_outlined,
            questions: const [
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
                'It shows the portion of the selected-period budget used by expenses. A warning may appear when spending reaches your reminder threshold. An excess-spending notice appears when expenses exceed the budget.',
              ),
            ],
            card: card,
            text: text,
            muted: muted,
            border: border,
            accent: accent,
          ),
          _helpCard(
            context,
            title: 'Expenses and transactions',
            icon: Icons.receipt_long_outlined,
            questions: const [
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
            card: card,
            text: text,
            muted: muted,
            border: border,
            accent: accent,
          ),
          _helpCard(
            context,
            title: 'Budgets',
            icon: Icons.account_balance_wallet_outlined,
            questions: const [
              _HelpQuestion(
                'What is a budget used for?',
                'A budget lets you set an amount to guide and monitor your spending. Compare your expenses with the budget to see how much remains or whether you have exceeded it.',
              ),
              _HelpQuestion(
                'Why is my budget reminder appearing?',
                'The reminder appears when your spending reaches the reminder percentage configured in Settings. An excess-spending notice appears when expenses are greater than the budget.',
              ),
            ],
            card: card,
            text: text,
            muted: muted,
            border: border,
            accent: accent,
          ),
          _helpCard(
            context,
            title: 'Analytics',
            icon: Icons.analytics_outlined,
            questions: const [
              _HelpQuestion(
                'What is the Analytics page for?',
                'Analytics organizes your recorded financial activity into summaries and comparisons to help you review spending patterns and budget performance.',
              ),
              _HelpQuestion(
                'Why can analytics totals differ from the Home page?',
                'Check that both pages are set to the same date range and that you are comparing the same type of records. Home uses its Daily, Weekly, or Monthly selection for its summary.',
              ),
            ],
            card: card,
            text: text,
            muted: muted,
            border: border,
            accent: accent,
          ),
          _helpCard(
            context,
            title: 'AI recommendations',
            icon: Icons.auto_awesome_outlined,
            questions: const [
              _HelpQuestion(
                'What are AI recommendations?',
                'They provide suggestions based on your recorded spending information and the app’s spending analysis. Use them as guidance when reviewing your financial decisions.',
              ),
              _HelpQuestion(
                'Why do I need an internet connection?',
                'Generating AI recommendations requires an internet connection because the app sends the relevant request to its online recommendation service.',
              ),
            ],
            card: card,
            text: text,
            muted: muted,
            border: border,
            accent: accent,
          ),
          _helpCard(
            context,
            title: 'Settings and data',
            icon: Icons.settings_outlined,
            questions: const [
              _HelpQuestion(
                'Can I change the app appearance?',
                'Open Settings and use the Theme option to choose the available appearance preference.',
              ),
              _HelpQuestion(
                'Where are my transactions stored?',
                'Your expense and budget records are stored locally on your device. Keep this in mind when managing or clearing app data.',
              ),
            ],
            card: card,
            text: text,
            muted: muted,
            border: border,
            accent: accent,
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Need help with a specific screen? Look for the ? icon on that screen.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 12, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      title,
      style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w900),
    ),
  );

  Widget _helpCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<_HelpQuestion> questions,
    required Color card,
    required Color text,
    required Color muted,
    required Color border,
    required Color accent,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(icon, color: accent),
          iconColor: accent,
          collapsedIconColor: muted,
          tilePadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 3),
          childrenPadding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
          title: Text(
            title,
            style: TextStyle(
              color: text,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          children: questions
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.question,
                        style: TextStyle(
                          color: text,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.answer,
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _HelpQuestion {
  final String question;
  final String answer;

  const _HelpQuestion(this.question, this.answer);
}
