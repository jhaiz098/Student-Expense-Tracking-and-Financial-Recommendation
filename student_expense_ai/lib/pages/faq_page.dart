import 'package:flutter/material.dart';

const Color _faqPurple = Color(0xFF5B45B5);
const Color _faqDarkPurple = Color(0xFFB9A8FF);

class FAQPage extends StatefulWidget {
  const FAQPage({super.key});

  @override
  State<FAQPage> createState() => _FAQPageState();
}

class _FAQPageState extends State<FAQPage> {
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _isDark ? const Color(0xFF15131E) : const Color(0xFFF7F7FB);

  Color get _card => _isDark ? const Color(0xFF211D2D) : Colors.white;

  Color get _border =>
      _isDark ? const Color(0xFF393246) : const Color(0xFFE7E4F0);

  Color get _text =>
      _isDark ? const Color(0xFFF5F2FF) : const Color(0xFF29263A);

  Color get _muted =>
      _isDark ? const Color(0xFFB7B2C8) : const Color(0xFF6F6B82);

  Color get _accent => _isDark ? _faqDarkPurple : _faqPurple;

  Color get _surface =>
      _isDark ? const Color(0xFF2A2538) : const Color(0xFFFAFAFD);

  final List<_FAQItem> _faqs = const [
    // EXPENSES
    _FAQItem(
      category: 'Expenses',
      question: 'How do I record an expense?',
      answer:
          'Open the expense entry option, enter the amount and the required details, then save the record. The saved expense will appear in your transaction history and be included in relevant spending summaries.',
    ),
    _FAQItem(
      category: 'Expenses',
      question: 'Can I edit or delete an expense?',
      answer:
          'Yes. Open the transaction from your transaction list to view its details. Use the available edit or delete action to update or remove the record.',
    ),
    _FAQItem(
      category: 'Expenses',
      question: 'What is the difference between an expense and a budget?',
      answer:
          'An expense records money you have spent. A budget records an amount you plan to allocate. Analytics and budget summaries use these records to help you monitor spending.',
    ),

    // BUDGETS
    _FAQItem(
      category: 'Budgets',
      question: 'How do I create a budget?',
      answer:
          'Open the Budgets section, choose the option to add a budget, enter the budget details and amount, then save it. Your saved budget will be available for monitoring.',
    ),
    _FAQItem(
      category: 'Budgets',
      question: 'What does budget usage mean?',
      answer:
          'Budget usage shows how much of a recorded budget has been used by expenses. The percentage and progress indicator help you see whether spending is approaching or exceeding the budget.',
    ),
    _FAQItem(
      category: 'Budgets',
      question: 'What does the Budget Reminder setting do?',
      answer:
          'The Budget Reminder setting lets you choose a spending threshold, such as 50% or 80%. The app uses your selected percentage as the budget reminder threshold.',
    ),

    // HOME AND ANALYTICS
    _FAQItem(
      category: 'Home & Analytics',
      question: 'What do Daily, Weekly, and Monthly mean on Home?',
      answer:
          'These options filter the Home summary by the date the records were created. Daily covers today, Weekly covers the current Monday-to-Sunday week, and Monthly covers the current calendar month.',
    ),
    _FAQItem(
      category: 'Home & Analytics',
      question: 'Why are my Home totals different after changing the period?',
      answer:
          'The Home summary changes to include only records within the selected period. Recent Transactions remains a separate list and can still show the latest records.',
    ),
    _FAQItem(
      category: 'Home & Analytics',
      question: 'What periods are available in Analytics?',
      answer:
          'Analytics provides This Day, This Week, This Month, Past 3 Months, Past 6 Months, Past 12 Months, and All Time. Select a period to view the corresponding spending information.',
    ),
    _FAQItem(
      category: 'Home & Analytics',
      question: 'Why might Analytics show no data?',
      answer:
          'The selected period may not contain saved records. Try another period or add expense and budget records, then revisit Analytics.',
    ),

    // AI RECOMMENDATIONS
    _FAQItem(
      category: 'AI Recommendations',
      question: 'What are AI recommendations?',
      answer:
          'AI recommendations provide suggestions based on the expense and budget information available in the app. Review each suggestion and decide whether it is useful for your situation.',
    ),
    _FAQItem(
      category: 'AI Recommendations',
      question: 'Do I need an internet connection for AI recommendations?',
      answer:
          'Yes. Generating AI recommendations requires an internet connection because the app sends the relevant spending information to its online recommendation service. Core expense and budget records are stored locally on your device.',
    ),
    _FAQItem(
      category: 'AI Recommendations',
      question: 'Why can’t I generate another recommendation immediately?',
      answer:
          'The recommendation feature may have a cooldown period between generations. Check the status information on the Advisor page for the remaining time or the next available generation.',
    ),

    // SETTINGS AND DATA
    _FAQItem(
      category: 'Settings & Data',
      question: 'How do I change the app theme?',
      answer:
          'Open Settings and use the Theme dropdown to choose System, Light, or Dark.',
    ),
    _FAQItem(
      category: 'Settings & Data',
      question: 'What happens when I clear data?',
      answer:
          'Clear Data lets you delete all expense and budget records, only expenses, or only budgets. The confirmation message explains what will be deleted. Categories and settings remain unchanged when using these options.',
    ),
    _FAQItem(
      category: 'Settings & Data',
      question: 'Will clearing expenses also delete my budgets?',
      answer:
          'No. Choosing Delete Expenses removes expense records only. Choosing Delete Budgets removes budget records only. Delete All Data removes both expenses and budgets.',
    ),
    _FAQItem(
      category: 'Settings & Data',
      question: 'Where can I manage my categories and profile?',
      answer:
          'Open Settings. Use Profile to manage your personal information and Manage Categories to add, edit, or remove categories.',
    ),
  ];

  List<String> get _categories {
    return _faqs.map((faq) => faq.category).toSet().toList();
  }

  List<_FAQItem> _itemsFor(String category) {
    return _faqs.where((faq) => faq.category == category).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleCategories = _categories;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: Text(
          'Frequently Asked Questions',
          style: TextStyle(
            color: _text,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        foregroundColor: _text,
        backgroundColor: _background,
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
              color: _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: _isDark ? 0.18 : 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.question_answer_outlined,
                    color: _accent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How can we help?',
                        style: TextStyle(
                          color: _text,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Browse common questions or search for a topic below.',
                        style: TextStyle(
                          color: _muted,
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

          const SizedBox(height: 8),

          ...visibleCategories.map((category) {
            final items = _itemsFor(category);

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
                          color: _accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        category,
                        style: TextStyle(
                          color: _text,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      children: [
                        for (int i = 0; i < items.length; i++) ...[
                          Theme(
                            data: Theme.of(context).copyWith(
                              dividerColor: Colors.transparent,
                              splashColor: _accent.withValues(alpha: 0.06),
                              highlightColor: _accent.withValues(alpha: 0.04),
                            ),
                            child: ExpansionTile(
                              key: PageStorageKey(
                                '${category}_${items[i].question}',
                              ),
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 3,
                              ),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                15,
                                0,
                                15,
                                16,
                              ),
                              iconColor: _accent,
                              collapsedIconColor: _muted,
                              title: Text(
                                items[i].question,
                                style: TextStyle(
                                  color: _text,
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
                                      color: _muted,
                                      fontSize: 13,
                                      height: 1.55,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (i != items.length - 1)
                            Divider(height: 1, color: _border),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),

          const SizedBox(height: 20),

          Center(
            child: Text(
              'Still need help? Visit Help & Guide from the Settings app bar.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 11, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _FAQItem {
  final String category;
  final String question;
  final String answer;

  const _FAQItem({
    required this.category,
    required this.question,
    required this.answer,
  });
}
