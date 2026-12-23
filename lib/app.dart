import 'package:flutter/material.dart';

import 'router.dart';
import 'ui/theme/app_colors.dart';

class LomhoApp extends StatelessWidget {
  const LomhoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.surface,
        inputDecorationTheme: const InputDecorationTheme(
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: AppColors.navy, width: 2),
          ),
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.navy,
        ),
        // App colors used by Flutter's built-in widgets (date/time pickers, dialogs...)
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.navy,
          primary: AppColors.navy, // selected day, OK / Cancel buttons
          surface: AppColors.surface, // white text background
          surfaceContainerHigh: AppColors.surface, // white dialog background
          surfaceContainerHighest: AppColors.background, // hour / minute boxes
          primaryContainer: AppColors.border, // selected hour / minute box
          onPrimaryContainer: AppColors.navy, // text in that box
          tertiaryContainer: AppColors.navy, // selected AM / PM
          onTertiaryContainer: Colors.white, // text on selected AM / PM
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.navy,
          surfaceTintColor: Colors.transparent, // no purple M3 tint on scroll
          elevation: 0,
          scrolledUnderElevation: 0,
          shape: Border(bottom: BorderSide(color: AppColors.border)),
        ),
      ),
      routerConfig: router,
    );
  }
}
