/// Drift table definitions for Halal Reminders local persistence.
library;

import 'package:drift/drift.dart';

/// User profile, preferences (Hanafi default), Effort Points, Exempt Day
/// mute state, and Guest-to-account merge flags.
class UserProfiles extends Table {
  TextColumn get id => text().withDefault(const Constant('default'))();

  /// `'brother'` or `'sister'` (matches [UserProfileType.name]).
  TextColumn get profileType => text().withDefault(const Constant('brother'))();

  /// Asr juristic school: `1` = Hanafi (default), `0` = Shafi/Standard.
  IntColumn get asrSchool => integer().withDefault(const Constant(1))();

  /// Total Effort Points earned (1 per 7 completed all-5 days; non-revocable).
  IntColumn get earnedEffortPoints => integer().withDefault(const Constant(0))();

  /// Effort Points spent unlocking Sahaba Cards.
  IntColumn get spentEffortPoints => integer().withDefault(const Constant(0))();

  /// Women's Exempt Days notification mute state.
  BoolColumn get isExemptActive =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get exemptMutedAt => dateTime().nullable()();
  DateTimeColumn get exemptPauseUntil => dateTime().nullable()();
  DateTimeColumn get exemptRepromptAt => dateTime().nullable()();

  /// Last Fajr-to-Fajr `YYYY-MM-DD` key where a prayer was logged.
  TextColumn get lastLoggedPrayerDayKey => text().nullable()();

  /// Guest-to-account merge flags.
  BoolColumn get isGuest => boolean().withDefault(const Constant(true))();
  TextColumn get linkedAccountId => text().nullable()();
  DateTimeColumn get guestMergedAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Daily prayer log keyed by Fajr-to-Fajr `prayerDayKey` (`YYYY-MM-DD`).
class PrayerDayLogs extends Table {
  TextColumn get prayerDayKey => text()();

  TextColumn get fajrStatus => text().withDefault(const Constant('missed'))();
  TextColumn get dhuhrStatus => text().withDefault(const Constant('missed'))();
  TextColumn get asrStatus => text().withDefault(const Constant('missed'))();
  TextColumn get maghribStatus =>
      text().withDefault(const Constant('missed'))();
  TextColumn get ishaStatus => text().withDefault(const Constant('missed'))();

  BoolColumn get witrLogged => boolean().withDefault(const Constant(false))();
  BoolColumn get tahajjudLogged =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get sunnahLogged => boolean().withDefault(const Constant(false))();
  BoolColumn get isExempt => boolean().withDefault(const Constant(false))();

  /// Total points for the day stored as integer tenths (`1.0 pt = 10`).
  IntColumn get totalPointsTenths => integer().withDefault(const Constant(0))();

  /// True when all 5 obligatory prayers are logged (not missed).
  BoolColumn get isCompletedDay =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get loggedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {prayerDayKey};
}

/// Non-revocable unlocked Sahaba Cards keyed by stable catalog ID.
class UnlockedSahabaCards extends Table {
  TextColumn get cardId => text()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();
  IntColumn get effortPointsSpent => integer().withDefault(const Constant(1))();
  DateTimeColumn get unlockedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {cardId};
}

/// Earned consistency and Jamaat medals/titles keyed by stable catalog ID.
class EarnedMedals extends Table {
  TextColumn get medalId => text()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();
  TextColumn get category => text()();
  DateTimeColumn get earnedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {medalId};
}

/// Cached daily prayer times keyed by Fajr-to-Fajr `prayerDayKey`.
class CachedPrayerTimes extends Table {
  TextColumn get prayerDayKey => text()();
  IntColumn get asrSchool => integer().withDefault(const Constant(1))();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();

  DateTimeColumn get fajrTime => dateTime()();
  DateTimeColumn get dhuhrTime => dateTime()();
  DateTimeColumn get asrTime => dateTime()();
  DateTimeColumn get maghribTime => dateTime()();
  DateTimeColumn get ishaTime => dateTime()();

  DateTimeColumn get fetchedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {prayerDayKey};
}
