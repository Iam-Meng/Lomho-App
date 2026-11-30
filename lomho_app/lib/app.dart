import 'package:flutter/material.dart';

import 'UI/screens/welcome_screen.dart';

class LomhoApp extends StatelessWidget {
  const LomhoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // TODO: Add Lomho theme and locale settings.
      home: const WelcomeScreen(),
    );
  }
}
