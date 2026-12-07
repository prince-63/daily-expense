import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/model/daily_expense.dart';
import 'package:material_ui/material_ui.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onTap,
    this.onLongPress,
  });

  final DailyExpense expense;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final date = expense.transactionDate;
    final formattedDate =
        '${date.day.toString().padLeft(2, '0')} '
        '${_monthName(date.month)} ${date.year}';

    final borderRadius = BorderRadius.circular(16);
    final tile = Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isSelected ? Colors.black.withValues(alpha: 0.06) : Colors.white,
        border: Border.all(color: Colors.black, width: isSelected ? 2 : 1),
        borderRadius: borderRadius,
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
            child: Icon(
              isSelectionMode
                  ? isSelected
                        ? Icons.check_rounded
                        : Icons.receipt_long_outlined
                  : Icons.receipt_long_outlined,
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
          if (isSelectionMode)
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: Colors.black,
            )
          else if (onTap != null)
            const Icon(Icons.edit_outlined, size: 18, color: Colors.black54),
          if (isSelectionMode || onTap != null) const SizedBox(width: 8),
          AppText(
            expense.price.toStringAsFixed(2),
            size: AppTextSize.medium,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
    if (onTap == null && onLongPress == null) return tile;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: borderRadius,
        child: tile,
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
