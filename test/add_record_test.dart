import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/ui/screens/Records/add_record_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('calculator keys calculate and display backspace deletes', (
    tester,
  ) async {
    await _pumpAddRecord(tester);
    await _tapKeys(tester, ['2', '+', '3', '.', '5', '=']);

    expect(find.text('USD 5.5'), findsOneWidget);

    final deleteIcon = find.byIcon(Icons.backspace_outlined);
    await tester.ensureVisible(deleteIcon);
    await tester.pumpAndSettle();
    await tester.tap(deleteIcon);
    await tester.pumpAndSettle();
    expect(find.text('USD 5.'), findsOneWidget);

    // The next digit is added to the result, it does not replace it
    await _tapKeys(tester, ['2']);
    expect(find.text('USD 5.2'), findsOneWidget);
  });

  testWidgets('only Expense and Income are available record types', (
    tester,
  ) async {
    await _pumpAddRecord(tester);

    expect(find.text('Expense'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Transfer'), findsNothing);
  });

  testWidgets('amount display can be selected', (tester) async {
    await _pumpAddRecord(tester);
    await tester.longPress(find.text('Enter Amount'));
    await tester.pumpAndSettle();

    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('pending calculator operation is visible while typing', (
    tester,
  ) async {
    await _pumpAddRecord(tester);
    await _tapKeys(tester, ['8', '+']);
    expect(find.text('8 +'), findsOneWidget);

    await _tapKeys(tester, ['2']);
    expect(find.text('8 + 2'), findsOneWidget);

    await _tapKeys(tester, ['=']);
    expect(find.text('USD 10'), findsOneWidget);
    expect(find.text('8 + 2'), findsNothing);
  });

  testWidgets('calculator hides while the user types a note', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 760);
    addTearDown(tester.view.reset);
    await _pumpAddRecord(tester);
    expect(find.text('+'), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    expect(find.text('+'), findsNothing);
  });

  testWidgets('all arithmetic operators handle decimal and chained values', (
    tester,
  ) async {
    const calculations = [
      ['8', '+', '2', '=', 'USD 10'],
      ['8', '-', '2', '=', 'USD 6'],
      ['8', '*', '2', '=', 'USD 16'],
      ['8', '/', '2', '=', 'USD 4'],
      ['1', '/', '3', '*', '3', '=', 'USD 0.99'],
    ];

    for (final calculation in calculations) {
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpAddRecord(tester);
      await _tapKeys(tester, calculation.take(calculation.length - 1));
      expect(find.text(calculation.last), findsOneWidget);
    }
  });

  testWidgets('USD allows 10 whole digits and 2 decimal digits', (
    tester,
  ) async {
    await _pumpAddRecord(tester);
    await _tapKeys(tester, [...List.filled(10, '9'), '1', '.', '1', '2', '3']);

    expect(find.text('USD 9999999999.12'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpAddRecord(tester);
    await _tapKeys(tester, ['1', '.', '2', '3', '.', '4']);

    expect(find.text('USD 1.23'), findsOneWidget);
  });

  testWidgets('KHR ignores decimal and limits whole amount to 10 digits', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'default_currency': 'khr'});
    await _pumpAddRecord(tester);
    await _tapKeys(tester, [
      '1',
      '.',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '0',
      '1',
    ]);

    expect(find.text('KHR 1,234,567,890'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpAddRecord(tester);
    await _tapKeys(tester, ['5', '/', '2', '=']);
    expect(find.text('KHR 3'), findsOneWidget);
  });

  testWidgets('division by zero and overlong results show errors', (
    tester,
  ) async {
    await _pumpAddRecord(tester);
    await _tapKeys(tester, ['6', '/', '0', '=']);
    expect(find.text('Cannot divide by zero'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpAddRecord(tester);
    await _tapKeys(tester, [...List.filled(10, '9'), '+', '1', '=']);
    expect(find.text('USD 1'), findsOneWidget);
    expect(find.text('Amount is too long'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpAddRecord(tester);
    await _tapKeys(tester, ['1', '-', ...List.filled(10, '9'), '=']);
    expect(find.text('USD -9999999998'), findsOneWidget);
    expect(find.text('Amount is too long'), findsNothing);
  });
}

Future<void> _pumpAddRecord(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: AddRecordScreen()));
  await tester.pumpAndSettle();
}

Future<void> _tapKeys(WidgetTester tester, Iterable<String> keys) async {
  for (final key in keys) {
    await tester.tap(find.text(key).last);
    await tester.pumpAndSettle();
  }
}
