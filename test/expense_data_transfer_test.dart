import 'package:excel/excel.dart';
import 'package:expense_tracker/services/expense_data_transfer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses exported workbook sheets and expense values', () {
    final parsed = ExpenseDataTransfer.parseWorkbook(
      _createWorkbook(amount: DoubleCellValue(12.5)).encode()!,
    );

    expect(parsed.paymentMethods, [
      {'name': 'CASH', 'is_active': true},
    ]);
    expect(parsed.expenseCategories, [
      {'name': 'FOOD', 'is_active': true},
    ]);
    expect(parsed.expenses, [
      {
        'transaction_date': '2025-03-04',
        'price': 12.5,
        'payment_method': 'CASH',
        'category': 'FOOD',
        'note': 'Lunch',
        'created_at': '2025-03-04 10:30:00',
        'updated_at': '2025-03-04 10:30:00',
      },
    ]);
  });

  test('rejects invalid expense amounts', () {
    final bytes = _createWorkbook(amount: TextCellValue('not a number'))
        .encode()!;

    expect(
      () => ExpenseDataTransfer.parseWorkbook(bytes),
      throwsFormatException,
    );
  });
}

Excel _createWorkbook({required CellValue amount}) {
  final workbook = Excel.createExcel();
  workbook.rename('Sheet1', 'Expenses');
  workbook['Expenses'].appendRow([
    TextCellValue('Transaction Date'),
    TextCellValue('Amount'),
    TextCellValue('Payment Method'),
    TextCellValue('Category'),
    TextCellValue('Note'),
    TextCellValue('Created At'),
    TextCellValue('Updated At'),
  ]);
  workbook['Expenses'].appendRow([
    TextCellValue('2025-03-04'),
    amount,
    TextCellValue('CASH'),
    TextCellValue('FOOD'),
    TextCellValue('Lunch'),
    TextCellValue('2025-03-04 10:30:00'),
    TextCellValue('2025-03-04 10:30:00'),
  ]);
  workbook['Payment Methods'].appendRow([
    TextCellValue('Name'),
    TextCellValue('Is Active'),
  ]);
  workbook['Payment Methods'].appendRow([
    TextCellValue('CASH'),
    BoolCellValue(true),
  ]);
  workbook['Categories'].appendRow([
    TextCellValue('Name'),
    TextCellValue('Is Active'),
  ]);
  workbook['Categories'].appendRow([
    TextCellValue('FOOD'),
    BoolCellValue(true),
  ]);
  return workbook;
}
