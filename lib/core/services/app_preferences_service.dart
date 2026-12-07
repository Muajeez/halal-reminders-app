/// Lightweight local preferences persistence for first-launch onboarding
/// state and user UI preferences without altering the Drift schema.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class AppPreferencesData {
  const AppPreferencesData({
    this.onboardingCompleted = false,
    this.displayName,
    this.manualCity,
    this.manualCountry,
    this.eveningCheckInHour,
    this.eveningCheckInMinute,
    this.tahajjudEnabled,
    this.unlockedSunnahIds = const [],
    this.performedSunnahIds = const [],
    this.sunnahPracticeCounts = const {},
    this.routineSunnahIds = const [],
    this.selectedSunnahPackId,
    this.prayerToneMode,
  });

  final bool onboardingCompleted;
  final String? displayName;
  final String? manualCity;
  final String? manualCountry;
  final int? eveningCheckInHour;
  final int? eveningCheckInMinute;
  final bool? tahajjudEnabled;
  final List<String> unlockedSunnahIds;
  final List<String> performedSunnahIds;
  final Map<String, int> sunnahPracticeCounts;
  final List<String> routineSunnahIds;
  final String? selectedSunnahPackId;
  final String? prayerToneMode;

  AppPreferencesData copyWith({
    bool? onboardingCompleted,
    String? displayName,
    String? manualCity,
    String? manualCountry,
    int? eveningCheckInHour,
    int? eveningCheckInMinute,
    bool? tahajjudEnabled,
    List<String>? unlockedSunnahIds,
    List<String>? performedSunnahIds,
    Map<String, int>? sunnahPracticeCounts,
    List<String>? routineSunnahIds,
    String? selectedSunnahPackId,
    String? prayerToneMode,
  }) {
    return AppPreferencesData(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      displayName: displayName ?? this.displayName,
      manualCity: manualCity ?? this.manualCity,
      manualCountry: manualCountry ?? this.manualCountry,
      eveningCheckInHour: eveningCheckInHour ?? this.eveningCheckInHour,
      eveningCheckInMinute: eveningCheckInMinute ?? this.eveningCheckInMinute,
      tahajjudEnabled: tahajjudEnabled ?? this.tahajjudEnabled,
      unlockedSunnahIds: unlockedSunnahIds ?? this.unlockedSunnahIds,
      performedSunnahIds: performedSunnahIds ?? this.performedSunnahIds,
      sunnahPracticeCounts: sunnahPracticeCounts ?? this.sunnahPracticeCounts,
      routineSunnahIds: routineSunnahIds ?? this.routineSunnahIds,
      selectedSunnahPackId: selectedSunnahPackId ?? this.selectedSunnahPackId,
      prayerToneMode: prayerToneMode ?? this.prayerToneMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'onboardingCompleted': onboardingCompleted,
        if (displayName != null) 'displayName': displayName,
        if (manualCity != null) 'manualCity': manualCity,
        if (manualCountry != null) 'manualCountry': manualCountry,
        if (eveningCheckInHour != null)
          'eveningCheckInHour': eveningCheckInHour,
        if (eveningCheckInMinute != null)
          'eveningCheckInMinute': eveningCheckInMinute,
        if (tahajjudEnabled != null) 'tahajjudEnabled': tahajjudEnabled,
        if (unlockedSunnahIds.isNotEmpty)
          'unlockedSunnahIds': unlockedSunnahIds,
        if (performedSunnahIds.isNotEmpty)
          'performedSunnahIds': performedSunnahIds,
        if (sunnahPracticeCounts.isNotEmpty)
          'sunnahPracticeCounts': sunnahPracticeCounts,
        if (routineSunnahIds.isNotEmpty) 'routineSunnahIds': routineSunnahIds,
        if (selectedSunnahPackId != null)
          'selectedSunnahPackId': selectedSunnahPackId,
        if (prayerToneMode != null) 'prayerToneMode': prayerToneMode,
      };

  factory AppPreferencesData.fromJson(Map<String, dynamic> json) {
    final rawCounts = json['sunnahPracticeCounts'] as Map<String, dynamic>?;
    final parsedCounts = <String, int>{};
    if (rawCounts != null) {
      for (final entry in rawCounts.entries) {
        final val = entry.value;
        if (val is int) {
          parsedCounts[entry.key] = val;
        }
      }
    }
    return AppPreferencesData(
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      displayName: json['displayName'] as String?,
      manualCity: json['manualCity'] as String?,
      manualCountry: json['manualCountry'] as String?,
      eveningCheckInHour: json['eveningCheckInHour'] as int?,
      eveningCheckInMinute: json['eveningCheckInMinute'] as int?,
      tahajjudEnabled: json['tahajjudEnabled'] as bool?,
      unlockedSunnahIds: (json['unlockedSunnahIds'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
      performedSunnahIds: (json['performedSunnahIds'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
      sunnahPracticeCounts: parsedCounts,
      routineSunnahIds: (json['routineSunnahIds'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
      selectedSunnahPackId: json['selectedSunnahPackId'] as String?,
      prayerToneMode: json['prayerToneMode'] as String?,
    );
  }
}

class AppPreferencesService {
  AppPreferencesService({
    Future<Directory?> Function()? directoryProvider,
  }) : _directoryProvider = directoryProvider;

  static const _fileName = 'halal_reminders_prefs.json';
  final Future<Directory?> Function()? _directoryProvider;

  Future<File?> _prefsFile() async {
    try {
      final dirProvider = _directoryProvider;
      if (dirProvider == null &&
          Platform.environment.containsKey('FLUTTER_TEST')) {
        return null;
      }
      final dir = dirProvider != null
          ? await dirProvider()
          : await getApplicationSupportDirectory();
      if (dir == null) return null;
      return File('${dir.path}${Platform.pathSeparator}$_fileName');
    } catch (_) {
      return null;
    }
  }

  Future<AppPreferencesData> load() async {
    try {
      final file = await _prefsFile();
      if (file == null || !await file.exists()) {
        return const AppPreferencesData();
      }
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return const AppPreferencesData();
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppPreferencesData.fromJson(decoded);
      }
      return const AppPreferencesData();
    } catch (_) {
      return const AppPreferencesData();
    }
  }

  Future<void> save(AppPreferencesData data) async {
    try {
      final file = await _prefsFile();
      if (file == null) return;
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(data.toJson()));
    } catch (_) {
      // Ignore persistence failures in restricted/test environments.
    }
  }

  Future<void> update(
    AppPreferencesData Function(AppPreferencesData current) updater,
  ) async {
    final current = await load();
    await save(updater(current));
  }
}
