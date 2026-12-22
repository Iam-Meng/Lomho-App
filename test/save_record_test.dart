import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/app.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/category.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/router.dart';
import 'package:lomho_app/service/app_services.dart';
import 'package:lomho_app/ui/screens/Records/widget/add_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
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
    expect(find.text('Create an account first, in Settings'), findsOneWidget);
    expect(find.text('Choose a category'), findsOneWidget);
    expect(find.text('Amount is required'), findsOneWidget);

    await pressKeys(tester, '0');
    expect(find.text('Amount must be more than 0'), findsOneWidget);
    await pressKeys(tester, '5+2');
    expect(find.text('Press = first'), findsOneWidget);
    await pressKeys(tester, '=');
    expect(find.text('Press = first'), findsNothing);
    expect(find.byType(AddRecord), findsOneWidget); // nothing was saved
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
    expect(find.byType(AddRecord), findsNothing);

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
    await pressKeys(tester, '4');
    await tapSave(tester);

    // Home shows the new balance as soon as Add Record closes
    expect(find.text('USD: 6.00 \$'), findsNWidgets(2));
    expect(find.text('-\$4.00'), findsOneWidget);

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
    expect(find.text('+\$7.00'), findsNothing);

    await tapText(tester, 'Income');
    expect(find.text('-\$4.00'), findsNothing);
    expect(find.text('+៛8,000'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('+\$7.00'), findsOneWidget);
    await tapText(tester, 'Expense');
    expect(find.text('No records this month'), findsOneWidget);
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
