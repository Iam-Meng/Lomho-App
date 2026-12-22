import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/app.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/router.dart';
import 'package:lomho_app/service/app_services.dart';
import 'package:lomho_app/ui/screens/Accounts/transfer_screen.dart';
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

  // No button opens Transfer now, so the test opens the screen itself.
  Future<void> openTransfer(WidgetTester tester) async {
    final screen = tester.element(find.text('Manage Bank Account'));
    Navigator.of(screen).push(
      MaterialPageRoute<void>(builder: (context) => const TransferScreen()),
    );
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
    await tapText(tester, 'Save');
    expect(find.text('Choose an account'), findsOneWidget);
    expect(find.text('Amount is required'), findsOneWidget);

    await tapText(tester, 'Select');
    await tapText(tester, 'Cash');
    expect(find.text('Choose a different account or currency'), findsOneWidget);
    await tester.tap(find.byType(DropdownBox<Account>).last);
    await tester.pumpAndSettle();
    await tapText(tester, 'ABA');
    expect(find.text('Choose a different account or currency'), findsNothing);

    final amountBox = find.byType(TextFormField);
    await tester.enterText(amountBox, '.');
    await tester.pumpAndSettle();
    expect(find.text('Enter a number'), findsOneWidget);
    await tester.enterText(amountBox, '0');
    await tester.pumpAndSettle();
    expect(find.text('Amount must be more than 0'), findsOneWidget);
    await tester.enterText(amountBox, '10.01');
    await tapText(tester, 'Save'); // Save does nothing
    expect(
      find.widgetWithText(TextFormField, 'Not enough balance'),
      findsOneWidget,
    );
    expect(accountService.getAll().first.balanceOf(Currency.usd), 1000);

    // Leaves 2.50, less than the amount: no error while the screen closes
    await tester.enterText(amountBox, '7.50');
    await tester.pump(); // the screen updates before the user taps Save
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Not enough balance'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(TransferScreen), findsNothing);
    expectBalance('ABA', usd: 750, khr: 0);
    expectBalance('Cash', usd: 250, khr: 0);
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
    final amountBox = find.byType(TextFormField);
    String amount() => tester.widget<TextFormField>(amountBox).controller!.text;

    // The first $ and ៛ buttons are for Amount, the last are for Receive
    Future<void> tapFirst(String symbol) async {
      await tester.tap(find.widgetWithText(OutlinedButton, symbol).first);
      await tester.pumpAndSettle();
    }

    // Changing the currency writes the amount again
    await tester.enterText(amountBox, '1500.50');
    await tapFirst('៛');
    expect(amount(), '1,500');
    await tapFirst('\$');
    expect(amount(), '1500');
    await tapFirst('៛');

    // The button is in the middle of the box, with and without an error
    final box = find.descendant(
      of: amountBox,
      matching: find.byType(EditableText),
    );
    final button = find.widgetWithText(OutlinedButton, '\$').first;
    double distance() =>
        (tester.getCenter(box).dy - tester.getCenter(button).dy).abs();
    expect(distance(), lessThan(2));
    await tester.enterText(amountBox, '2000000');
    await tapText(tester, 'Save');
    expect(find.text('Not enough balance'), findsOneWidget);
    expect(distance(), lessThan(2));

    await tester.enterText(amountBox, '250000');
    expect(amount(), '250,000');
    await tapText(tester, 'Select');
    await tapText(tester, 'ABA');
    await tapText(tester, 'Save');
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
    await tester.enterText(find.byType(TextFormField), '10');
    await tapText(tester, 'Save');
    expect(find.text('Choose a different account or currency'), findsOneWidget);

    await tapText(tester, '៛'); // the last ៛ button is for Receive
    expect(find.text('Choose a different account or currency'), findsNothing);
    expect(find.text('៛41,000'), findsOneWidget);
    await tapText(tester, 'Save');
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
    final amountBox = find.byType(TextFormField);

    // Save is never tapped in this test
    await tester.enterText(amountBox, '10');
    await tester.pumpAndSettle();
    expect(error, findsNothing); // exactly the balance is allowed
    await tester.enterText(amountBox, '11');
    await tester.pumpAndSettle();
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
    await tester.enterText(amountBox, '');
    await tester.pumpAndSettle();
    expect(error, findsNothing);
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
