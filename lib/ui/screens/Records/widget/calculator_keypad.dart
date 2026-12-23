import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

/// The calculator keys at the bottom of Add Record.
class CalculatorKeypad extends StatelessWidget {
  const CalculatorKeypad({super.key, required this.onKeyPressed});

  final ValueChanged<String> onKeyPressed;

  static const _keys = [
    ['+', '7', '8', '9'],
    ['-', '4', '5', '6'],
    ['*', '1', '2', '3'],
    ['/', '.', '0', '='],
  ];

  @override
  Widget build(BuildContext context) {
    // Lower keys on a small phone, so the date and time stay visible
    final bool isSmall = MediaQuery.sizeOf(context).height < 650;

    return Container(
      height: isSmall ? 156 : 216,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          for (final row in _keys)
            Expanded(
              child: Row(
                children: [
                  for (final key in row) Expanded(child: _buildKey(key)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKey(String key) {
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: () => onKeyPressed(key),
        child: Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            border: Border(
              right: BorderSide(color: AppColors.border),
              bottom: BorderSide(color: AppColors.border),
            ),
          ),
          child: Text(
            key,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
