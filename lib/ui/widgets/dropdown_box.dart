import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'form_style.dart';
import 'downward_menu.dart';

/// A dropdown whose list opens under the box and has the same width.
/// T is the type of the value, for example AccountType or Currency.
class DropdownBox<T> extends StatelessWidget {
  const DropdownBox({
    super.key,
    required this.value,
    required this.options,
    this.icons = const {},
    required this.onChanged,
    this.validator,
  });

  final T? value; // null shows "Select"
  final Map<T, String> options; // each value and the text to show for it
  final Map<T, IconData> icons; // empty when the list has no icons
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      initialValue: value,
      validator: validator,
      builder: (state) {
        final selected = state.value;
        return DownwardMenu<T>(
          values: options.keys.toList(growable: false),
          onSelected: (option) {
            state.didChange(option);
            onChanged(option);
          },
          itemBuilder: (context, option, select) => MenuItemButton(
            onPressed: select,
            leadingIcon: icons[option] == null ? null : Icon(icons[option]),
            child: Text(
              options[option]!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          child: InputDecorator(
            decoration: boxDecoration('Select').copyWith(
              prefixIcon: icons[selected] == null
                  ? null
                  : Icon(icons[selected]),
              suffixIcon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.textSecondary,
              ),
              errorText: state.errorText,
            ),
            isEmpty: selected == null,
            child: Text(
              selected == null ? '' : options[selected]!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      },
    );
  }
}
