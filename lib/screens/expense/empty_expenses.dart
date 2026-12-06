import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

class EmptyExpenses extends StatelessWidget {
  const EmptyExpenses({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: const [
          Icon(Icons.receipt_long_outlined, size: 44, color: Colors.black),
          SizedBox(height: 16),
          AppText(
            'No expenses yet',
            size: AppTextSize.large,
            fontWeight: FontWeight.w700,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          AppText(
            'Add your first expense to start tracking your daily spending.',
            size: AppTextSize.medium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
