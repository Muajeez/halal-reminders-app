import 'package:halal_reminders/core/constants/catalog_registry.dart';
import 'package:halal_reminders/core/utils/prayer_day_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CatalogV1 and CatalogRegistry', () {
    test('has contentSchemaVersion 1 and 15 Sahaba cards starting with Abu Bakr and Umar', () {
      expect(CatalogV1.contentSchemaVersion, 1);
      expect(CatalogRegistry.contentSchemaVersion, 1);
      expect(CatalogRegistry.allSahabaCards.length, 15);

      final first = CatalogRegistry.allSahabaCards[0];
      final second = CatalogRegistry.allSahabaCards[1];
      expect(first.id, 'sahaba_01_abu_bakr');
      expect(first.order, 1);
      expect(first.effortPointCost, 1);
      expect(second.id, 'sahaba_02_umar');
      expect(second.order, 2);
      expect(second.effortPointCost, 1);

      // All IDs are unique and cost 1 Effort Point.
      final ids = CatalogRegistry.allSahabaCards.map((c) => c.id).toSet();
      expect(ids.length, 15);
      expect(
        CatalogRegistry.allSahabaCards.every((c) => c.effortPointCost == 1),
        isTrue,
      );
    });

    test('supports user-choice unlocking at 1 Effort Point each without duplicate unlock', () {
      final unlocked = <String>{'sahaba_01_abu_bakr'};

      // Can choose card #05 directly instead of sequential order.
      expect(
        CatalogRegistry.canUnlockSahabaCard(
          cardId: 'sahaba_05_talhah',
          unlockedCardIds: unlocked,
          availableEffortPoints: 1,
        ),
        isTrue,
      );
      expect(
        CatalogRegistry.canUnlockSahabaCard(
          cardId: 'sahaba_01_abu_bakr',
          unlockedCardIds: unlocked,
          availableEffortPoints: 5,
        ),
        isFalse,
      );
      expect(
        CatalogRegistry.canUnlockSahabaCard(
          cardId: 'sahaba_02_umar',
          unlockedCardIds: unlocked,
          availableEffortPoints: 0,
        ),
        isFalse,
      );
    });

    test('medalsForProfile scopes Jamaat medals to Brother profiles only', () {
      final brotherMedals = CatalogRegistry.medalsForProfile(
        UserProfileType.brother,
      );
      final sisterMedals = CatalogRegistry.medalsForProfile(
        UserProfileType.sister,
      );

      expect(
        brotherMedals.any((m) => m.category == MedalCategory.jamaat),
        isTrue,
      );
      expect(
        brotherMedals.any((m) => m.category == MedalCategory.consistency),
        isTrue,
      );
      expect(
        sisterMedals.any((m) => m.category == MedalCategory.jamaat),
        isFalse,
      );
      expect(
        sisterMedals.every((m) => m.category == MedalCategory.consistency),
        isTrue,
      );
    });

    test('append-only merge preserves v1 items and appends v2+ drops cleanly', () {
      const v2Drop = CatalogDrop(
        schemaVersion: 2,
        sahabaCards: [
          SahabaCardItem(
            id: 'sahaba_01_abu_bakr',
            order: 1,
            name: 'Should Not Overwrite',
            title: 'Duplicate',
            summary: 'Duplicate ID should be ignored.',
            schemaVersion: 2,
          ),
          SahabaCardItem(
            id: 'sahaba_16_musab',
            order: 16,
            name: "Mus'ab ibn Umayr",
            title: 'First Ambassador of Islam',
            summary: 'Sent to Madinah to teach the Quran before the Hijrah.',
            schemaVersion: 2,
          ),
        ],
        medals: [],
      );

      final merged = CatalogRegistry.mergeSahabaDrops([v2Drop, CatalogV1.drop]);
      expect(merged.length, 16);
      expect(merged.first.name, 'Abu Bakr al-Siddiq');
      expect(merged.first.schemaVersion, 1);
      expect(merged.last.id, 'sahaba_16_musab');
      expect(merged.last.schemaVersion, 2);
    });
  });
}
