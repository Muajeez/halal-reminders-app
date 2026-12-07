/// Repository for Journey progression: completed days, integer-tenth totals,
/// non-revocable Effort Points, and profile-scoped medals/titles.
library;

import '../../core/constants/catalog_registry.dart';
import '../../core/utils/prayer_day_utils.dart';
import '../local/app_database.dart';

class JourneySummary {
  const JourneySummary({
    required this.totalPointsTenths,
    required this.completedDays,
    required this.earnedEffortPoints,
    required this.availableEffortPoints,
    required this.applicableMedals,
    required this.earnedMedalIds,
  });

  final int totalPointsTenths;
  final int completedDays;
  final int earnedEffortPoints;
  final int availableEffortPoints;
  final List<MedalDefinition> applicableMedals;
  final Set<String> earnedMedalIds;
}

class JourneyRepository {
  JourneyRepository({required AppDatabase database}) : _db = database;

  final AppDatabase _db;

  Future<JourneySummary> getJourneySummary() async {
    final profile = await _db.ensureProfile();
    final profileType = UserProfileType.values.firstWhere(
      (e) => e.name == profile.profileType,
      orElse: () => UserProfileType.brother,
    );

    final logs = await _db.select(_db.prayerDayLogs).get();
    final totalTenths = logs.fold<int>(0, (sum, l) => sum + l.totalPointsTenths);
    final completedDays = logs.where((l) => l.isCompletedDay).length;

    final earnedMedals = await _db.select(_db.earnedMedals).get();
    final earnedIds = earnedMedals.map((m) => m.medalId).toSet();

    return JourneySummary(
      totalPointsTenths: totalTenths,
      completedDays: completedDays,
      earnedEffortPoints: profile.earnedEffortPoints,
      availableEffortPoints:
          profile.earnedEffortPoints - profile.spentEffortPoints,
      applicableMedals: CatalogRegistry.medalsForProfile(profileType),
      earnedMedalIds: earnedIds,
    );
  }
}
