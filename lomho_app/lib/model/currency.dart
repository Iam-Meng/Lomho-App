import 'dart:math';

enum Currency {
  usd('\$', 2),
  khr('៛', 0);

  final String symbol;
  final int decimals;

  const Currency(this.symbol, this.decimals);

  int toMinor(double value) => (value * pow(10, decimals)).round();

  String format(int amount) {
    final value = amount / pow(10, decimals);
    return '$symbol${value.toStringAsFixed(decimals)}';
  }
}
