import 'account.dart';
import 'category.dart';
import 'currency.dart';
import 'money.dart';

/// The 3 tabs on the Add record screen.
enum RecordType { expense, income, transfer }

/// One saved record: an expense, an income or a transfer.
/// Not called "Record" because Dart already has a type with that name.
class MoneyRecord {
  final String id;
  final RecordType type;
  final Money money;
  final Category? category; // null for a transfer
  final String?
  customName; // the typed name for "More" or "Other", example: "Haircut"
  final Account account; // money comes out of it (or goes in, for income)
  final Account? toAccount; // only for a transfer: where the money goes
  final DateTime dateTime; // date AND time (the Report needs the time)
  final String note;
  final int rate; // exchange rate on the day it was saved

  MoneyRecord({
    required this.id,
    required this.type,
    required this.money,
    required this.account,
    required this.dateTime,
    required this.rate,
    this.category,
    this.customName,
    this.toAccount,
    this.note = '',
  });

  bool isExpense() {
    return type == RecordType.expense;
  }

  bool isIncome() {
    return type == RecordType.income;
  }

  bool isTransfer() {
    return type == RecordType.transfer;
  }

  /// The name shown in lists: "Haircut", "Food" or "Transfer".
  String title() {
    // Use the typed name only if it is not empty ("" or "   ").
    if (customName != null && customName!.trim().isNotEmpty) {
      return customName!.trim();
    }
    if (category != null) {
      return category!.name;
    }
    return 'Transfer';
  }

  /// The amount in another currency, using this record's own rate.
  Money amountIn(Currency currency) {
    return money.convertTo(currency, rate);
  }
}
