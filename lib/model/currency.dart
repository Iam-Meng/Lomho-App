import 'dart:math';

import 'package:intl/intl.dart';

enum Currency {
  usd('\$', 2),
  khr('៛', 0);

  final String symbol;
  final int decimals;

  const Currency(this.symbol, this.decimals);

  int toMinor(double value) => (value * pow(10, decimals)).round();

  String format(int amount) => '$symbol${formatNumber(amount)}';

  /// Same as format, but without the symbol: 2.50 for USD, 100,000 for KHR
  String formatNumber(int amount) {
    if (this == Currency.khr) return NumberFormat('#,##0').format(amount);
    final value = amount / pow(10, decimals);
    return value.toStringAsFixed(decimals);
  }

  /// Reads an amount the user typed: '100,000' gives 100000 for KHR.
  /// Returns null if the text is not a number.
  int? parse(String text) {
    final value = double.tryParse(text.replaceAll(',', ''));
    if (value == null) return null;
    return toMinor(value);
  }
}
