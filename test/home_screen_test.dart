import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/ui/screens/Homes/home_screen.dart';
import 'package:lomho_app/ui/screens/Homes/widget/greeting_box.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('hide/show toggles all balances and preserves currency choice', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('USD: 0.00 \$'), findsNWidgets(2));
    expect(find.text('KHR: 0 ៛'), findsOneWidget);

    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pumpAndSettle();

    expect(find.text('••••'), findsNWidgets(3));
    expect(find.text('USD: 0.00 \$'), findsNothing);
    expect(find.text('KHR: 0 ៛'), findsNothing);

    await tester.tap(find.byTooltip('KHR/USD'));
    await tester.pumpAndSettle();
    expect(find.text('••••'), findsNWidgets(3));

    await tester.tap(find.byTooltip('Show balance'));
    await tester.pumpAndSettle();

    expect(find.text('KHR: 0 ៛'), findsNWidgets(2));
    expect(find.text('USD: 0.00 \$'), findsOneWidget);
  });

  testWidgets('a name that starts with an emoji does not crash Home', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: GreetingBox(name: '😀 Lin')),
    );
    expect(find.text('😀L'), findsOneWidget);
  });
}
