import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

/// The bar at the bottom of Home, Account, Records and Challenge.
class HomeNavigation extends StatelessWidget {
  const HomeNavigation({
    super.key,
    required this.selectedIndex,
    this.onRecordAdded,
  });

  final int selectedIndex;
  // Called when Add Record closes, so the screen can show the new data
  final VoidCallback? onRecordAdded;

  static const _destinations = [
    _NavigationDestination('Home', Icons.home_outlined, '/home'),
    _NavigationDestination(
      'Account',
      Icons.account_balance_outlined,
      '/accounts',
    ),
    _NavigationDestination('Add Record', Icons.add, '/add-record'),
    _NavigationDestination('Records', Icons.receipt_long_outlined, '/records'),
    _NavigationDestination(
      'Challenge',
      Icons.emoji_events_outlined,
      '/challenges',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 68,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            for (var index = 0; index < _destinations.length; index++)
              Expanded(
                child: _NavigationButton(
                  destination: _destinations[index],
                  selected: index == selectedIndex,
                  onPressed: () async {
                    final path = _destinations[index].path;
                    if (index == 2) {
                      await context.push(path);
                      if (context.mounted) onRecordAdded?.call();
                    } else {
                      context.go(path);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({
    required this.destination,
    required this.selected,
    required this.onPressed,
  });

  final _NavigationDestination destination;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isAddButton = destination.path == '/add-record';
    final color = selected ? AppColors.navy : AppColors.textSecondary;

    return InkWell(
      onTap: onPressed,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: isAddButton ? 34 : null,
            height: isAddButton ? 34 : null,
            alignment: Alignment.center,
            decoration: isAddButton
                ? const BoxDecoration(
                    color: AppColors.navy,
                    shape: BoxShape.circle,
                  )
                : null,
            child: Icon(
              destination.icon,
              size: isAddButton ? 24 : 22,
              color: isAddButton ? Colors.white : color,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            destination.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationDestination {
  const _NavigationDestination(this.label, this.icon, this.path);

  final String label;
  final IconData icon;
  final String path;
}
