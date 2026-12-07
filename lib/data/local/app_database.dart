/// Drift database for Halal Reminders with atomic day log upserts,
/// non-revocable Effort Points / card unlocks, and Exempt Day resume logic.
library;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/constants/catalog_registry.dart';
import '../../core/utils/prayer_day_utils.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    UserProfiles,
    PrayerDayLogs,
    UnlockedSahabaCards,
    EarnedMedals,
    CachedPrayerTimes,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() =>
      driftDatabase(name: 'halal_reminders_db');

  /// Ensures a local profile row exists and returns it.
  Future<UserProfile> ensureProfile({
    String profileId = 'default',
    UserProfileType defaultType = UserProfileType.brother,
  }) async {
    final existing = await (select(userProfiles)
          ..where((t) => t.id.equals(profileId)))
        .getSingleOrNull();
    if (existing != null) {
      return existing;
    }
    await into(userProfiles).insert(
      UserProfilesCompanion.insert(
        id: Value(profileId),
        profileType: Value(defaultType.name),
      ),
    );
    return (select(userProfiles)..where((t) => t.id.equals(profileId)))
        .getSingle();
  }

  /// Atomically upserts/replaces a prayer day log, recalculates integer-tenth
  /// points and non-revocable Effort Points, and resumes notifications if a
  /// prayer is logged during an active Exempt Day mute.
  Future<PrayerDayLog> upsertPrayerDayLog({
    required DateTime prayerDay,
    required Map<ObligatoryPrayer, PrayerLogStatus> obligatoryLogs,
    Set<ExtraPrayer> extraPrayers = const {},
    bool isExempt = false,
    String profileId = 'default',
    DateTime? now,
    bool gateMilestoneForGuest = false,
  }) {
    final timestamp = now ?? DateTime.now();
    final normalizedDay = PrayerDayUtils.normalizeDate(prayerDay);
    final dayKey = PrayerDayUtils.formatPrayerDayKey(normalizedDay);

    return transaction(() async {
      final profile = await ensureProfile(profileId: profileId);
      final profileType = UserProfileType.values.firstWhere(
        (e) => e.name == profile.profileType,
        orElse: () => UserProfileType.brother,
      );

      final totalTenths = PrayerDayUtils.calculateDayTotalTenths(
        prayerDay: normalizedDay,
        profile: profileType,
        obligatoryLogs: obligatoryLogs,
        extraPrayers: extraPrayers,
      );

      final isCompleted = PrayerDayUtils.isCompletedPrayerDay(
        PrayerDayRecord(
          prayerDay: normalizedDay,
          obligatoryLogs: obligatoryLogs,
          isExempt: isExempt,
        ),
      );

      String statusName(ObligatoryPrayer prayer) =>
          (obligatoryLogs[prayer] ?? PrayerLogStatus.missed).name;

      await into(prayerDayLogs).insertOnConflictUpdate(
        PrayerDayLogsCompanion.insert(
          prayerDayKey: dayKey,
          fajrStatus: Value(statusName(ObligatoryPrayer.fajr)),
          dhuhrStatus: Value(statusName(ObligatoryPrayer.dhuhr)),
          asrStatus: Value(statusName(ObligatoryPrayer.asr)),
          maghribStatus: Value(statusName(ObligatoryPrayer.maghrib)),
          ishaStatus: Value(statusName(ObligatoryPrayer.isha)),
          witrLogged: Value(extraPrayers.contains(ExtraPrayer.witr)),
          tahajjudLogged: Value(extraPrayers.contains(ExtraPrayer.tahajjud)),
          sunnahLogged: Value(
            extraPrayers.contains(ExtraPrayer.sunnahOrNawafil),
          ),
          isExempt: Value(isExempt),
          totalPointsTenths: Value(totalTenths),
          isCompletedDay: Value(isCompleted),
          loggedAt: Value(timestamp),
          updatedAt: Value(timestamp),
        ),
      );

      final hasAnyLoggedPrayer = extraPrayers.isNotEmpty ||
          obligatoryLogs.values.any((s) => s != PrayerLogStatus.missed);

      final completedCountResult = await (select(prayerDayLogs)
            ..where((t) => t.isCompletedDay.equals(true)))
          .get();
      final computedEffortPoints = PrayerDayUtils.totalEffortPoints(
        completedDays: completedCountResult.length,
        previouslyAwardedEffortPoints: profile.earnedEffortPoints,
      );
      final updatedEffortPoints = gateMilestoneForGuest && profile.isGuest
          ? profile.earnedEffortPoints
          : computedEffortPoints;

      final shouldResumeExempt =
          profile.isExemptActive && !isExempt && hasAnyLoggedPrayer;

      await (update(userProfiles)..where((t) => t.id.equals(profileId))).write(
        UserProfilesCompanion(
          earnedEffortPoints: Value(updatedEffortPoints),
          isExemptActive: shouldResumeExempt
              ? const Value(false)
              : Value(profile.isExemptActive),
          exemptMutedAt: shouldResumeExempt
              ? const Value(null)
              : Value(profile.exemptMutedAt),
          exemptPauseUntil: shouldResumeExempt
              ? const Value(null)
              : Value(profile.exemptPauseUntil),
          exemptRepromptAt: shouldResumeExempt
              ? const Value(null)
              : Value(profile.exemptRepromptAt),
          lastLoggedPrayerDayKey: hasAnyLoggedPrayer
              ? Value(dayKey)
              : Value(profile.lastLoggedPrayerDayKey),
          updatedAt: Value(timestamp),
        ),
      );

      if (!(gateMilestoneForGuest && profile.isGuest)) {
        await _evaluateAndAwardMedalsInTx(
          profileType: profileType,
          completedDays: completedCountResult.length,
          now: timestamp,
        );
      }

      return (select(prayerDayLogs)
            ..where((t) => t.prayerDayKey.equals(dayKey)))
          .getSingle();
    });
  }

  /// Evaluates consistency & Brother Jamaat milestones against all saved logs
  /// and inserts any newly earned medals (never revoking existing ones).
  Future<void> evaluateAndAwardMedals({
    String profileId = 'default',
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    await transaction(() async {
      final profile = await ensureProfile(profileId: profileId);
      final profileType = UserProfileType.values.firstWhere(
        (e) => e.name == profile.profileType,
        orElse: () => UserProfileType.brother,
      );
      final completedCountResult = await (select(prayerDayLogs)
            ..where((t) => t.isCompletedDay.equals(true)))
          .get();
      await _evaluateAndAwardMedalsInTx(
        profileType: profileType,
        completedDays: completedCountResult.length,
        now: timestamp,
      );
    });
  }

  Future<void> _evaluateAndAwardMedalsInTx({
    required UserProfileType profileType,
    required int completedDays,
    required DateTime now,
  }) async {
    final allLogs = await select(prayerDayLogs).get();
    final jamaatName = PrayerLogStatus.inJamaat.name;
    var jamaatCount = 0;
    for (final row in allLogs) {
      if (row.fajrStatus == jamaatName) jamaatCount++;
      if (row.dhuhrStatus == jamaatName) jamaatCount++;
      if (row.asrStatus == jamaatName) jamaatCount++;
      if (row.maghribStatus == jamaatName) jamaatCount++;
      if (row.ishaStatus == jamaatName) jamaatCount++;
    }

    final existingMedals = await select(earnedMedals).get();
    final existingIds = existingMedals.map((m) => m.medalId).toSet();
    final applicable = CatalogRegistry.medalsForProfile(profileType);

    for (final medal in applicable) {
      if (existingIds.contains(medal.id)) continue;
      final qualified = switch (medal.category) {
        MedalCategory.consistency => completedDays >= medal.milestoneCount,
        MedalCategory.jamaat =>
          profileType == UserProfileType.brother &&
              jamaatCount >= medal.milestoneCount,
      };
      if (qualified) {
        await into(earnedMedals).insertOnConflictUpdate(
          EarnedMedalsCompanion.insert(
            medalId: medal.id,
            schemaVersion: Value(medal.schemaVersion),
            category: medal.category.name,
            earnedAt: Value(now),
          ),
        );
      }
    }
  }

  /// Starts a 1-week Exempt Day notification mute with a 20-day re-prompt.
  Future<UserProfile> startExemptMute({
    String profileId = 'default',
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final muteState = PrayerDayUtils.startExemptMute(timestamp);
    await ensureProfile(profileId: profileId);
    await (update(userProfiles)..where((t) => t.id.equals(profileId))).write(
      UserProfilesCompanion(
        isExemptActive: const Value(true),
        exemptMutedAt: Value(muteState.mutedAt),
        exemptPauseUntil: Value(muteState.pauseUntil),
        exemptRepromptAt: Value(muteState.repromptAt),
        updatedAt: Value(timestamp),
      ),
    );
    return (select(userProfiles)..where((t) => t.id.equals(profileId)))
        .getSingle();
  }

  /// Atomically unlocks a Sahaba Card by user choice if not already unlocked
  /// and sufficient Effort Points are available. Unlocks are non-revocable.
  Future<bool> unlockSahabaCard({
    required String cardId,
    String profileId = 'default',
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    return transaction(() async {
      final existing = await (select(unlockedSahabaCards)
            ..where((t) => t.cardId.equals(cardId)))
          .getSingleOrNull();
      if (existing != null) {
        return false;
      }

      final card = CatalogRegistry.sahabaCardById(cardId);
      if (card == null) {
        return false;
      }

      final profile = await ensureProfile(profileId: profileId);
      final available =
          profile.earnedEffortPoints - profile.spentEffortPoints;
      if (available < card.effortPointCost) {
        return false;
      }

      await into(unlockedSahabaCards).insert(
        UnlockedSahabaCardsCompanion.insert(
          cardId: card.id,
          schemaVersion: Value(card.schemaVersion),
          effortPointsSpent: Value(card.effortPointCost),
          unlockedAt: Value(timestamp),
        ),
      );

      await (update(userProfiles)..where((t) => t.id.equals(profileId))).write(
        UserProfilesCompanion(
          spentEffortPoints:
              Value(profile.spentEffortPoints + card.effortPointCost),
          updatedAt: Value(timestamp),
        ),
      );

      return true;
    });
  }

  /// Marks a guest profile as merged into [accountId].
  Future<UserProfile> markGuestMerged({
    required String accountId,
    String profileId = 'default',
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    await ensureProfile(profileId: profileId);
    await (update(userProfiles)..where((t) => t.id.equals(profileId))).write(
      UserProfilesCompanion(
        isGuest: const Value(false),
        linkedAccountId: Value(accountId),
        guestMergedAt: Value(timestamp),
        updatedAt: Value(timestamp),
      ),
    );
    return (select(userProfiles)..where((t) => t.id.equals(profileId)))
        .getSingle();
  }

  Future<PrayerDayLog?> getPrayerDayLog(String prayerDayKey) {
    return (select(prayerDayLogs)
          ..where((t) => t.prayerDayKey.equals(prayerDayKey)))
        .getSingleOrNull();
  }

  Future<List<UnlockedSahabaCard>> getUnlockedSahabaCards() {
    return select(unlockedSahabaCards).get();
  }
}
