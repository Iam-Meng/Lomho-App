import 'package:flutter/material.dart';

import '../../model/money_record.dart';
import '../../utils/date_format.dart';
import '../../utils/money_format.dart';
import '../theme/app_colors.dart';
import '../theme/category_style.dart';

/// One row of a records list. Stateless: everything comes from [record].
class RecordTile extends StatelessWidget {
  const RecordTile({super.key, required this.record, this.hidden = false});

  final MoneyRecord record;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = CategoryStyle.of(record.category?.id);

    final String amount;
    final Color amountColor;
    if (hidden) {
      amount = hiddenAmount;
      amountColor = scheme.onSurface;
    } else if (record.isTransfer()) {
      amount = formatMoney(record.money);
      amountColor = scheme.onSurface;
    } else {
      amount = formatSigned(record.money, isIncome: record.isIncome());
      amountColor = record.isIncome() ? AppColors.income : AppColors.expense;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: style.color.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(style.icon, size: 20, color: scheme.onSurface),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '${record.account.name} · ${formatRecordTime(record.dateTime)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: amountColor,
            ),
          ),
        ],
      ),
    );
  }
}
