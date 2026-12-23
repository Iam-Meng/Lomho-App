import 'package:flutter/material.dart';

import '../../../../model/challenge.dart';
import '../../../../service/app_services.dart';
import 'progress_card.dart';

/// One saving budget on the Challenges screen.
class ChallengeCard extends StatelessWidget {
  const ChallengeCard({
    super.key,
    required this.challenge,
    required this.onTap,
    required this.onDelete,
  });

  final Challenge challenge;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final int spent = challengeService.getChallengeSpent(
      challenge,
      DateTime.now(),
    );
    final int left = challenge.limit - spent;

    // Stops at the limit, for example $20.00 / $20.00
    final int shown = left < 0 ? challenge.limit : spent;
    final String spentText = challenge.currency.format(shown);
    final String limitText = challenge.currency.format(challenge.limit);

    // For example: Food  |  Cook dinner at home
    String details = challenge.category.name;
    if (challenge.note != '') details = '$details  |  ${challenge.note}';

    return ProgressCard(
      icon: challenge.category.icon,
      name: challenge.name,
      details: details,
      status: challengeService.getStatus(challenge, DateTime.now()),
      amount: shown,
      limit: challenge.limit,
      amountText: '$spentText / $limitText',
      start: challenge.start,
      end: challenge.end,
      // left is negative when the user spent too much
      moneyText: left >= 0
          ? '${challenge.currency.format(left)} left'
          : 'Over the limit',
      onTap: onTap,
      onDelete: onDelete,
    );
  }
}
