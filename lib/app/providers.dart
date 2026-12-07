/// Riverpod providers wiring AppDatabase, CatalogRegistry, runtime services,
/// repositories, and onboarding/navigation state.
library;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/catalog_registry.dart';
import '../core/services/app_preferences_service.dart';
import '../core/services/auth_sync_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/prayer_time_api_service.dart';
import '../data/local/app_database.dart';
import '../data/repositories/card_repository.dart';
import '../data/repositories/journey_repository.dart';
import '../data/repositories/prayer_repository.dart';
import '../data/repositories/settings_repository.dart';

/// Singleton Drift database provider (overrideable in tests).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Exposes current versioned catalog schema version from [CatalogRegistry].
final catalogSchemaVersionProvider = Provider<int>(
  (ref) => CatalogRegistry.contentSchemaVersion,
);

/// Prayer time API service provider.
final prayerTimeApiServiceProvider = Provider<PrayerTimeApiService>((ref) {
  return PrayerTimeApiService(database: ref.watch(appDatabaseProvider));
});

/// Local notification service provider.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Lightweight local preferences persistence provider.
final appPreferencesServiceProvider = Provider<AppPreferencesService>((ref) {
  return AppPreferencesService();
});

/// Domain repositories.
final prayerRepositoryProvider = Provider<PrayerRepository>((ref) {
  return PrayerRepository(
    database: ref.watch(appDatabaseProvider),
    apiService: ref.watch(prayerTimeApiServiceProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});

final journeyRepositoryProvider = Provider<JourneyRepository>((ref) {
  return JourneyRepository(database: ref.watch(appDatabaseProvider));
});

final cardRepositoryProvider = Provider<CardRepository>((ref) {
  return CardRepository(database: ref.watch(appDatabaseProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(
    database: ref.watch(appDatabaseProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});

/// Tracks whether the user has completed initial onboarding.
final onboardingCompletedProvider = StateProvider<bool>((ref) => false);

/// Tracks whether the splash bootstrap phase has finished.
final splashCompletedProvider = StateProvider<bool>((ref) => false);

/// User display name shown in the Home greeting.
final displayNameProvider = StateProvider<String>((ref) => 'Amina');

/// Optional manual city/country fallback selected by the user.
final manualCityProvider =
    StateProvider<({String city, String? country})?>((ref) => null);

/// Evening check-in reminder time (defaults to 21:30).
final eveningCheckInTimeProvider = StateProvider<TimeOfDay>(
  (ref) => const TimeOfDay(hour: 21, minute: 30),
);

/// Whether optional Tahajjud reminders/logging are highlighted for the user.
final tahajjudEnabledProvider = StateProvider<bool>((ref) => false);

/// Selected notification tone for prayer alerts.
final prayerToneProvider = StateProvider<PrayerToneMode>(
  (ref) => PrayerToneMode.chime,
);

/// Fallback no-op auth gateway used when Firebase has not been initialized
/// (e.g. widget/unit tests or unconfigured offline environments).
class _OfflineAuthGateway implements AuthGateway {
  @override
  AuthUserInfo? get currentUser => null;

  @override
  Stream<AuthUserInfo?> authStateChanges() => const Stream.empty();

  @override
  Future<AuthUserInfo?> signInWithGoogle() async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteCurrentUser() async {}
}

class _OfflineCloudSyncStore implements CloudSyncStore {
  @override
  Future<CloudUserBundle> fetchUserBundle(String uid) async =>
      const CloudUserBundle();

  @override
  Future<void> writeUserBundle(String uid, CloudUserBundle bundle) async {}

  @override
  Future<void> deleteUserData(String uid) async {}
}

/// Offline-first Auth & Firestore cloud sync coordinator.
final authSyncServiceProvider = Provider<AuthSyncService>((ref) {
  final hasFirebase = Firebase.apps.isNotEmpty;
  final connectivityStream = hasFirebase
      ? Connectivity().onConnectivityChanged.map(
            (results) => results.any((r) => r != ConnectivityResult.none),
          )
      : const Stream<bool>.empty();
  final service = AuthSyncService(
    database: ref.watch(appDatabaseProvider),
    authGateway: hasFirebase ? FirebaseAuthGateway() : _OfflineAuthGateway(),
    cloudStore: hasFirebase ? FirestoreSyncStore() : _OfflineCloudSyncStore(),
    preferencesService: ref.watch(appPreferencesServiceProvider),
    connectivityChanges: connectivityStream,
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Incremented after cloud sign-in or manual sync so all tabs refresh cleanly.
final syncRevisionProvider = StateProvider<int>((ref) => 0);

/// Reactive signed-in user stream (null when in Guest / offline mode).
final authUserProvider = StreamProvider<AuthUserInfo?>((ref) async* {
  final service = ref.watch(authSyncServiceProvider);
  yield service.currentUser;
  yield* service.authStateChanges();
});

/// Reactive cloud sync status stream.
final syncStatusProvider = StreamProvider<SyncStatus>((ref) async* {
  final service = ref.watch(authSyncServiceProvider);
  yield service.syncStatus;
  yield* service.syncStatusChanges();
});
