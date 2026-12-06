import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

enum AppTextSize { small, medium, large, extraLarge }

class AppText extends StatelessWidget {
  const AppText(
    this.text, {
    this.size = AppTextSize.medium,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    super.key,
  });

  final String text;
  final AppTextSize size;
  final Color? color;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: switch (size) {
          AppTextSize.small => 12,
          AppTextSize.medium => 16,
          AppTextSize.large => 20,
          AppTextSize.extraLarge => 24,
        },
        color: color,
        fontWeight: fontWeight,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

@Preview(name: 'AppText Preview')
Widget appTextPreview() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: const [
      AppText('Small Text', size: AppTextSize.small),
      AppText('Medium Text', size: AppTextSize.medium),
      AppText('Large Text', size: AppTextSize.large),
      AppText('Extra Large Text', size: AppTextSize.extraLarge),
    ],
  );
}