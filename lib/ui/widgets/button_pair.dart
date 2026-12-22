import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Two buttons side by side, for example Discard and Save.
class ButtonPair extends StatelessWidget {
  const ButtonPair({
    super.key,
    required this.leftLabel,
    required this.onLeft,
    required this.rightLabel,
    required this.onRight,
    this.leftColor = AppColors.textPrimary,
  });

  final String leftLabel;
  final VoidCallback onLeft;
  final String rightLabel;
  final VoidCallback onRight;
  final Color leftColor; // red for Delete

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onLeft,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: leftColor,
              side: const BorderSide(color: AppColors.border),
            ),
            child: Text(leftLabel),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: onRight,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(rightLabel),
          ),
        ),
      ],
    );
  }
}
