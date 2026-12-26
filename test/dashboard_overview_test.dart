import 'package:expense_tracker/model/daily_expense.dart';
import 'package:expense_tracker/screens/dashboard/dashboard_overview.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2025, 3, 10);
  final expenses = [
    _expense(1, 5, DateTime(2025, 2, 27)),
    _expense(2, 11, DateTime(2025, 3, 3)),
    _expense(3, 3, DateTime(2025, 3, 4)),
    _expense(4, 7, DateTime(2025, 3, 10)),
    _expense(5, 100, DateTime(2025, 3, 11)),
  ];

  test('shows spending for the selected previous 7-day period', () {
    final overview = DashboardOverview.fromExpenses(
      expenses,
      now,
      weekOffset: -1,
    );

    expect(overview.weeklySpending, hasLength(7));
    expect(overview.weeklySpending.first.date, DateTime(2025, 2, 25));
    expect(overview.weeklySpending.last.date, DateTime(2025, 3, 3));
    expect(overview.weeklySpending[2].total, 5);
    expect(overview.weeklySpending.last.total, 11);
    expect(overview.weekTotal, 16);
  });

  test('keeps the default 7-day period ending today', () {
    final overview = DashboardOverview.fromExpenses(expenses, now);

    expect(overview.weeklySpending.first.date, DateTime(2025, 3, 4));
    expect(overview.weeklySpending.last.date, DateTime(2025, 3, 10));
    expect(overview.weekTotal, 10);
  });
}

DailyExpense _expense(int id, double price, DateTime date) => DailyExpense(
  id: id,
  price: price,
  paymentMethod: 'CASH',
  category: 'FOOD',
  transactionDate: date,
);
