/// Version 1 catalog definitions for Sahaba Cards, consistency medals/titles,
/// and Jamaat medals/titles with stable IDs and schema versioning.
library;

/// Category for earned medals and titles.
enum MedalCategory {
  consistency,
  jamaat,
}

/// A collectible Sahaba Card unlocked via user choice using Effort Points.
class SahabaCardItem {
  const SahabaCardItem({
    required this.id,
    required this.order,
    required this.name,
    required this.title,
    required this.summary,
    this.effortPointCost = 1,
    required this.schemaVersion,
  });

  final String id;
  final int order;
  final String name;
  final String title;
  final String summary;
  final int effortPointCost;
  final int schemaVersion;
}

/// A milestone medal/title earned through consistency or Jamaat prayers.
class MedalDefinition {
  const MedalDefinition({
    required this.id,
    required this.order,
    required this.title,
    required this.description,
    required this.category,
    required this.milestoneCount,
    required this.brotherOnly,
    required this.schemaVersion,
  });

  final String id;
  final int order;
  final String title;
  final String description;
  final MedalCategory category;
  final int milestoneCount;
  final bool brotherOnly;
  final int schemaVersion;
}

/// A versioned catalog drop that can be appended to [CatalogRegistry].
class CatalogDrop {
  const CatalogDrop({
    required this.schemaVersion,
    required this.sahabaCards,
    required this.medals,
  });

  final int schemaVersion;
  final List<SahabaCardItem> sahabaCards;
  final List<MedalDefinition> medals;
}

/// Initial v1 content catalog.
abstract final class CatalogV1 {
  static const int contentSchemaVersion = 1;

  /// 15 Sahaba Cards starting with #01 Abu Bakr and #02 Umar (1 Effort Point each).
  static const List<SahabaCardItem> sahabaCards = [
    SahabaCardItem(
      id: 'sahaba_01_abu_bakr',
      order: 1,
      name: 'Abu Bakr al-Siddiq',
      title: 'Al-Siddiq (The Truthful)',
      summary: 'First adult male to accept Islam and closest companion of the Prophet.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_02_umar',
      order: 2,
      name: 'Umar ibn al-Khattab',
      title: 'Al-Faruq (Criterion of Truth)',
      summary: 'Second Caliph known for unwavering justice and strength in faith.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_03_uthman',
      order: 3,
      name: 'Uthman ibn Affan',
      title: 'Dhun-Nurayn (Possessor of Two Lights)',
      summary: 'Third Caliph renowned for modesty, generosity, and compiling the Mushaf.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_04_ali',
      order: 4,
      name: 'Ali ibn Abi Talib',
      title: 'Asadullah (Lion of Allah)',
      summary: 'Fourth Caliph celebrated for courage, wisdom, and deep knowledge.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_05_talhah',
      order: 5,
      name: 'Talhah ibn Ubaydullah',
      title: 'The Living Martyr',
      summary: 'Promised Paradise; shielded the Prophet at Uhud with steadfast devotion.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_06_zubayr',
      order: 6,
      name: 'Zubayr ibn al-Awwam',
      title: 'Hawari of the Messenger',
      summary: 'Disciple of the Prophet and among the earliest defenders of Islam.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_07_abdur_rahman',
      order: 7,
      name: 'Abd al-Rahman ibn Awf',
      title: 'Al-Amin (The Trustworthy)',
      summary: 'Generous companion who spent his wealth freely in the path of Allah.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_08_sad_abi_waqqas',
      order: 8,
      name: "Sa'd ibn Abi Waqqas",
      title: 'First Archer of Islam',
      summary: 'Devoted companion whose supplications were famously answered.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_09_said_ibn_zayd',
      order: 9,
      name: "Sa'id ibn Zayd",
      title: 'Steadfast Early Believer',
      summary: 'Among the ten promised Paradise and early upholder of monotheism.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_10_abu_ubaydah',
      order: 10,
      name: 'Abu Ubaydah ibn al-Jarrah',
      title: 'Amin al-Ummah (Trustee of the Ummah)',
      summary: 'Trusted commander praised by the Prophet for integrity and humility.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_11_bilal',
      order: 11,
      name: 'Bilal ibn Rabah',
      title: 'First Muadhin of Islam',
      summary: 'Symbol of perseverance whose call to prayer echoed across Madinah.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_12_salman',
      order: 12,
      name: 'Salman al-Farisi',
      title: 'Seeker of Truth',
      summary: 'Wise companion whose counsel of the trench protected Madinah.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_13_khadijah',
      order: 13,
      name: 'Khadijah bint Khuwaylid',
      title: 'Mother of the Believers',
      summary: 'First believer in Islam and pillar of support for the Prophet.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_14_aishah',
      order: 14,
      name: 'Aishah bint Abi Bakr',
      title: 'Scholar of the Ummah',
      summary: 'Preserver of Prophetic traditions and teacher of generations.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
    SahabaCardItem(
      id: 'sahaba_15_fatimah',
      order: 15,
      name: 'Fatimah al-Zahra',
      title: 'Leader of the Women of Paradise',
      summary: 'Beloved daughter of the Prophet, known for piety and patience.',
      effortPointCost: 1,
      schemaVersion: contentSchemaVersion,
    ),
  ];

  /// Initial consistency medals/titles available to all profiles.
  static const List<MedalDefinition> consistencyMedals = [
    MedalDefinition(
      id: 'medal_consistency_3_days',
      order: 1,
      title: 'Steady Steps',
      description: 'Complete all 5 obligatory prayers for 3 days.',
      category: MedalCategory.consistency,
      milestoneCount: 3,
      brotherOnly: false,
      schemaVersion: contentSchemaVersion,
    ),
    MedalDefinition(
      id: 'medal_consistency_7_days',
      order: 2,
      title: 'First Week Guardian',
      description: 'Complete all 5 obligatory prayers for 7 days.',
      category: MedalCategory.consistency,
      milestoneCount: 7,
      brotherOnly: false,
      schemaVersion: contentSchemaVersion,
    ),
    MedalDefinition(
      id: 'medal_consistency_14_days',
      order: 3,
      title: 'Fortnight Steadfast',
      description: 'Complete all 5 obligatory prayers for 14 days.',
      category: MedalCategory.consistency,
      milestoneCount: 14,
      brotherOnly: false,
      schemaVersion: contentSchemaVersion,
    ),
    MedalDefinition(
      id: 'medal_consistency_30_days',
      order: 4,
      title: 'Monthly Anchor',
      description: 'Complete all 5 obligatory prayers for 30 days.',
      category: MedalCategory.consistency,
      milestoneCount: 30,
      brotherOnly: false,
      schemaVersion: contentSchemaVersion,
    ),
    MedalDefinition(
      id: 'medal_consistency_90_days',
      order: 5,
      title: 'Season of Devotion',
      description: 'Complete all 5 obligatory prayers for 90 days.',
      category: MedalCategory.consistency,
      milestoneCount: 90,
      brotherOnly: false,
      schemaVersion: contentSchemaVersion,
    ),
  ];

  /// Initial Jamaat medals/titles for Brother profiles.
  ///
  /// Sister profiles may still log In Jamaat, without Jamaat milestones.
  static const List<MedalDefinition> jamaatMedals = [
    MedalDefinition(
      id: 'medal_jamaat_10',
      order: 1,
      title: 'First Rows',
      description: 'Pray 10 obligatory prayers In Jamaat.',
      category: MedalCategory.jamaat,
      milestoneCount: 10,
      brotherOnly: true,
      schemaVersion: contentSchemaVersion,
    ),
    MedalDefinition(
      id: 'medal_jamaat_35',
      order: 2,
      title: 'Masjid Regular',
      description: 'Pray 35 obligatory prayers In Jamaat.',
      category: MedalCategory.jamaat,
      milestoneCount: 35,
      brotherOnly: true,
      schemaVersion: contentSchemaVersion,
    ),
    MedalDefinition(
      id: 'medal_jamaat_100',
      order: 3,
      title: 'Companion of the Masjid',
      description: 'Pray 100 obligatory prayers In Jamaat.',
      category: MedalCategory.jamaat,
      milestoneCount: 100,
      brotherOnly: true,
      schemaVersion: contentSchemaVersion,
    ),
    MedalDefinition(
      id: 'medal_jamaat_250',
      order: 4,
      title: 'Pillar of Congregation',
      description: 'Pray 250 obligatory prayers In Jamaat.',
      category: MedalCategory.jamaat,
      milestoneCount: 250,
      brotherOnly: true,
      schemaVersion: contentSchemaVersion,
    ),
  ];

  static const CatalogDrop drop = CatalogDrop(
    schemaVersion: contentSchemaVersion,
    sahabaCards: sahabaCards,
    medals: [...consistencyMedals, ...jamaatMedals],
  );
}
