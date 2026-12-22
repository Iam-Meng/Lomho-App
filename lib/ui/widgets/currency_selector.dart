import 'package:flutter/material.dart';

import '../../model/currency.dart';
import '../theme/app_colors.dart';

/// The two small buttons: $ and ៛.
/// Used by the Settings, account form and Transfer screens.
class CurrencySelector extends StatelessWidget {
  const CurrencySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Currency selected;
  final ValueChanged<Currency> onChanged; // gives back the tapped currency

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildButton(Currency.usd),
        const SizedBox(width: 6),
        _buildButton(Currency.khr),
      ],
    );
  }

  Widget _buildButton(Currency currency) {
    final bool isSelected = selected == currency;

    return OutlinedButton(
      onPressed: () => onChanged(currency),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(40, 40),
        padding: EdgeInsets.zero,
        backgroundColor: isSelected ? AppColors.navy : AppColors.surface,
        foregroundColor: isSelected ? Colors.white : AppColors.textPrimary,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(currency.symbol),
    );
  }
}
