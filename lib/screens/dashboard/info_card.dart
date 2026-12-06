import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(16),
      ),
      child: AppText(message, size: AppTextSize.medium),
    );
  }
}
