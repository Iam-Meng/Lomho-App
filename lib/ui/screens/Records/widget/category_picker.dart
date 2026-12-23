import 'package:flutter/material.dart';

import '../../../../model/category.dart';
import '../../../../service/app_services.dart';
import '../../../theme/app_colors.dart';
import 'category_sheet.dart';
import 'small_dropdown.dart';

/// The Category box of Add Record. It opens the panel with the categories.
class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.type,
    required this.value,
    required this.onChanged,
    this.error,
  });

  final RecordType type;
  final Category? value; // null shows "Select"
  final ValueChanged<Category> onChanged;
  final String? error;

  Future<void> _open(BuildContext context) async {
    final category = await showCategorySheet(
      context,
      title: type == RecordType.expense
          ? 'Choose Expense Category'
          : 'Choose Income Category',
      categories: categoryService.getAll(type: type),
    );
    if (category != null) onChanged(category);
  }

  @override
  Widget build(BuildContext context) {
    final Category? category = value;

    return SmallBox(
      label: 'Category',
      padding: 12,
      error: error,
      onTap: () => _open(context),
      child: Row(
        children: [
          if (category != null) ...[
            Icon(category.icon, size: 16),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              category == null ? 'Select' : category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: category == null
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
          SmallBox.arrow,
        ],
      ),
    );
  }
}
