import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Challenge progress with small Gold / Silver / Bronze markers at 25/50/75%.
/// Stateless: it only draws the number it is given.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, this.showMedalMarkers = true});

  /// 0.0 to 1.0 (values outside are clamped).
  final double value;
  final bool showMedalMarkers;

  @override
  Widget build(BuildContext context) {
    final double v = value.clamp(0.0, 1.0);
    final Color track = Theme.of(context).colorScheme.outline.withValues(alpha: 0.5);
    final Color fill = value > 1 ? AppColors.expense : AppColors.mint;

    return SizedBox(
      height: 16,
      child: LayoutBuilder(
        builder: (context, box) {
          final double w = box.maxWidth;
          Widget marker(double at, Color color) => Positioned(
                left: w * at - 1.5,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 3,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );

          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 10,
                decoration: BoxDecoration(
                  color: track,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              Container(
                height: 10,
                width: w * v,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              if (showMedalMarkers) ...[
                marker(0.25, AppColors.gold),
                marker(0.50, AppColors.silver),
                marker(0.75, AppColors.bronze),
              ],
            ],
          );
        },
      ),
    );
  }
}
