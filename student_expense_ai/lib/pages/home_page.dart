import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:showcaseview/showcaseview.dart';
import '../services/expense_reminder_service.dart';
import '../database/database_helper.dart';
import 'add_transaction_modal.dart';
import 'package:student_expense_ai/pages/transactions_page.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_details_page.dart';
import 'help_guide_page.dart';

class HomePage extends StatefulWidget {
  final GlobalKey budgetKey;
  final GlobalKey budgetUsageKey;

  const HomePage({
    super.key,
    required this.budgetKey,
    required this.budgetUsageKey,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color _primary = Color(0xFF5B45B5);
  static const Color _green = Color(0xFF159A75);
  static const Color _orange = Color(0xFFF59E0B);
  static const Color _red = Color(0xFFE05252);

  final NumberFormat _money = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '\u20B1',
    decimalDigits: 2,
  );

  int budgetReminder = 80;
  List<Map<String, dynamic>> recentTransactions = [];
  double periodBudget = 0;
  double periodExpenses = 0;
  String selectedPeriod = 'Monthly';
  String firstName = '';
  String? selectedTransactionType;
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _isDark ? const Color(0xFF15131E) : const Color(0xFFF7F7FB);

  Color get _cardColor => _isDark ? const Color(0xFF211D2D) : Colors.white;

  Color get _textColor =>
      _isDark ? const Color(0xFFF5F2FF) : const Color(0xFF29263A);

  Color get _mutedColor =>
      _isDark ? const Color(0xFFB7B2C8) : const Color(0xFF6F6B82);

  Color get _borderColor =>
      _isDark ? const Color(0xFF393246) : const Color(0xFFE7E4F0);

  Color get _accentColor => _isDark ? const Color(0xFFB9A8FF) : _primary;

  Color get _progressBackground =>
      _isDark ? const Color(0xFF393246) : const Color(0xFFECEAF3);

  Color get _noteBackground =>
      _isDark ? const Color(0xFF282239) : const Color(0xFFF6F4FC);

  Color get _noteBorder =>
      _isDark ? const Color(0xFF40365E) : const Color(0xFFE9E4FA);

  int totalBudgets = 0;
  int totalExpenses = 0;

  @override
  void initState() {
    super.initState();
    loadProfile();
    loadTransactions();
  }

  Future<void> refresh() async {
    await Future.wait([loadSummary(), loadTransactions()]);
  }

  Future<void> loadProfile() async {
    final results = await Future.wait([
      DatabaseHelper.instance.getUserProfile(),
      DatabaseHelper.instance.getHomePeriod(),
    ]);
    final profile = results[0] as Map<String, dynamic>?;
    final savedPeriod = results[1] as String;

    if (!mounted) return;

    setState(() {
      firstName = profile?['firstName'] ?? '';
      selectedPeriod = savedPeriod;
    });

    await loadSummary();
  }

  String get selectedPeriodBudgetLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (selectedPeriod) {
      case 'Daily':
        final tomorrow = today.add(const Duration(days: 1));
        final hoursLeft = (tomorrow.difference(now).inMinutes / 60).ceil();

        return '${DateFormat('MMMM d, yyyy').format(now)} budget · '
            '${hoursLeft}h left';

      case 'Weekly':
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        final daysLeft = endOfWeek.difference(today).inDays;

        return '${DateFormat('MMM d').format(startOfWeek)} – '
            '${DateFormat('MMM d, yyyy').format(endOfWeek)} budget · '
            '$daysLeft days left';

      case 'Monthly':
        final endOfMonth = DateTime(now.year, now.month + 1, 0);
        final daysLeft = endOfMonth.difference(today).inDays;

        return '${DateFormat('MMMM yyyy').format(now)} budget · '
            '$daysLeft days left';

      default:
        return '$selectedPeriod budget';
    }
  }

  DateTime _periodStart(DateTime now) {
    switch (selectedPeriod) {
      case 'Daily':
        return DateTime(now.year, now.month, now.day);
      case 'Weekly':
        final today = DateTime(now.year, now.month, now.day);
        return today.subtract(Duration(days: today.weekday - 1));
      default:
        return DateTime(now.year, now.month, 1);
    }
  }

  DateTime _periodEnd(DateTime now) {
    switch (selectedPeriod) {
      case 'Daily':
        return _periodStart(now).add(const Duration(days: 1));
      case 'Weekly':
        return _periodStart(now).add(const Duration(days: 7));
      default:
        return DateTime(now.year, now.month + 1, 1);
    }
  }

  String get _periodDescription {
    switch (selectedPeriod) {
      case 'Daily':
        return 'today';
      case 'Weekly':
        return 'this week';
      default:
        return 'this month';
    }
  }

  Future<void> loadSummary() async {
    final results = await Future.wait([
      DatabaseHelper.instance.getExpenses(),
      DatabaseHelper.instance.getBudget(),
      DatabaseHelper.instance.getBudgetReminder(),
    ]);

    final now = DateTime.now();
    final start = _periodStart(now);
    final end = _periodEnd(now);
    final expenses = results[0] as List<Map<String, dynamic>>;
    final budgets = results[1] as List<Map<String, dynamic>>;

    double expenseTotal = 0;
    double budgetTotal = 0;

    for (final expense in expenses) {
      final date = DateTime.tryParse(expense['createdAt']?.toString() ?? '');
      if (date != null && !date.isBefore(start) && date.isBefore(end)) {
        expenseTotal += (expense['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    for (final budget in budgets) {
      final date = DateTime.tryParse(budget['createdAt']?.toString() ?? '');
      if (date != null && !date.isBefore(start) && date.isBefore(end)) {
        budgetTotal += (budget['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    if (!mounted) return;

    setState(() {
      periodExpenses = expenseTotal;
      periodBudget = budgetTotal;
      budgetReminder = results[2] as int;
      totalBudgets = budgets.length;
      totalExpenses = expenses.length;
    });
  }

  Future<void> loadTransactions() async {
    final data = await DatabaseHelper.instance.getRecentTransactions(
      type: selectedTransactionType,
    );

    if (!mounted) return;

    setState(() {
      recentTransactions = data;
    });
  }

  Future<void> _changePeriod(String value) async {
    if (value == selectedPeriod) return;

    setState(() {
      selectedPeriod = value;
    });

    await DatabaseHelper.instance.updateHomePeriod(value);
    await loadSummary();
  }

  Widget _periodSelector() {
    const periods = ['Daily', 'Weekly', 'Monthly'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: periods.map((period) {
          final isSelected = selectedPeriod == period;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Material(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.23)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _changePeriod(period),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Center(
                      child: Text(
                        period,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  double getBudgetPercentage() {
    if (periodBudget <= 0) return 0;
    return periodExpenses / periodBudget * 100;
  }

  double getRemainingBudget() {
    return (periodBudget - periodExpenses)
        .clamp(0.0, double.infinity)
        .toDouble();
  }

  double getExcessSpending() {
    if (periodBudget <= 0) return 0;

    return (periodExpenses - periodBudget)
        .clamp(0.0, double.infinity)
        .toDouble();
  }

  Color getBudgetColor(int percentage) {
    if (percentage >= budgetReminder) return _red;
    if (percentage >= budgetReminder - 20) return _orange;
    return _isDark ? const Color(0xFF54D6A4) : _green;
  }

  Widget _transactionFilterButton({
    required String label,
    required String type,
    required IconData icon,
  }) {
    final isSelected = selectedTransactionType == type;

    return OutlinedButton(
      onPressed: () async {
        final newType = isSelected ? null : type;

        setState(() {
          selectedTransactionType = newType;
          recentTransactions = [];
        });

        await loadTransactions();
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? _primary : _cardColor,
        foregroundColor: isSelected ? Colors.white : _textColor,
        side: BorderSide(color: isSelected ? _primary : _borderColor),
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  void _openHelpGuide() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HelpGuidePage()),
    );
  }

  void _showContextHelp(String title, String message, {Color? iconColor}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _mutedColor.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(
                    Icons.help_outline_rounded,
                    color: iconColor ?? _accentColor,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: Icon(Icons.close_rounded, color: _mutedColor),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: TextStyle(
                  color: _mutedColor,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: Text(
                    'Got it',
                    style: TextStyle(
                      color: _accentColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _helpButton(String title, String message, {Color? color}) {
    final helpColor = color ?? _accentColor;
    return SizedBox(
      width: 30,
      height: 30,
      child: IconButton(
        tooltip: 'Help: $title',
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        onPressed: () => _showContextHelp(title, message, iconColor: helpColor),
        icon: Icon(Icons.help_outline_rounded, size: 18, color: helpColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgetUsage = periodBudget <= 0 ? 0.0 : periodExpenses / periodBudget;

    final budgetPercentage = (budgetUsage * 100).floor().clamp(0, 100);

    final isOverBudget = getExcessSpending() > 0;
    final hasBudget = periodBudget > 0;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: Text('Home', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
        backgroundColor: _background,
        foregroundColor: _textColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        color: _accentColor,
        backgroundColor: _cardColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Text(
              'Hello, ${firstName.isNotEmpty ? firstName : 'there'}!',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
                color: _textColor,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              "Here's your financial overview for $_periodDescription.",
              style: TextStyle(fontSize: 13, color: _mutedColor, height: 1.4),
            ),
            const SizedBox(height: 20),

            // Budget Reminder
            if (periodBudget <= 0) ...[
              _budgetReminderCard(),
              const SizedBox(height: 14),
            ],

            // Monthly Budget
            Showcase(
              key: widget.budgetKey,
              title: 'Budget Summary',
              description:
                  'This shows your budget, total spending, and remaining amount for the selected period.',
              targetBorderRadius: BorderRadius.circular(22),
              overlayColor: Colors.black,
              overlayOpacity: 0.65,
              tooltipBackgroundColor: _primary,
              tooltipBorderRadius: BorderRadius.circular(16),
              tooltipPadding: const EdgeInsets.all(16),
              textColor: Colors.white,
              disableBarrierInteraction: true,
              titleTextStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              descTextStyle: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: Colors.white,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isOverBudget
                        ? [
                            const Color(0xFFB83245),
                            _isDark
                                ? const Color(0xFF702938)
                                : const Color(0xFF9E3547),
                          ]
                        : _isDark
                        ? [const Color(0xFF7560D5), const Color(0xFF49368F)]
                        : [const Color(0xFF6B54C7), const Color(0xFF4B359D)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: _isDark
                      ? Border.all(color: Colors.white.withValues(alpha: 0.10))
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: (isOverBudget ? _red : _primary).withValues(
                        alpha: _isDark ? 0.18 : 0.14,
                      ),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _periodSelector()),
                        const SizedBox(width: 4),
                        _helpButton(
                          'Time period',
                          'Choose Daily, Weekly, or Monthly to view the budgets and expenses recorded within that period. Daily covers today, Weekly covers Monday through Sunday, and Monthly covers the current calendar month. This only changes the Home summary; it does not change or move your saved transactions.',
                          color: Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Remaining Budget',
                            style: TextStyle(
                              color: Color(0xFFDCD5FF),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        _helpButton(
                          'Budget summary',
                          'This section compares the budgets and expenses recorded during your selected period. Remaining Budget is the amount left after subtracting expenses from the budget. If spending is higher than the budget, the card shows that you are over budget.',
                          color: Colors.white,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isOverBudget
                                    ? Icons.warning_amber_rounded
                                    : Icons.account_balance_wallet_outlined,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isOverBudget
                                    ? 'Over budget'
                                    : hasBudget
                                    ? selectedPeriodBudgetLabel
                                    : 'No budget set',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _money.format(getRemainingBudget()),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.7,
                        ),
                      ),
                    ),
                    if (isOverBudget) ...[
                      const SizedBox(height: 5),
                      Text(
                        '${_money.format(getExcessSpending())} over your budget',
                        style: const TextStyle(
                          color: Color(0xFFFFE0E2),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Container(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.20),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _budgetValue(
                            '$selectedPeriod budget',
                            _money.format(periodBudget),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _budgetValue(
                            'Spent so far',
                            _money.format(periodExpenses),
                            alignRight: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Budget Usage
            Showcase(
              key: widget.budgetUsageKey,
              title: 'Budget Usage',
              description:
                  'Monitor how much of your budget you have used during the selected period.',
              targetBorderRadius: BorderRadius.circular(18),
              overlayColor: Colors.black,
              overlayOpacity: 0.65,
              tooltipBackgroundColor: _primary,
              tooltipBorderRadius: BorderRadius.circular(16),
              tooltipPadding: const EdgeInsets.all(16),
              textColor: Colors.white,
              titleTextStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              descTextStyle: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: Colors.white,
              ),
              child: _panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _iconBox(Icons.pie_chart_outline_rounded, _accentColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Budget Usage',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: _textColor,
                            ),
                          ),
                        ),
                        _helpButton(
                          'Budget usage',
                          'The percentage shows how much of your selected-period budget has been used. The progress bar fills as your expenses increase. A warning appears when spending reaches your reminder threshold, and an overspending notice appears when expenses go beyond the budget.',
                        ),
                        if (hasBudget)
                          Text(
                            '$budgetPercentage%',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: getBudgetColor(budgetPercentage),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Spent',
                          style: TextStyle(color: _mutedColor, fontSize: 11),
                        ),
                        Flexible(
                          child: Text(
                            '${_money.format(periodExpenses)} / ${_money.format(periodBudget)}',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: budgetUsage.clamp(0.0, 1.0),
                        minHeight: 9,
                        backgroundColor: _progressBackground,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          hasBudget
                              ? getBudgetColor(budgetPercentage)
                              : _accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      !hasBudget
                          ? 'Add a budget for this period to start tracking your usage.'
                          : isOverBudget
                          ? 'You have exceeded your budget by ${_money.format(getExcessSpending())}.'
                          : '${_money.format(getRemainingBudget())} remaining in your $selectedPeriod budget.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: isOverBudget ? _red : _mutedColor,
                        fontWeight: isOverBudget
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                    if (hasBudget &&
                        !isOverBudget &&
                        getBudgetPercentage() >= budgetReminder) ...[
                      const SizedBox(height: 12),
                      _notice(
                        icon: Icons.warning_amber_rounded,
                        title: 'Budget Warning',
                        message:
                            'You have used ${getBudgetPercentage().toStringAsFixed(0)}% of your $selectedPeriod budget.',
                        color: _orange,
                      ),
                    ],
                    if (isOverBudget) ...[
                      const SizedBox(height: 12),
                      _notice(
                        icon: Icons.error_outline_rounded,
                        title: 'Overspending',
                        message:
                            'Your expenses are above your $selectedPeriod budget.',
                        color: _red,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Transaction Filters',
              style: TextStyle(
                color: _textColor,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _transactionFilterButton(
                    label: 'Expenses',
                    type: 'Expense',
                    icon: Icons.receipt_long_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _transactionFilterButton(
                    label: 'Budgets',
                    type: 'Budget',
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Center(
              child: Text(
                'Tap to filter by type. Tap again to show all transactions.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: _mutedColor),
              ),
            ),

            const SizedBox(height: 10),

            // Recent Transactions heading
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                      color: _textColor,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                TextButton(
                  onPressed: _openAllTransactions,
                  style: TextButton.styleFrom(
                    foregroundColor: _accentColor,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'See all',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              'Your 5 latest recorded expenses and budget transactions this period.',
              style: TextStyle(color: _mutedColor, fontSize: 12, height: 1.4),
            ),
            const SizedBox(height: 12),

            if (recentTransactions.isEmpty)
              _panel(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 34,
                        color: _isDark
                            ? const Color(0xFFA69BBF)
                            : const Color(0xFF9A94B0),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No transactions yet',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: _textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your recent transactions will appear here once you add them.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _mutedColor,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _borderColor),
                  boxShadow: _isDark
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(
                              0xFF29263A,
                            ).withValues(alpha: 0.025),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Column(
                  children: recentTransactions.asMap().entries.map((entry) {
                    final index = entry.key;
                    final transaction = entry.value;
                    final isExpense = transaction['type'] == 'Expense';
                    final amount =
                        (transaction['amount'] as num?)?.toDouble() ?? 0;

                    return Column(
                      children: [
                        TransactionTile(
                          transaction: transaction,
                          icon: isExpense
                              ? Icons.receipt_long_outlined
                              : Icons.account_balance_wallet_outlined,
                          category: transaction['category'] ?? 'Unknown',
                          subtitle: transaction['note'] ?? 'No description',
                          amount: _money.format(amount),
                          isExpense: isExpense,
                          disableDelete:
                              !isExpense &&
                              totalBudgets <= 1 &&
                              totalExpenses > 0,
                          onDelete: () async {
                            await _deleteTransaction(transaction);
                            await refresh();
                          },
                          onEdit: () async {
                            final result = await showAddModal(
                              context,
                              transaction: transaction,
                            );

                            if (result == true) {
                              await refresh();
                            }
                          },
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TransactionDetailsPage(
                                  transaction: transaction,
                                ),
                              ),
                            );

                            await refresh();
                          },
                        ),
                        if (index != recentTransactions.length - 1)
                          Divider(
                            height: 1,
                            color: _borderColor,
                            indent: 8,
                            endIndent: 8,
                          ),
                      ],
                    );
                  }).toList(),
                ),
              ),

            const SizedBox(height: 14),
            _dataNote(),
          ],
        ),
      ),
    );
  }

  Widget _budgetValue(String label, String value, {bool alignRight = false}) {
    return Column(
      crossAxisAlignment: alignRight
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFFDCD5FF), fontSize: 11),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          textAlign: alignRight ? TextAlign.right : TextAlign.left,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderColor),
        boxShadow: _isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF29263A).withValues(alpha: 0.025),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: child,
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: _isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _notice({
    required IconData icon,
    required String title,
    required String message,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: _isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: _isDark ? 0.28 : 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: TextStyle(
                    color: _isDark ? _textColor : color,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _budgetReminderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF282239) : const Color(0xFFF6F4FC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isDark ? const Color(0xFF51436F) : const Color(0xFFE3DDF5),
        ),
      ),
      child: Row(
        children: [
          _iconBox(Icons.account_balance_wallet_outlined, _accentColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No budget set for $_periodDescription',
                  style: TextStyle(
                    color: _textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Set a budget to start tracking your spending.',
                  style: TextStyle(
                    color: _mutedColor,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 9),
                GestureDetector(
                  onTap: () async {
                    final result = await showAddModal(context);

                    if (result == true) {
                      await refresh();
                    }

                    if (result == true) {
                      await refresh();
                    }
                  },
                  child: Text(
                    'Set a Budget →',
                    style: TextStyle(
                      color: _accentColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dataNote() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _noteBackground,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _noteBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: _accentColor, size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Your overview is based on the expenses and budget records saved in the app.',
              style: TextStyle(fontSize: 11, height: 1.45, color: _mutedColor),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAllTransactions() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TransactionsPage()),
    );

    await refresh();
  }

  Future<void> _deleteTransaction(Map<String, dynamic> transaction) async {
    final int id = transaction['id'] as int;
    final type = transaction['type'];

    if (type == 'Budget') {
      final budgets = await DatabaseHelper.instance.getBudget();
      final expenses = await DatabaseHelper.instance.getExpenses();

      final shouldBlockDelete = budgets.length <= 1 && expenses.isNotEmpty;

      if (shouldBlockDelete) {
        if (!mounted) return;

        await showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: _isDark ? const Color(0xFF211D2D) : Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: _borderColor),
            ),
            title: Text(
              'Cannot Delete Budget',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _textColor,
              ),
            ),
            content: Text(
              'You cannot delete the only remaining budget while expense records exist. '
              'At least one budget must be available to track your expenses.',
              style: TextStyle(color: _mutedColor, height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('OK', style: TextStyle(color: _accentColor)),
              ),
            ],
          ),
        );

        return;
      }
    }

    int deletedRows;

    if (type == 'Expense') {
      deletedRows = await DatabaseHelper.instance.deleteExpenses(id);
    } else {
      deletedRows = await DatabaseHelper.instance.deleteBudget(id);
    }

    if (!mounted) return;

    if (deletedRows > 0) {
      // Refresh the reminder only when an expense is deleted.
      if (type == 'Expense') {
        try {
          await ExpenseReminderService.refreshSchedule();
        } catch (e) {
          debugPrint('Failed to refresh expense reminder: $e');
        }
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transaction deleted')));
    }
  }
}
