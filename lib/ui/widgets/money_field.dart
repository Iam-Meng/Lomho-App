import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../model/currency.dart';
import 'form_style.dart';

/// A box where the user can only type an amount of money.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.currency,
    required this.validator,
    this.instantError,
  });

  final TextEditingController controller;
  final Currency currency;
  final String? Function(String?) validator; // checked when the user saves
  final String? instantError; // shown immediately, null means no error

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        if (currency == Currency.usd) ...[
          // numbers, then one dot, then at most 2 numbers: 12.50
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          LengthLimitingTextInputFormatter(12),
        ] else
          RielFormatter(),
      ],
      decoration: boxDecoration(currency.name.toUpperCase()), // USD or KHR
      validator: validator,
      forceErrorText: instantError,
    );
  }
}

/// Adds the commas while the user types: 100000 becomes 100,000
class RielFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue, // before the user typed
    TextEditingValue newValue, // after the user typed
  ) {
    // Keep only the numbers (Riel has no decimals)
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > 12) return oldValue; // too long, ignore the new key

    final text = Currency.khr.formatNumber(int.parse(digits));

    // Keep the cursor where it was, counted from the end of the text
    final afterCursor = newValue.text.length - newValue.selection.end;
    int cursor = text.length - afterCursor;
    if (cursor < 0) cursor = 0;
    // Stay before a comma, so the delete key always deletes a number
    if (cursor > 0 && text[cursor - 1] == ',') cursor--;

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}
