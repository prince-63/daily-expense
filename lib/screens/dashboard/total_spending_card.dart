import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

class TotalSpendingCard extends StatelessWidget {
  const TotalSpendingCard({
    super.key,
    required this.total,
    required this.expenseCount,
  });

  final double total;
  final int expenseCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'TOTAL SPENDING',
            size: AppTextSize.small,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: 12),
          AppText(
            formatMoney(total),
            size: AppTextSize.extraLarge,
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          const SizedBox(height: 8),
          AppText(
            '$expenseCount recorded ${expenseCount == 1 ? 'expense' : 'expenses'}',
            size: AppTextSize.small,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

String formatMoney(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final wholePart = parts.first;
  final groupedWholePart = wholePart.length <= 3
      ? wholePart
      : '${wholePart.substring(0, wholePart.length - 3).replaceAllMapped(RegExp(r'\B(?=(\d{2})+(?!\d))'), (match) => ',')},${wholePart.substring(wholePart.length - 3)}';
  return '₹$groupedWholePart.${parts.last}';
}
