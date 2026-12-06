import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

class EmptyPaymentMethods extends StatelessWidget {
  const EmptyPaymentMethods({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: const [
          Icon(Icons.credit_card_outlined, size: 44, color: Colors.black),
          SizedBox(height: 16),
          AppText(
            'No payment methods yet',
            size: AppTextSize.large,
            fontWeight: FontWeight.w700,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          AppText(
            'Add a payment method to keep your expenses organized.',
            size: AppTextSize.medium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
