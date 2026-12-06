import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/components/ui/text_form.dart';
import 'package:expense_tracker/components/ui_config/app_button_config.dart';
import 'package:material_ui/material_ui.dart';

class AddPaymentMethodDialog extends StatefulWidget {
  const AddPaymentMethodDialog({super.key});

  @override
  State<AddPaymentMethodDialog> createState() => _AddPaymentMethodDialogState();
}

class _AddPaymentMethodDialogState extends State<AddPaymentMethodDialog> {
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
        'Add payment method',
        size: AppTextSize.large,
        fontWeight: FontWeight.w700,
      ),
      content: Form(
        key: _formKey,
        child: TextForm(
          controller: _nameController,
          autofocus: true,
          labelText: 'Name',
          hintText: 'For example, CASH',
          maxLength: 50,
          textCapitalization: TextCapitalization.characters,
          prefixIcon: Icons.credit_card_outlined,
          validator: (value) {
            final name = value?.trim() ?? '';
            if (name.isEmpty) {
              return 'Enter a payment method name.';
            }
            if (name.length > 50) {
              return 'Use 50 characters or fewer.';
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
