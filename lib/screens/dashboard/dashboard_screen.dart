import 'package:expense_tracker/components/load_error.dart';
import 'package:expense_tracker/components/logo.dart';
import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/db/app_db.dart';
import 'package:expense_tracker/model/daily_expense.dart';
import 'package:expense_tracker/model/daily_spending.dart';
import 'package:expense_tracker/services/expense_data_transfer.dart';
import 'package:expense_tracker/screens/dashboard/category_spending_tile.dart';
import 'package:expense_tracker/screens/dashboard/dashboard_overview.dart';
import 'package:expense_tracker/screens/dashboard/info_card.dart';
import 'package:expense_tracker/screens/dashboard/section_heading.dart';
import 'package:expense_tracker/screens/dashboard/summary_card.dart';
import 'package:expense_tracker/screens/dashboard/total_spending_card.dart';
import 'package:expense_tracker/screens/dashboard/weekly_spending_chart.dart';
import 'package:expense_tracker/screens/expense/empty_expenses.dart';
import 'package:expense_tracker/screens/expense/expense_tile.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

enum _DashboardDataAction { import, export, clear }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<DailyExpense>> _expensesFuture;
  bool _isProcessingData = false;
  int _selectedWeekOffset = 0;

  @override
  void initState() {
    super.initState();
    _expensesFuture = _fetchExpenses();
  }

  Future<List<DailyExpense>> _fetchExpenses() async {
    final rows = await AppDatabase.getAllExpenses();
    return rows.map(DailyExpense.fromMap).toList(growable: false);
  }

  Future<void> _refresh() async {
    final future = _fetchExpenses();
    setState(() {
      _expensesFuture = future;
    });
    await future;
  }

  void _retry() {
    setState(() {
      _expensesFuture = _fetchExpenses();
    });
  }

  Future<void> _importData() async {
    await _runDataOperation(() async {
      final files = await FilePicker.pickFiles(
        dialogTitle: 'Select an expense workbook',
        type: FileType.custom,
        allowedExtensions: const ['xlsx'],
      );
      if (files.isEmpty) return;

      final file = files.first;
      if (file.extension?.toLowerCase() != 'xlsx') {
        throw const FormatException('Please select an .xlsx workbook.');
      }
      final importedCount = await ExpenseDataTransfer.importWorkbook(
        await file.readAsBytes(),
      );
      await _refresh();
      if (mounted) {
        _showMessage('$importedCount expenses imported successfully.');
      }
    });
  }

  Future<void> _exportData() async {
    await _runDataOperation(() async {
      final bytes = await ExpenseDataTransfer.exportWorkbook();
      final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
      final location = isIOS
          ? await FileSaver.instance.saveFile(
              name: 'daily_expense_tracker_backup',
              bytes: bytes,
              fileExtension: 'xlsx',
              mimeType: MimeType.microsoftExcel,
            )
          : await FileSaver.instance.saveToDownloads(
              name: 'daily_expense_tracker_backup',
              bytes: bytes,
              fileExtension: 'xlsx',
              mimeType: MimeType.microsoftExcel,
            );
      if (location == null) {
        throw StateError('The workbook could not be saved.');
      }
      if (!mounted) return;
      _showMessage(
        isIOS
            ? 'Workbook saved to the app Documents folder.'
            : 'Workbook saved to Downloads.',
      );
    });
  }

  Future<void> _confirmClearData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This permanently deletes all expenses and custom methods and '
          'categories. Default methods and categories will be restored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await _runDataOperation(() async {
      await AppDatabase.clearAllData();
      await _refresh();
      if (mounted) _showMessage('All data cleared.');
    });
  }

  Future<void> _runDataOperation(Future<void> Function() operation) async {
    if (_isProcessingData) return;
    setState(() => _isProcessingData = true);
    try {
      await operation();
    } catch (error) {
      if (mounted) _showMessage('Data operation failed: $error');
    } finally {
      if (mounted) setState(() => _isProcessingData = false);
    }
  }

  String _weekTitle(List<DailySpending> days, int weekOffset) {
    if (weekOffset == 0 || days.isEmpty) return 'Last 7 days';

    final first = days.first.date;
    final last = days.last.date;
    String formatDate(DateTime date) =>
        '${date.month}/${date.day}/${date.year}';

    return '${formatDate(first)} - ${formatDate(last)}';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleDataAction(_DashboardDataAction action) async {
    switch (action) {
      case _DashboardDataAction.import:
        await _importData();
      case _DashboardDataAction.export:
        await _exportData();
      case _DashboardDataAction.clear:
        await _confirmClearData();
    }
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
              onRetry: _retry,
              message: 'Could not load dashboard',
            );
          }

          final expenses = snapshot.data ?? const <DailyExpense>[];
          final overview = DashboardOverview.fromExpenses(
            expenses,
            DateTime.now(),
            weekOffset: _selectedWeekOffset,
          );
          return RefreshIndicator(
            color: Colors.black,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText('Your overview', size: AppTextSize.medium),
                          SizedBox(height: 4),
                          AppText(
                            'Dashboard',
                            size: AppTextSize.extraLarge,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
                    if (_isProcessingData)
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 2,
                        ),
                      )
                    else
                      PopupMenuButton<_DashboardDataAction>(
                        tooltip: 'Data options',
                        onSelected: _handleDataAction,
                        child: const DailyExpenseLogo(iconSize: 44),
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: _DashboardDataAction.import,
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.file_upload_outlined),
                              title: Text('Import Excel'),
                            ),
                          ),
                          PopupMenuItem(
                            value: _DashboardDataAction.export,
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.file_download_outlined),
                              title: Text('Export Excel'),
                            ),
                          ),
                          PopupMenuItem(
                            value: _DashboardDataAction.clear,
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.delete_outline),
                              title: Text('Clear all data'),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                TotalSpendingCard(
                  total: overview.allTimeTotal,
                  expenseCount: expenses.length,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        title: 'Today',
                        value: formatMoney(overview.todayTotal),
                        caption: '${overview.todayExpenses.length} expenses',
                        icon: Icons.today_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        title: 'This month',
                        value: formatMoney(overview.monthTotal),
                        caption: '${overview.monthExpenses.length} expenses',
                        icon: Icons.calendar_month_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        _weekTitle(
                          overview.weeklySpending,
                          _selectedWeekOffset,
                        ),
                        size: AppTextSize.large,
                        fontWeight: FontWeight.w700,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppText(
                      formatMoney(overview.weekTotal),
                      size: AppTextSize.small,
                      fontWeight: FontWeight.w600,
                    ),
                    IconButton(
                      tooltip: 'Previous 7 days',
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        setState(() => _selectedWeekOffset--);
                      },
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      tooltip: 'Next 7 days',
                      visualDensity: VisualDensity.compact,
                      onPressed: _selectedWeekOffset < 0
                          ? () {
                              setState(() => _selectedWeekOffset++);
                            }
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                WeeklySpendingChart(days: overview.weeklySpending),
                const SizedBox(height: 28),
                const SectionHeading(title: 'Top categories this month'),
                const SizedBox(height: 14),
                if (overview.categorySpending.isEmpty)
                  const InfoCard(
                    message:
                        'Category spending will appear once you add expenses.',
                  )
                else
                  ...overview.categorySpending.map(
                    (entry) => CategorySpendingTile(
                      spending: entry,
                      maximum: overview.categorySpending.first.total,
                    ),
                  ),
                const SizedBox(height: 28),
                SectionHeading(
                  title: 'Recent expenses',
                  trailing:
                      '${overview.recentExpenses.length} of ${expenses.length}',
                ),
                const SizedBox(height: 14),
                if (expenses.isEmpty)
                  const EmptyExpenses()
                else
                  ...overview.recentExpenses.map(
                    (expense) => ExpenseTile(expense: expense),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
