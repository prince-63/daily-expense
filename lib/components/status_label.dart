import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isActive ? Colors.black : Colors.white,
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        isActive ? 'ACTIVE' : 'INACTIVE',
        size: AppTextSize.small,
        color: isActive ? Colors.white : Colors.black,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
