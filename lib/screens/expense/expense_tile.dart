import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/model/daily_expense.dart';
import 'package:material_ui/material_ui.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense});

  final DailyExpense expense;

  @override
  Widget build(BuildContext context) {
    final date = expense.transactionDate;
    final formattedDate =
        '${date.day.toString().padLeft(2, '0')} '
        '${_monthName(date.month)} ${date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  expense.category,
                  size: AppTextSize.medium,
                  fontWeight: FontWeight.w700,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                AppText(
                  [
                    expense.paymentMethod,
                    if (expense.note != null && expense.note!.isNotEmpty)
                      expense.note!,
                  ].join(' · '),
                  size: AppTextSize.small,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                AppText(formattedDate, size: AppTextSize.small),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AppText(
            expense.price.toStringAsFixed(2),
            size: AppTextSize.medium,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }

  String _monthName(int month) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][month - 1];
}
