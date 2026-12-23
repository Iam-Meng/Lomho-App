import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/ui/widgets/month_selector.dart';

void main() {
  testWidgets('year picker changes only the year and month arrows remain', (
    tester,
  ) async {
    var month = DateTime(2026, 12);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => MonthSelector(
              month: month,
              onChanged: (value) => setState(() => month = value),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('December 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Select year'), findsOneWidget);

    await tester.tap(find.text('2024'));
    await tester.pumpAndSettle();
    expect(find.text('December 2024'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('November 2024'), findsOneWidget);

    await tester.tap(find.byTooltip('Next'));
    await tester.pumpAndSettle();
    expect(find.text('December 2024'), findsOneWidget);
  });
}
