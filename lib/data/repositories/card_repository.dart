/// Repository for Sahaba Card catalog access and user-choice Effort Point unlocks.
library;

import '../../core/constants/catalog_registry.dart';
import '../local/app_database.dart';

class CardCatalogSnapshot {
  const CardCatalogSnapshot({
    required this.schemaVersion,
    required this.cards,
    required this.unlockedCardIds,
    required this.availableEffortPoints,
  });

  final int schemaVersion;
  final List<SahabaCardItem> cards;
  final Set<String> unlockedCardIds;
  final int availableEffortPoints;
}

class CardRepository {
  CardRepository({required AppDatabase database}) : _db = database;

  final AppDatabase _db;

  Future<CardCatalogSnapshot> getCatalogSnapshot() async {
    final profile = await _db.ensureProfile();
    final unlocked = await _db.getUnlockedSahabaCards();
    return CardCatalogSnapshot(
      schemaVersion: CatalogRegistry.contentSchemaVersion,
      cards: CatalogRegistry.allSahabaCards,
      unlockedCardIds: unlocked.map((c) => c.cardId).toSet(),
      availableEffortPoints:
          profile.earnedEffortPoints - profile.spentEffortPoints,
    );
  }

  Future<bool> unlockCard(String cardId) {
    return _db.unlockSahabaCard(cardId: cardId);
  }
}
