import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:expense_tracker/db/app_db.dart';

class ParsedExpenseWorkbook {
  const ParsedExpenseWorkbook({
    required this.paymentMethods,
    required this.expenseCategories,
    required this.expenses,
  });

  final List<Map<String, Object?>> paymentMethods;
  final List<Map<String, Object?>> expenseCategories;
  final List<Map<String, Object?>> expenses;
}

class ExpenseDataTransfer {
  ExpenseDataTransfer._();

  static Future<Uint8List> exportWorkbook() async {
    final expenses = await AppDatabase.getAllExpenses();
    final paymentMethods = await AppDatabase.getAllPaymentMethods();
    final categories = await AppDatabase.getAllExpenseCategories();

    final workbook = Excel.createExcel();
    workbook.rename('Sheet1', 'Expenses');
    final expenseSheet = workbook['Expenses'];
    expenseSheet.appendRow([
      TextCellValue('Transaction Date'),
      TextCellValue('Amount'),
      TextCellValue('Payment Method'),
      TextCellValue('Category'),
      TextCellValue('Note'),
      TextCellValue('Created At'),
      TextCellValue('Updated At'),
    ]);
    for (final expense in expenses) {
      expenseSheet.appendRow([
        TextCellValue(expense['transaction_date'] as String),
        DoubleCellValue((expense['price'] as num).toDouble()),
        TextCellValue(expense['payment_method'] as String),
        TextCellValue(expense['category'] as String),
        TextCellValue(expense['note'] as String? ?? ''),
        TextCellValue(expense['created_at'] as String),
        TextCellValue(expense['updated_at'] as String),
      ]);
    }

    final paymentSheet = workbook['Payment Methods'];
    paymentSheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('Is Active'),
    ]);
    for (final method in paymentMethods) {
      paymentSheet.appendRow([
        TextCellValue(method['name'] as String),
        BoolCellValue(method['is_active'] as bool),
      ]);
    }

    final categorySheet = workbook['Categories'];
    categorySheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('Is Active'),
    ]);
    for (final category in categories) {
      categorySheet.appendRow([
        TextCellValue(category['name'] as String),
        BoolCellValue(category['is_active'] as bool),
      ]);
    }

    final bytes = workbook.encode();
    if (bytes == null) {
      throw StateError('Could not encode the expense workbook.');
    }
    return Uint8List.fromList(bytes);
  }

  static ParsedExpenseWorkbook parseWorkbook(List<int> bytes) {
    final workbook = Excel.decodeBytes(bytes);
    final expensesSheet = _findSheet(workbook, 'Expenses');
    final paymentSheet = _findSheet(workbook, 'Payment Methods');
    final categorySheet = _findSheet(workbook, 'Categories');

    return ParsedExpenseWorkbook(
      paymentMethods: _parseNamedItems(paymentSheet, 'Payment Methods'),
      expenseCategories: _parseNamedItems(categorySheet, 'Categories'),
      expenses: _parseExpenses(expensesSheet),
    );
  }

  static Future<int> importWorkbook(List<int> bytes) {
    final parsed = parseWorkbook(bytes);
    return AppDatabase.importData(
      paymentMethods: parsed.paymentMethods,
      expenseCategories: parsed.expenseCategories,
      expenses: parsed.expenses,
    );
  }

  static Sheet _findSheet(Excel workbook, String name) {
    for (final entry in workbook.tables.entries) {
      if (entry.key.toLowerCase() == name.toLowerCase()) {
        return entry.value;
      }
    }
    throw FormatException('The workbook is missing the "$name" sheet.');
  }

  static List<Map<String, Object?>> _parseNamedItems(
    Sheet sheet,
    String sheetName,
  ) {
    final columns = _readColumns(sheet, sheetName, {
      'name',
      'is active',
    });
    final results = <Map<String, Object?>>[];
    for (var index = 1; index < sheet.rows.length; index++) {
      final row = sheet.rows[index];
      if (_isEmptyRow(row)) continue;
      final name = _requiredText(row, columns['name']!, sheetName, index);
      results.add({
        'name': name,
        'is_active': _readBool(
          _cellAt(row, columns['is active']!),
          sheetName,
          index,
        ),
      });
    }
    return results;
  }

  static List<Map<String, Object?>> _parseExpenses(Sheet sheet) {
    const requiredColumns = {
      'transaction date',
      'amount',
      'payment method',
      'category',
      'note',
      'created at',
      'updated at',
    };
    final columns = _readColumns(sheet, 'Expenses', requiredColumns);
    final results = <Map<String, Object?>>[];
    for (var index = 1; index < sheet.rows.length; index++) {
      final row = sheet.rows[index];
      if (_isEmptyRow(row)) continue;

      final dateText = _requiredText(
        row,
        columns['transaction date']!,
        'Expenses',
        index,
      );
      final date = DateTime.tryParse(dateText);
      if (date == null) {
        throw FormatException(
          'Invalid transaction date in Expenses row ${index + 1}.',
        );
      }

      final paymentMethod = _requiredText(
        row,
        columns['payment method']!,
        'Expenses',
        index,
      );
      final category = _requiredText(
        row,
        columns['category']!,
        'Expenses',
        index,
      );
      final amount = _readNumber(
        _cellAt(row, columns['amount']!),
        'Expenses',
        index,
      );
      final note = _cellText(_cellAt(row, columns['note']!)).trim();
      final createdAt = _optionalTimestamp(
        _cellAt(row, columns['created at']!),
        'Created At',
        index,
      );
      final updatedAt = _optionalTimestamp(
        _cellAt(row, columns['updated at']!),
        'Updated At',
        index,
      );

      results.add({
        'transaction_date': _formatDate(date),
        'price': amount,
        'payment_method': paymentMethod,
        'category': category,
        'note': note.isEmpty ? null : note,
        'created_at': createdAt,
        'updated_at': updatedAt,
      });
    }
    return results;
  }

  static Map<String, int> _readColumns(
    Sheet sheet,
    String sheetName,
    Set<String> requiredHeaders,
  ) {
    final rows = sheet.rows;
    if (rows.isEmpty) {
      throw FormatException('The "$sheetName" sheet is empty.');
    }
    final columns = <String, int>{};
    for (var index = 0; index < rows.first.length; index++) {
      final header = _cellText(rows.first[index])
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'[\s_]+'), ' ');
      if (header.isEmpty) continue;
      if (columns.containsKey(header)) {
        throw FormatException(
          'The "$sheetName" sheet has a duplicate "$header" column.',
        );
      }
      columns[header] = index;
    }
    final missing = requiredHeaders
        .where((header) => !columns.containsKey(header))
        .toList();
    if (missing.isNotEmpty) {
      throw FormatException(
        'The "$sheetName" sheet is missing required columns: ${missing.join(', ')}.',
      );
    }
    return columns;
  }

  static String _requiredText(
    List<Data?> row,
    int column,
    String sheetName,
    int rowIndex,
  ) {
    final value = _cellText(_cellAt(row, column)).trim();
    if (value.isEmpty) {
      throw FormatException(
        'Missing required value in $sheetName row ${rowIndex + 1}.',
      );
    }
    return value;
  }

  static double _readNumber(Data? cell, String sheetName, int rowIndex) {
    final value = cell?.value;
    final number = switch (value) {
      IntCellValue(:final value) => value.toDouble(),
      DoubleCellValue(:final value) => value,
      TextCellValue() => double.tryParse(_cellText(cell).trim()),
      _ => null,
    };
    if (number == null || !number.isFinite) {
      throw FormatException(
        'Invalid amount in $sheetName row ${rowIndex + 1}.',
      );
    }
    return number;
  }

  static bool _readBool(Data? cell, String sheetName, int rowIndex) {
    final value = cell?.value;
    if (value is BoolCellValue) return value.value;
    final text = _cellText(cell).trim().toLowerCase();
    if (text == 'true' || text == '1') return true;
    if (text == 'false' || text == '0') return false;
    throw FormatException(
      'Invalid Is Active value in $sheetName row ${rowIndex + 1}.',
    );
  }

  static String? _optionalTimestamp(
    Data? cell,
    String columnName,
    int rowIndex,
  ) {
    final value = _cellText(cell).trim();
    if (value.isEmpty) return null;
    if (DateTime.tryParse(value) == null) {
      throw FormatException(
        'Invalid $columnName timestamp in Expenses row ${rowIndex + 1}.',
      );
    }
    return value;
  }

  static String _cellText(Data? cell) {
    final value = cell?.value;
    return switch (value) {
      null => '',
      TextCellValue(:final value) => value.text ?? '',
      IntCellValue(:final value) => value.toString(),
      DoubleCellValue(:final value) => value.toString(),
      BoolCellValue(:final value) => value.toString(),
      DateCellValue(:final year, :final month, :final day) =>
        DateTime(year, month, day).toIso8601String(),
      DateTimeCellValue(
        :final year,
        :final month,
        :final day,
        :final hour,
        :final minute,
        :final second,
      ) =>
        DateTime(year, month, day, hour, minute, second).toIso8601String(),
      TimeCellValue() => value.toString(),
      FormulaCellValue() => throw const FormatException(
        'Formula cells are not supported in import workbooks.',
      ),
    };
  }

  static bool _isEmptyRow(List<Data?> row) =>
      row.every((cell) => _cellText(cell).trim().isEmpty);

  static Data? _cellAt(List<Data?> row, int column) =>
      column < row.length ? row[column] : null;

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
