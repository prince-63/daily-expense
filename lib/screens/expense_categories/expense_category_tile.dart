import 'package:expense_tracker/components/ui/app_text.dart';
import 'package:expense_tracker/model/expense_category.dart';
import 'package:material_ui/material_ui.dart';

class ExpenseCategoryTile extends StatelessWidget {
  const ExpenseCategoryTile({
    super.key,
    required this.category,
    required this.isDeleting,
    required this.onDelete,
  });

  final ExpenseCategory category;
  final bool isDeleting;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.category_outlined, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(
                  category.name,
                  size: AppTextSize.medium,
                  fontWeight: FontWeight.w700,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (isDeleting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.black,
              ),
            )
          else
            IconButton(
              tooltip: 'Delete ${category.name}',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: Colors.black),
            ),
        ],
      ),
    );
  }
}
