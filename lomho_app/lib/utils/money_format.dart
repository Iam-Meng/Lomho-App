// import 'package:intl/intl.dart';

// import '../model/currency.dart';
// import '../model/money.dart';

// final NumberFormat _dollarFormat = NumberFormat('#,##0.00');
// final NumberFormat _rielFormat = NumberFormat('#,##0');

// /// Shown instead of an amount when the user hides their money.
// const String hiddenAmount = '••••';

// /// "$12.50" or "៛8,000" (no sign).
// String _plain(Money money) {
//   final int abs = money.amount.abs();
//   if (money.currency == Currency.usd) {
//     return '\$${_dollarFormat.format(abs / 100)}';
//   }
//   return '៛${_rielFormat.format(abs)}';
// }

// /// "$12.50", or "−$12.50" if the amount is below 0.
// String formatMoney(Money money) {
//   return money.amount < 0 ? '−${_plain(money)}' : _plain(money);
// }

// /// "+$350.00" for income, "−$2.50" for expense.
// String formatSigned(Money money, {required bool isIncome}) {
//   return '${isIncome ? '+' : '−'}${_plain(money)}';
// }
