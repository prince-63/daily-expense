import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppText(
            title,
            size: AppTextSize.large,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (trailing != null)
          AppText(
            trailing!,
            size: AppTextSize.small,
            fontWeight: FontWeight.w600,
          ),
      ],
    );
  }
}
