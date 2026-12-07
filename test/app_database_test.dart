import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_reminders/core/utils/prayer_day_utils.dart';
import 'package:halal_reminders/data/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('default profile uses Hanafi asrSchool = 1 and supports guest merge', () async {
    final profile = await db.ensureProfile();
    expect(profile.asrSchool, 1);
    expect(profile.isGuest, isTrue);
    expect(profile.linkedAccountId, isNull);

    final merged = await db.markGuestMerged(accountId: 'uid_123');
    expect(merged.isGuest, isFalse);
    expect(merged.linkedAccountId, 'uid_123');
    expect(merged.guestMergedAt, isNotNull);
  });

  test('atomic day log upsert/replacement updates points and completion', () async {
    final thursday = DateTime(2026, 12, 3);
    final key = PrayerDayUtils.formatPrayerDayKey(thursday);

    // Initial partial log: Fajr onTime (20) + Asr late (5) = 25 tenths.
    final first = await db.upsertPrayerDayLog(
      prayerDay: thursday,
      obligatoryLogs: {
        ObligatoryPrayer.fajr: PrayerLogStatus.onTime,
        ObligatoryPrayer.asr: PrayerLogStatus.late,
      },
    );
    expect(first.prayerDayKey, key);
    expect(first.totalPointsTenths, 25);
    expect(first.isCompletedDay, isFalse);

    // Atomic replacement for the same day: all 5 In Jamaat = 70 + 20 bonus = 90.
    final replaced = await db.upsertPrayerDayLog(
      prayerDay: thursday,
      obligatoryLogs: {
        for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.inJamaat,
      },
    );
    expect(replaced.prayerDayKey, key);
    expect(replaced.totalPointsTenths, 90);
    expect(replaced.isCompletedDay, isTrue);

    final allRows = await db.select(db.prayerDayLogs).get();
    expect(allRows.length, 1);
  });

  test('Effort Points and Sahaba Card unlocks are non-revocable', () async {
    final start = DateTime(2026, 12, 1);
    for (var i = 0; i < 7; i++) {
      await db.upsertPrayerDayLog(
        prayerDay: start.add(Duration(days: i)),
        obligatoryLogs: {
          for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.onTime,
        },
      );
    }

    var profile = await db.ensureProfile();
    expect(profile.earnedEffortPoints, 1);
    expect(profile.spentEffortPoints, 0);

    // Replacing day 0 as incomplete does NOT revoke the awarded Effort Point.
    await db.upsertPrayerDayLog(
      prayerDay: start,
      obligatoryLogs: {
        ObligatoryPrayer.fajr: PrayerLogStatus.missed,
      },
    );
    profile = await db.ensureProfile();
    expect(profile.earnedEffortPoints, 1);

    // Unlocking #01 Abu Bakr succeeds once and cannot be double-spent.
    final unlockedFirst = await db.unlockSahabaCard(
      cardId: 'sahaba_01_abu_bakr',
    );
    expect(unlockedFirst, isTrue);

    final duplicateUnlock = await db.unlockSahabaCard(
      cardId: 'sahaba_01_abu_bakr',
    );
    expect(duplicateUnlock, isFalse);

    // No Effort Points left for a second card.
    final insufficientUnlock = await db.unlockSahabaCard(
      cardId: 'sahaba_02_umar',
    );
    expect(insufficientUnlock, isFalse);

    final cards = await db.getUnlockedSahabaCards();
    expect(cards.length, 1);
    expect(cards.first.cardId, 'sahaba_01_abu_bakr');
  });

  test('exempt mute sets 7-day pause and 20-day reprompt, and resumes on log', () async {
    final muteStart = DateTime(2026, 12, 1, 8, 0);
    final muted = await db.startExemptMute(now: muteStart);
    expect(muted.isExemptActive, isTrue);
    expect(muted.exemptPauseUntil, muteStart.add(const Duration(days: 7)));
    expect(muted.exemptRepromptAt, muteStart.add(const Duration(days: 20)));

    // Logging a prayer resumes notifications immediately.
    await db.upsertPrayerDayLog(
      prayerDay: DateTime(2026, 12, 3),
      obligatoryLogs: {
        ObligatoryPrayer.fajr: PrayerLogStatus.onTime,
      },
      now: DateTime(2026, 12, 3, 6, 0),
    );

    final resumed = await db.ensureProfile();
    expect(resumed.isExemptActive, isFalse);
    expect(resumed.exemptMutedAt, isNull);
    expect(resumed.exemptPauseUntil, isNull);
    expect(resumed.exemptRepromptAt, isNull);
    expect(resumed.lastLoggedPrayerDayKey, '2026-12-03');
  });

  test('auto-awards Brother Jamaat medals at 10 In Jamaat prayers and excludes Sister profiles', () async {
    await db.ensureProfile();
    final day1 = DateTime(2026, 12, 1);
    final day2 = DateTime(2026, 12, 2);

    // Log 2 days x 5 prayers In Jamaat = 10 In Jamaat prayers -> earns medal_jamaat_10.
    for (final day in [day1, day2]) {
      await db.upsertPrayerDayLog(
        prayerDay: day,
        obligatoryLogs: {
          for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.inJamaat,
        },
      );
    }

    var medals = await db.select(db.earnedMedals).get();
    expect(medals.any((m) => m.medalId == 'medal_jamaat_10'), isTrue);

    // Sister profile should not receive Jamaat medals even with 10 In Jamaat logs.
    final sisterDb = AppDatabase(NativeDatabase.memory());
    addTearDown(sisterDb.close);
    await sisterDb.ensureProfile();
    await (sisterDb.update(sisterDb.userProfiles)
          ..where((t) => t.id.equals('default')))
        .write(const UserProfilesCompanion(profileType: Value('sister')));

    for (final day in [day1, day2]) {
      await sisterDb.upsertPrayerDayLog(
        prayerDay: day,
        obligatoryLogs: {
          for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.inJamaat,
        },
      );
    }

    medals = await sisterDb.select(sisterDb.earnedMedals).get();
    expect(medals.any((m) => m.medalId == 'medal_jamaat_10'), isFalse);
  });
}
