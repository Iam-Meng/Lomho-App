// import '../../../model/account.dart';
// import '../../../model/category.dart';
// import '../../../model/currency.dart';
// import '../../../model/money.dart';
// import '../../../model/money_record.dart';

// /// One slice of "Where it went".
// class CategorySpend {
//   final Category? category; // null = the grouped "Other" slice
//   final String label;
//   final Money money;

//   const CategorySpend({required this.category, required this.label, required this.money});
// }

// /// All the numbers Home shows, worked out from the models.
// /// Plain Dart (no widgets), so it is easy to test and the screen stays short.
// class HomeSummary {
//   final Money totalBalance; // in the display currency
//   final Money totalBalanceOther; // the same total in the other currency
//   final Money usdHeld;
//   final Money rielHeld;
//   final Money moneyIn; // for the chosen month, in the display currency
//   final Money moneyOut;
//   final List<CategorySpend> spending; // biggest first, max 5 slices
//   final List<MoneyRecord> recent; // newest first, max 4

//   const HomeSummary({
//     required this.totalBalance,
//     required this.totalBalanceOther,
//     required this.usdHeld,
//     required this.rielHeld,
//     required this.moneyIn,
//     required this.moneyOut,
//     required this.spending,
//     required this.recent,
//   });

//   factory HomeSummary.from({
//     required List<Account> accounts,
//     required List<MoneyRecord> records,
//     required Currency currency,
//     required int rate,
//     required DateTime month,
//   }) {
//     final Currency other = currency == Currency.usd ? Currency.riel : Currency.usd;

//     Money total = Money(amount: 0, currency: currency);
//     Money totalOther = Money(amount: 0, currency: other);
//     Money usd = Money(amount: 0, currency: Currency.usd);
//     Money riel = Money(amount: 0, currency: Currency.riel);
//     for (final Account a in accounts) {
//       total = total.add(a.totalIn(currency, rate));
//       totalOther = totalOther.add(a.totalIn(other, rate));
//       usd = usd.add(a.balanceOf(Currency.usd));
//       riel = riel.add(a.balanceOf(Currency.riel));
//     }

//     Money moneyIn = Money(amount: 0, currency: currency);
//     Money moneyOut = Money(amount: 0, currency: currency);
//     final Map<String, Money> byCategory = {};
//     final Map<String, Category> categories = {};

//     for (final MoneyRecord r in records) {
//       final bool inMonth = r.dateTime.year == month.year && r.dateTime.month == month.month;
//       if (!inMonth || r.isTransfer()) continue;

//       final Money amount = r.amountIn(currency);
//       if (r.isIncome()) {
//         moneyIn = moneyIn.add(amount);
//       } else {
//         moneyOut = moneyOut.add(amount);
//         final Category? c = r.category;
//         if (c != null) {
//           categories[c.id] = c;
//           byCategory[c.id] = (byCategory[c.id] ?? Money(amount: 0, currency: currency)).add(amount);
//         }
//       }
//     }

//     final List<CategorySpend> all = byCategory.entries
//         .map((e) => CategorySpend(
//               category: categories[e.key],
//               label: categories[e.key]!.name,
//               money: e.value,
//             ))
//         .toList()
//       ..sort((a, b) => b.money.amount.compareTo(a.money.amount));

//     // Keep the top 4 and fold the rest into "Other".
//     final List<CategorySpend> spending = all.take(4).toList();
//     if (all.length > 4) {
//       Money rest = Money(amount: 0, currency: currency);
//       for (final CategorySpend s in all.skip(4)) {
//         rest = rest.add(s.money);
//       }
//       spending.add(CategorySpend(category: null, label: 'Other', money: rest));
//     }

//     final List<MoneyRecord> sorted = [...records]
//       ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

//     return HomeSummary(
//       totalBalance: total,
//       totalBalanceOther: totalOther,
//       usdHeld: usd,
//       rielHeld: riel,
//       moneyIn: moneyIn,
//       moneyOut: moneyOut,
//       spending: spending,
//       recent: sorted.take(4).toList(),
//     );
//   }
// }
