import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../widgets/error_message.dart';
import '../../../widgets/downward_menu.dart';

/// The small Account dropdown of Add Record.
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
    return SmallBox(
      label: label,
      padding: 0, // so the open list is as wide as the box
      error: error,
      child: DownwardMenu<T>(
        values: options.keys.toList(growable: false),
        onSelected: onChanged,
        itemBuilder: (context, option, select) => InkWell(
          onTap: select,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: options[option]!,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: value == null ? const Text('Select') : options[value]!,
              ),
              SmallBox.arrow,
            ],
          ),
        ),
      ),
    );
  }
}

/// A small box with a label above it and an error below it.
class SmallBox extends StatelessWidget {
  const SmallBox({
    super.key,
    required this.label,
    required this.padding,
    required this.error,
    this.onTap,
    required this.child,
  });

  static const Widget arrow = Icon(
    Icons.keyboard_arrow_down,
    color: AppColors.textSecondary,
    size: 16,
  );

  final String label;
  final double padding; // the space on the left and on the right
  final String? error; // null means no error
  final VoidCallback? onTap;
  final Widget child;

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
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: padding),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(
                color: error == null ? AppColors.border : errorColor,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: child,
          ),
        ),
        if (error != null) ErrorText(error!),
      ],
    );
  }
}
