import 'package:flutter/material.dart';

import '../../../../model/saving_goal.dart';
import '../../../../service/app_services.dart';
import 'progress_card.dart';

/// One saving goal on the Challenges screen.
class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.goal, required this.onDelete});

  final SavingGoal goal;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final int saved = goalService.getSaved(goal.accountId, goal.currency);
    final String savedText = goal.currency.format(saved);
    final String targetText = goal.currency.format(goal.target);

    // Never below 0 when the user saved more than the target
    final int left = saved >= goal.target ? 0 : goal.target - saved;

    // For example: Savings  |  For my new laptop
    String details = storage.getAccount(goal.accountId).name;
    if (goal.note != '') details = '$details  |  ${goal.note}';

    return ProgressCard(
      icon: Icons.savings_outlined,
      name: goal.name,
      details: details,
      status: goalService.getStatus(goal, DateTime.now()),
      amount: saved,
      limit: goal.target,
      amountText: '$savedText / $targetText',
      end: goal.end,
      moneyText: '${goal.currency.format(left)} to go',
      onDelete: onDelete,
    );
  }
}
