import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_reminders/features/reports/reports_mock_data.dart';
import 'package:halal_reminders/features/reports/reports_screen.dart';
import 'package:halal_reminders/theme/noor_theme_barrel.dart';

void main() {
  testWidgets(
    'ReportsScreen renders gamified ring, streaks, interactive bars, quests, weekday/weekend card, hadith toggle/cycle, and 28-day matrix',
    (tester) async {
      MatrixDayColumn? tappedDay;

      await tester.pumpWidget(
        MaterialApp(
          theme: NoorTheme.light,
          home: Scaffold(
            body: ReportsScreen(
              onDayTap: (day) => tappedDay = day,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1 & 2. Header, ring, streak pills, and interactive Fajr bar counts.
      expect(find.text('Your reports'), findsOneWidget);
      expect(find.text('78%'), findsOneWidget);
      expect(find.text('6d'), findsOneWidget);
      expect(find.text('12d'), findsOneWidget);
      expect(find.text('11/13'), findsOneWidget);
      expect(find.text('78% On Time · 14% Late · 8% Qada'), findsOneWidget);

      await tester.tap(find.text('Fajr'));
      await tester.pumpAndSettle();
      expect(find.text('9 On Time · 2 Late · 2 Qada'), findsOneWidget);

      // Switch across Week, Month, and Total periods.
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(find.text('83% On Time · 11% Late · 6% Qada'), findsOneWidget);

      await tester.tap(find.text('Total'));
      await tester.pumpAndSettle();
      expect(find.text('76% On Time · 15% Late · 9% Qada'), findsOneWidget);

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(find.text('74% On Time · 17% Late · 9% Qada'), findsOneWidget);

      final listScrollable = find.byType(Scrollable).first;

      // 3. Where to Focus guidance + Hadith + 1-tap action.
      await tester.drag(listScrollable, const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.text('Where to Focus'), findsOneWidget);
      expect(find.text('3 Guides'), findsOneWidget);
      await tester.ensureVisible(find.text('Set 15m nudge'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set 15m nudge'));
      await tester.pumpAndSettle();
      expect(
        find.text('Preview: Gentle 15-minute mid-Asr reminder set.'),
        findsOneWidget,
      );

      // 4. Weekday vs Weekend card.
      await tester.drag(listScrollable, const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(find.text('Weekday vs. Weekend'), findsOneWidget);

      // 5. Contextual Hadith card: Show Arabic toggle & cycle.
      await tester.drag(listScrollable, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Show Arabic'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Arabic'));
      await tester.pumpAndSettle();
      expect(find.text('Hide Arabic'), findsOneWidget);

      await tester.ensureVisible(find.text('Another hadith'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Another hadith'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Whoever prays the two cool prayers'),
        findsOneWidget,
      );

      // 6. 4-Week Rhythm matrix with W1-W4 labels & day sheet.
      await tester.drag(listScrollable, const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.text('4-Week Rhythm'), findsOneWidget);
      expect(find.text('W1'), findsOneWidget);
      expect(find.text('W4'), findsOneWidget);

      final dayFinder = find.byKey(const ValueKey('matrix_day_2026-12-06'));
      if (dayFinder.evaluate().isNotEmpty) {
        await tester.ensureVisible(dayFinder);
        await tester.pumpAndSettle();
        await tester.tap(dayFinder);
      } else {
        await tester.ensureVisible(find.byType(InkWell).last);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(InkWell).last);
      }
      await tester.pumpAndSettle();
      expect(tappedDay, isNotNull);
      expect(find.text('Close preview'), findsOneWidget);
    },
  );

  testWidgets('ReportsScreen shows calm early-state card when < 3 days logged', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NoorTheme.light,
        home: const Scaffold(
          body: ReportsScreen(previewEarlyState: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 days logged so far'), findsOneWidget);
    expect(find.text('Building your quiet rhythm'), findsOneWidget);
    expect(find.text('Where to Focus'), findsNothing);
  });
}
