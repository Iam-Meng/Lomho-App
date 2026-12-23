import 'package:flutter/material.dart';

import '../../../../model/category.dart';
import '../../../../service/app_services.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/error_message.dart';

class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.type,
    required this.value,
    required this.onChanged,
    this.error,
  });

  final RecordType type;
  final Category? value;
  final ValueChanged<Category> onChanged;
  final String? error;

  Future<void> _open(BuildContext context) async {
    final category = await showDialog<Category>(
      context: context,
      builder: (context) => _CategoryPickerDialog(type: type),
    );
    if (category != null) onChanged(category);
  }

  @override
  Widget build(BuildContext context) {
    final Color errorColor = Theme.of(context).colorScheme.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            'Category',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(
                color: error == null ? AppColors.border : errorColor,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: value == null
                      ? const Text(
                          'Select',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        )
                      : Row(
                          children: [
                            Icon(value!.icon, size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                value!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        if (error != null) ErrorText(error!),
      ],
    );
  }
}

class _CategoryPickerDialog extends StatelessWidget {
  const _CategoryPickerDialog({required this.type});

  final RecordType type;

  @override
  Widget build(BuildContext context) {
    final categories = categoryService.getAll(type: type);
    return AlertDialog(
      title: Text(
        type == RecordType.expense
            ? 'Choose Expense Category'
            : 'Choose Income Category',
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.sizeOf(context).height * 0.55,
        child: ListView.builder(
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return ListTile(
              leading: Icon(category.icon),
              title: Text(category.name),
              onTap: () => Navigator.pop(context, category),
            );
          },
        ),
      ),
    );
  }
}
