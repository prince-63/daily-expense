import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

class EmptyExpenseCategories extends StatelessWidget {
  const EmptyExpenseCategories({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: const [
          Icon(Icons.category_outlined, size: 44, color: Colors.black),
          SizedBox(height: 16),
          AppText(
            'No categories yet',
            size: AppTextSize.large,
            fontWeight: FontWeight.w700,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          AppText(
            'Add categories to organize your daily expenses.',
            size: AppTextSize.medium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
