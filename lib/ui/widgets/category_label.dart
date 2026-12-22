import 'package:flutter/material.dart';

import '../../model/category.dart';

/// The icon and the name of a category, side by side.
class CategoryLabel extends StatelessWidget {
  const CategoryLabel(this.category, {super.key, this.iconSize = 16});

  final Category category;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(category.icon, size: iconSize),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
