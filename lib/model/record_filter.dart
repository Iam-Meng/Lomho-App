import 'account.dart';
import 'record.dart';

/// What the user chose in the filter. An empty text means "All".
class RecordFilter {
  const RecordFilter({
    this.type = '',
    this.category = '',
    this.accountType = '',
    this.account = '',
    this.currency = '',
  });

  final String type; // Expense or Income
  final String category; // for example Food
  final String accountType; // for example Saving
  final String account; // for example ABA
  final String currency; // USD or KHR

  RecordFilter withType(String newType) => RecordFilter(
    type: newType,
    category: category,
    accountType: accountType,
    account: account,
    currency: currency,
  );

  /// For example: Food, Cash, USD
  String get text {
    final List<String> chosen = [];
    for (final choice in [type, category, accountType, account, currency]) {
      if (choice != '') chosen.add(choice);
    }
    return chosen.join(', ');
  }

  /// Checks everything but the type: the totals of Records need both types.
  bool matches(MoneyRecord record, Account from) {
    if (category != '' && record.category.name != category) return false;
    if (accountType != '' && from.type.label != accountType) return false;
    if (account != '' && from.name != account) return false;
    if (currency != '' && record.currency.name.toUpperCase() != currency) {
      return false;
    }
    return true;
  }
}
