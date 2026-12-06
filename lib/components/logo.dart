import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

class DailyExpenseLogo extends StatelessWidget {
  const DailyExpenseLogo({this.iconSize = 48, super.key});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: iconSize,
      height: iconSize,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(iconSize * 0.25),
      ),
      child: Icon(
        Icons.receipt_long_rounded,
        color: Colors.white,
        size: iconSize * 0.56,
      ),
    );
  }
}

@Preview(name: 'Daily Expense Logo')
Widget dailyExpenseLogoPreview() {
  return const Center(child: DailyExpenseLogo());
}
