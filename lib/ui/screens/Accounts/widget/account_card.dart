import 'package:flutter/material.dart';

import '../../../../model/account.dart';
import '../../../../model/currency.dart';
import '../../../theme/app_colors.dart';

/// One account on the Manage Bank Account screen.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.account, required this.onTap});

  final Account account;
  final VoidCallback onTap;

  IconData _buildIcon() {
    if (account.type == AccountType.cash) return Icons.payments_outlined;
    if (account.type == AccountType.saving) return Icons.savings_outlined;
    return Icons.account_balance_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final String usd = Currency.usd.format(account.balanceOf(Currency.usd));
    final String khr = Currency.khr.format(account.balanceOf(Currency.khr));

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        tileColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        leading: Icon(_buildIcon(), color: AppColors.textPrimary),
        title: Text(
          account.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '$usd  |  $khr',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        trailing: account.isDefault
            ? const Text(
                'Default',
                style: TextStyle(
                  color: AppColors.income,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              )
            : null,
      ),
    );
  }
}
