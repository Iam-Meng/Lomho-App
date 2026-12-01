import 'package:flutter/material.dart';

import '../../../../model/money.dart';
import '../../../../utils/date_format.dart';
import '../../../../utils/money_format.dart';
import '../../../theme/app_colors.dart';

/// "< November 2026 >" and the Money in / Money out tiles.
/// Stateless: the chosen month lives in HomeScreen.
class MonthSummary extends StatelessWidget {
  const MonthSummary({
    super.key,
    required this.month,
    required this.moneyIn,
    required this.moneyOut,
    required this.hidden,
    required this.onPrevious,
    required this.onNext, // null = can't go past the current month
  });

  final DateTime month;
  final Money moneyIn;
  final Money moneyOut;
  final bool hidden;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Previous month',
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              formatMonthYear(month),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            IconButton(
              tooltip: 'Next month',
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _Tile(
                label: 'Money in',
                icon: Icons.south,
                color: AppColors.income,
                value: hidden ? hiddenAmount : '+${formatMoney(moneyIn)}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Tile(
                label: 'Money out',
                icon: Icons.north,
                color: AppColors.expense,
                value: hidden ? hiddenAmount : '−${formatMoney(moneyOut)}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.icon, required this.color, required this.value});

  final String label;
  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}
