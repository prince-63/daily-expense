import 'dart:ui' as ui;

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

class DailyExpenseLogo extends StatelessWidget {
  const DailyExpenseLogo({this.iconSize = 48, super.key});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: iconSize,
      height: iconSize,
      child: CustomPaint(painter: _DailyExpenseLogoPainter()),
    );
  }
}

class _DailyExpenseLogoPainter extends CustomPainter {
  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    canvas.save();
    canvas.scale(size.width / 108, size.height / 108);

    final background = ui.Path()
      ..moveTo(28, 4)
      ..lineTo(80, 4)
      ..cubicTo(93.25, 4, 104, 14.75, 104, 28)
      ..lineTo(104, 80)
      ..cubicTo(104, 93.25, 93.25, 104, 80, 104)
      ..lineTo(28, 104)
      ..cubicTo(14.75, 104, 4, 93.25, 4, 80)
      ..lineTo(4, 28)
      ..cubicTo(4, 14.75, 14.75, 4, 28, 4)
      ..close();
    canvas.drawPath(background, ui.Paint()..color = Colors.black);

    final receipt = ui.Path()
      ..moveTo(38, 24)
      ..lineTo(70, 24)
      ..lineTo(70, 82)
      ..lineTo(65, 78)
      ..lineTo(60, 82)
      ..lineTo(54, 78)
      ..lineTo(48, 82)
      ..lineTo(43, 78)
      ..lineTo(38, 82)
      ..close();
    canvas.drawPath(receipt, ui.Paint()..color = Colors.white);

    final ink = ui.Paint()..color = Colors.black;
    canvas
      ..drawRect(const ui.Rect.fromLTWH(45, 39, 18, 4), ink)
      ..drawRect(const ui.Rect.fromLTWH(45, 50, 18, 4), ink)
      ..drawRect(const ui.Rect.fromLTWH(45, 61, 13, 4), ink)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _DailyExpenseLogoPainter oldDelegate) => false;
}

@Preview(name: 'Daily Expense Logo')
Widget dailyExpenseLogoPreview() {
  return const Center(child: DailyExpenseLogo());
}
