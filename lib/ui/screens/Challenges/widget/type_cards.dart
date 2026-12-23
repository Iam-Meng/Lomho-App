import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

/// The two cards of Create Challenge: Saving Budget and Saving Goal.
class TypeCards extends StatelessWidget {
  const TypeCards({super.key, required this.isGoal, required this.onChanged});

  final bool isGoal; // false is Saving Budget, true is Saving Goal
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildCard(
          false,
          Icons.receipt_long_outlined,
          'Saving Budget',
          'Spending limit',
        ),
        const SizedBox(width: 12),
        _buildCard(
          true,
          Icons.savings_outlined,
          'Saving Goal',
          'Target to save',
        ),
      ],
    );
  }

  // The chosen card is dark
  Widget _buildCard(bool goal, IconData icon, String title, String details) {
    final bool isSelected = isGoal == goal;

    return Expanded(
      child: OutlinedButton(
        onPressed: () => onChanged(goal),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
          foregroundColor: isSelected ? Colors.white : AppColors.textPrimary,
          backgroundColor: isSelected ? AppColors.navy : AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(details, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
