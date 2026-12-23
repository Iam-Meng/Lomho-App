import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/app.dart';
import 'package:lomho_app/model/account.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/router.dart';
import 'package:lomho_app/service/app_services.dart';
import 'package:lomho_app/ui/theme/app_colors.dart';
import 'package:lomho_app/ui/widgets/dropdown_box.dart';
import 'package:lomho_app/ui/widgets/money_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Uses the real screens like a user does: tap, type and check the text.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage.accounts.clear();
  });

  // Opens Account from the bottom bar.
  Future<void> openAccounts(WidgetTester tester) async {
    router.go('/home');
    await tester.pumpWidget(const LomhoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    // The word inside a box does not take the tap, the box does.
    await tester.tap(find.text(text).last, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  testWidgets('A1 empty balances default to zero', (tester) async {
    await openAccounts(tester);
    expect(
      find.text('No account yet. Tap Create Account to add one.'),
      findsOneWidget,
    );

    await tapText(tester, 'Create Account');
    await tapText(tester, 'Save');
    expect(find.text('Account name is required'), findsOneWidget);
    expect(find.text('Balance is required'), findsNothing);
    expect(find.text('Account type is required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'ABA');
    final typeBox = find.byType(DropdownBox<AccountType>);
    expect(
      find.descendant(
        of: typeBox,
        matching: find.byIcon(Icons.keyboard_arrow_down),
      ),
      findsOneWidget,
    );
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
    expect(find.text('\$0.00  |  ៛0'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
  });

  testWidgets('dropdown menu always opens below its anchor', (tester) async {
    tester.view.physicalSize = const Size(390, 763);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: SizedBox(
                width: 240,
                child: DropdownBox<String>(
                  value: null,
                  options: const {
                    'one': 'First',
                    'two': 'Second',
                    'three': 'Third',
                    'four': 'Fourth',
                  },
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final anchor = tester.getRect(find.byType(DropdownBox<String>));
    await tester.tap(find.byType(DropdownBox<String>));
    await tester.pumpAndSettle();
    final firstOption = tester.getRect(find.text('First'));
    expect(firstOption.top, greaterThanOrEqualTo(anchor.bottom));
    expect(firstOption.bottom, lessThan(tester.view.physicalSize.height));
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

  testWidgets('focused text input has a visible focus indicator', (
    tester,
  ) async {
    await openAccounts(tester);
    await tapText(tester, 'Create Account');

    final nameField = find.byType(TextFormField).first;
    await tester.tap(nameField);
    await tester.pumpAndSettle();

    final theme = Theme.of(tester.element(nameField));
    expect(theme.inputDecorationTheme.focusedBorder, isA<OutlineInputBorder>());
    final decorator = tester.widget<InputDecorator>(
      find.descendant(of: nameField, matching: find.byType(InputDecorator)),
    );
    expect(decorator.decoration.focusedBorder, isA<OutlineInputBorder>());
    expect(theme.textSelectionTheme.cursorColor, AppColors.navy);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).first)
          .focusNode
          .hasFocus,
      isTrue,
    );
  });

  testWidgets('A4 create starts with the default currency', (tester) async {
    SharedPreferences.setMockInitialValues({'default_currency': 'khr'});
    await openAccounts(tester);
    await tapText(tester, 'Create Account');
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

  testWidgets('only one Cash account can be selected', (tester) async {
    accountService.createAccount('Wallet', type: AccountType.cash);
    await openAccounts(tester);
    await tapText(tester, 'Create Account');
    await tester.enterText(find.byType(TextFormField).first, 'Pocket');
    await tester.tap(find.byType(DropdownBox<AccountType>));
    await tester.pumpAndSettle();
    await tapText(tester, 'Cash');
    await tapText(tester, 'Save');
    expect(find.text('Only one Cash account is allowed'), findsOneWidget);
    expect(accountService.getAll().length, 1);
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
