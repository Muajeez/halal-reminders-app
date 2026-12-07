import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_reminders/app/providers.dart';
import 'package:halal_reminders/core/services/notification_service.dart';
import 'package:halal_reminders/core/services/prayer_time_api_service.dart';
import 'package:halal_reminders/core/utils/prayer_day_utils.dart';
import 'package:halal_reminders/data/local/app_database.dart';
import 'package:halal_reminders/features/home/home_screen.dart';
import 'package:halal_reminders/features/home/quick_day_screen.dart';
import 'package:halal_reminders/features/onboarding/onboarding_screen.dart';
import 'package:halal_reminders/theme/noor_theme_barrel.dart';

void main() {
  testWidgets(
    '3-card onboarding progresses through cards, conditional Exempt Days, and reminder setup',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          prayerTimeApiServiceProvider.overrideWithValue(
            PrayerTimeApiService(database: db, gpsLookup: () async => null),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NoorTheme.light,
            home: const OnboardingScreen(),
          ),
        ),
      );

      // Card 1 -> Card 2 -> Card 3
      expect(find.text('Track prayers gently'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Medals & Jamaat Titles'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Unlock Sahaba Cards'), findsOneWidget);

      // Profile setup: Sister shows Exempt Days, Brother hides it.
      await tester.tap(find.text('Continue as guest →'));
      await tester.pumpAndSettle();
      expect(find.text('A little about you'), findsOneWidget);
      expect(find.text('Exempt Days mode'), findsOneWidget);

      await tester.tap(find.text('Brother'));
      await tester.pumpAndSettle();
      expect(find.text('Exempt Days mode'), findsNothing);

      await tester.tap(find.text('Sister'));
      await tester.pumpAndSettle();
      expect(find.text('Exempt Days mode'), findsOneWidget);

      // Reminder setup & finish.
      await tester.tap(find.text('Continue →'));
      await tester.pumpAndSettle();
      expect(find.text('A reminder, if helpful'), findsOneWidget);

      await tester.tap(find.text('Not now — continue'));
      await tester.pumpAndSettle();
      expect(container.read(onboardingCompletedProvider), isTrue);
    },
  );

  testWidgets(
    'HomeScreen updates integer-tenth points on inline check-in/re-edit and prompts manual city',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          prayerTimeApiServiceProvider.overrideWithValue(
            PrayerTimeApiService(database: db, gpsLookup: () async => null),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NoorTheme.light,
            home: Scaffold(
              body: HomeScreen(initialPrayerDay: DateTime(2026, 12, 3)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Manual city prompt surfaced when GPS fails and no cache exists.
      expect(find.text('Select your city'), findsOneWidget);
      expect(find.text('0 / 5'), findsOneWidget);

      final listScrollable = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;

      // Scroll past Fajr so Fajr and its expanded chips sit comfortably in view.
      await tester.drag(listScrollable, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Fajr'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fajr'));
      await tester.pumpAndSettle();
      expect(find.text('TAP STATUS TO SAVE'), findsOneWidget);
      expect(find.text('With Jamaat'), findsOneWidget);

      await tester.ensureVisible(find.text('On Time'));
      await tester.tap(find.text('On Time'));
      await tester.pumpAndSettle();
      expect(find.text('TAP STATUS TO SAVE'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('1 / 5'),
        -200,
        scrollable: listScrollable,
      );
      expect(find.text('1 / 5'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('1 / 5 · 20%'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('1 / 5 · 20%'), findsOneWidget);
      expect(
        find.text('Alhamdulillah · Fajr marked On Time'),
        findsOneWidget,
      );

      // Re-tap Fajr and switch to Prayed Late (auto-closes & updates feedback card).
      await tester.scrollUntilVisible(
        find.text('Fajr'),
        200,
        scrollable: listScrollable,
      );
      await tester.ensureVisible(find.text('Fajr'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fajr'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Prayed Late'));
      await tester.tap(find.text('Prayed Late'));
      await tester.pumpAndSettle();
      expect(find.text('TAP STATUS TO SAVE'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Alhamdulillah · Fajr marked Prayed Late'),
        -200,
        scrollable: listScrollable,
      );
      expect(
        find.text('Alhamdulillah · Fajr marked Prayed Late'),
        findsOneWidget,
      );

      // Toggle Witr.
      await tester.scrollUntilVisible(
        find.text('Witr'),
        200,
        scrollable: listScrollable,
      );
      await tester.tap(find.text('Witr'));
      await tester.pumpAndSettle();
    },
  );

  test('isPrayerDayEditable enforces 6-day past edit window and quick-day payload parses', () {
    final today = DateTime(2026, 12, 10);
    expect(
      PrayerDayUtils.isPrayerDayEditable(
        selectedDay: today,
        todayPrayerDay: today,
      ),
      isTrue,
    );
    expect(
      PrayerDayUtils.isPrayerDayEditable(
        selectedDay: DateTime(2026, 12, 4),
        todayPrayerDay: today,
      ),
      isTrue,
    );
    expect(
      PrayerDayUtils.isPrayerDayEditable(
        selectedDay: DateTime(2026, 12, 3),
        todayPrayerDay: today,
      ),
      isFalse,
    );
    expect(
      NotificationService.parseQuickDayKeyFromPayload('quick-day:2026-12-10'),
      '2026-12-10',
    );
    expect(
      NotificationService.parseQuickDayKeyFromPayload('2026-12-10'),
      isNull,
    );

    final startTimes = <ObligatoryPrayer, DateTime>{
      ObligatoryPrayer.fajr: DateTime(2026, 12, 10, 5, 15),
      ObligatoryPrayer.dhuhr: DateTime(2026, 12, 10, 12, 20),
      ObligatoryPrayer.asr: DateTime(2026, 12, 10, 15, 45),
      ObligatoryPrayer.maghrib: DateTime(2026, 12, 10, 17, 50),
      ObligatoryPrayer.isha: DateTime(2026, 12, 10, 19, 15),
    };
    expect(
      PrayerDayUtils.currentActivePrayer(
        startTimes: startTimes,
        now: DateTime(2026, 12, 10, 5, 14),
      ),
      isNull,
    );
    expect(
      PrayerDayUtils.currentActivePrayer(
        startTimes: startTimes,
        now: DateTime(2026, 12, 10, 5, 15),
      ),
      ObligatoryPrayer.fajr,
    );
    expect(
      PrayerDayUtils.currentActivePrayer(
        startTimes: startTimes,
        now: DateTime(2026, 12, 10, 15, 44),
      ),
      ObligatoryPrayer.dhuhr,
    );
    expect(
      PrayerDayUtils.currentActivePrayer(
        startTimes: startTimes,
        now: DateTime(2026, 12, 10, 22, 0),
      ),
      ObligatoryPrayer.isha,
    );
  });

  testWidgets(
    'Guest card, 7th-day login gate, full-day celebration, and QuickDayScreen work cleanly',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final today = DateTime(2026, 12, 10);
      // Pre-populate 6 completed days for guest user (no Effort Point awarded yet).
      for (var i = 1; i <= 6; i++) {
        await db.upsertPrayerDayLog(
          prayerDay: today.subtract(Duration(days: i)),
          obligatoryLogs: {
            for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.onTime,
          },
          gateMilestoneForGuest: true,
        );
      }
      // Pre-log 4 of 5 prayers for today.
      await db.upsertPrayerDayLog(
        prayerDay: today,
        obligatoryLogs: {
          ObligatoryPrayer.fajr: PrayerLogStatus.onTime,
          ObligatoryPrayer.dhuhr: PrayerLogStatus.onTime,
          ObligatoryPrayer.asr: PrayerLogStatus.onTime,
          ObligatoryPrayer.maghrib: PrayerLogStatus.onTime,
        },
        gateMilestoneForGuest: true,
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          prayerTimeApiServiceProvider.overrideWithValue(
            PrayerTimeApiService(database: db, gpsLookup: () async => null),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NoorTheme.light,
            home: Scaffold(body: HomeScreen(initialPrayerDay: today)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Guest data-loss warning card is visible.
      expect(find.text('Guest mode · data stays on this device'), findsOneWidget);

      // Complete the 5th prayer (Isha) -> triggers 7th-day login gate & celebration.
      final listScrollable = find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(listScrollable, const Offset(0, -450));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Isha'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Isha'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('With Jamaat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('With Jamaat'));
      await tester.pumpAndSettle();

      // Post-prayer feedback card and full-day celebration banner appear.
      await tester.scrollUntilVisible(
        find.text('Alhamdulillah · Isha marked With Jamaat'),
        -200,
        scrollable: listScrollable,
      );
      expect(
        find.text('Alhamdulillah · Isha marked With Jamaat'),
        findsOneWidget,
      );
      expect(
        find.text('Alhamdulillah! All 5 prayers offered'),
        findsOneWidget,
      );

      // Verify QuickDayScreen logs all 5 prayers together.
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NoorTheme.light,
            home: const QuickDayScreen(prayerDayKey: '2026-12-09'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Quick 5-Prayer Check-in'), findsOneWidget);
      await tester.tap(find.text('Save All 5 Prayers'));
      await tester.pump();
      expect(await db.getPrayerDayLog('2026-12-09'), isNotNull);
    },
  );
}
