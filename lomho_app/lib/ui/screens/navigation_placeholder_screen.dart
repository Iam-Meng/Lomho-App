import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'Homes/widget/home_navigation.dart';

class NavigationPlaceholderScreen extends StatelessWidget {
  const NavigationPlaceholderScreen({
    super.key,
    required this.title,
    required this.selectedIndex,
  });

  final String title;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title screen coming soon',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
        ),
      ),
      bottomNavigationBar: HomeNavigation(selectedIndex: selectedIndex),
    );
  }
}
