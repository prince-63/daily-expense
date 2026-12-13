import 'package:expense_tracker/components/load_error.dart';
import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/components/ui_config/app_button_config.dart';
import 'package:expense_tracker/db/app_db.dart';
import 'package:expense_tracker/model/expense_category.dart';
import 'package:expense_tracker/screens/expense_categories/empty_expense_categories.dart';
import 'package:expense_tracker/screens/expense_categories/expense_category_dialog.dart';
import 'package:expense_tracker/screens/expense_categories/expense_category_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_logs/flutter_logs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

class ExpenseCategoriesScreen extends StatefulWidget {
  const ExpenseCategoriesScreen({super.key});

  @override
  State<ExpenseCategoriesScreen> createState() =>
      _ExpenseCategoriesScreenState();
}

class _ExpenseCategoriesScreenState extends State<ExpenseCategoriesScreen> {
  late Future<List<ExpenseCategory>> _categoriesFuture;
  final Set<int> _deletingIds = {};

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _fetchCategories();
  }

  Future<List<ExpenseCategory>> _fetchCategories() async {
    final rows = await AppDatabase.getAllExpenseCategories();
    return rows.map(ExpenseCategory.fromMap).toList(growable: false);
  }

  void _reload() {
    setState(() {
      _categoriesFuture = _fetchCategories();
    });
  }

  Future<void> _addCategory() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const ExpenseCategoryDialog(),
    );
    if (name == null || !mounted) {
      return;
    }

    try {
      await AppDatabase.insertExpenseCategory(name);
      if (!mounted) {
        return;
      }
      _reload();
      _showMessage('Category added.');
    } on DatabaseException catch (error) {
      if (mounted) {
        _showMessage('Could not add category: $error');
      }
    } on ArgumentError catch (error) {
      if (mounted) {
        _showMessage('Could not add category: $error');
      }
    }
  }

  Future<void> _deleteCategory(ExpenseCategory category) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText(
          'Delete category?',
          size: AppTextSize.large,
          fontWeight: FontWeight.w700,
        ),
        content: AppText(
          'Delete ${category.name}? Categories linked to existing expenses '
          'cannot be deleted.',
          size: AppTextSize.medium,
        ),
        actions: [
          AppButtonConfig.getSecondaryButton(
            label: 'Cancel',
            onPressed: () => Navigator.pop(context, false),
          ),
          AppButtonConfig.getPrimaryButton(
            label: 'Delete',
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) {
      return;
    }

    setState(() {
      _deletingIds.add(category.id);
    });
    try {
      final deleted = await AppDatabase.deleteExpenseCategory(category.id);
      if (!mounted) {
        return;
      }
      if (deleted) {
        _reload();
        _showMessage('Category deleted.');
      } else {
        _showMessage('This category no longer exists.');
        _reload();
      }
    } on DatabaseException catch (error) {
      if (mounted) {
        if (!kIsWeb &&
            (defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS)) {
          try {
            await FlutterLogs.logThis(
              tag: 'PaymentMethodsScreen',
              subTag: 'deletePaymentMethod',
              logMessage: 'DatabaseException',
              exception: error,
              level: LogLevel.ERROR,
            );
          } catch (loggingError) {
            debugPrint('Error logging DatabaseException: $loggingError');
          }
        } else {
          debugPrint('DatabaseException while deleting payment method: $error');
        }
        _showMessage(
          'Pls delete all associated expenses before deleting this payment method!',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _deletingIds.remove(category.id);
        });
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
                        'Organize your spending',
                        size: AppTextSize.small,
                      ),
                      SizedBox(height: 4),
                      AppText(
                        'Categories',
                        size: AppTextSize.extraLarge,
                        fontWeight: FontWeight.w700,
                      ),
                    ],
                  ),
                ),
                AppButtonConfig.getPrimaryButton(
                  label: 'Add category',
                  onPressed: _addCategory,
                  height: 40,
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<ExpenseCategory>>(
              future: _categoriesFuture,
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
                    message: 'Could not load categories',
                  );
                }

                final categories = snapshot.data ?? const <ExpenseCategory>[];
                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: [
                    AppText(
                      '${categories.length} ${categories.length == 1 ? 'category' : 'categories'}',
                      size: AppTextSize.small,
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(height: 14),
                    if (categories.isEmpty)
                      const EmptyExpenseCategories()
                    else
                      ...categories.map(
                        (category) => ExpenseCategoryTile(
                          category: category,
                          isDeleting: _deletingIds.contains(category.id),
                          onDelete: () => _deleteCategory(category),
                        ),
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
