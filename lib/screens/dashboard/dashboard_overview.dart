import 'package:expense_tracker/model/category_spending.dart';
import 'package:expense_tracker/model/daily_expense.dart';
import 'package:expense_tracker/model/daily_spending.dart';

class DashboardOverview {
  const DashboardOverview({
    required this.allExpenses,
    required this.todayExpenses,
    required this.monthExpenses,
    required this.recentExpenses,
    required this.weeklySpending,
    required this.categorySpending,
  });

  factory DashboardOverview.fromExpenses(
    List<DailyExpense> expenses,
    DateTime now, {
    int weekOffset = 0,
  }) {
    final todayExpenses = expenses
        .where((expense) => _isSameDay(expense.transactionDate, now))
        .toList(growable: false);
    final monthExpenses = expenses
        .where(
          (expense) =>
              expense.transactionDate.year == now.year &&
              expense.transactionDate.month == now.month,
        )
        .toList(growable: false);

    final today = DateTime(now.year, now.month, now.day);
    final weekDays = List.generate(7, (index) {
      final date = today.add(Duration(days: weekOffset * 7 - 6 + index));
      final total = expenses
          .where((expense) => _isSameDay(expense.transactionDate, date))
          .fold<double>(0, (sum, expense) => sum + expense.price);
      return DailySpending(date: date, total: total);
    });

    final categoryTotals = <String, double>{};
    for (final expense in monthExpenses) {
      categoryTotals.update(
        expense.category,
        (total) => total + expense.price,
        ifAbsent: () => expense.price,
      );
    }
    final categorySpending =
        categoryTotals.entries
            .map((entry) => CategorySpending(entry.key, entry.value))
            .toList()
          ..sort((first, second) => second.total.compareTo(first.total));

    return DashboardOverview(
      allExpenses: expenses,
      todayExpenses: todayExpenses,
      monthExpenses: monthExpenses,
      recentExpenses: expenses.take(5).toList(growable: false),
      weeklySpending: weekDays,
      categorySpending: categorySpending.take(5).toList(growable: false),
    );
  }

  final List<DailyExpense> allExpenses;
  final List<DailyExpense> todayExpenses;
  final List<DailyExpense> monthExpenses;
  final List<DailyExpense> recentExpenses;
  final List<DailySpending> weeklySpending;
  final List<CategorySpending> categorySpending;

  double get todayTotal =>
      todayExpenses.fold<double>(0, (sum, expense) => sum + expense.price);

  double get monthTotal =>
      monthExpenses.fold<double>(0, (sum, expense) => sum + expense.price);

  double get allTimeTotal =>
      allExpenses.fold<double>(0, (sum, expense) => sum + expense.price);

  double get weekTotal =>
      weeklySpending.fold<double>(0, (sum, day) => sum + day.total);
}

bool _isSameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;
