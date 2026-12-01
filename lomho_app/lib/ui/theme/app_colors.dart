import 'package:flutter/material.dart';

/// Lomho brand palette, taken from the app logo (navy + mint + gold).
class AppColors {
  AppColors._();

  // Brand
  static const Color navy = Color(0xFF0B1E3F); // logo background
  static const Color mint = Color(0xFF4CC38A); // logo wallet green
  static const Color mintLight = Color(0xFFE6F7EE); // soft mint tint
  static const Color gold = Color(0xFFC9A55C); // logo coin accent

  // Medals (progress bar markers)
  static const Color silver = Color(0xFFA7B1BE);
  static const Color bronze = Color(0xFFC0773F);

  // Money
  static const Color income = Color(0xFF17804F);
  static const Color expense = Color(0xFFE5484D);

  // Surfaces
  static const Color background = Color(0xFFF6F8FA);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE4E6EE);
  // Matches the background baked into assets/welcome-screen-riel-usd.webp.
  static const Color welcomeBackground = Color(0xFFF5F3FB); // soft lavender

  // Text
  static const Color textPrimary = navy;
  static const Color textSecondary = Color(0xFF6B7280);
}
