import 'package:expense_tracker/components/load_error.dart';
import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/components/ui_config/app_button_config.dart';
import 'package:expense_tracker/db/app_db.dart';
import 'package:expense_tracker/model/daily_expense.dart';
import 'package:expense_tracker/screens/expense/add_expense_dialog.dart';
import 'package:expense_tracker/screens/expense/empty_expenses.dart';
import 'package:expense_tracker/screens/expense/expense_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  late Future<List<DailyExpense>> _expensesFuture;

  @override
  void initState() {
    super.initState();
    _expensesFuture = _fetchExpenses();
  }

  Future<List<DailyExpense>> _fetchExpenses() async {
    final rows = await AppDatabase.getAllExpenses();
    return rows.map(DailyExpense.fromMap).toList(growable: false);
  }

  void _reload() {
    setState(() {
      _expensesFuture = _fetchExpenses();
    });
  }

  Future<void> _addExpense() async {
    final expense = await showDialog<ExpenseInput>(
      context: context,
      builder: (context) => const AddExpenseDialog(),
    );
    if (expense == null || !mounted) {
      return;
    }

    try {
      await AppDatabase.insertDailyExpense(
        price: expense.price,
        paymentMethodId: expense.paymentMethodId,
        categoryId: expense.categoryId,
        note: expense.note,
        transactionDate: expense.transactionDate,
      );
      if (!mounted) {
        return;
      }
      _reload();
      _showMessage('Expense added.');
    } on DatabaseException catch (error) {
      if (mounted) {
        _showMessage('Could not add expense: $error');
      }
    } on ArgumentError catch (error) {
      if (mounted) {
        _showMessage('Could not add expense: $error');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppText(
            message,
            size: AppTextSize.medium,
            color: Colors.white,
          ),
          backgroundColor: Colors.black,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 16, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'Keep track of your spending',
                        size: AppTextSize.small,
                      ),
                      SizedBox(height: 4),
                      AppText(
                        'Expenses',
                        size: AppTextSize.extraLarge,
                        fontWeight: FontWeight.w700,
                      ),
                    ],
                  ),
                ),
                AppButtonConfig.getPrimaryButton(
                  label: 'Add expense',
                  onPressed: _addExpense,
                  height: 40,
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<DailyExpense>>(
              future: _expensesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  );
                }
                if (snapshot.hasError) {
                  return LoadError(
                    error: snapshot.error!,
                    onRetry: _reload,
                    message: 'Could not load expenses',
                  );
                }

                final expenses = snapshot.data ?? const <DailyExpense>[];
                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: [
                    AppText(
                      '${expenses.length} ${expenses.length == 1 ? 'expense' : 'expenses'}',
                      size: AppTextSize.small,
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(height: 14),
                    if (expenses.isEmpty)
                      const EmptyExpenses()
                    else
                      ...expenses.map(
                        (expense) => ExpenseTile(expense: expense),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
