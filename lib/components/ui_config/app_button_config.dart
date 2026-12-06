import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/app_button.dart';

class AppButtonConfig {
  static const Color primaryBackgroundColor = Colors.black;
  static const Color primaryForegroundColor = Colors.white;
  static const Color secondaryBackgroundColor = Colors.white;
  static const Color secondaryForegroundColor = Colors.black;
  static const double primaryHeight = 30;
  static const double primaryBorderRadius = 12;

  static Widget getPrimaryButton({
    required String label,
    required VoidCallback? onPressed,
    double? width,
    double height = primaryHeight,
    double borderRadius = primaryBorderRadius,
  }) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      width: width,
      height: height,
      backgroundColor: primaryBackgroundColor,
      foregroundColor: primaryForegroundColor,
      borderRadius: borderRadius,
    );
  }

  static Widget getSecondaryButton({
    required String label,
    required VoidCallback? onPressed,
    double? width,
    double height = primaryHeight,
    double borderRadius = primaryBorderRadius,
  }) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      width: width,
      height: height,
      backgroundColor: secondaryBackgroundColor,
      foregroundColor: secondaryForegroundColor,
      borderRadius: borderRadius,
    );
  }
}

@Preview(name: 'AppButtonConfig Preview')
Widget appButtonConfigPreview() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppButtonConfig.getPrimaryButton(
        label: 'Primary Button',
        onPressed: () {},
      ),
      const SizedBox(height: 10),
      AppButtonConfig.getSecondaryButton(
        label: 'Secondary Button',
        onPressed: () {},
      ),
    ],
  );
}
