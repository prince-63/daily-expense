class DailyExpense {
  const DailyExpense({
    required this.id,
    required this.price,
    required this.paymentMethod,
    required this.category,
    required this.transactionDate,
    this.note,
  });

  factory DailyExpense.fromMap(Map<String, Object?> row) {
    final id = row['id'];
    final price = row['price'];
    final paymentMethod = row['payment_method'];
    final category = row['category'];
    final transactionDate = row['transaction_date'];
    final note = row['note'];

    if (id is! int ||
        price is! num ||
        paymentMethod is! String ||
        category is! String ||
        transactionDate is! String ||
        (note != null && note is! String)) {
      throw const FormatException('Invalid expense database row.');
    }

    return DailyExpense(
      id: id,
      price: price.toDouble(),
      paymentMethod: paymentMethod,
      category: category,
      transactionDate: DateTime.parse(transactionDate),
      note: note as String?,
    );
  }

  final int id;
  final double price;
  final String paymentMethod;
  final String category;
  final DateTime transactionDate;
  final String? note;
}
