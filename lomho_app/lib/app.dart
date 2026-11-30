import 'package:flutter/material.dart';

import 'ui/screens/onboarding/welcome_screen.dart';
import 'ui/theme/app_theme.dart';

class LomhoApp extends StatelessWidget {
  const LomhoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // TODO: Add locale settings.
      home: const WelcomeScreen(),
    );
  }
}
