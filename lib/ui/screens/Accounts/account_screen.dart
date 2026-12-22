import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../service/app_services.dart';
import '../../theme/app_colors.dart';
import '../Homes/widget/home_navigation.dart';
import 'widget/account_card.dart';

/// Manage Bank Account: the list of all accounts.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  // Opens another screen, then shows the list again because it may have changed.
  Future<void> _open(String path) async {
    await context.push(path);
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final accounts = accountService.getAll();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Manage Bank Account',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: accounts.isEmpty
                  ? const Center(
                      child: Text(
                        'No account yet. Tap Create to add one.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        for (final account in accounts)
                          AccountCard(
                            account: account,
                            onTap: () => _open('/edit-account/${account.id}'),
                          ),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: FilledButton(
                onPressed: () => _open('/create-account'),
                style: FilledButton.styleFrom(
                  // Half of the screen width
                  fixedSize: Size(MediaQuery.sizeOf(context).width / 2, 52),
                ),
                child: const Text('Create'),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: HomeNavigation(
        selectedIndex: 1,
        onRecordAdded: () => setState(() {}),
      ),
    );
  }
}
