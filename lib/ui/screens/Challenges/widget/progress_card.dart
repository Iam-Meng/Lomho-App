import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../model/challenge.dart';
import '../../../theme/app_colors.dart';

/// How long until the end, for example: 9 days left
String timeLeft(DateTime end, DateTime now) {
  // Compares only the days, without the time
  final DateTime endDay = DateTime.utc(end.year, end.month, end.day);
  final DateTime today = DateTime.utc(now.year, now.month, now.day);
  final int days = endDay.difference(today).inDays;
  if (days == 0) return 'Ends today';
  return days == 1 ? '1 day left' : '$days days left';
}

/// The box with a progress bar, used by ChallengeCard and GoalCard.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.icon,
    required this.name,
    required this.details,
    required this.status,
    required this.amount,
    required this.limit,
    required this.amountText,
    required this.start,
    required this.end,
    required this.moneyText,
    required this.onTap,
    required this.onDelete,
  });

  final IconData icon;
  final String name;
  final String details; // for example: Food  |  Cook dinner at home
  final ChallengeStatus status;
  final int amount; // the money spent or saved
  final int limit; // the money of a full bar
  final String amountText; // above the bar, for example $5.00 / $20.00
  final DateTime start;
  final DateTime end;
  final String moneyText; // above the bar, for example $15.00 left
  final VoidCallback onTap;
  final VoidCallback onDelete;

  String _buildTimeText() {
    if (status == ChallengeStatus.upcoming) return 'Not started yet';
    if (status == ChallengeStatus.ongoing) return timeLeft(end, DateTime.now());
    return 'Finished';
  }

  Color _buildColor() {
    if (status == ChallengeStatus.failed) return AppColors.expense;
    if (status == ChallengeStatus.completed) return AppColors.income;
    return AppColors.navy;
  }

  @override
  Widget build(BuildContext context) {
    final Color color = _buildColor();
    final DateFormat dateFormat = DateFormat('d MMM yyyy, h:mm a');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.textPrimary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  status.label,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete challenge',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    details,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildRow('Start', dateFormat.format(start)),
                  const SizedBox(height: 4),
                  _buildRow('End', dateFormat.format(end)),
                  const SizedBox(height: 4),
                  _buildRow(amountText, moneyText),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: amount / limit, // 1 is full
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                    color: color,
                    backgroundColor: AppColors.border,
                  ),
                  const SizedBox(height: 8),
                  _buildRow(_buildTimeText(), ''),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // One text on the left and one on the right.
  Widget _buildRow(String leftText, String rightText) {
    const style = TextStyle(color: AppColors.textSecondary, fontSize: 13);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(leftText, style: style)),
        const SizedBox(width: 8),
        Text(rightText, style: style),
      ],
    );
  }
}
