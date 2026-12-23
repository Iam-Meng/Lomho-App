import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../widgets/error_message.dart';
import '../../../widgets/downward_menu.dart';

/// One of the small dropdowns of Add Record: Account, Currency and Category.
/// T is the type of the value.
class SmallDropdown<T> extends StatelessWidget {
  const SmallDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.error,
  });

  final String label;
  final T? value; // null shows "Select"
  final Map<T, Widget> options; // each value and how it looks in the list
  final ValueChanged<T> onChanged;
  final String? error; // null means no error

  @override
  Widget build(BuildContext context) {
    final Color errorColor = Theme.of(context).colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          height: 44,
          // With 16, the open list has the same width as the box
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(
              color: error == null ? AppColors.border : errorColor,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DownwardMenu<T>(
            values: options.keys.toList(growable: false),
            onSelected: onChanged,
            itemBuilder: (context, option, select) => InkWell(
              onTap: select,
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  child: options[option]!,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: value == null ? const Text('Select') : options[value]!,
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
