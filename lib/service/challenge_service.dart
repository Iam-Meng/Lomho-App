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

  /// Starts a challenge. It counts the expenses from today until the end.
  Challenge createChallenge({
    required String name,
    required Category category,
    required Currency currency,
    required int limit,
    required DateTime now,
    required DateTime end,
    String note = '',
  }) {
    if (name.trim().isEmpty) throw ArgumentError('Name cannot be empty');
    if (limit <= 0) throw ArgumentError('Limit must be greater than zero');
    if (!end.isAfter(now)) throw ArgumentError('End must be after now');
    if (hasChallenge(category, now)) {
      throw StateError('This category already has a challenge');
    }
    final challenge = Challenge(
      id: _storage.nextId(),
      name: name.trim(),
      category: category,
      currency: currency,
      limit: limit,
      start: DateTime(now.year, now.month, now.day),
      end: end,
      note: note.trim(),
    );
    _storage.challenges.add(challenge);
    _storage.save();
    return challenge;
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
  bool hasChallenge(Category category, DateTime now) {
    for (final challenge in _storage.challenges) {
      if (challenge.category.id == category.id && !challenge.isOver(now)) {
        return true;
      }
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
    return _accountService.convert(usd, Currency.usd, currency) +
        _accountService.convert(khr, Currency.khr, currency);
  }

  int getChallengeSpent(Challenge challenge, DateTime now) {
    if (challenge.completedSpent != null) return challenge.completedSpent!;
    if (challenge.isOver(now)) {
      challenge.completedSpent = getSpent(
        challenge.category,
        challenge.start,
        challenge.end,
        challenge.currency,
      );
      _storage.save();
      return challenge.completedSpent!;
    }
    final spent = getSpent(
      challenge.category,
      challenge.start,
      challenge.end,
      challenge.currency,
    );
    return spent;
  }

  void freezeCompletedChallenges(DateTime now, {bool persist = true}) {
    bool changed = false;
    for (final challenge in _storage.challenges) {
      if (challenge.completedSpent != null || !challenge.isOver(now)) continue;
      challenge.completedSpent = getSpent(
        challenge.category,
        challenge.start,
        challenge.end,
        challenge.currency,
      );
      changed = true;
    }
    if (changed && persist) _storage.save();
  }

  ChallengeStatus getStatus(Challenge challenge, DateTime now) {
    final int spent = getChallengeSpent(challenge, now);
    if (spent > challenge.limit) return ChallengeStatus.failed;
    if (challenge.isOver(now)) return ChallengeStatus.completed;
    return ChallengeStatus.ongoing;
  }
}
