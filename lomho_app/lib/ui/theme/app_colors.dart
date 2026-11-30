import 'package:flutter/material.dart';

/// Lomho brand palette, taken from the app logo (navy + mint + gold).
class AppColors {
  AppColors._();

  // Brand
  static const Color navy = Color(0xFF0B1E3F); // logo background
  static const Color mint = Color(0xFF4CC38A); // logo wallet green
  static const Color mintLight = Color(0xFFE6F7EE); // soft mint tint
  static const Color gold = Color(0xFFC9A55C); // logo coin accent

  // Surfaces
  static const Color background = Color(0xFFF6F8FA);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE4E6EE);

  // Text
  static const Color textPrimary = navy;
  static const Color textSecondary = Color(0xFF6B7280);
}
