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
