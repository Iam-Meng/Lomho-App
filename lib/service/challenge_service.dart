import '../model/category.dart';
import '../model/challenge.dart';
import '../model/currency.dart';
import 'account_service.dart';
import 'storage_service.dart';

class ChallengeService {
  final StorageService _storage;
  final AccountService _accountService;

  ChallengeService(this._storage, this._accountService);

  List<Challenge> getAll() => List.unmodifiable(_storage.challenges);

  /// Adds a challenge, or changes the one with this id.
  /// A finished challenge keeps its result, so it cannot be changed.
  Challenge saveChallenge({
    String? id, // null for a new challenge
    required String name,
    required Category category,
    required Currency currency,
    required int limit,
    required DateTime now,
    DateTime? start, // null is 00:00 today
    required DateTime end,
    String note = '',
  }) {
    final int index = _storage.challenges.indexWhere((old) => old.id == id);
    if (index >= 0 && isFinished(_storage.challenges[index], now)) {
      throw StateError('A finished challenge cannot be changed');
    }
    final challenge = Challenge(
      id: id ?? _storage.nextId(),
      name: name.trim(),
      category: category,
      currency: currency,
      limit: limit,
      start: start ?? DateTime(now.year, now.month, now.day),
      end: end,
      note: note.trim(),
    );
    _check(challenge, now);
    if (index >= 0) {
      _storage.challenges[index] = challenge;
    } else {
      _storage.challenges.add(challenge);
    }
    _storage.save();
    return challenge;
  }

  // The rules for both a new and a changed challenge.
  void _check(Challenge challenge, DateTime now) {
    if (challenge.name.isEmpty) throw ArgumentError('Name cannot be empty');
    if (challenge.limit <= 0) {
      throw ArgumentError('Limit must be greater than zero');
    }
    if (!challenge.end.isAfter(now)) {
      throw ArgumentError('End must be after now');
    }
    if (!challenge.end.isAfter(challenge.start)) {
      throw ArgumentError('End must be after start');
    }
    if (hasChallenge(
      challenge.category,
      challenge.start,
      challenge.end,
      now,
      exceptId: challenge.id,
    )) {
      throw StateError('This category already has a challenge');
    }
  }

  void deleteChallenge(String id) {
    _storage.challenges.removeWhere((challenge) => challenge.id == id);
    _storage.save();
  }

  void deleteAllChallenges() {
    _storage.challenges.clear();
    _storage.save();
  }

  /// Only one challenge at a time for each category.
  /// When editing, exceptId is the challenge itself.
  bool hasChallenge(
    Category category,
    DateTime start,
    DateTime end,
    DateTime now, {
    String? exceptId,
  }) {
    for (final challenge in _storage.challenges) {
      if (challenge.id == exceptId) continue;
      if (challenge.category.id != category.id) continue;
      if (challenge.isOver(now)) continue;
      // One ends before the other starts, so both are fine
      if (challenge.end.isBefore(start)) continue;
      if (end.isBefore(challenge.start)) continue;
      return true;
    }
    return false;
  }

  /// The expenses of one category from start to end, from every account.
  int getSpent(
    Category category,
    DateTime start,
    DateTime end,
    Currency currency,
  ) {
    int usd = 0;
    int khr = 0;
    for (final account in _storage.accounts) {
      for (final record in account.records) {
        if (record.category.id != category.id) continue;
        if (record.type != RecordType.expense) continue;
        if (record.date.isBefore(start)) continue;
        if (record.date.isAfter(end)) continue;
        if (record.createdAt.isAfter(end)) continue;
        if (record.updatedAt.isAfter(end)) continue;
        if (record.currency == Currency.usd) {
          usd += record.amount;
        } else {
          khr += record.amount;
        }
      }
    }
    return _accountService.convertBoth(usd, khr, currency);
  }

  int _countSpent(Challenge challenge) => getSpent(
    challenge.category,
    challenge.start,
    challenge.end,
    challenge.currency,
  );

  /// The money spent. A finished challenge keeps its last amount.
  int getChallengeSpent(Challenge challenge, DateTime now) {
    if (challenge.completedSpent == null && challenge.isOver(now)) {
      challenge.completedSpent = _countSpent(challenge);
      _storage.save();
    }
    return challenge.completedSpent ?? _countSpent(challenge);
  }

  /// Saves the last amount of every challenge that is over.
  /// Called before the records change.
  void freezeCompletedChallenges(DateTime now, {bool persist = true}) {
    bool changed = false;
    for (final challenge in _storage.challenges) {
      if (challenge.completedSpent != null || !challenge.isOver(now)) continue;
      challenge.completedSpent = _countSpent(challenge);
      changed = true;
    }
    if (changed && persist) _storage.save();
  }

  /// Completed or failed.
  bool isFinished(Challenge challenge, DateTime now) {
    final ChallengeStatus status = getStatus(challenge, now);
    return status == ChallengeStatus.completed ||
        status == ChallengeStatus.failed;
  }

  ChallengeStatus getStatus(Challenge challenge, DateTime now) {
    if (challenge.isUpcoming(now)) return ChallengeStatus.upcoming;
    final int spent = getChallengeSpent(challenge, now);
    if (spent > challenge.limit) return ChallengeStatus.failed;
    if (challenge.isOver(now)) return ChallengeStatus.completed;
    return ChallengeStatus.ongoing;
  }
}
