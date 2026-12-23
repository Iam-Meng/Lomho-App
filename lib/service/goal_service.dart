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

  SavingGoal createGoal({
    required String name,
    required String accountId,
    required Currency currency,
    required int target,
    required DateTime now,
    required DateTime end,
    String note = '',
  }) {
    if (name.trim().isEmpty) throw ArgumentError('Name cannot be empty');
    if (target <= 0) throw ArgumentError('Target must be greater than zero');
    if (!end.isAfter(now)) throw ArgumentError('End must be after now');
    if (_storage.getAccount(accountId).type != AccountType.saving) {
      throw ArgumentError('A goal needs a Saving account');
    }
    if (_storage.hasGoal(accountId)) {
      throw StateError('This account already has a goal');
    }
    final goal = SavingGoal(
      id: _storage.nextId(),
      name: name.trim(),
      accountId: accountId,
      currency: currency,
      target: target,
      end: end,
      note: note.trim(),
    );
    _storage.goals.add(goal);
    _storage.save();
    return goal;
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
  bool hasGoal(String accountId) => _storage.hasGoal(accountId);

  /// All the money of the account, in one currency.
  int getSaved(String accountId, Currency currency) {
    final account = _storage.getAccount(accountId);
    final int usd = account.balanceOf(Currency.usd);
    final int khr = account.balanceOf(Currency.khr);
    return _accountService.convert(usd, Currency.usd, currency) +
        _accountService.convert(khr, Currency.khr, currency);
  }

  /// Stops counting the goals that reached the target or passed the end.
  /// Called before the money of an account changes.
  void finishGoals(DateTime now) {
    bool changed = false;
    for (final goal in _storage.goals) {
      if (goal.finishedSaved != null) continue; // already finished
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

  ChallengeStatus getStatus(SavingGoal goal, DateTime now) {
    final int saved = getGoalSaved(goal, now);
    if (saved >= goal.target) return ChallengeStatus.completed;
    if (goal.isOver(now)) return ChallengeStatus.failed;
    return ChallengeStatus.ongoing;
  }
}
