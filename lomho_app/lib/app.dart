import 'package:flutter/material.dart';

import 'ui/screens/onboarding/welcome_screen.dart';
import 'ui/theme/app_theme.dart';
import 'ui/theme/theme_controller.dart';

class LomhoApp extends StatelessWidget {
  const LomhoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          // TODO: Add locale settings.
          home: const WelcomeScreen(),
        );
      },
    );
  }
}
