import 'package:flutter/material.dart';

/// Icon and color for a category id. Keeps the look out of the model.
class CategoryStyle {
  final IconData icon;
  final Color color;

  const CategoryStyle(this.icon, this.color);

  static const CategoryStyle _other =
      CategoryStyle(Icons.more_horiz, Color(0xFF90A4AE));

  static const Map<String, CategoryStyle> _styles = {
    'food': CategoryStyle(Icons.restaurant, Color(0xFFFF8A65)),
    'drinks': CategoryStyle(Icons.local_cafe_outlined, Color(0xFFA1887F)),
    'transport': CategoryStyle(Icons.directions_bus_outlined, Color(0xFF4FC3F7)),
    'shopping': CategoryStyle(Icons.shopping_bag_outlined, Color(0xFFF06292)),
    'games': CategoryStyle(Icons.sports_esports_outlined, Color(0xFFBA68C8)),
    'bills': CategoryStyle(Icons.receipt_long_outlined, Color(0xFF7986CB)),
    'study': CategoryStyle(Icons.school_outlined, Color(0xFF4DB6AC)),
    'salary': CategoryStyle(Icons.work_outline, Color(0xFFFFB020)),
    'allowance': CategoryStyle(Icons.account_balance_wallet_outlined, Color(0xFFFFB020)),
    'part_time': CategoryStyle(Icons.work_history_outlined, Color(0xFFFFB020)),
    'gift': CategoryStyle(Icons.card_giftcard, Color(0xFFFFB020)),
    'sale': CategoryStyle(Icons.sell_outlined, Color(0xFFFFB020)),
  };

  /// Pass null for a transfer.
  static CategoryStyle of(String? categoryId) {
    if (categoryId == null) {
      return const CategoryStyle(Icons.swap_horiz, Color(0xFF90A4AE));
    }
    return _styles[categoryId] ?? _other;
  }

  static CategoryStyle get other => _other;
}
