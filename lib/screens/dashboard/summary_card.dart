import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
  });

  final String title;
  final String value;
  final String caption;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.black),
          const SizedBox(height: 14),
          AppText(title, size: AppTextSize.small, fontWeight: FontWeight.w600),
          const SizedBox(height: 4),
          AppText(
            value,
            size: AppTextSize.large,
            fontWeight: FontWeight.w700,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          AppText(caption, size: AppTextSize.small),
        ],
      ),
    );
  }
}
