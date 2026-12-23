import 'package:flutter/material.dart';

import '../../../../model/category.dart';
import '../../../../model/currency.dart';
import '../../../../model/record_filter.dart';
import '../../../../service/app_services.dart';
import '../../../theme/app_colors.dart';

/// The three boxes of Records: Expense, Income and Total of one month.
class MonthSummary extends StatelessWidget {
  const MonthSummary({
    super.key,
    required this.month,
    required this.filter,
    required this.defaultCurrency,
  });

  final DateTime month;
  final RecordFilter filter;
  final Currency defaultCurrency; // used when the filter has no currency

  @override
  Widget build(BuildContext context) {
    final Currency currency = filter.currency == ''
        ? defaultCurrency
        : Currency.values.byName(filter.currency.toLowerCase());
    int getTotal(RecordType type) =>
        recordService.getMonthTotal(type, month, filter, currency);
    final int expense = getTotal(RecordType.expense);
    final int income = getTotal(RecordType.income);
    final int total = income - expense;
    final String sign = total < 0 ? '-' : '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Row(
        children: [
          _buildBox('Expense', currency.format(expense)),
          const SizedBox(width: 8),
          _buildBox('Income', currency.format(income)),
          const SizedBox(width: 8),
          _buildBox('Total', '$sign${currency.format(total.abs())}'),
        ],
      ),
    );
  }

  Widget _buildBox(String label, String amount) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            // Makes a long amount smaller, so it stays on one line
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                amount,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
