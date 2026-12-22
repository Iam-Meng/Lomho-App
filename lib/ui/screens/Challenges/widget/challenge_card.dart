import 'package:flutter/material.dart';

import '../../../../model/challenge.dart';
import '../../../../service/app_services.dart';
import 'progress_card.dart';

/// One saving budget on the Challenges screen.
class ChallengeCard extends StatelessWidget {
  const ChallengeCard({
    super.key,
    required this.challenge,
    required this.onDelete,
  });

  final Challenge challenge;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final int spent = challengeService.getSpent(
      challenge.category,
      challenge.start,
      challenge.end,
      challenge.currency,
    );
    final int left = challenge.limit - spent;

    final String spentText = challenge.currency.format(spent);
    final String limitText = challenge.currency.format(challenge.limit);

    // For example: Food  |  Cook dinner at home
    String details = challenge.category.name;
    if (challenge.note != '') details = '$details  |  ${challenge.note}';

    return ProgressCard(
      icon: challenge.category.icon,
      name: challenge.name,
      details: details,
      status: challengeService.getStatus(challenge, DateTime.now()),
      amount: spent,
      limit: challenge.limit,
      amountText: '$spentText / $limitText',
      end: challenge.end,
      // left is negative when the user spent too much
      moneyText: left >= 0
          ? '${challenge.currency.format(left)} left'
          : '${challenge.currency.format(-left)} over',
      onDelete: onDelete,
    );
  }
}
