import '../model/account.dart';
import '../model/category.dart';
import '../model/challenge.dart';
import '../model/currency.dart';
import '../model/money.dart';
import '../model/money_record.dart';
// TODO: Remove when Has Real Data
/// TEMPORARY fake data so Home has something to show.
/// Delete this file when the services can supply real data.
class SampleData {
  SampleData._();

  static Category _cat(String id) {
    return [...expenseCategories, ...incomeCategories]
        .firstWhere((c) => c.id == id);
  }

  static Account _account(String id, String name, AccountType type,
      {int usd = 0, int riel = 0}) {
    final a = Account(id: id, name: name, type: type);
    if (usd > 0) a.deposit(Money(amount: usd, currency: Currency.usd));
    if (riel > 0) a.deposit(Money(amount: riel, currency: Currency.riel));
    return a;
  }

  static final Account cash =
      _account('cash', 'Cash', AccountType.cash, usd: 4520, riel: 183000);
  static final Account aba =
      _account('aba', 'ABA', AccountType.bank, usd: 21000);

  static List<Account> accounts() => [cash, aba];

  static List<MoneyRecord> records() {
    final now = DateTime.now();
    DateTime at(int daysAgo, int hour, int minute) =>
        DateTime(now.year, now.month, now.day - daysAgo, hour, minute);

    MoneyRecord make(String id, RecordType type, int amount, Currency cur,
        String? catId, Account account, DateTime when,
        {String? customName}) {
      return MoneyRecord(
        id: id,
        type: type,
        money: Money(amount: amount, currency: cur),
        category: catId == null ? null : _cat(catId),
        customName: customName,
        account: account,
        dateTime: when,
        rate: defaultRate,
      );
    }

    return [
      make('1', RecordType.expense, 250, Currency.usd, 'food', cash, at(0, 7, 45),
          customName: 'Coffee'),
      make('2', RecordType.expense, 8000, Currency.riel, 'transport', cash,
          at(0, 7, 20), customName: 'Tuk-tuk to school'),
      make('3', RecordType.expense, 500, Currency.usd, 'games', aba, at(1, 21, 12),
          customName: 'Game top-up'),
      make('4', RecordType.income, 35000, Currency.usd, 'part_time', aba,
          at(1, 11, 0), customName: 'Part-time salary'),
      make('5', RecordType.expense, 100, Currency.usd, 'games', aba, at(3, 20, 0)),
      make('6', RecordType.expense, 28000, Currency.riel, 'drinks', cash, at(2, 15, 30)),
    ];
  }

  static List<Challenge> challenges() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      Challenge(
        id: 'c1',
        name: 'No game top-ups',
        category: _cat('games'),
        limit: Money(amount: 2000, currency: Currency.usd),
        start: today.subtract(const Duration(days: 20)),
        end: today.add(const Duration(days: 8)),
      ),
      Challenge(
        id: 'c2',
        name: 'Less bubble tea',
        category: _cat('drinks'),
        limit: Money(amount: 40000, currency: Currency.riel),
        start: today.subtract(const Duration(days: 25)),
        end: today.add(const Duration(days: 3)),
      ),
    ];
  }
}
