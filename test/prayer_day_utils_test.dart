import 'package:halal_reminders/core/utils/prayer_day_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Fajr-to-Fajr day boundary', () {
    test('post-midnight Isha before Fajr belongs to preceding prayer day', () {
      // Friday 2026-12-04 at 01:15 AM, with Fajr at 05:30 AM.
      final postMidnightIsha = DateTime(2026, 12, 4, 1, 15);
      final fajrOnDec4 = DateTime(2026, 12, 4, 5, 30);

      final prayerDay = PrayerDayUtils.resolvePrayerDay(
        postMidnightIsha,
        fajrOnDec4,
      );

      expect(prayerDay, DateTime(2026, 12, 3));
      expect(PrayerDayUtils.formatPrayerDayKey(prayerDay), '2026-12-03');
    });

    test('prayer at or after Fajr belongs to current calendar day', () {
      final atFajr = DateTime(2026, 12, 4, 5, 30);
      final prayerDay = PrayerDayUtils.resolvePrayerDayWithTimeOfDay(
        atFajr,
        fajrHour: 5,
        fajrMinute: 30,
      );

      expect(prayerDay, DateTime(2026, 12, 4));
    });
  });

  group('Friday Jumuah detection and points', () {
    final friday = DateTime(2026, 12, 4); // Friday
    final thursday = DateTime(2026, 12, 3); // Thursday

    test('detects Friday and renames Dhuhr to Jumuah', () {
      expect(PrayerDayUtils.isFridayPrayerDay(friday), isTrue);
      expect(PrayerDayUtils.isFridayPrayerDay(thursday), isFalse);
      expect(
        PrayerDayUtils.obligatoryPrayerDisplayName(
          ObligatoryPrayer.dhuhr,
          prayerDay: friday,
        ),
        "Jumu'ah",
      );
      expect(
        PrayerDayUtils.obligatoryPrayerDisplayName(
          ObligatoryPrayer.dhuhr,
          prayerDay: thursday,
        ),
        'Dhuhr',
      );
    });

    test('Friday Jumuah awards 20 tenths for Brother In Jamaat and Sister On Time', () {
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.dhuhr,
          prayerDay: friday,
          profile: UserProfileType.brother,
          status: PrayerLogStatus.inJamaat,
        ),
        20,
      );
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.dhuhr,
          prayerDay: friday,
          profile: UserProfileType.sister,
          status: PrayerLogStatus.onTime,
        ),
        20,
      );
    });

    test('non-Friday Dhuhr awards 10 tenths on time', () {
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.dhuhr,
          prayerDay: thursday,
          profile: UserProfileType.brother,
          status: PrayerLogStatus.inJamaat,
        ),
        10,
      );
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.dhuhr,
          prayerDay: thursday,
          profile: UserProfileType.sister,
          status: PrayerLogStatus.onTime,
        ),
        10,
      );
    });
  });

  group('Integer-tenth points and late half-points', () {
    final thursday = DateTime(2026, 12, 3);

    test('base points for Fajr, Isha, Asr, Maghrib', () {
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.fajr,
          prayerDay: thursday,
          profile: UserProfileType.brother,
          status: PrayerLogStatus.onTime,
        ),
        20,
      );
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.isha,
          prayerDay: thursday,
          profile: UserProfileType.sister,
          status: PrayerLogStatus.onTime,
        ),
        20,
      );
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.asr,
          prayerDay: thursday,
          profile: UserProfileType.sister,
          status: PrayerLogStatus.onTime,
        ),
        10,
      );
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.maghrib,
          prayerDay: thursday,
          profile: UserProfileType.brother,
          status: PrayerLogStatus.inJamaat,
        ),
        10,
      );
    });

    test('late halves base points: 10 -> 5 and 20 -> 10', () {
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.asr,
          prayerDay: thursday,
          profile: UserProfileType.brother,
          status: PrayerLogStatus.late,
        ),
        5,
      );
      expect(
        PrayerDayUtils.obligatoryPrayerPointsTenths(
          prayer: ObligatoryPrayer.fajr,
          prayerDay: thursday,
          profile: UserProfileType.sister,
          status: PrayerLogStatus.late,
        ),
        10,
      );
      expect(PrayerDayUtils.formatTenthsAsPoints(5), '0.5');
      expect(PrayerDayUtils.formatTenthsAsPoints(15), '1.5');
    });
  });

  group('Brother/Sister daily bonuses and extra prayers', () {
    final thursday = DateTime(2026, 12, 3);

    test('Brother all 5 In Jamaat earns +20 bonus; onTime alone does not', () {
      final allJamaat = {
        for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.inJamaat,
      };
      final mixedOnTime = {
        ...allJamaat,
        ObligatoryPrayer.asr: PrayerLogStatus.onTime,
      };

      expect(
        PrayerDayUtils.qualifiesForAllFiveBonus(
          profile: UserProfileType.brother,
          obligatoryLogs: allJamaat,
        ),
        isTrue,
      );
      expect(
        PrayerDayUtils.qualifiesForAllFiveBonus(
          profile: UserProfileType.brother,
          obligatoryLogs: mixedOnTime,
        ),
        isFalse,
      );
      // 20 + 10 + 10 + 10 + 20 = 70 + 20 bonus = 90
      expect(
        PrayerDayUtils.calculateDayTotalTenths(
          prayerDay: thursday,
          profile: UserProfileType.brother,
          obligatoryLogs: allJamaat,
        ),
        90,
      );
    });

    test('Sister all 5 On Time (or In Jamaat) earns +20 bonus', () {
      final allOnTime = {
        for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.onTime,
      };
      final withJamaat = {
        ...allOnTime,
        ObligatoryPrayer.maghrib: PrayerLogStatus.inJamaat,
      };

      expect(
        PrayerDayUtils.qualifiesForAllFiveBonus(
          profile: UserProfileType.sister,
          obligatoryLogs: allOnTime,
        ),
        isTrue,
      );
      expect(
        PrayerDayUtils.qualifiesForAllFiveBonus(
          profile: UserProfileType.sister,
          obligatoryLogs: withJamaat,
        ),
        isTrue,
      );
      expect(
        PrayerDayUtils.calculateDayTotalTenths(
          prayerDay: thursday,
          profile: UserProfileType.sister,
          obligatoryLogs: allOnTime,
        ),
        90,
      );
    });

    test('Witr = +10, Tahajjud = +30, Sunnah/Nawafil = 0', () {
      expect(PrayerDayUtils.extraPrayerPointsTenths(ExtraPrayer.witr), 10);
      expect(PrayerDayUtils.extraPrayerPointsTenths(ExtraPrayer.tahajjud), 30);
      expect(
        PrayerDayUtils.extraPrayerPointsTenths(ExtraPrayer.sunnahOrNawafil),
        0,
      );

      final allOnTime = {
        for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.onTime,
      };
      expect(
        PrayerDayUtils.calculateDayTotalTenths(
          prayerDay: thursday,
          profile: UserProfileType.sister,
          obligatoryLogs: allOnTime,
          extraPrayers: {
            ExtraPrayer.witr,
            ExtraPrayer.tahajjud,
            ExtraPrayer.sunnahOrNawafil,
          },
        ),
        130, // 70 base + 20 bonus + 10 Witr + 30 Tahajjud + 0 Sunnah
      );
    });
  });

  group('7-day Effort Point cadence, Exempt Days, and Welcome back', () {
    PrayerDayRecord completedDay(int dayOffset, {bool late = false}) {
      return PrayerDayRecord(
        prayerDay: DateTime(2026, 12, 1).add(Duration(days: dayOffset)),
        obligatoryLogs: {
          for (final p in ObligatoryPrayer.values)
            p: late ? PrayerLogStatus.late : PrayerLogStatus.onTime,
        },
      );
    }

    test('every 7 completed days awards 1 Effort Point and keeps once awarded', () {
      final records = List.generate(7, (i) => completedDay(i, late: i == 3));
      final completed = PrayerDayUtils.countCompletedPrayerDays(records);

      expect(completed, 7);
      expect(
        PrayerDayUtils.totalEffortPoints(completedDays: completed),
        1,
      );
      expect(
        PrayerDayUtils.newlyAwardedEffortPoints(
          completedDays: 14,
          previouslyAwardedEffortPoints: 1,
        ),
        1,
      );
      // Kept once awarded even if completedDays input is lower.
      expect(
        PrayerDayUtils.totalEffortPoints(
          completedDays: 5,
          previouslyAwardedEffortPoints: 2,
        ),
        2,
      );
    });

    test('Exempt Days excluded from missed expectations and mute resumes on log', () {
      final exemptRecord = PrayerDayRecord(
        prayerDay: DateTime(2026, 12, 5),
        obligatoryLogs: const {},
        isExempt: true,
      );
      expect(PrayerDayUtils.countMissedObligatoryPrayers(exemptRecord), 0);

      final start = DateTime(2026, 12, 1, 9, 0);
      final muteState = PrayerDayUtils.startExemptMute(start);
      expect(
        PrayerDayUtils.isNotificationPaused(
          muteState,
          start.add(const Duration(days: 6)),
        ),
        isTrue,
      );
      expect(
        PrayerDayUtils.isNotificationPaused(
          muteState,
          start.add(const Duration(days: 7)),
        ),
        isFalse,
      );
      expect(
        PrayerDayUtils.shouldShowExemptReprompt(
          muteState,
          start.add(const Duration(days: 19)),
        ),
        isFalse,
      );
      expect(
        PrayerDayUtils.shouldShowExemptReprompt(
          muteState,
          start.add(const Duration(days: 20)),
        ),
        isTrue,
      );

      final resumed = PrayerDayUtils.onPrayerLoggedDuringExempt(muteState);
      expect(resumed.isExemptActive, isFalse);
      expect(PrayerDayUtils.isNotificationPaused(resumed, start), isFalse);
    });

    test('2-day Welcome back trigger', () {
      final lastLog = DateTime(2026, 12, 1);
      expect(
        PrayerDayUtils.shouldTriggerWelcomeBack(
          lastLoggedPrayerDay: lastLog,
          currentPrayerDay: DateTime(2026, 12, 2),
        ),
        isFalse,
      );
      expect(
        PrayerDayUtils.shouldTriggerWelcomeBack(
          lastLoggedPrayerDay: lastLog,
          currentPrayerDay: DateTime(2026, 12, 3),
        ),
        isTrue,
      );
      expect(
        PrayerDayUtils.shouldTriggerWelcomeBack(
          lastLoggedPrayerDay: lastLog,
          currentPrayerDay: DateTime(2026, 12, 3),
          isCurrentlyExempt: true,
        ),
        isFalse,
      );
    });
  });
}
