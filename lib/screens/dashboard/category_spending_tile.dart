import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/model/category_spending.dart';
import 'package:expense_tracker/screens/dashboard/total_spending_card.dart';
import 'package:material_ui/material_ui.dart';

class CategorySpendingTile extends StatelessWidget {
  const CategorySpendingTile({
    super.key,
    required this.spending,
    required this.maximum,
  });

  final CategorySpending spending;
  final double maximum;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  spending.category,
                  size: AppTextSize.medium,
                  fontWeight: FontWeight.w600,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              AppText(
                formatMoney(spending.total),
                size: AppTextSize.medium,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: maximum == 0 ? 0 : spending.total / maximum,
              minHeight: 6,
              color: Colors.black,
              backgroundColor: Colors.black12,
            ),
          ),
        ],
      ),
    );
  }
}
