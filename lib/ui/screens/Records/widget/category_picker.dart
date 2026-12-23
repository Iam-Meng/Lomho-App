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
    final category = await showModalBottomSheet<Category>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true, // the panel is as tall as its content
      backgroundColor: AppColors.surface,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      builder: (context) => _CategorySheet(type: type),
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

/// The panel that slides up from the bottom. It closes with the category
/// the user taps, or null if the user closes it.
class _CategorySheet extends StatelessWidget {
  const _CategorySheet({required this.type});

  final RecordType type;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            type == RecordType.expense
                ? 'Choose Expense Category'
                : 'Choose Income Category',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: ListView(
              shrinkWrap: true, // no empty space under a short list
              children: [
                for (final category in categoryService.getAll(type: type))
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: Icon(category.icon),
                    title: Text(category.name),
                    onTap: () => Navigator.pop(context, category),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
