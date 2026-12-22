import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../model/challenge.dart';
import '../../../model/saving_goal.dart';
import '../../../service/app_services.dart';
import '../../theme/app_colors.dart';
import '../../widgets/confirm_dialog.dart';
import '../Homes/widget/home_navigation.dart';
import 'widget/challenge_card.dart';
import 'widget/goal_card.dart';

/// The list of all saving budgets and saving goals, newest first.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  // Opens the form, then shows the list again because it may have changed.
  Future<void> _create() async {
    await context.push('/create-challenge');
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _delete(Challenge challenge) async {
    final bool confirmed = await showConfirmDialog(
      context,
      'Are you sure you want to delete this challenge? '
      'Your records will stay.',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      challengeService.deleteChallenge(challenge.id);
    });
  }

  Future<void> _deleteGoal(SavingGoal goal) async {
    final bool confirmed = await showConfirmDialog(
      context,
      'Are you sure you want to delete this goal? '
      'Your money will stay in the account.',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      goalService.deleteGoal(goal.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Challenge> challenges = challengeService.getAll();
    final List<SavingGoal> goals = goalService.getAll();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Challenges',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(onPressed: _create, child: const Text('Create')),
          const SizedBox(width: 8),
        ],
      ),
      body: challenges.isEmpty && goals.isEmpty
          ? const Center(
              child: Text(
                'No challenge yet. Tap Create to add one.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (challenges.isNotEmpty)
                  _buildTitle('Saving Budget', challenges.length),
                for (final challenge in challenges.reversed)
                  ChallengeCard(
                    challenge: challenge,
                    onDelete: () => _delete(challenge),
                  ),
                if (goals.isNotEmpty) _buildTitle('Saving Goal', goals.length),
                for (final goal in goals.reversed)
                  GoalCard(goal: goal, onDelete: () => _deleteGoal(goal)),
              ],
            ),
      bottomNavigationBar: HomeNavigation(
        selectedIndex: 4,
        onRecordAdded: () => setState(() {}),
      ),
    );
  }

  // The title of a group and how many cards it has
  Widget _buildTitle(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          Text(
            count == 1 ? '1 challenge' : '$count challenges',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
