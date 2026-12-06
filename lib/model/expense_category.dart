class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.isActive,
  });

  factory ExpenseCategory.fromMap(Map<String, Object?> row) {
    final id = row['id'];
    final name = row['name'];
    final isActive = row['is_active'];
    if (id is! int || name is! String || isActive is! bool) {
      throw const FormatException('Invalid expense category database row.');
    }
    return ExpenseCategory(id: id, name: name, isActive: isActive);
  }

  final int id;
  final String name;
  final bool isActive;
}
