import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.width,
    this.height = 30,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius = 12,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final double? width;
  final double height;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

@Preview(name: 'AppButton Preview')
Widget appButtonPreview() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppButton(
        label: 'Default Button',
        onPressed: () {},
      ),
      const SizedBox(height: 10),
      AppButton(
        label: 'Custom Button',
        onPressed: () {},
        width: 200,
        height: 50,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        borderRadius: 20,
      ),
    ],
  );
}
