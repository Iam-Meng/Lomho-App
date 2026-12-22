import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../model/currency.dart';
import '../../../service/setting_service.dart';
import '../../theme/app_colors.dart';
import 'widget/settings_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Currency _currency = Currency.usd;

  @override
  void initState() {
    super.initState();
    _loadCurrency();
  }

  Future<void> _loadCurrency() async {
    final currency = await SettingsService().loadCurrency();
    if (!mounted) return;
    setState(() {
      _currency = currency;
    });
  }

  Future<void> _changeCurrency(Currency currency) async {
    setState(() {
      _currency = currency;
    });
    await SettingsService().saveCurrency(currency);
  }

  // Asks the user first, then deletes everything and goes back to Welcome.
  Future<void> _deleteAllData() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: const Text(
          'Are you sure you want to delete all data? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Back'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    // confirmed is null when the user taps outside the pop-up
    if (confirmed != true) return;

    await SettingsService().deleteAllData();
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SettingsTile(
              icon: Icons.account_circle_outlined,
              label: 'Profile',
              onTap: () => context.push('/edit-profile'),
            ),
            SettingsTile(
              icon: Icons.account_balance_outlined,
              label: 'Manage Bank Account',
              onTap: () => context.push('/accounts'),
            ),
            SettingsTile(
              icon: Icons.monetization_on_outlined,
              label: 'Default Currency',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildCurrencyButton(Currency.usd),
                  const SizedBox(width: 6),
                  _buildCurrencyButton(Currency.khr),
                ],
              ),
            ),
            const SettingsTile(
              icon: Icons.lock_outline,
              label: 'Exchange Rate',
              trailing: Text(
                '\$1 = ${SettingsService.exchangeRate}៛',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SettingsTile(
              icon: Icons.sell_outlined,
              label: 'Add New Category',
              onTap: () => context.push('/add-category'),
            ),
            const SizedBox(height: 60),
            SettingsTile(
              icon: Icons.delete_outline,
              label: 'Delete all data',
              color: AppColors.expense,
              onTap: _deleteAllData,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrencyButton(Currency currency) {
    final bool selected = _currency == currency;

    return OutlinedButton(
      onPressed: () => _changeCurrency(currency),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(40, 40),
        padding: EdgeInsets.zero,
        backgroundColor: selected ? AppColors.navy : AppColors.surface,
        foregroundColor: selected ? Colors.white : AppColors.textPrimary,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(currency.symbol),
    );
  }
}
