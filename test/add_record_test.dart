import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/ui/screens/Records/widget/add_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('calculator keys calculate and display backspace deletes', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AddRecord()));
    await tester.pumpAndSettle();

    Future<void> tapKey(String key) async {
      await tester.tap(find.text(key).last);
      await tester.pumpAndSettle();
    }

    await tapKey('2');
    await tapKey('+');
    await tapKey('3');
    await tapKey('.');
    await tapKey('5');
    await tapKey('=');

    expect(find.text('USD 5.5'), findsOneWidget);

    final deleteIcon = find.byIcon(Icons.backspace_outlined);
    await tester.ensureVisible(deleteIcon);
    await tester.pumpAndSettle();
    await tester.tap(deleteIcon);
    await tester.pumpAndSettle();
    expect(find.text('USD 5.'), findsOneWidget);
  });
}
