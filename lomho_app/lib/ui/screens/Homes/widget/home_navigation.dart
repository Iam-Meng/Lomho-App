import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../theme/app_colors.dart';

class HomeNavigation extends StatelessWidget {
  const HomeNavigation({super.key, required this.selectedIndex});

  final int selectedIndex;

  static const _destinations = [
    _NavigationDestination('Home', Icons.home_outlined, '/home'),
    _NavigationDestination('Analysis', Icons.bar_chart_outlined, '/analysis'),
    _NavigationDestination('Add Record', Icons.add, '/add-record'),
    _NavigationDestination('Records', Icons.receipt_long_outlined, '/records'),
    _NavigationDestination(
      'Challenge',
      Icons.emoji_events_outlined,
      '/challenge',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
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
                  onPressed: () {
                    final path = _destinations[index].path;
                    if (index == 2) {
                      context.push(path);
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

    return IconButton(
      tooltip: destination.label,
      onPressed: onPressed,
      icon: Container(
        width: isAddButton ? 42 : null,
        height: isAddButton ? 42 : null,
        alignment: Alignment.center,
        decoration: isAddButton
            ? const BoxDecoration(color: AppColors.navy, shape: BoxShape.circle)
            : null,
        child: Icon(
          destination.icon,
          size: isAddButton ? 28 : 24,
          color: isAddButton
              ? Colors.white
              : selected
              ? AppColors.navy
              : AppColors.textSecondary,
        ),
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
