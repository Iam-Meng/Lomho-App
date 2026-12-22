import '../model/category.dart';
import '../model/currency.dart';
import '../model/record.dart';
import 'storage_service.dart';

class RecordService {
  final StorageService _storage;

  RecordService(this._storage);

  MoneyRecord addRecord({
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
    final account = _storage.getAccount(accountId);
    if (category.type == RecordType.expense &&
        amount > account.balanceOf(currency)) {
      throw StateError('Expense is bigger than the available balance');
    }
    final record = MoneyRecord(
      id: _storage.nextId(),
      category: category,
      currency: currency,
      amount: amount,
      date: date,
      note: note,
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
    account.removeRecord(recordId);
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
