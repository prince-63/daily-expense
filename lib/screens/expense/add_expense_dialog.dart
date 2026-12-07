import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/components/ui/drop_down.dart';
import 'package:expense_tracker/components/ui/text_form.dart';
import 'package:expense_tracker/components/ui_config/app_button_config.dart';
import 'package:expense_tracker/db/app_db.dart';
import 'package:expense_tracker/model/daily_expense.dart';
import 'package:expense_tracker/model/expense_category.dart';
import 'package:expense_tracker/model/payment_method.dart';
import 'package:material_ui/material_ui.dart';

class AddExpenseDialog extends StatefulWidget {
  const AddExpenseDialog({this.expense, super.key});

  final DailyExpense? expense;

  @override
  State<AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<AddExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceController;
  late final TextEditingController _noteController;
  late Future<_ExpenseOptions> _optionsFuture;
  int? _paymentMethodId;
  int? _categoryId;
  DateTime _transactionDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _priceController = TextEditingController(
      text: expense?.price.toStringAsFixed(2) ?? '',
    );
    _noteController = TextEditingController(text: expense?.note ?? '');
    _transactionDate = expense?.transactionDate ?? DateTime.now();
    _optionsFuture = _loadOptions();
  }

  Future<_ExpenseOptions> _loadOptions() async {
    final results = await Future.wait([
      AppDatabase.getAllPaymentMethods(),
      AppDatabase.getAllExpenseCategories(),
    ]);
    final paymentMethods = results[0]
        .map(PaymentMethod.fromMap)
        .where(
          (method) =>
              method.isActive || method.name == widget.expense?.paymentMethod,
        )
        .toList(growable: false);
    final categories = results[1]
        .map(ExpenseCategory.fromMap)
        .where(
          (category) =>
              category.isActive || category.name == widget.expense?.category,
        )
        .toList(growable: false);
    return _ExpenseOptions(
      paymentMethods: paymentMethods,
      categories: categories,
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit(_ExpenseOptions options) {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final paymentMethodId = _paymentMethodId;
    final categoryId = _categoryId;
    if (paymentMethodId == null || categoryId == null) {
      return;
    }
    Navigator.pop(
      context,
      ExpenseInput(
        price: double.parse(_priceController.text.trim()),
        paymentMethodId: paymentMethodId,
        categoryId: categoryId,
        note: _noteController.text.trim(),
        transactionDate: _transactionDate,
      ),
    );
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(1900),
      lastDate: _transactionDate.isAfter(DateTime.now())
          ? _transactionDate
          : DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Colors.black,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (selectedDate != null) {
      setState(() {
        _transactionDate = selectedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: AppText(
        widget.expense == null ? 'Add expense' : 'Edit expense',
        size: AppTextSize.large,
        fontWeight: FontWeight.w700,
      ),
      content: FutureBuilder<_ExpenseOptions>(
        future: _optionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox(
              height: 120,
              child: Center(
                child: CircularProgressIndicator(color: Colors.black),
              ),
            );
          }
          if (snapshot.hasError) {
            return AppText(
              'Could not load payment methods and categories: '
              '${snapshot.error}',
              size: AppTextSize.small,
            );
          }
          final options = snapshot.data!;
          if (options.paymentMethods.isEmpty || options.categories.isEmpty) {
            return AppText(
              options.paymentMethods.isEmpty
                  ? 'Add an active payment method before creating an expense.'
                  : 'Add an active category before creating an expense.',
              size: AppTextSize.medium,
            );
          }
          _paymentMethodId ??= options.paymentMethods
              .firstWhere(
                (method) => method.name == widget.expense?.paymentMethod,
                orElse: () => options.paymentMethods.first,
              )
              .id;
          _categoryId ??= options.categories
              .firstWhere(
                (category) => category.name == widget.expense?.category,
                orElse: () => options.categories.first,
              )
              .id;

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextForm(
                    controller: _priceController,
                    autofocus: true,
                    textInputType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    labelText: 'Amount',
                    prefixIcon: Icons.currency_rupee,
                    hintText: '0.00',
                    validator: (value) {
                      final price = double.tryParse(value?.trim() ?? '');
                      if (price == null || !price.isFinite || price <= 0) {
                        return 'Enter an amount greater than zero.';
                      }
                      if (price >= 10000000000 ||
                          (price - double.parse(price.toStringAsFixed(2)))
                                  .abs() >
                              0.000001) {
                        return 'Use up to 2 decimal places.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropDown(
                    labelText: 'Payment method',
                    itemList: options.paymentMethods
                        .map((method) => method.name)
                        .toList(growable: false),
                    initialValue: options.paymentMethods
                        .firstWhere((method) => method.id == _paymentMethodId)
                        .name,
                    leadingIcon: Icons.credit_card_outlined,
                    selectedText: (name) {
                      setState(() {
                        _paymentMethodId = options.paymentMethods
                            .firstWhere((method) => method.name == name)
                            .id;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropDown(
                    labelText: 'Category',
                    itemList: options.categories
                        .map((category) => category.name)
                        .toList(growable: false),
                    initialValue: options.categories
                        .firstWhere((category) => category.id == _categoryId)
                        .name,
                    leadingIcon: Icons.category_outlined,
                    selectedText: (name) {
                      setState(() {
                        _categoryId = options.categories
                            .firstWhere((category) => category.name == name)
                            .id;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextForm(
                    key: ValueKey(_transactionDate),
                    initialValue: _formatDate(_transactionDate),
                    labelText: 'Date',
                    prefixIcon: Icons.calendar_today_outlined,
                    suffixIcon: Icons.edit_calendar_outlined,
                    readOnly: true,
                    onTap: _selectDate,
                  ),
                  const SizedBox(height: 16),
                  TextForm(
                    controller: _noteController,
                    labelText: 'Note (optional)',
                    maxLength: 100,
                    textCapitalization: TextCapitalization.sentences,
                    prefixIcon: Icons.notes_outlined,
                  ),
                ],
              ),
            ),
          );
        },
      ),
      actions: [
        AppButtonConfig.getSecondaryButton(
          label: 'Cancel',
          onPressed: () => Navigator.pop(context),
        ),
        FutureBuilder<_ExpenseOptions>(
          future: _optionsFuture,
          builder: (context, snapshot) {
            final options = snapshot.data;
            final canSubmit =
                snapshot.connectionState == ConnectionState.done &&
                !snapshot.hasError &&
                options != null &&
                options.paymentMethods.isNotEmpty &&
                options.categories.isNotEmpty;
            return AppButtonConfig.getPrimaryButton(
              label: widget.expense == null ? 'Save expense' : 'Update expense',
              onPressed: canSubmit ? () => _submit(options) : null,
            );
          },
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _ExpenseOptions {
  const _ExpenseOptions({
    required this.paymentMethods,
    required this.categories,
  });

  final List<PaymentMethod> paymentMethods;
  final List<ExpenseCategory> categories;
}

class ExpenseInput {
  const ExpenseInput({
    required this.price,
    required this.paymentMethodId,
    required this.categoryId,
    required this.transactionDate,
    this.note,
  });

  final double price;
  final int paymentMethodId;
  final int categoryId;
  final String? note;
  final DateTime transactionDate;
}
