import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../widgets/error_message.dart';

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
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              hint: const Text('Select'),
              isExpanded: true,
              dropdownColor: AppColors.surface,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.textSecondary,
                size: 16,
              ),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
              items: [
                for (final option in options.keys)
                  DropdownMenuItem(value: option, child: options[option]!),
              ],
              onChanged: (newValue) {
                if (newValue != null) onChanged(newValue);
              },
            ),
          ),
        ),
        if (error != null) ErrorText(error!),
      ],
    );
  }
}
