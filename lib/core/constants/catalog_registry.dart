/// Versioned catalog registry that aggregates append-only catalog drops
/// (v1, v2+, ...) while preserving stable IDs and existing unlocks.
library;

import '../utils/prayer_day_utils.dart';
import 'catalog_v1.dart';

export 'catalog_v1.dart';

/// Central registry for all versioned Sahaba Cards and Medals/Titles.
abstract final class CatalogRegistry {
  /// Ordered list of catalog drops. Future v2+ drops append here.
  static const List<CatalogDrop> drops = [
    CatalogV1.drop,
  ];

  /// Highest content schema version currently registered.
  static int get contentSchemaVersion =>
      drops.isEmpty ? 0 : drops.last.schemaVersion;

  /// All Sahaba Cards across registered drops, preserving stable IDs
  /// without overwriting earlier versions if a duplicate ID appears.
  static List<SahabaCardItem> get allSahabaCards =>
      _mergeById(drops.expand((d) => d.sahabaCards), (item) => item.id);

  /// All Medals/Titles across registered drops, preserving stable IDs.
  static List<MedalDefinition> get allMedals =>
      _mergeById(drops.expand((d) => d.medals), (item) => item.id);

  /// Consistency medals/titles (available to all profiles).
  static List<MedalDefinition> get consistencyMedals => allMedals
      .where((m) => m.category == MedalCategory.consistency)
      .toList(growable: false);

  /// Jamaat medals/titles (for Brother profiles).
  static List<MedalDefinition> get jamaatMedals => allMedals
      .where((m) => m.category == MedalCategory.jamaat)
      .toList(growable: false);

  /// Returns medals applicable to [profile].
  ///
  /// Sister profiles receive consistency medals only (Jamaat remains selectable
  /// when logging prayers without Jamaat milestone tracking).
  static List<MedalDefinition> medalsForProfile(UserProfileType profile) {
    if (profile == UserProfileType.sister) {
      return allMedals
          .where((m) => !m.brotherOnly)
          .toList(growable: false);
    }
    return allMedals;
  }

  /// Looks up a Sahaba Card by its stable [id], or returns `null`.
  static SahabaCardItem? sahabaCardById(String id) {
    for (final card in allSahabaCards) {
      if (card.id == id) return card;
    }
    return null;
  }

  /// Looks up a Medal/Title by its stable [id], or returns `null`.
  static MedalDefinition? medalById(String id) {
    for (final medal in allMedals) {
      if (medal.id == id) return medal;
    }
    return null;
  }

  /// Returns `true` if the user can unlock [cardId] by choice given
  /// [unlockedCardIds] and [availableEffortPoints].
  static bool canUnlockSahabaCard({
    required String cardId,
    required Set<String> unlockedCardIds,
    required int availableEffortPoints,
  }) {
    if (unlockedCardIds.contains(cardId)) {
      return false;
    }
    final card = sahabaCardById(cardId);
    if (card == null) {
      return false;
    }
    return availableEffortPoints >= card.effortPointCost;
  }

  /// Merges [customDrops] append-only by [schemaVersion], preserving earlier
  /// items on ID collision so existing unlocks are never overwritten.
  static List<SahabaCardItem> mergeSahabaDrops(Iterable<CatalogDrop> customDrops) {
    final sorted = customDrops.toList()
      ..sort((a, b) => a.schemaVersion.compareTo(b.schemaVersion));
    return _mergeById(
      sorted.expand((d) => d.sahabaCards),
      (item) => item.id,
    );
  }

  static List<T> _mergeById<T>(
    Iterable<T> items,
    String Function(T) idOf,
  ) {
    final seen = <String>{};
    final result = <T>[];
    for (final item in items) {
      final id = idOf(item);
      if (seen.add(id)) {
        result.add(item);
      }
    }
    return List<T>.unmodifiable(result);
  }
}
