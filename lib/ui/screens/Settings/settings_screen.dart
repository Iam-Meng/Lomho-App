import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../model/currency.dart';
import '../../../service/app_services.dart';
import '../../../service/setting_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/currency_selector.dart';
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
    final bool confirmed = await showConfirmDialog(
      context,
      'Are you sure you want to delete all data? This cannot be undone.',
    );
    if (!confirmed) return;

    await SettingsService().deleteAllData();
    accountService.deleteAllAccounts();
    challengeService.deleteAllChallenges();
    goalService.deleteAllGoals();
    categoryService.deleteAll();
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
              icon: Icons.monetization_on_outlined,
              label: 'Default Currency',
              trailing: CurrencySelector(
                selected: _currency,
                onChanged: _changeCurrency,
              ),
            ),
            SettingsTile(
              icon: Icons.lock_outline,
              label: 'Exchange Rate',
              trailing: Text(
                '\$1 = ${Currency.khr.formatNumber(SettingsService.exchangeRate)}៛',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
}
