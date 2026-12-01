import 'package:flutter/material.dart';

import '../../model/challenge.dart';
import '../../model/money.dart';
import '../../utils/date_format.dart';
import '../../utils/money_format.dart';
import '../theme/app_colors.dart';
import '../theme/category_style.dart';
import 'progress_bar.dart';

/// Small card for a running challenge. Stateless: [spent] is worked out
/// by the caller with challenge.spent(records).
class ChallengeCard extends StatelessWidget {
  const ChallengeCard({
    super.key,
    required this.challenge,
    required this.spent,
    this.hidden = false,
    this.onTap,
  });

  final Challenge challenge;
  final Money spent;
  final bool hidden;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = CategoryStyle.of(challenge.category.id);
    final double used = challenge.limit.amount <= 0
        ? 0
        : spent.amount / challenge.limit.amount;

    final Medal? pace = challenge.paceMedal(spent);
    final (String paceLabel, Color paceColor) = switch (pace) {
      Medal.gold => ('Gold pace', AppColors.gold),
      Medal.silver => ('Silver pace', AppColors.silver),
      Medal.bronze => ('Bronze pace', AppColors.bronze),
      Medal.none => ('No medal yet', scheme.onSurfaceVariant),
      null => ('Over limit', AppColors.expense),
    };

    final String amounts = hidden
        ? hiddenAmount
        : '${formatMoney(spent)} of ${formatMoney(challenge.limit)}';

    return SizedBox(
      width: 236,
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: style.color.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(style.icon, size: 20, color: scheme.onSurface),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            challenge.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            daysLeftLabel(challenge.end),
                            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ProgressBar(value: used),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        amounts,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(color: paceColor, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          paceLabel,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
