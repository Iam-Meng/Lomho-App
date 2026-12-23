import '../model/account.dart';
import '../model/challenge.dart';
import '../model/currency.dart';
import '../model/saving_goal.dart';
import 'account_service.dart';
import 'storage_service.dart';

class GoalService {
  final StorageService _storage;
  final AccountService _accountService;

  GoalService(this._storage, this._accountService);

  List<SavingGoal> getAll() => List.unmodifiable(_storage.goals);

  /// Adds a goal, or changes the one with this id.
  /// A finished goal keeps its result, so it cannot be changed.
  SavingGoal saveGoal({
    String? id, // null for a new goal
    required String name,
    required String accountId,
    required Currency currency,
    required int target,
    required DateTime now,
    DateTime? start, // null is 00:00 today
    required DateTime end,
    String note = '',
  }) {
    final int index = _storage.goals.indexWhere((old) => old.id == id);
    if (index >= 0 && isFinished(_storage.goals[index], now)) {
      throw StateError('A finished challenge cannot be changed');
    }
    final goal = SavingGoal(
      id: id ?? _storage.nextId(),
      name: name.trim(),
      accountId: accountId,
      currency: currency,
      target: target,
      start: start ?? DateTime(now.year, now.month, now.day),
      end: end,
      note: note.trim(),
    );
    _check(goal, now);
    if (index >= 0) {
      _storage.goals[index] = goal;
    } else {
      _storage.goals.add(goal);
    }
    _storage.save();
    return goal;
  }

  // The rules for both a new and a changed goal.
  void _check(SavingGoal goal, DateTime now) {
    if (goal.name.isEmpty) throw ArgumentError('Name cannot be empty');
    if (goal.target <= 0) {
      throw ArgumentError('Target must be greater than zero');
    }
    if (!goal.end.isAfter(now)) throw ArgumentError('End must be after now');
    if (!goal.end.isAfter(goal.start)) {
      throw ArgumentError('End must be after start');
    }
    if (_storage.getAccount(goal.accountId).type != AccountType.saving) {
      throw ArgumentError('A goal needs a Saving account');
    }
    if (hasGoal(goal.accountId, exceptId: goal.id)) {
      throw StateError('This account already has a goal');
    }
  }

  void deleteGoal(String id) {
    _storage.goals.removeWhere((goal) => goal.id == id);
    _storage.save();
  }

  void deleteAllGoals() {
    _storage.goals.clear();
    _storage.save();
  }

  /// Two goals on one account would count the same money twice.
  /// When editing, exceptId is the goal itself.
  bool hasGoal(String accountId, {String? exceptId}) =>
      _storage.hasGoal(accountId, exceptId: exceptId);

  /// All the money of the account, in one currency.
  int getSaved(String accountId, Currency currency) {
    final account = _storage.getAccount(accountId);
    final int usd = account.balanceOf(Currency.usd);
    final int khr = account.balanceOf(Currency.khr);
    return _accountService.convertBoth(usd, khr, currency);
  }

  /// Stops counting the goals that reached the target or passed the end.
  /// Called before the money of an account changes.
  void finishGoals(DateTime now) {
    bool changed = false;
    for (final goal in _storage.goals) {
      if (goal.finishedSaved != null) continue; // already finished
      if (goal.isUpcoming(now)) continue; // not started
      final int saved = getSaved(goal.accountId, goal.currency);
      if (saved < goal.target && !goal.isOver(now)) continue; // still ongoing
      // Never more than the target
      goal.finishedSaved = saved > goal.target ? goal.target : saved;
      changed = true;
    }
    if (changed) _storage.save();
  }

  /// The money of one goal. A finished goal keeps its last amount.
  int getGoalSaved(SavingGoal goal, DateTime now) {
    finishGoals(now);
    return goal.finishedSaved ?? getSaved(goal.accountId, goal.currency);
  }

  /// Completed or failed.
  bool isFinished(SavingGoal goal, DateTime now) {
    final ChallengeStatus status = getStatus(goal, now);
    return status == ChallengeStatus.completed ||
        status == ChallengeStatus.failed;
  }

  ChallengeStatus getStatus(SavingGoal goal, DateTime now) {
    if (goal.isUpcoming(now)) return ChallengeStatus.upcoming;
    final int saved = getGoalSaved(goal, now);
    if (saved >= goal.target) return ChallengeStatus.completed;
    if (goal.isOver(now)) return ChallengeStatus.failed;
    return ChallengeStatus.ongoing;
  }
}
