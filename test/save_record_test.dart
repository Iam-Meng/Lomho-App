import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/app.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/category.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/router.dart';
import 'package:lomho_app/service/app_services.dart';
import 'package:lomho_app/ui/screens/Records/add_record_screen.dart';
import 'package:lomho_app/ui/widgets/dropdown_box.dart';
import 'package:lomho_app/ui/widgets/money_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    categoryService.deleteAll();
    accountService.deleteAllAccounts();
  });

  Future<void> openAddRecord(WidgetTester tester) async {
    router.go('/home');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Record'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> pressKeys(WidgetTester tester, String keys) async {
    for (final key in keys.split('')) {
      await tester.tap(find.widgetWithText(InkWell, key).last);
      await tester.pumpAndSettle();
    }
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();
  }

  testWidgets('R1 every mistake shows its own error', (tester) async {
    await openAddRecord(tester);
    await tapSave(tester);
    expect(find.text('Create an account first'), findsOneWidget);
    expect(find.text('Choose a category'), findsOneWidget);
    expect(find.text('Amount is required'), findsOneWidget);

    await pressKeys(tester, '0');
    expect(find.text('Amount must be more than 0'), findsOneWidget);
    await pressKeys(tester, '5+2');
    expect(find.text('Press = first'), findsOneWidget);
    await pressKeys(tester, '=');
    expect(find.text('Press = first'), findsNothing);
    expect(find.byType(AddRecordScreen), findsOneWidget); // nothing was saved
  });

  testWidgets('R2 an expense is saved with its note and date', (tester) async {
    final Account cash = accountService.createAccount(
      'Cash',
      openingBalance: {Currency.usd: 1000},
      isDefault: true,
    );
    await openAddRecord(tester);
    await tapText(tester, 'Select'); // the account is already chosen
    expect(find.text('Salary'), findsNothing); // only for Income
    await tapText(tester, 'Food');
    await tester.enterText(find.byType(TextField), ' Lunch ');

    await pressKeys(tester, '11'); // more than the balance
    expect(find.text('Not enough balance'), findsOneWidget);
    await tapSave(tester);
    expect(cash.records, isEmpty);

    await tester.tap(find.byTooltip('Delete last digit'));
    await pressKeys(tester, '0');
    await tester.tap(find.byIcon(Icons.check));
    await tester.pump();
    expect(find.text('Not enough balance'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(AddRecordScreen), findsNothing);

    final record = cash.records.single;
    expect(record.category.name, 'Food');
    expect(record.note, 'Lunch');
    expect(record.amount, 1000);
    expect(DateUtils.isSameDay(record.date, DateTime.now()), isTrue);
    expect(cash.balanceOf(Currency.usd), 0);
  });

  testWidgets('R4 Home and Records show the new records', (tester) async {
    final Account cash = accountService.createAccount(
      'Cash',
      openingBalance: {Currency.usd: 1000},
      isDefault: true,
    );
    await openAddRecord(tester);
    await tapText(tester, 'Select');
    await tapText(tester, 'Food');
    expect(find.byIcon(categories.first.icon), findsOneWidget);
    await pressKeys(tester, '4');
    await tapSave(tester);

    // Home shows the new balance as soon as Add Record closes
    expect(find.text('USD: 6.00 \$'), findsNWidgets(2));
    expect(find.text('-\$4.00'), findsOneWidget);
    expect(find.byIcon(categories.first.icon), findsOneWidget);

    // A second record this month, and one last month
    final now = DateTime.now();
    recordService.addRecord(
      accountId: cash.id,
      category: categories.last,
      currency: Currency.khr,
      amount: 8000,
      date: now,
      note: 'Refund',
    );
    recordService.addRecord(
      accountId: cash.id,
      category: categories.last,
      currency: Currency.usd,
      amount: 700,
      date: DateTime(now.year, now.month - 1, 5),
    );
    await tapText(tester, 'Records');
    expect(find.text('+៛8,000'), findsOneWidget);
    expect(find.text('Cash  |  Refund'), findsOneWidget);
    expect(find.text('-\$4.00'), findsOneWidget);
    expect(find.text('Expense'), findsNWidgets(2));
    expect(find.text('Income'), findsNWidgets(2));
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('-\$2.05'), findsOneWidget);
    expect(find.text('+\$7.00'), findsNothing);

    await tester.tap(find.text('Income').first);
    await tester.pumpAndSettle();
    expect(find.text('-\$4.00'), findsNothing);
    expect(find.text('+៛8,000'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('+\$7.00'), findsOneWidget);
    expect(find.text('\$7.00'), findsNWidgets(2));
    await tester.tap(find.text('Expense').first);
    await tester.pumpAndSettle();
    expect(find.text('No records this month'), findsOneWidget);
  });

  testWidgets('R7 tapping a record opens edit and updates the list', (
    tester,
  ) async {
    final source = accountService.createAccount(
      'Cash',
      openingBalance: const {Currency.usd: 2000},
    );
    final destination = accountService.createAccount(
      'Bank',
      openingBalance: const {Currency.usd: 3000},
    );
    recordService.addRecord(
      accountId: source.id,
      category: categories.first,
      currency: Currency.usd,
      amount: 500,
      date: DateTime.now(),
    );

    router.go('/records');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Record'), findsOneWidget);

    await tester.enterText(find.byType(MoneyField), '7');
    await tester.tap(find.byType(DropdownBox<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bank').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Lunch');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(source.records, isEmpty);
    expect(source.balanceOf(Currency.usd), 2000);
    expect(destination.records.single.amount, 700);
    expect(destination.records.single.note, 'Lunch');
    expect(destination.balanceOf(Currency.usd), 2300);
    expect(find.text('-\$7.00'), findsNWidgets(2));
    expect(find.text('Bank  |  Lunch'), findsOneWidget);
  });

  testWidgets('R8 an edit cannot use too much money, then delete', (
    tester,
  ) async {
    final cash = accountService.createAccount(
      'Cash',
      openingBalance: const {Currency.usd: 2000},
    );
    recordService.addRecord(
      accountId: cash.id,
      category: categories.first,
      currency: Currency.usd,
      amount: 500,
      date: DateTime.now(),
    );

    router.go('/records');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(MoneyField), '20.01');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('balance negative'), findsOneWidget);
    expect(cash.balanceOf(Currency.usd), 1500); // nothing changed

    await tester.pump(const Duration(seconds: 5)); // the red bar goes away
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('No records this month'), findsOneWidget);
    expect(cash.balanceOf(Currency.usd), 2000); // the money is back
  });

  testWidgets('R6 Records filters, also by account type', (tester) async {
    tester.view.physicalSize = const Size(390, 763);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const money = {Currency.usd: 10000, Currency.khr: 100000};
    final aba = accountService.createAccount('ABA', openingBalance: money);
    final cash = accountService.createAccount(
      'Cash',
      openingBalance: money,
      type: AccountType.cash,
    );
    void add(
      Account account,
      Category category,
      Currency currency,
      int amount,
    ) {
      recordService.addRecord(
        accountId: account.id,
        category: category,
        currency: currency,
        amount: amount,
        date: DateTime.now(),
      );
    }

    add(aba, categories[0], Currency.usd, 100); // Food
    add(cash, categories[0], Currency.usd, 200);
    add(cash, categories[0], Currency.khr, 3000);
    add(cash, categories[1], Currency.usd, 400); // Transport

    router.go('/records');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();

    // 0 is Account type, 1 is Account, 2 is Currency
    Future<void> choose(int box, String text) async {
      await tester.tap(find.byType(DropdownBox<String>).at(box));
      await tester.pumpAndSettle();
      await tapText(tester, text);
    }

    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    // Category opens the same panel as Add Record, over the filter
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down).first);
    await tester.pumpAndSettle();
    expect(find.text('Choose Category'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget); // expense and income, once
    expect(find.text('Expense / Income'), findsOneWidget);
    await tapText(tester, 'Food');
    expect(find.text('Choose Category'), findsNothing);
    await choose(1, 'Cash');
    await choose(2, 'USD');
    await tapText(tester, 'Apply');
    expect(find.text('Food, Cash, USD'), findsOneWidget);
    expect(find.text('-\$2.00'), findsNWidgets(2));
    expect(find.text('-\$1.00'), findsNothing); // other account
    expect(find.text('-៛3,000'), findsNothing); // other currency
    expect(find.text('-\$4.00'), findsNothing); // other category

    // It works together with Expense / Income
    await tester.tap(find.text('Income').first);
    await tester.pumpAndSettle();
    expect(find.text('No records match this filter'), findsOneWidget);
    await tapText(tester, 'All');

    // One filter can go back to All, and Clear removes the rest
    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await choose(2, 'All');
    await tapText(tester, 'Apply');
    expect(find.text('-៛3,000'), findsOneWidget);
    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Clear');
    expect(find.text('Food, Cash'), findsNothing);
    expect(find.text('-\$1.00'), findsOneWidget);
    expect(find.text('-\$4.00'), findsOneWidget);

    // Account type: only the bank accounts, in the list and in the totals
    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await choose(1, 'Cash');
    await choose(0, 'Bank Account'); // the account goes back to All
    await tapText(tester, 'Apply');
    expect(find.text('Bank Account'), findsOneWidget);
    expect(find.text('-\$1.00'), findsNWidgets(2)); // the record and Total
    expect(find.text('-\$4.00'), findsNothing);

    // Home opens the same panel, and also has Expense / Income in it
    await tapText(tester, 'Home');
    await tester.ensureVisible(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Income');
    await tapText(tester, 'Apply');
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('No records this month'), findsOneWidget);
    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Expense');
    await choose(0, 'Cash');
    await tapText(tester, 'Apply');
    expect(find.text('Expense, Cash'), findsOneWidget);
    expect(find.text('-\$4.00'), findsOneWidget);
    expect(find.text('-\$1.00'), findsNothing);

    // A chosen category can go back to All in the panel
    Future<void> chooseCategory(String text) async {
      await tester.tap(find.byTooltip('Filter'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.keyboard_arrow_down).first);
      await tester.pumpAndSettle();
      await tapText(tester, text);
      await tapText(tester, 'Apply');
    }

    await chooseCategory('Transport');
    expect(find.text('Expense, Transport, Cash'), findsOneWidget);
    await chooseCategory('All');
    expect(find.text('Expense, Cash'), findsOneWidget);
  });

  testWidgets('category picker lists categories without create action', (
    tester,
  ) async {
    accountService.createAccount(
      'Cash',
      openingBalance: const {Currency.usd: 1000},
      isDefault: true,
    );
    await openAddRecord(tester);
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('Salary'), findsNothing);
    expect(find.text('Create New Category'), findsNothing);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tapText(tester, 'Transport'); // the sheet closes with the choice
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Transport'), findsOneWidget);
  });

  testWidgets('R5 the bottom bar opens every screen', (tester) async {
    accountService.createAccount('Cash');
    router.go('/home');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();

    await tapText(tester, 'Account');
    expect(find.text('Account'), findsWidgets);
    expect(find.text('Cash'), findsOneWidget);
    await tapText(tester, 'Challenge');
    expect(find.text('Challenges'), findsOneWidget);
    await tapText(tester, 'Records');
    expect(find.text('No records this month'), findsOneWidget);
    await tapText(tester, 'Home');

    // Home uses the new default currency when Settings closes
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Account'), findsNothing); // in the bottom bar
    await tapText(tester, '៛');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('KHR: 0 ៛'), findsNWidgets(2));
  });

  testWidgets('R3 an income in riel has no balance check', (tester) async {
    final Account cash = accountService.createAccount('Cash');
    await openAddRecord(tester);
    await tapText(tester, 'Select');
    await tapText(tester, 'Food');
    await tapText(tester, 'Income'); // the category is empty again
    expect(find.text('Food'), findsNothing);

    await tester.tap(find.text('Select').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Cash');
    await tapText(tester, 'Select');
    await tapText(tester, 'Salary');
    await tapText(tester, 'USD');
    await tapText(tester, 'KHR');
    await pressKeys(tester, '50000');
    await tapSave(tester);
    expect(cash.balanceOf(Currency.khr), 50000);
  });
}
