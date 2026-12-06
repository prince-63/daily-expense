import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/components/ui_config/app_button_config.dart';
import 'package:material_ui/material_ui.dart';

class LoadError extends StatelessWidget {
  const LoadError({
    super.key,
    required this.error,
    required this.onRetry,
    this.message = 'Could not load payment methods',
  });

  final Object error;
  final VoidCallback onRetry;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: Colors.black),
            const SizedBox(height: 16),
            AppText(
              message,
              size: AppTextSize.large,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            AppText(
              error.toString(),
              size: AppTextSize.small,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            AppButtonConfig.getPrimaryButton(
              label: 'Retry',
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
