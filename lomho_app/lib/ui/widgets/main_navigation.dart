import 'package:flutter/material.dart';

import '../../model/user_settings.dart';
import '../../utils/sample_data.dart';
import '../screens/accounts/accounts_screen.dart';
import '../screens/add_record/add_record_screen.dart';
import '../screens/challenges/challenges_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/records/records_screen.dart';
import '../theme/app_colors.dart';

/// Stateful because it remembers which tab is selected (_index).
/// The centre "+" is an action, not a tab: it opens Add record as a modal.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, required this.settings});

  final UserSettings settings;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0; // 0 Home, 1 Records, 2 Challenges, 3 Accounts

  // TEMPORARY: swap for the services when they exist.
  final _accounts = SampleData.accounts();
  final _records = SampleData.records();
  final _challenges = SampleData.challenges();

  void _select(int i) => setState(() => _index = i);

  void _openAddRecord() {
    Navigator.of(context).push(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => const AddRecordScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps every tab alive, so scroll position and Home's
      // month/hide state survive when you switch tabs.
      body: IndexedStack(
        index: _index,
        children: [
          // HomeScreen(
          //   settings: widget.settings,
          //   accounts: _accounts,
          //   records: _records,
          //   challenges: _challenges,
          //   onAddRecord: _openAddRecord,
          //   onSeeRecords: () => _select(1),
          //   onSeeChallenges: () => _select(2),
          // ),
          const RecordsScreen(),
          const ChallengesScreen(),
          const AccountScreen(),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        index: _index,
        onSelect: _select,
        onAdd: _openAddRecord,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onSelect, required this.onAdd});

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      child: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: scheme.outline))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                _Item(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home', selected: index == 0, onTap: () => onSelect(0)),
                _Item(icon: Icons.list_alt_outlined, activeIcon: Icons.list_alt, label: 'Records', selected: index == 1, onTap: () => onSelect(1)),
                Expanded(
                  child: Center(
                    child: Transform.translate(
                      offset: const Offset(0, -14),
                      child: Semantics(
                        button: true,
                        label: 'Add record',
                        child: SizedBox(
                          width: 58,
                          height: 58,
                          child: FilledButton(
                            onPressed: onAdd,
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.zero,
                              backgroundColor: AppColors.mint,
                              foregroundColor: AppColors.navy,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            child: const Icon(Icons.add, size: 28),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _Item(icon: Icons.emoji_events_outlined, activeIcon: Icons.emoji_events, label: 'Challenges', selected: index == 2, onTap: () => onSelect(2)),
                _Item(icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet, label: 'Accounts', selected: index == 3, onTap: () => onSelect(3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color color = selected ? scheme.onSurface : scheme.onSurfaceVariant;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? activeIcon : icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
