import 'package:flutter/material.dart';

import '../../../../model/category.dart';
import '../../../../model/record.dart';
import '../../../theme/app_colors.dart';

/// One expense or income in the list of records.
class RecordTile extends StatelessWidget {
  const RecordTile({
    super.key,
    required this.record,
    required this.accountName,
    this.onTap,
  });

  final MoneyRecord record;
  final String accountName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isIncome = record.type == RecordType.income;
    final String amount = record.currency.format(record.amount);
    final String details = record.note.isEmpty
        ? accountName
        : '$accountName  |  ${record.note}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        tileColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        leading: Icon(record.category.icon, color: AppColors.textPrimary),
        title: Text(
          record.category.name,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          details,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        trailing: Text(
          isIncome ? '+$amount' : '-$amount',
          style: TextStyle(
            color: isIncome ? AppColors.income : AppColors.expense,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
