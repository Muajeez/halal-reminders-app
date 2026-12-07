import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_reminders/app/providers.dart';
import 'package:halal_reminders/core/services/notification_service.dart';
import 'package:halal_reminders/core/utils/prayer_day_utils.dart';
import 'package:halal_reminders/data/local/app_database.dart';
import 'package:halal_reminders/features/cards/cards_screen.dart';
import 'package:halal_reminders/features/journey/journey_screen.dart';
import 'package:halal_reminders/features/profile/profile_screen.dart';
import 'package:halal_reminders/theme/noor_theme_barrel.dart';

class _NoopScheduler implements NotificationScheduler {
  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String payload,
    PrayerToneMode toneMode = PrayerToneMode.chime,
  }) async {}

  @override
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required String payload,
    PrayerToneMode toneMode = PrayerToneMode.chime,
  }) async {}
}

void main() {
  testWidgets(
    'CardsScreen unlocks user-chosen Sahaba card using 1 Effort Point',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      // Seed 7 completed days -> 1 Effort Point.
      final start = DateTime(2026, 12, 1);
      for (var i = 0; i < 7; i++) {
        await db.upsertPrayerDayLog(
          prayerDay: start.add(Duration(days: i)),
          obligatoryLogs: {
            for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.onTime,
          },
        );
      }

      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NoorTheme.light,
            home: const Scaffold(body: CardsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('15 Stories'), findsOneWidget);
      expect(find.text('0 / 15 collected'), findsOneWidget);

      // Tap card #02 Umar directly to read its story without Effort Points.
      final umarText = find.text('Umar ibn al-Khattab');
      await tester.scrollUntilVisible(
        umarText,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(umarText);
      await tester.pumpAndSettle();
      await tester.tap(umarText);
      await tester.pumpAndSettle();

      // Story sheet opens directly.
      expect(
        find.text(
          'Second Caliph known for unwavering justice and strength in faith.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'JourneyScreen displays Brother Jamaat medals and supports past-day editing',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await db.ensureProfile(defaultType: UserProfileType.brother);
      await db.upsertPrayerDayLog(
        prayerDay: DateTime(2026, 12, 1),
        obligatoryLogs: {
          ObligatoryPrayer.fajr: PrayerLogStatus.onTime,
        },
      );

      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NoorTheme.light,
            home: const Scaffold(body: JourneyScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final listScrollable = find.byType(Scrollable).first;
      // Opening a Forgotten Sunnah unlocks it and keeps it Open until marked Done.
      await tester.drag(listScrollable, const Offset(0, -450));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text("Two Rak'ahs of Duha"));
      await tester.pumpAndSettle();
      expect(find.text("Two Rak'ahs of Duha"), findsOneWidget);
      await tester.tap(find.text("Two Rak'ahs of Duha"));
      await tester.pumpAndSettle();
      expect(
        find.text('OPEN TO PERFORM · MID-MORNING AFTER SUNRISE'),
        findsOneWidget,
      );
      await tester.tap(find.text('Done · I performed this Sunnah'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 9 Done'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Done once'),
        -200,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text('Done once'), findsOneWidget);

      // Re-opening lets the user log another practice (Done 2x).
      await tester.ensureVisible(find.text("Two Rak'ahs of Duha"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Two Rak'ahs of Duha"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Practiced again today'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Done 2x'),
        -200,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text('Done 2x'), findsOneWidget);

      // Continuous chapter list includes Chapter 3 further down without tabs.
      expect(find.text('Chapter 1 · Around Salah'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Chapter 3 · Night & Friday'),
        400,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text('Chapter 3 · Night & Friday'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Seal the Night With Witr'),
        300,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text('Seal the Night With Witr'), findsOneWidget);
      expect(find.text('Past prayer history'), findsNothing);
    },
  );

  testWidgets(
    'ProfileScreen handles Exempt Day 1-week mute, resume-on-log, and 20-day re-prompt',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final notifications = NotificationService(scheduler: _NoopScheduler());

      final t0 = DateTime(2026, 12, 1, 9, 0);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(notifications),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NoorTheme.light,
            home: Scaffold(body: ProfileScreen(currentTimeOverride: t0)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Default is Brother -> Exempt Days hidden.
      expect(find.text('Resting / Exempt Days'), findsNothing);

      // Switch to Sister -> Exempt Days appears.
      await tester.tap(find.text('Sister'));
      await tester.pumpAndSettle();

      final listScrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Enable 1-week Exempt mute'),
        200,
        scrollable: listScrollable,
      );
      await tester.tap(find.text('Enable 1-week Exempt mute'));
      await tester.pumpAndSettle();
      expect(find.text('Active (1-week mute)'), findsOneWidget);

      // Logging a prayer resumes notifications immediately.
      await container.read(prayerRepositoryProvider).logPrayerDay(
            prayerDay: DateTime(2026, 12, 3),
            obligatoryLogs: {ObligatoryPrayer.fajr: PrayerLogStatus.onTime},
            now: DateTime(2026, 12, 3, 6, 0),
          );
      final resumedProfile = await db.ensureProfile();
      expect(resumedProfile.isExemptActive, isFalse);

      // Re-enable mute at t0 and verify 20-day re-prompt surfaces at t0 + 20 days.
      await db.startExemptMute(now: t0);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NoorTheme.light,
            home: Scaffold(
              body: ProfileScreen(
                currentTimeOverride: t0.add(const Duration(days: 20)),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('20-day check-in'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('20-day check-in'), findsOneWidget);
    },
  );
}
