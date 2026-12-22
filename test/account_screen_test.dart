import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/app.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/router.dart';
import 'package:lomho_app/service/app_services.dart';
import 'package:lomho_app/ui/screens/Records/widget/transfer_form.dart';
import 'package:lomho_app/ui/widgets/dropdown_box.dart';
import 'package:lomho_app/ui/widgets/money_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Uses the real screens like a user does: tap, type and check the text.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage.accounts.clear();
  });

  // Opens Manage Bank Account from Settings.
  Future<void> openAccounts(WidgetTester tester) async {
    router.go('/settings');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manage Bank Account'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    // The word inside a box does not take the tap, the box does.
    await tester.tap(find.text(text).last, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  // Opens Add Record from Home, then the Transfer tab.
  Future<void> openTransfer(WidgetTester tester) async {
    router.go('/home');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tapText(tester, 'Add Record');
    await tapText(tester, 'Transfer');
  }

  // Enters an amount with the calculator, for example '7.50' or '5+3='.
  Future<void> pressKeys(WidgetTester tester, String keys) async {
    for (final key in keys.split('')) {
      await tester.tap(find.widgetWithText(InkWell, key).last);
      await tester.pumpAndSettle();
    }
  }

  Future<void> deleteAmount(WidgetTester tester) async {
    for (int i = 0; i < 12; i++) {
      await tester.tap(find.byTooltip('Delete last digit'));
    }
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();
  }

  void expectBalance(String name, {required int usd, required int khr}) {
    for (final account in accountService.getAll()) {
      if (account.name == name) {
        expect(account.balanceOf(Currency.usd), usd);
        expect(account.balanceOf(Currency.khr), khr);
        return;
      }
    }
    fail('No account called $name');
  }

  testWidgets('A1 create shows errors, then adds the account', (tester) async {
    await openAccounts(tester);
    expect(find.text('No account yet. Tap Create to add one.'), findsOneWidget);

    await tapText(tester, 'Create');
    await tapText(tester, 'Save');
    expect(find.text('Account name is required'), findsOneWidget);
    expect(find.text('Balance is required'), findsNWidgets(2));
    expect(find.text('Account type is required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'ABA');
    await tester.enterText(find.byType(TextFormField).at(1), '12.50');
    final typeBox = find.byType(DropdownBox<AccountType>);
    await tester.tap(typeBox);
    await tester.pumpAndSettle();
    // The open list is not wider than the Account Type box
    final option = find.widgetWithText(MenuItemButton, 'Bank Account').last;
    expect(
      tester.getSize(option).width,
      lessThanOrEqualTo(tester.getSize(typeBox).width),
    );
    await tapText(tester, 'Bank Account');
    expect(find.textContaining('is required'), findsNothing);
    await tapText(tester, 'Not Default');
    await tapText(tester, 'Default');
    await tapText(tester, 'Save');

    expect(find.text('ABA'), findsOneWidget);
    expect(find.text('\$12.50  |  ៛0'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
  });

  testWidgets('A2 edit, name already used, then delete', (tester) async {
    accountService.createAccount('Cash', openingBalance: {Currency.usd: 100});
    accountService.createAccount('ABA');
    await openAccounts(tester);

    await tapText(tester, 'Cash');
    expect(find.text('1.00'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'aba');
    await tapText(tester, 'Save');
    expect(
      find.widgetWithText(TextFormField, 'Account name already exists'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Wallet');
    await tester.enterText(find.byType(TextFormField).at(2), '4000');
    await tapText(tester, 'Save');
    expect(find.text('\$1.00  |  ៛4,000'), findsOneWidget);

    await tapText(tester, 'Wallet');
    await tapText(tester, 'Delete');
    await tapText(tester, 'Back');
    expect(accountService.getAll().length, 2);
    await tapText(tester, 'Delete');
    await tapText(tester, 'Confirm');
    expect(find.text('Wallet'), findsNothing);
    expect(accountService.getAll().length, 1);
  });

  testWidgets('A3 transfer', (tester) async {
    await openAccounts(tester);
    expect(find.text('Transfer'), findsNothing); // the button is gone
    accountService.createAccount(
      'Cash',
      openingBalance: {Currency.usd: 1000},
      isDefault: true,
    );
    accountService.createAccount('ABA');
    await tester.pumpAndSettle();

    await openTransfer(tester);
    await tapSave(tester);
    expect(find.text('Choose an account'), findsOneWidget);
    expect(find.text('Amount is required'), findsOneWidget);

    await tapText(tester, 'Select');
    await tapText(tester, 'Cash');
    expect(find.text('Choose a different account or currency'), findsOneWidget);
    await tester.tap(find.byType(DropdownBox<Account>).last);
    await tester.pumpAndSettle();
    await tapText(tester, 'ABA');
    expect(find.text('Choose a different account or currency'), findsNothing);

    await pressKeys(tester, '0');
    expect(find.text('Amount must be more than 0'), findsOneWidget);
    await pressKeys(tester, '3-8='); // -5
    expect(find.text('Amount must be more than 0'), findsOneWidget);
    await pressKeys(tester, '10.01');
    await tapSave(tester); // does nothing
    expect(find.text('Not enough balance'), findsOneWidget);
    expect(accountService.getAll().first.balanceOf(Currency.usd), 1000);

    // Leaves 2.50, less than the amount: no error while the screen closes
    await deleteAmount(tester);
    await pressKeys(tester, '5+2.50');
    await tapSave(tester); // the calculation is not finished
    expect(find.text('Press = first'), findsOneWidget);
    await pressKeys(tester, '=');
    expect(find.text('7.5'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.check));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Not enough balance'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(TransferForm), findsNothing);
    expectBalance('ABA', usd: 750, khr: 0);
    expectBalance('Cash', usd: 250, khr: 0);
  });

  testWidgets('A10 the Transfer tab: no account, date and note', (
    tester,
  ) async {
    await openTransfer(tester);
    expect(find.text('Create an account first, in Settings'), findsOneWidget);
    await tapSave(tester); // does nothing
    expect(find.byType(TransferForm), findsOneWidget);

    // The other tabs still have the calculator
    await tapText(tester, 'Expense');
    expect(find.text('Enter Amount'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);

    // The note stays when the user changes the tab
    accountService.createAccount('Cash');
    final noteBox = find.widgetWithText(TextField, 'Add note');
    await tester.ensureVisible(noteBox);
    await tester.enterText(noteBox, 'Lunch');
    await tapText(tester, 'Transfer');
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    expect(find.byIcon(Icons.access_time), findsOneWidget);

    // The same calculator, and close does not save
    await pressKeys(tester, '7');
    expect(find.text('Discard'), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(TransferForm), findsNothing);
  });

  testWidgets('A4 create starts with the default currency', (tester) async {
    SharedPreferences.setMockInitialValues({'default_currency': 'khr'});
    await openAccounts(tester);
    await tapText(tester, 'Create');
    await tester.enterText(find.byType(TextFormField).at(0), 'Wing');
    await tester.enterText(find.byType(TextFormField).at(2), '4000');
    await tester.tap(find.byType(DropdownBox<AccountType>));
    await tester.pumpAndSettle();
    await tapText(tester, 'Saving');
    await tapText(tester, 'Save');
    expect(accountService.getAll().first.currency, Currency.khr);
    await tapText(tester, 'Wing');
    await tapText(tester, '\$');
    await tapText(tester, 'Save');
    expect(accountService.getAll().first.currency, Currency.usd);
  });

  testWidgets('A5 delete all data also deletes the accounts', (tester) async {
    accountService.createAccount('Cash');
    router.go('/settings');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tapText(tester, 'Delete all data');
    await tapText(tester, 'Confirm');
    expect(accountService.getAll(), isEmpty);
  });

  testWidgets('A6 commas while typing, and the buttons line up', (
    tester,
  ) async {
    accountService.createAccount(
      'Cash',
      openingBalance: {Currency.usd: 200000, Currency.khr: 1000000},
      isDefault: true,
    );
    accountService.createAccount('ABA');
    await openAccounts(tester);
    expect(find.text('\$2000.00  |  ៛1,000,000'), findsOneWidget);
    await openTransfer(tester);

    // The first $ and ៛ buttons are for Amount, the last are for Receive
    Future<void> tapFirst(String symbol) async {
      await tester.tap(find.widgetWithText(OutlinedButton, symbol).first);
      await tester.pumpAndSettle();
    }

    // Changing the currency writes the amount again
    await pressKeys(tester, '1500.50');
    await tapFirst('៛');
    expect(find.text('1,500'), findsOneWidget);
    await tapFirst('\$');
    expect(find.text('1500'), findsOneWidget);
    await tapFirst('៛');

    // The button is in the middle of the box, with and without an error
    await deleteAmount(tester);
    await pressKeys(tester, '5');
    final box = find.text('5').first;
    final button = find.widgetWithText(OutlinedButton, '\$').first;
    double distance() =>
        (tester.getCenter(box).dy - tester.getCenter(button).dy).abs();
    expect(distance(), lessThan(2));
    expect(find.text('Not enough balance'), findsNothing);
    await tapFirst('\$'); // 5 dollars, then more than the balance
    await pressKeys(tester, '0000');
    expect(find.text('Not enough balance'), findsOneWidget);
    final button2 = tester.getCenter(button).dy;
    expect(
      (tester.getCenter(find.text('50000')).dy - button2).abs(),
      lessThan(2),
    );

    await tapFirst('៛');
    await deleteAmount(tester);
    await pressKeys(tester, '250000');
    expect(find.text('250,000'), findsOneWidget);
    await tapText(tester, 'Select');
    await tapText(tester, 'ABA');
    await tapSave(tester);
    expectBalance('Cash', usd: 200000, khr: 750000);
    expectBalance('ABA', usd: 0, khr: 250000);
  });

  testWidgets('A8 change USD to KHR inside one account', (tester) async {
    accountService.createAccount(
      'ABA',
      openingBalance: {Currency.usd: 5000},
      isDefault: true,
    );
    await openAccounts(tester);
    await openTransfer(tester);
    await tester.tap(find.byType(DropdownBox<Account>).last);
    await tester.pumpAndSettle();
    await tapText(tester, 'ABA');
    await pressKeys(tester, '10');
    await tapSave(tester);
    expect(find.text('Choose a different account or currency'), findsOneWidget);

    await tester.ensureVisible(find.text('៛').last);
    await tapText(tester, '៛'); // the last ៛ button is for Receive
    expect(find.text('Choose a different account or currency'), findsNothing);
    expect(find.text('៛41,000'), findsOneWidget);
    await tapSave(tester);
    expectBalance('ABA', usd: 4000, khr: 41000);
  });

  testWidgets('A9 the balance is checked while typing', (tester) async {
    accountService.createAccount(
      'ABA',
      openingBalance: {Currency.usd: 1000, Currency.khr: 50000},
      isDefault: true,
    );
    accountService.createAccount('Cash');
    await openAccounts(tester);
    await openTransfer(tester);
    final error = find.text('Not enough balance');

    // Save is never tapped in this test
    await pressKeys(tester, '10');
    expect(error, findsNothing); // exactly the balance is allowed
    await pressKeys(tester, '+1=');
    expect(error, findsOneWidget);

    // 11 riel is less than 50,000 riel
    await tester.tap(find.widgetWithText(OutlinedButton, '៛').first);
    await tester.pumpAndSettle();
    expect(error, findsNothing);

    // Cash has no money
    await tester.tap(find.byType(DropdownBox<Account>).first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Cash');
    expect(error, findsOneWidget);
    await deleteAmount(tester);
    expect(error, findsNothing);
  });

  testWidgets('A11 the calculator hides while the user types a note', (
    tester,
  ) async {
    accountService.createAccount('ABA');
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 760);
    addTearDown(tester.view.reset);
    await openTransfer(tester);
    expect(find.text('+'), findsOneWidget);

    // 260 is the space of the phone keyboard
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    expect(find.text('+'), findsNothing);
  });

  test('A7 the cursor stays in place when a comma is added or deleted', () {
    TextEditingValue value(String text, int cursor) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
    TextEditingValue type(String text, int cursor) =>
        RielFormatter().formatEditUpdate(value('9', 1), value(text, cursor));

    expect(type('1000', 4), value('1,000', 5));
    expect(type('15,000', 2), value('15,000', 2)); // 5 typed after the 1
    expect(type('1000', 1), value('1,000', 1)); // the comma was deleted
    expect(type(',000', 0), value('0', 0));
    expect(type('', 0).text, '');
    expect(type('1234567890123', 13).text, '9'); // too long
  });
}
