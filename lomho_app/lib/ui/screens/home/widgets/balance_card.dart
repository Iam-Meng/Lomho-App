import 'package:flutter/material.dart';

import '../../../../model/money.dart';
import '../../../../utils/money_format.dart';
import '../../../theme/app_colors.dart';

/// The navy "TOTAL BALANCE" card. Stateless: whether amounts are hidden
/// lives in HomeScreen, and this card just reports the tap.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.total,
    required this.totalOther,
    required this.accountCount,
    required this.usdHeld,
    required this.rielHeld,
    required this.hidden,
    required this.onToggleHidden,
  });

  final Money total;
  final Money totalOther;
  final int accountCount;
  final Money usdHeld;
  final Money rielHeld;
  final bool hidden;
  final VoidCallback onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final String accounts = accountCount == 1 ? '1 account' : '$accountCount accounts';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL BALANCE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              TextButton.icon(
                onPressed: onToggleHidden,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: const StadiumBorder(),
                ),
                icon: Icon(
                  hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 16,
                ),
                label: Text(
                  hidden ? 'Show' : 'Hide',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hidden ? hiddenAmount : formatMoney(total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '≈ ${hidden ? hiddenAmount : formatMoney(totalOther)} · $accounts',
            style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _Pocket(label: '\$ Dollars', value: hidden ? hiddenAmount : formatMoney(usdHeld))),
              const SizedBox(width: 8),
              Expanded(child: _Pocket(label: '៛ Riels', value: hidden ? hiddenAmount : formatMoney(rielHeld))),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pocket extends StatelessWidget {
  const _Pocket({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.mint, fontSize: 11, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
