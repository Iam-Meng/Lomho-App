import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'form_style.dart';

/// A dropdown. Its list opens under the box and has the same width.
/// T is the type of the value, for example AccountType or Currency.
class DropdownBox<T> extends StatelessWidget {
  const DropdownBox({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.validator,
  });

  final T? value; // null shows "Select"
  final Map<T, String> options; // each value and the text to show for it
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder tells us the width of the box (constraints.maxWidth)
    return LayoutBuilder(
      builder: (context, constraints) => DropdownMenuFormField<T>(
        initialSelection: value,
        onSelected: onChanged,
        validator: validator,
        selectOnly: true, // the user can only choose, not type
        expandedInsets: EdgeInsets.zero, // the box fills the space
        decorationBuilder: (context, controller) => boxDecoration('Select'),
        menuStyle: MenuStyle(
          backgroundColor: const WidgetStatePropertyAll(AppColors.surface),
          // The list can never be wider than the box
          maximumSize: WidgetStatePropertyAll(
            Size(constraints.maxWidth, double.infinity),
          ),
        ),
        dropdownMenuEntries: [
          for (final option in options.keys)
            DropdownMenuEntry(
              value: option,
              label: options[option]!,
              labelWidget: Text(
                options[option]!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis, // long names end with ...
              ),
            ),
        ],
      ),
    );
  }
}
