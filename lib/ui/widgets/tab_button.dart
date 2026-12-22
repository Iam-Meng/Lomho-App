import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// One button of a row where only one can be chosen. The chosen one is dark.
/// Used by Add Record (Expense / Income / Transfer) and Records.
class TabButton extends StatelessWidget {
  const TabButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: isSelected ? Colors.white : AppColors.textPrimary,
          backgroundColor: isSelected ? AppColors.navy : AppColors.surface,
          side: BorderSide(
            color: isSelected ? AppColors.navy : AppColors.border,
          ),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
