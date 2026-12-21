import 'package:flutter/material.dart';

import '../navigation_placeholder_screen.dart';

class RecordScreen extends StatelessWidget {
  const RecordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const NavigationPlaceholderScreen(
      title: 'Records',
      selectedIndex: 3,
    );
  }
}
