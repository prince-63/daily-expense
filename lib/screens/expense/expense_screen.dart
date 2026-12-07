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
  final Set<int> _selectedExpenseIds = {};

  bool get _isSelectionMode => _selectedExpenseIds.isNotEmpty;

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

  Future<void> _editExpense(DailyExpense existingExpense) async {
    final expense = await showDialog<ExpenseInput>(
      context: context,
      builder: (context) => AddExpenseDialog(expense: existingExpense),
    );
    if (expense == null || !mounted) return;

    try {
      await AppDatabase.updateDailyExpense(
        id: existingExpense.id,
        price: expense.price,
        paymentMethodId: expense.paymentMethodId,
        categoryId: expense.categoryId,
        note: expense.note,
        transactionDate: expense.transactionDate,
      );
      if (!mounted) return;
      setState(_selectedExpenseIds.clear);
      _reload();
      _showMessage('Expense updated.');
    } on DatabaseException catch (error) {
      if (mounted) _showMessage('Could not update expense: $error');
    } on ArgumentError catch (error) {
      if (mounted) _showMessage('Could not update expense: $error');
    }
  }

  Future<void> _deleteSelectedExpenses() async {
    final selectedIds = _selectedExpenseIds.toList(growable: false);
    if (selectedIds.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete ${selectedIds.length} '
          '${selectedIds.length == 1 ? 'expense' : 'expenses'}?',
        ),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final deletedCount = await AppDatabase.deleteDailyExpenses(selectedIds);
      if (!mounted) return;
      setState(_selectedExpenseIds.clear);
      _reload();
      _showMessage(
        '$deletedCount ${deletedCount == 1 ? 'expense' : 'expenses'} deleted.',
      );
    } on DatabaseException catch (error) {
      if (mounted) _showMessage('Could not delete expenses: $error');
    }
  }

  void _toggleSelection(int expenseId) {
    setState(() {
      if (!_selectedExpenseIds.add(expenseId)) {
        _selectedExpenseIds.remove(expenseId);
      }
    });
  }

  void _selectAll(List<DailyExpense> expenses) {
    setState(() {
      _selectedExpenseIds
        ..clear()
        ..addAll(expenses.map((expense) => expense.id));
    });
  }

  void _clearSelection() {
    setState(_selectedExpenseIds.clear);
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
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            _isSelectionMode
                                ? '${_selectedExpenseIds.length} selected'
                                : 'Keep track of your spending',
                            size: AppTextSize.small,
                          ),
                          const SizedBox(height: 4),
                          const AppText(
                            'Expenses',
                            size: AppTextSize.extraLarge,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
                    if (!_isSelectionMode)
                      AppButtonConfig.getPrimaryButton(
                        label: 'Add expense',
                        onPressed: _addExpense,
                        height: 40,
                      )
                    else ...[
                      if (_selectedExpenseIds.length < expenses.length)
                        IconButton(
                          tooltip: 'Select all',
                          onPressed: () => _selectAll(expenses),
                          icon: const Icon(Icons.select_all),
                        ),
                      if (_selectedExpenseIds.length == 1)
                        IconButton(
                          tooltip: 'Edit selected expense',
                          onPressed: () {
                            final selectedId = _selectedExpenseIds.first;
                            final expense = expenses.firstWhere(
                              (item) => item.id == selectedId,
                            );
                            _editExpense(expense);
                          },
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      IconButton(
                        tooltip: 'Delete selected expenses',
                        onPressed: _deleteSelectedExpenses,
                        icon: const Icon(Icons.delete_outline),
                      ),
                      IconButton(
                        tooltip: 'Cancel selection',
                        onPressed: _clearSelection,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: [
                    AppText(
                      '${expenses.length} ${expenses.length == 1 ? 'expense' : 'expenses'}',
                      size: AppTextSize.small,
                      fontWeight: FontWeight.w600,
                    ),
                    if (_isSelectionMode)
                      const AppText(
                        'Tap to select or deselect expenses.',
                        size: AppTextSize.small,
                      ),
                    const SizedBox(height: 14),
                    if (expenses.isEmpty)
                      const EmptyExpenses()
                    else
                      ...expenses.map(
                        (expense) => ExpenseTile(
                          expense: expense,
                          isSelectionMode: _isSelectionMode,
                          isSelected: _selectedExpenseIds.contains(expense.id),
                          onLongPress: () => _toggleSelection(expense.id),
                          onTap: () {
                            if (_isSelectionMode) {
                              _toggleSelection(expense.id);
                            } else {
                              _editExpense(expense);
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
