import '../model/category.dart';
import '../model/currency.dart';
import '../model/record.dart';
import 'account_service.dart';
import 'challenge_service.dart';
import 'goal_service.dart';
import 'storage_service.dart';

class RecordService {
  final StorageService _storage;
  final ChallengeService _challengeService;
  final GoalService _goalService;

  RecordService(StorageService storage, {AccountService? accountService})
    : _storage = storage,
      _challengeService = ChallengeService(
        storage,
        accountService ?? AccountService(storage),
      ),
      _goalService = GoalService(
        storage,
        accountService ?? AccountService(storage),
      );

  MoneyRecord addRecord({
    required String accountId,
    required Category category,
    required Currency currency,
    required int amount,
    required DateTime date,
    String note = '',
    DateTime? recordedAt,
  }) {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than zero');
    }
    final account = _storage.getAccount(accountId);
    if (category.type == RecordType.expense &&
        amount > account.balanceOf(currency)) {
      throw StateError('Expense is bigger than the available balance');
    }
    final timestamp = recordedAt ?? DateTime.now();
    _challengeService.freezeCompletedChallenges(timestamp, persist: false);
    _goalService.finishGoals(timestamp);
    final record = MoneyRecord(
      id: _storage.nextId(),
      category: category,
      currency: currency,
      amount: amount,
      date: date,
      note: note,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    account.addRecord(record);
    _storage.save();
    return record;
  }

  void deleteRecord(String accountId, String recordId) {
    final account = _storage.getAccount(accountId);
    final record = account.findRecord(recordId);
    if (record.type == RecordType.income &&
        account.balanceOf(record.currency) - record.amount < 0) {
      throw StateError('Deleting this income would make the balance negative');
    }
    _challengeService.freezeCompletedChallenges(DateTime.now(), persist: false);
    _goalService.finishGoals(DateTime.now());
    account.removeRecord(recordId);
    _storage.save();
  }

  void updateRecord({
    required String fromAccountId,
    required String recordId,
    required String accountId,
    required Category category,
    required Currency currency,
    required int amount,
    required DateTime date,
    String note = '',
  }) {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than zero');
    }

    final source = _storage.getAccount(fromAccountId);
    final destination = _storage.getAccount(accountId);
    final current = source.findRecord(recordId);
    final timestamp = DateTime.now();
    final updated = MoneyRecord(
      id: current.id,
      category: category,
      currency: currency,
      amount: amount,
      date: date,
      note: note,
      createdAt: current.createdAt,
      updatedAt: timestamp,
    );

    if (source.id == destination.id) {
      for (final balanceCurrency in Currency.values) {
        var balance = source.balanceOf(balanceCurrency);
        if (balanceCurrency == current.currency) {
          balance -= current.signedAmount;
        }
        if (balanceCurrency == currency) {
          balance += updated.signedAmount;
        }
        if (balance < 0) {
          throw StateError(
            'Editing this record would make the balance negative',
          );
        }
      }
    } else {
      final sourceBalance =
          source.balanceOf(current.currency) - current.signedAmount;
      if (sourceBalance < 0) {
        throw StateError('Editing this record would make the balance negative');
      }
      final destinationBalance =
          destination.balanceOf(currency) + updated.signedAmount;
      if (destinationBalance < 0) {
        throw StateError('Not enough balance');
      }
    }

    _challengeService.freezeCompletedChallenges(timestamp, persist: false);
    _goalService.finishGoals(timestamp);
    source.removeRecord(recordId);
    destination.addRecord(updated);
    _storage.save();
  }

  List<MoneyRecord> getRecordsByMonth(String accountId, int year, int month) {
    final list = _storage
        .getAccount(accountId)
        .records
        .where(
          (record) => record.date.year == year && record.date.month == month,
        )
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }
}
