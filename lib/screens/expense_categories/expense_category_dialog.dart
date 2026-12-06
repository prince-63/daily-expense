import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/components/ui/text_form.dart';
import 'package:expense_tracker/components/ui_config/app_button_config.dart';
import 'package:material_ui/material_ui.dart';

class ExpenseCategoryDialog extends StatefulWidget {
  const ExpenseCategoryDialog({super.key});

  @override
  State<ExpenseCategoryDialog> createState() => _ExpenseCategoryDialogState();
}

class _ExpenseCategoryDialogState extends State<ExpenseCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _nameController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const AppText(
        'Add category',
        size: AppTextSize.large,
        fontWeight: FontWeight.w700,
      ),
      content: Form(
        key: _formKey,
        child: TextForm(
          controller: _nameController,
          autofocus: true,
          labelText: 'Name',
          hintText: 'For example, GROCERIES',
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          prefixIcon: Icons.category_outlined,
          validator: (value) {
            final name = value?.trim() ?? '';
            if (name.isEmpty) {
              return 'Enter a category name.';
            }
            if (name.length > 100) {
              return 'Use 100 characters or fewer.';
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        AppButtonConfig.getSecondaryButton(
          label: 'Cancel',
          onPressed: () => Navigator.pop(context),
        ),
        AppButtonConfig.getPrimaryButton(label: 'Add', onPressed: _submit),
      ],
    );
  }
}
