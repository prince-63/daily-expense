import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static const String _databaseName = 'daily_expense_tracker.db';
  static const int _databaseVersion = 1;

  static Future<Database>? _database;

  static Future<Database> get database => _database ??= _openDatabase();

  static Future<Database> _openDatabase() async {
    final databasesPath = await getDatabasesPath();
    return openDatabase(
      path.join(databasesPath, _databaseName),
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
    );
  }

  static Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE payment_methods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE COLLATE NOCASE
          CHECK (length(name) <= 50 AND length(trim(name)) > 0),
        is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))
      )
    ''');
    await db.execute('''
      CREATE TABLE expense_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE COLLATE NOCASE
          CHECK (length(name) <= 100 AND length(trim(name)) > 0),
        is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))
      )
    ''');
    await db.execute('''
      CREATE TABLE daily_expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        price NUMERIC NOT NULL
          CHECK (
            price > 0
            AND price < 10000000000
            AND price = ROUND(price, 2)
          ),
        payment_method_id INTEGER NOT NULL
          REFERENCES payment_methods(id),
        category_id INTEGER NOT NULL
          REFERENCES expense_categories(id),
        note TEXT CHECK (note IS NULL OR length(note) <= 100),
        transaction_date TEXT NOT NULL DEFAULT CURRENT_DATE,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    final batch = db.batch();
    for (final name in _defaultPaymentMethods) {
      batch.insert('payment_methods', {
        'name': name,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    for (final name in _defaultExpenseCategories) {
      batch.insert('expense_categories', {
        'name': name,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  }

  static const List<String> _defaultPaymentMethods = [
    'UPI',
    'CASH',
    'DEBIT CARD',
    'CREDIT CARD',
    'NET BANKING',
  ];

  static const List<String> _defaultExpenseCategories = [
    'FRUITS',
    'ROOM RENT',
    'KITCHEN UTILITIES',
    'TRAVEL',
    'OUT SIDE FOOD',
  ];

  static Future<int> insertPaymentMethod(String name) async {
    final db = await database;
    return db.insert('payment_methods', {
      'name': _normalizeName(name, maxLength: 50),
    });
  }

  static Future<List<Map<String, Object?>>> getAllPaymentMethods() async {
    final db = await database;
    final rows = await db.query('payment_methods', orderBy: 'id ASC');
    return rows
        .map(
          (row) =>
              Map<String, Object?>.from(row)
                ..['is_active'] = row['is_active'] == 1,
        )
        .toList(growable: false);
  }

  static Future<bool> deletePaymentMethod(int id) async {
    final db = await database;
    final deletedRows = await db.delete(
      'payment_methods',
      where: 'id = ?',
      whereArgs: [id],
    );
    return deletedRows > 0;
  }

  static Future<int> updatePaymentMethod({
    required int id,
    required String name,
    required bool isActive,
  }) async {
    final db = await database;
    final updatedRows = await db.update(
      'payment_methods',
      {
        'name': _normalizeName(name, maxLength: 50),
        'is_active': isActive ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return _requireUpdatedRow(updatedRows, 'Payment method', id);
  }

  static Future<int> insertExpenseCategory(String name) async {
    final db = await database;
    return db.insert('expense_categories', {
      'name': _normalizeName(name, maxLength: 100),
    });
  }

  static Future<List<Map<String, Object?>>> getAllExpenseCategories() async {
    final db = await database;
    final rows = await db.query('expense_categories', orderBy: 'id ASC');
    return rows
        .map(
          (row) =>
              Map<String, Object?>.from(row)
                ..['is_active'] = row['is_active'] == 1,
        )
        .toList(growable: false);
  }

  static Future<bool> deleteExpenseCategory(int id) async {
    final db = await database;
    final deletedRows = await db.delete(
      'expense_categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    return deletedRows > 0;
  }

  static Future<int> updateExpenseCategory({
    required int id,
    required String name,
    required bool isActive,
  }) async {
    final db = await database;
    final updatedRows = await db.update(
      'expense_categories',
      {
        'name': _normalizeName(name, maxLength: 100),
        'is_active': isActive ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return _requireUpdatedRow(updatedRows, 'Expense category', id);
  }

  static Future<int> insertDailyExpense({
    required double price,
    required int paymentMethodId,
    required int categoryId,
    String? note,
    DateTime? transactionDate,
  }) async {
    _validatePrice(price);
    final db = await database;
    return db.insert('daily_expenses', {
      'price': price,
      'payment_method_id': paymentMethodId,
      'category_id': categoryId,
      'note': _normalizeNote(note),
      if (transactionDate != null)
        'transaction_date': _formatDate(transactionDate),
    });
  }

  static Future<List<Map<String, Object?>>> getAllExpenses() async {
    final db = await database;
    return db.rawQuery('''
      SELECT
        e.id,
        e.price,
        pm.name AS payment_method,
        ec.name AS category,
        e.note,
        e.transaction_date,
        e.created_at,
        e.updated_at
      FROM daily_expenses AS e
      JOIN payment_methods AS pm ON pm.id = e.payment_method_id
      JOIN expense_categories AS ec ON ec.id = e.category_id
      ORDER BY e.created_at DESC, e.id DESC
    ''');
  }

  static Future<int> deleteDailyExpenses(Iterable<int> ids) async {
    final expenseIds = ids.toSet().toList(growable: false);
    if (expenseIds.isEmpty) return 0;

    final db = await database;
    return db.transaction((transaction) async {
      var deletedCount = 0;
      for (final id in expenseIds) {
        deletedCount += await transaction.delete(
          'daily_expenses',
          where: 'id = ?',
          whereArgs: [id],
        );
      }
      return deletedCount;
    });
  }

  static Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((transaction) async {
      await transaction.delete('daily_expenses');
      await transaction.delete('payment_methods');
      await transaction.delete('expense_categories');

      for (final name in _defaultPaymentMethods) {
        await transaction.insert('payment_methods', {'name': name});
      }
      for (final name in _defaultExpenseCategories) {
        await transaction.insert('expense_categories', {'name': name});
      }
    });
  }

  static Future<int> importData({
    required List<Map<String, Object?>> paymentMethods,
    required List<Map<String, Object?>> expenseCategories,
    required List<Map<String, Object?>> expenses,
  }) async {
    final db = await database;
    return db.transaction((transaction) async {
      final paymentMethodIds = <String, int>{};
      for (final method in paymentMethods) {
        final name = _normalizeName(method['name'] as String, maxLength: 50);
        final isActive = method['is_active'] as bool;
        await transaction.insert('payment_methods', {
          'name': name,
          'is_active': isActive ? 1 : 0,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        final rows = await transaction.query(
          'payment_methods',
          columns: ['id'],
          where: 'name = ? COLLATE NOCASE',
          whereArgs: [name],
          limit: 1,
        );
        paymentMethodIds[name.toLowerCase()] = rows.single['id'] as int;
      }

      final expenseCategoryIds = <String, int>{};
      for (final category in expenseCategories) {
        final name = _normalizeName(category['name'] as String, maxLength: 100);
        final isActive = category['is_active'] as bool;
        await transaction.insert('expense_categories', {
          'name': name,
          'is_active': isActive ? 1 : 0,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        final rows = await transaction.query(
          'expense_categories',
          columns: ['id'],
          where: 'name = ? COLLATE NOCASE',
          whereArgs: [name],
          limit: 1,
        );
        expenseCategoryIds[name.toLowerCase()] = rows.single['id'] as int;
      }

      var importedCount = 0;
      for (final expense in expenses) {
        final price = (expense['price'] as num).toDouble();
        _validatePrice(price);
        final paymentMethod = _normalizeName(
          expense['payment_method'] as String,
          maxLength: 50,
        );
        final category = _normalizeName(
          expense['category'] as String,
          maxLength: 100,
        );
        final paymentMethodId = paymentMethodIds[paymentMethod.toLowerCase()];
        final categoryId = expenseCategoryIds[category.toLowerCase()];
        if (paymentMethodId == null || categoryId == null) {
          throw FormatException(
            'Expense references a payment method or category missing from its workbook.',
          );
        }

        final transactionDate = DateTime.parse(
          expense['transaction_date'] as String,
        );
        final createdAt = expense['created_at'] as String?;
        final updatedAt = expense['updated_at'] as String?;
        if (createdAt != null) DateTime.parse(createdAt);
        if (updatedAt != null) DateTime.parse(updatedAt);

        await transaction.insert('daily_expenses', {
          'price': price,
          'payment_method_id': paymentMethodId,
          'category_id': categoryId,
          'note': _normalizeNote(expense['note'] as String?),
          'transaction_date': _formatDate(transactionDate),
          'created_at': ?createdAt,
          'updated_at': ?updatedAt,
        });
        importedCount++;
      }
      return importedCount;
    });
  }

  static Future<int> updateDailyExpense({
    required int id,
    required double price,
    required int paymentMethodId,
    required int categoryId,
    required DateTime transactionDate,
    String? note,
  }) async {
    _validatePrice(price);
    final db = await database;
    final updatedRows = await db.rawUpdate(
      '''
      UPDATE daily_expenses
      SET
        price = ?,
        payment_method_id = ?,
        category_id = ?,
        note = ?,
        transaction_date = ?,
        updated_at = CURRENT_TIMESTAMP
      WHERE id = ?
      ''',
      [
        price,
        paymentMethodId,
        categoryId,
        _normalizeNote(note),
        _formatDate(transactionDate),
        id,
      ],
    );
    return _requireUpdatedRow(updatedRows, 'Expense', id);
  }

  static Future<void> close() async {
    final databaseFuture = _database;
    if (databaseFuture != null) {
      final db = await databaseFuture;
      await db.close();
      _database = null;
    }
  }

  static String _normalizeName(String name, {required int maxLength}) {
    final normalizedName = name.trim().toUpperCase();
    if (normalizedName.isEmpty || normalizedName.length > maxLength) {
      throw ArgumentError.value(
        name,
        'name',
        'Must contain 1 to $maxLength characters.',
      );
    }
    return normalizedName;
  }

  static String? _normalizeNote(String? note) {
    final normalizedNote = note?.trim();
    if (normalizedNote == null || normalizedNote.isEmpty) {
      return null;
    }
    if (normalizedNote.length > 100) {
      throw ArgumentError.value(
        note,
        'note',
        'Must be at most 100 characters.',
      );
    }
    return normalizedNote;
  }

  static void _validatePrice(double price) {
    if (!price.isFinite ||
        price <= 0 ||
        price >= 10000000000 ||
        (price - double.parse(price.toStringAsFixed(2))).abs() > 0.000001) {
      throw ArgumentError.value(
        price,
        'price',
        'Must be greater than zero, below 10,000,000,000, and have at most 2 decimal places.',
      );
    }
  }

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static int _requireUpdatedRow(int updatedRows, String entity, int id) {
    if (updatedRows == 0) {
      throw StateError('$entity with ID $id was not found.');
    }
    return id;
  }
}
