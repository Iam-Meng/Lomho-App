import 'account.dart';
import 'category.dart';
import 'currency.dart';

enum RecordType { income, expense, transfer }

class Record {
  final String id;
  final Category titleCategory;
  final String description;
  final DateTime date;
  // USD amounts use cents and KHR amounts use whole riel.
  final int amountInMinorUnits;
  final Currency currency;
  final Account account;
  final RecordType type;

  const Record({
    required this.id,
    required this.titleCategory,
    required this.description,
    required this.date,
    required this.amountInMinorUnits,
    required this.currency,
    required this.account,
    required this.type,
  });
}
