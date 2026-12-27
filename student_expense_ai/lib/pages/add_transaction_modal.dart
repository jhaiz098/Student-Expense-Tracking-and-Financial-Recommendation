import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../services/expense_reminder_service.dart';
import '../services/expense_checkin_notification_service.dart';
import '../database/database_helper.dart';
import 'package:student_expense_ai/models/category.dart';

const Color _primaryPurple = Color(0xFF5B45B5);
const Color _darkPurple = Color(0xFFB9A8FF);
const Color _expenseRed = Color(0xFFE05252);
const Color _incomeGreen = Color(0xFF159A75);

Future<bool?> showAddModal(
  BuildContext context, {
  Map<String, dynamic>? transaction,
}) {
  return Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => AddModalPage(transaction: transaction)),
  );
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawText = newValue.text.replaceAll(',', '');

    if (rawText.isEmpty) {
      return newValue.copyWith(
        text: '',
        selection: const TextSelection.collapsed(offset: 0),
      );
    }

    if (!RegExp(r'^\d*\.?\d{0,2}$').hasMatch(rawText)) {
      return oldValue;
    }

    final decimalIndex = rawText.indexOf('.');
    final integerPart = decimalIndex == -1
        ? rawText
        : rawText.substring(0, decimalIndex);

    final decimalPart = decimalIndex == -1
        ? ''
        : rawText.substring(decimalIndex);

    final formattedInteger = integerPart.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    final formattedText = '$formattedInteger$decimalPart';

    final oldCursor = newValue.selection.baseOffset.clamp(
      0,
      newValue.text.length,
    );

    final charactersBeforeCursor = newValue.text
        .substring(0, oldCursor)
        .replaceAll(',', '')
        .length;

    int newCursor = 0;
    int countedCharacters = 0;

    while (newCursor < formattedText.length &&
        countedCharacters < charactersBeforeCursor) {
      if (formattedText[newCursor] != ',') {
        countedCharacters++;
      }
      newCursor++;
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
  }
}

class AddModalPage extends StatefulWidget {
  final Map<String, dynamic>? transaction;

  const AddModalPage({super.key, this.transaction});

  @override
  State<AddModalPage> createState() => _AddModalPageState();
}

class _AddModalPageState extends State<AddModalPage> {
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  String homePeriod = 'Monthly';
  double periodBudget = 0;
  double periodExpenses = 0;
  bool isLoadingPeriodSummary = false;

  String selectedType = 'Budget';
  Category? selectedCategory;
  List<Category> categories = [];

  bool isSaving = false;
  bool isLoadingCategories = false;
  bool categoriesLoaded = false;
  Future<List<Category>>? _categoriesFuture;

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

  Color get _subtle =>
      _isDark ? const Color(0xFF928BA8) : const Color(0xFF8B8798);

  Color get _surface =>
      _isDark ? const Color(0xFF2A2538) : const Color(0xFFFAFAFD);

  Color get _softPurple =>
      _isDark ? const Color(0xFF302844) : const Color(0xFFF6F4FC);

  Color get _accent => _isDark ? _darkPurple : _primaryPurple;

  @override
  void initState() {
    super.initState();
    initializeTransaction();
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> initializeTransaction() async {
    if (widget.transaction != null) {
      selectedType = widget.transaction!['type']?.toString() ?? 'Budget';

      final rawAmount = widget.transaction!['amount'];
      final amount = rawAmount is num ? rawAmount.toDouble() : 0.0;

      amountController.text = NumberFormat('#,##0.00').format(amount);
      noteController.text = widget.transaction!['note']?.toString() ?? '';
    }

    // Start loading categories immediately, even if Budget is selected.
    final data = await loadCategories();

    if (!mounted) return;

    if (selectedType == 'Expense' && widget.transaction != null) {
      final categoryId = widget.transaction!['categoryId'];

      Category? match;

      for (final category in data) {
        if (category.id == categoryId) {
          match = category;
          break;
        }
      }

      setState(() {
        selectedCategory = match;
      });
    }

    await loadPeriodBudgetSummary();
  }

  Future<List<Category>> loadCategories() async {
    // Return cached categories instead of querying the database again.
    if (categoriesLoaded) {
      return categories;
    }

    // Reuse the same pending request if categories are already loading.
    if (_categoriesFuture != null) {
      return _categoriesFuture!;
    }

    if (mounted) {
      setState(() {
        isLoadingCategories = true;
      });
    }

    _categoriesFuture = DatabaseHelper.instance.getExpenseCategories();

    try {
      final data = await _categoriesFuture!;

      if (mounted) {
        setState(() {
          categories = data;
          categoriesLoaded = true;
          isLoadingCategories = false;
        });
      }

      return data;
    } catch (e) {
      debugPrint('Failed to load expense categories: $e');

      _categoriesFuture = null;

      if (mounted) {
        setState(() {
          isLoadingCategories = false;
        });
      }

      return [];
    }
  }

  Future<void> changeType(String type) async {
    if (selectedType == type || isSaving) return;

    setState(() {
      selectedType = type;
      selectedCategory = null;
    });

    if (type == 'Expense') {
      if (!categoriesLoaded) {
        await loadCategories();
      }

      await loadPeriodBudgetSummary();
    }
  }

  DateTime _getPeriodStart(String period, DateTime now) {
    switch (period) {
      case 'Daily':
        return DateTime(now.year, now.month, now.day);

      case 'Weekly':
        final today = DateTime(now.year, now.month, now.day);
        return today.subtract(Duration(days: today.weekday - 1));

      case 'Monthly':
      default:
        return DateTime(now.year, now.month, 1);
    }
  }

  DateTime _getPeriodEnd(String period, DateTime start) {
    switch (period) {
      case 'Daily':
        return start.add(const Duration(days: 1));

      case 'Weekly':
        return start.add(const Duration(days: 7));

      case 'Monthly':
      default:
        return DateTime(start.year, start.month + 1, 1);
    }
  }

  String get _periodLabel {
    switch (homePeriod) {
      case 'Daily':
        return 'Remaining today';
      case 'Weekly':
        return 'Remaining this week';
      default:
        return 'Remaining this month';
    }
  }

  Future<Map<String, dynamic>> getPeriodSummary() async {
    final db = DatabaseHelper.instance;

    final period = await db.getHomePeriod();
    final budgets = await db.getBudget();
    final expenses = await db.getExpenses();

    final now = DateTime.now();
    final start = _getPeriodStart(period, now);
    final end = _getPeriodEnd(period, start);

    double budgetTotal = 0;
    double expenseTotal = 0;

    for (final budget in budgets) {
      final date = DateTime.tryParse(budget['createdAt']?.toString() ?? '');

      if (date != null && !date.isBefore(start) && date.isBefore(end)) {
        budgetTotal += (budget['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    for (final expense in expenses) {
      final date = DateTime.tryParse(expense['createdAt']?.toString() ?? '');

      if (date == null || date.isBefore(start) || !date.isBefore(end)) {
        continue;
      }

      // Exclude the existing expense when editing it.
      if (widget.transaction != null &&
          widget.transaction!['type'] == 'Expense' &&
          expense['id'].toString() == widget.transaction!['id'].toString()) {
        continue;
      }

      expenseTotal += (expense['amount'] as num?)?.toDouble() ?? 0;
    }

    return {'period': period, 'budget': budgetTotal, 'expenses': expenseTotal};
  }

  Future<void> loadPeriodBudgetSummary() async {
    if (!mounted) return;

    setState(() {
      isLoadingPeriodSummary = true;
    });

    try {
      final summary = await getPeriodSummary();

      if (!mounted) return;

      setState(() {
        homePeriod = summary['period'];
        periodBudget = summary['budget'];
        periodExpenses = summary['expenses'];
        isLoadingPeriodSummary = false;
      });
    } catch (e) {
      debugPrint('Failed to load period budget summary: $e');

      if (!mounted) return;

      setState(() {
        isLoadingPeriodSummary = false;
      });
    }
  }

  Future<void> saveTransaction() async {
    if (isSaving) return;

    // A category is required for an expense, but not for a budget.
    if (amountController.text.trim().isEmpty ||
        (selectedType == 'Expense' && selectedCategory == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required fields'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final amount = double.tryParse(amountController.text.replaceAll(',', ''));

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      if (selectedType == 'Expense') {
        final summary = await getPeriodSummary();

        final selectedBudget = summary['budget'] as double;
        final currentExpenses = summary['expenses'] as double;
        final period = summary['period'] as String;

        if (selectedBudget <= 0) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Please add a budget for this $period period before recording an expense.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }

        final remainingBudget = selectedBudget - currentExpenses;
        final projectedExpenses = currentExpenses + amount;
        final projectedExcess = projectedExpenses - selectedBudget;

        if (projectedExpenses > selectedBudget) {
          if (!mounted) return;

          final shouldProceed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) {
              return AlertDialog(
                backgroundColor: _card,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: _border),
                ),
                title: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: _expenseRed),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Overspending Warning',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _text,
                        ),
                      ),
                    ),
                  ],
                ),
                content: Text(
                  'Your $period budget has ₱${selectedBudget.toStringAsFixed(2)}.\n\n'
                  'Your remaining budget is '
                  '₱${remainingBudget.toStringAsFixed(2)}.\n\n'
                  'This expense is ₱${amount.toStringAsFixed(2)}.\n\n'
                  'Recording this expense will result in '
                  '₱${projectedExcess.toStringAsFixed(2)} '
                  'of overspending for this $period period.\n\n'
                  'Do you want to continue?',
                  style: TextStyle(height: 1.5, color: _muted),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text('Cancel', style: TextStyle(color: _muted)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text(
                      'Proceed',
                      style: TextStyle(
                        color: _expenseRed,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              );
            },
          );

          if (shouldProceed != true) return;
        }
      }

      final createdAt = widget.transaction != null
          ? widget.transaction!['createdAt']
          : DateTime.now().toIso8601String();

      final Map<String, dynamic> data = {
        'amount': amount,
        'note': noteController.text.trim(),
        'createdAt': createdAt,
      };

      if (selectedType == 'Expense') {
        data['categoryId'] = selectedCategory!.id;
      }

      if (widget.transaction != null) {
        final oldType = widget.transaction!['type']?.toString() ?? 'Budget';
        final id = widget.transaction!['id'];

        if (oldType == selectedType) {
          if (selectedType == 'Expense') {
            await DatabaseHelper.instance.updateExpenses(id, data);
          } else {
            await DatabaseHelper.instance.updateBudget(id, data);
          }
        } else {
          if (oldType == 'Expense' && selectedType == 'Budget') {
            await DatabaseHelper.instance.deleteExpenses(id);
            await DatabaseHelper.instance.insertBudget(data);
          } else if (oldType == 'Budget' && selectedType == 'Expense') {
            await DatabaseHelper.instance.deleteBudget(id);
            await DatabaseHelper.instance.insertExpense(data);
          }
        }
      } else {
        if (selectedType == 'Expense') {
          await DatabaseHelper.instance.insertExpense(data);

          // Start/reset the recurring expense reminder after saving.
          try {
            await ExpenseCheckInNotificationService.scheduleAfterExpense();
          } catch (e) {
            debugPrint('Failed to schedule recurring expense reminder: $e');
          }
        } else {
          await DatabaseHelper.instance.insertBudget(data);
        }
      }

      // Refresh the daily expense reminder after saving.
      try {
        await ExpenseReminderService.refreshSchedule();
      } catch (e) {
        debugPrint('Failed to refresh expense reminder: $e');
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.transaction == null
                ? 'Added successfully'
                : 'Updated successfully',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (e, stackTrace) {
      debugPrint('Failed to save transaction: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save transaction. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.transaction != null;

    return Scaffold(
      backgroundColor: _background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          color: _muted,
          tooltip: 'Close',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Edit Transaction' : 'Add Transaction',
          style: TextStyle(
            color: _text,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          TextButton(
            onPressed: isSaving ? null : saveTransaction,
            child: Text(
              'Save',
              style: TextStyle(
                color: isSaving ? _subtle : _accent,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current period budget summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: _softPurple,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: _border),
                ),
                child: isLoadingPeriodSummary
                    ? Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _accent,
                          ),
                        ),
                      )
                    : Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            color: _accent,
                            size: 21,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _periodLabel,
                                  style: TextStyle(
                                    color: _muted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '₱${(periodBudget - periodExpenses).toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: periodExpenses > periodBudget
                                        ? _expenseRed
                                        : _text,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Spent',
                                style: TextStyle(color: _muted, fontSize: 10),
                              ),
                              Text(
                                '₱${periodExpenses.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: _text,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'of ₱${periodBudget.toStringAsFixed(2)}',
                                style: TextStyle(color: _muted, fontSize: 10),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 18),
              Text(
                'What do you want to add?',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: _text,
                ),
              ),
              const SizedBox(height: 14),

              // Keep both Expense and Budget flows.
              Row(
                children: [
                  Expanded(
                    child: _typeButton(
                      title: 'Expense',
                      icon: Icons.receipt_long_rounded,
                      type: 'Expense',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _typeButton(
                      title: 'Budget',
                      icon: Icons.account_balance_wallet_rounded,
                      type: 'Budget',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Amount field
              _fieldLabel('Amount'),
              const SizedBox(height: 7),
              Container(
                height: 58,
                decoration: _fieldDecoration(),
                child: TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [ThousandsSeparatorInputFormatter()],
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _text,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.payments_outlined,
                      color: selectedType == 'Expense'
                          ? _expenseRed
                          : _incomeGreen,
                      size: 21,
                    ),
                    prefixText: '₱ ',
                    prefixStyle: TextStyle(
                      color: selectedType == 'Expense'
                          ? _expenseRed
                          : _incomeGreen,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                    hintText: '0.00',
                    hintStyle: TextStyle(color: _subtle),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 17),
                  ),
                ),
              ),
              const SizedBox(height: 17),

              // Description field
              _fieldLabel('Note / Description'),
              const SizedBox(height: 7),
              Container(
                decoration: _fieldDecoration(),
                child: TextField(
                  controller: noteController,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(fontSize: 14, color: _text),
                  decoration: InputDecoration(
                    hintText: 'Enter details (optional)',
                    hintStyle: TextStyle(color: _subtle, fontSize: 13),
                    prefixIcon: Icon(
                      Icons.notes_rounded,
                      color: selectedType == 'Expense'
                          ? _expenseRed
                          : _incomeGreen,
                      size: 21,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.fromLTRB(0, 14, 12, 12),
                  ),
                ),
              ),

              // Show categories only for Expense.
              if (selectedType == 'Expense') ...[
                const SizedBox(height: 20),
                Row(
                  children: [
                    _fieldLabel('Category'),
                    const Spacer(),
                    if (selectedCategory != null)
                      Flexible(
                        child: Text(
                          selectedCategory!.name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                if (isLoadingCategories)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: _fieldDecoration(),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _accent,
                        ),
                      ),
                    ),
                  )
                else if (categories.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: _fieldDecoration(),
                    child: Text(
                      'No expense categories available',
                      style: TextStyle(color: _muted, fontSize: 13),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((category) {
                      final selected = selectedCategory?.id == category.id;

                      return ChoiceChip(
                        avatar: Icon(
                          category.icon,
                          size: 16,
                          color: selected ? Colors.white : _expenseRed,
                        ),
                        label: Text(category.name),
                        selected: selected,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : _text,
                        ),
                        selectedColor: _primaryPurple,
                        backgroundColor: _card,
                        side: BorderSide(
                          color: selected ? _primaryPurple : _border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                        visualDensity: const VisualDensity(
                          horizontal: -2,
                          vertical: -2,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        onSelected: (value) {
                          setState(() {
                            selectedCategory = value ? category : null;
                          });
                        },
                      );
                    }).toList(),
                  ),
              ],

              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : saveTransaction,
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded, size: 19),
                  label: Text(
                    isSaving
                        ? 'Saving...'
                        : isEditing
                        ? 'Save Changes'
                        : 'Save Transaction',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryPurple,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _isDark
                        ? const Color(0xFF393246)
                        : const Color(0xFFE5E3EB),
                    disabledForegroundColor: _isDark
                        ? const Color(0xFF928BA8)
                        : const Color(0xFF777386),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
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

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: _text),
    );
  }

  BoxDecoration _fieldDecoration() {
    return BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: _border),
    );
  }

  Widget _typeButton({
    required String title,
    required IconData icon,
    required String type,
  }) {
    final selected = selectedType == type;
    final typeColor = type == 'Expense' ? _expenseRed : _incomeGreen;

    return Material(
      color: selected ? _softPurple : _card,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => changeType(type),
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? _accent : _border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: selected
                      ? _primaryPurple
                      : typeColor.withValues(alpha: _isDark ? 0.15 : 0.09),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: selected ? Colors.white : typeColor,
                  size: 19,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: selected ? _accent : _text,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: _accent, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
