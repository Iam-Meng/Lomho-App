import 'package:flutter/material.dart';

import '../../../../model/category.dart';
import '../../../../service/app_services.dart';
import '../../../theme/app_colors.dart';

/// The panel that slides up from the bottom, used by Add Record and the filter.
/// It closes with the category the user taps, or null if the user closes it.
/// showType adds a small "Expense" or "Income" after each name.
Future<Category?> showCategorySheet(
  BuildContext context, {
  required String title,
  required List<Category> categories,
  bool showType = false,
}) {
  return showModalBottomSheet<Category>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true, // the panel is as tall as its content
    backgroundColor: AppColors.surface,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.7,
    ),
    builder: (context) => _CategorySheet(
      title: title,
      categories: categories,
      showType: showType,
    ),
  );
}

class _CategorySheet extends StatelessWidget {
  const _CategorySheet({
    required this.title,
    required this.categories,
    required this.showType,
  });

  final String title;
  final List<Category> categories;
  final bool showType;

  // For example: Expense. "Other" is used by both, so it shows both.
  String _typeHint(Category category) {
    final List<String> types = [];
    for (final other in categoryService.getAll()) {
      if (other.name != category.name) continue;
      types.add(other.type == RecordType.expense ? 'Expense' : 'Income');
    }
    return types.join(' / '); // empty for All
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: ListView(
              shrinkWrap: true, // no empty space under a short list
              children: [
                for (final category in categories)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: Icon(category.icon),
                    title: Text(category.name),
                    trailing: showType
                        ? Text(
                            _typeHint(category),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          )
                        : null,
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
