import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../widgets/error_message.dart';

/// Shows the amount from the calculator, with its error below.
/// Used by Expense and Income.
class AmountBox extends StatelessWidget {
  const AmountBox({
    super.key,
    required this.text,
    required this.operation,
    required this.error,
    required this.isActive,
    required this.onDeleteDigit,
  });

  final String text; // for example USD 12.50, empty shows "Enter Amount"
  final String? operation;
  final String? error; // null means no error
  final bool isActive; // true while the calculator types in this box
  final VoidCallback onDeleteDigit;

  @override
  Widget build(BuildContext context) {
    Color borderColor = isActive ? AppColors.navy : AppColors.border;
    if (error != null) borderColor = Theme.of(context).colorScheme.error;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              // The same dark line as a text box the user clicked on
              border: Border.all(color: borderColor, width: isActive ? 2 : 1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (operation != null) ...[
                  Text(
                    operation!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        text.isEmpty ? 'Enter Amount' : text,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: text.isEmpty
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                          fontSize: text.isEmpty ? 17 : 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete last digit',
                      onPressed: onDeleteDigit,
                      icon: const Icon(Icons.backspace_outlined),
                      color: AppColors.textSecondary,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (error != null) ErrorText(error!),
        ],
      ),
    );
  }
}
