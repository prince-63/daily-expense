import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/model/daily_spending.dart';
import 'package:material_ui/material_ui.dart';

class WeeklySpendingChart extends StatelessWidget {
  const WeeklySpendingChart({super.key, required this.days});

  final List<DailySpending> days;

  @override
  Widget build(BuildContext context) {
    final maximum = days.fold<double>(
      0,
      (largest, day) => day.total > largest ? day.total : largest,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: days.map((day) {
          final fraction = maximum == 0 ? 0.0 : day.total / maximum;
          final barHeight = maximum == 0 ? 4.0 : 8 + 68 * fraction;
          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 80,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 18,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AppText(
                  day.date.day.toString().padLeft(2, '0'),
                  size: AppTextSize.small,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
