import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../model/currency.dart';
import '../../../../service/app_services.dart';

/// The second box of Home: the total balance, and its $ and ៛ parts below.
/// Money in saving accounts is not counted.
class BalanceBox extends StatelessWidget {
  const BalanceBox({
    super.key,
    required this.totalCurrency,
    required this.isVisible,
    required this.onVisibleTap,
    required this.onCurrencyTap,
  });

  final Currency totalCurrency;
  final bool isVisible; // false shows •••• in place of the amounts
  final VoidCallback onVisibleTap;
  final VoidCallback onCurrencyTap;

  // Same style for every balance: USD: 5.00 $ or KHR: 1,000 ៛
  String _formatBalance(Currency currency, int amount) {
    if (!isVisible) return '••••';
    final String code = currency.name.toUpperCase(); // USD or KHR
    return '$code: ${currency.formatNumber(amount)} ${currency.symbol}';
  }

  TextStyle _textStyle(double size, FontWeight weight) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: const Color(0xFF14181F),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTotal(),
          const SizedBox(height: 8),
          // Goes to a second line when the amounts are long
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildSubtotal(Currency.usd),
              _buildSubtotal(Currency.khr),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotal() {
    final int total = accountService.getTotalBalance(totalCurrency);

    return Row(
      children: [
        Text('Total Balance ', style: _textStyle(14, FontWeight.w600)),
        const SizedBox(width: 8),
        Expanded(
          // Makes a long amount smaller, so it stays on one line
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _formatBalance(totalCurrency, total),
              style: _textStyle(20, FontWeight.w800),
            ),
          ),
        ),
        IconButton(
          icon: Icon(
            isVisible
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          tooltip: isVisible ? 'Hide balance' : 'Show balance',
          onPressed: onVisibleTap,
        ),
        IconButton(
          icon: const Icon(Icons.swap_horiz_outlined),
          tooltip: 'KHR/USD',
          onPressed: onCurrencyTap,
        ),
      ],
    );
  }

  Widget _buildSubtotal(Currency currency) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        border: Border.all(color: const Color(0xFFE4E6EE), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _formatBalance(currency, accountService.getSubtotal(currency)),
        style: _textStyle(14, FontWeight.w600),
      ),
    );
  }
}
