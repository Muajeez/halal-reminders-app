import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_reminders/app/providers.dart';
import 'package:halal_reminders/core/constants/catalog_registry.dart';
import 'package:halal_reminders/core/services/auth_sync_service.dart';
import 'package:halal_reminders/core/utils/prayer_day_utils.dart';
import 'package:halal_reminders/data/local/app_database.dart';
import 'package:halal_reminders/features/profile/profile_screen.dart';
import 'package:halal_reminders/theme/noor_theme_barrel.dart';

class _FakeAuthGateway implements AuthGateway {
  AuthUserInfo? _user;
  bool deleted = false;
  final _controller = StreamController<AuthUserInfo?>.broadcast();

  AuthUserInfo nextSignInUser = const AuthUserInfo(
    uid: 'uid_amina_123',
    email: 'amina@example.com',
    displayName: 'Amina',
  );

  @override
  AuthUserInfo? get currentUser => _user;

  @override
  Stream<AuthUserInfo?> authStateChanges() => _controller.stream;

  @override
  Future<AuthUserInfo?> signInWithGoogle() async {
    _user = nextSignInUser;
    _controller.add(_user);
    return _user;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  @override
  Future<void> deleteCurrentUser() async {
    deleted = true;
    _user = null;
    _controller.add(null);
  }

  void dispose() {
    unawaited(_controller.close());
  }
}

class _InMemoryCloudSyncStore implements CloudSyncStore {
  final Map<String, CloudUserBundle> bundles = {};
  bool shouldFail = false;

  @override
  Future<CloudUserBundle> fetchUserBundle(String uid) async {
    if (shouldFail) throw StateError('Network offline');
    return bundles[uid] ?? const CloudUserBundle();
  }

  @override
  Future<void> writeUserBundle(String uid, CloudUserBundle bundle) async {
    if (shouldFail) throw StateError('Network offline');
    bundles[uid] = bundle;
  }

  @override
  Future<void> deleteUserData(String uid) async {
    if (shouldFail) throw StateError('Network offline');
    bundles.remove(uid);
  }
}

void main() {
  test(
    'Guest-to-Account union merge combines cards, medals, Effort Points, and per-slot prayer timestamps',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final auth = _FakeAuthGateway();
      addTearDown(auth.dispose);
      final cloud = _InMemoryCloudSyncStore();

      final tOld = DateTime.utc(2026, 12, 1, 8, 0);
      final tNew = DateTime.utc(2026, 12, 1, 22, 30);

      final card1Id = CatalogRegistry.allSahabaCards[0].id;
      final card2Id = CatalogRegistry.allSahabaCards[1].id;

      // Local guest state: 7 completed days (1 Effort Pt), card 1 unlocked,
      // medal 'days_7' earned, and day 2026-12-01 has fajr=onTime (newer locally)
      // and isha=missed (older locally).
      await db.ensureProfile(defaultType: UserProfileType.sister);
      final start = DateTime(2026, 11, 20);
      for (var i = 0; i < 7; i++) {
        await db.upsertPrayerDayLog(
          prayerDay: start.add(Duration(days: i)),
          obligatoryLogs: {
            for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.onTime,
          },
        );
      }
      final unlockedLocally = await db.unlockSahabaCard(cardId: card1Id);
      expect(unlockedLocally, isTrue);
      await db.into(db.earnedMedals).insertOnConflictUpdate(
            EarnedMedalsCompanion.insert(
              medalId: 'days_7',
              category: 'consistency',
              earnedAt: Value(tOld),
            ),
          );
      await db.into(db.prayerDayLogs).insertOnConflictUpdate(
            PrayerDayLogsCompanion.insert(
              prayerDayKey: '2026-12-01',
              fajrStatus: const Value('onTime'),
              dhuhrStatus: const Value('onTime'),
              asrStatus: const Value('onTime'),
              maghribStatus: const Value('onTime'),
              ishaStatus: const Value('missed'),
              totalPointsTenths: const Value(40),
              isCompletedDay: const Value(false),
              loggedAt: Value(tOld),
              updatedAt: Value(tOld),
            ),
          );

      // Cloud state: has card 'umar', medal 'days_14', Effort Points = 2,
      // and 2026-12-01 has fajr=missed (older) but isha=onTime & witr=true (newer!).
      cloud.bundles['uid_amina_123'] = CloudUserBundle(
        profile: CloudProfileSnapshot(
          profileType: 'sister',
          asrSchool: 1,
          earnedEffortPoints: 2,
          spentEffortPoints: 1,
          updatedAt: tOld,
        ),
        unlockedCards: [
          CloudUnlockedCardSnapshot(
            cardId: card2Id,
            schemaVersion: 1,
            effortPointsSpent: 1,
            unlockedAt: tOld,
          ),
        ],
        medals: [
          CloudEarnedMedalSnapshot(
            medalId: 'days_14',
            schemaVersion: 1,
            category: 'consistency',
            earnedAt: tOld,
          ),
        ],
        prayerDays: [
          CloudPrayerDaySnapshot(
            prayerDayKey: '2026-12-01',
            fajrStatus: 'missed',
            dhuhrStatus: 'onTime',
            asrStatus: 'onTime',
            maghribStatus: 'onTime',
            ishaStatus: 'onTime',
            witrLogged: true,
            tahajjudLogged: false,
            sunnahLogged: false,
            isExempt: false,
            totalPointsTenths: 50,
            isCompletedDay: false,
            loggedAt: tOld,
            updatedAt: tNew,
            slotUpdatedAt: {
              'fajr': tOld.subtract(const Duration(hours: 2)),
              'dhuhr': tOld,
              'asr': tOld,
              'maghrib': tOld,
              'isha': tNew,
              'witr': tNew,
            },
          ),
        ],
      );

      final service = AuthSyncService(
        database: db,
        authGateway: auth,
        cloudStore: cloud,
      );
      addTearDown(service.dispose);

      final user = await service.signInWithGoogleAndMerge();
      expect(user?.uid, 'uid_amina_123');
      expect(service.syncStatus.phase, SyncPhase.synced);

      // Strict union of unlocked cards & medals (never revoked).
      final localCards = await db.getUnlockedSahabaCards();
      expect(localCards.map((c) => c.cardId).toSet(), {card1Id, card2Id});

      final localMedals = await db.select(db.earnedMedals).get();
      expect(
        localMedals.map((m) => m.medalId).toSet(),
        containsAll({'days_7', 'days_14', 'medal_consistency_3_days', 'medal_consistency_7_days'}),
      );

      // Effort points preserved without loss (at least 2 earned, 2 spent).
      final mergedProfile = await db.ensureProfile();
      expect(mergedProfile.isGuest, isFalse);
      expect(mergedProfile.linkedAccountId, 'uid_amina_123');
      expect(mergedProfile.earnedEffortPoints, greaterThanOrEqualTo(2));
      expect(mergedProfile.spentEffortPoints, 2);

      // 2026-12-01 took fajr='onTime' from local (newer than cloud's tOld-2h)
      // and isha='onTime' + witr=true from cloud (newer at tNew), resulting in
      // Fajr(20) + Dhuhr(10) + Asr(10) + Maghrib(10) + Isha(20) + daily bonus(20) + Witr(10) = 100 tenths (10.0 pts).
      final mergedDay = await db.getPrayerDayLog('2026-12-01');
      expect(mergedDay, isNotNull);
      expect(mergedDay!.fajrStatus, 'onTime');
      expect(mergedDay.ishaStatus, 'onTime');
      expect(mergedDay.witrLogged, isTrue);
      expect(mergedDay.isCompletedDay, isTrue);
      expect(mergedDay.totalPointsTenths, 100);

      // Cloud also received the full merged union.
      final cloudAfter = cloud.bundles['uid_amina_123']!;
      expect(
        cloudAfter.unlockedCards.map((c) => c.cardId).toSet(),
        {card1Id, card2Id},
      );
    },
  );

  test(
    'queues offline changes, retries when back online, supports signOut and deleteCloudAccountAndData',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final auth = _FakeAuthGateway();
      addTearDown(auth.dispose);
      final cloud = _InMemoryCloudSyncStore();

      final service = AuthSyncService(
        database: db,
        authGateway: auth,
        cloudStore: cloud,
      );
      addTearDown(service.dispose);

      await service.signInWithGoogleAndMerge();
      expect(service.currentUser?.uid, 'uid_amina_123');

      // Simulate offline local prayer log.
      cloud.shouldFail = true;
      await db.upsertPrayerDayLog(
        prayerDay: DateTime(2026, 12, 3),
        obligatoryLogs: {
          ObligatoryPrayer.fajr: PrayerLogStatus.onTime,
        },
      );
      await service.notifyLocalChange();
      expect(service.syncStatus.phase, SyncPhase.pendingOffline);
      expect(service.syncStatus.pendingChanges, greaterThan(0));

      // Connectivity returns -> retry flushes pending changes.
      cloud.shouldFail = false;
      await service.retryPendingSync();
      expect(service.syncStatus.phase, SyncPhase.synced);
      expect(service.syncStatus.pendingChanges, 0);
      expect(
        cloud.bundles['uid_amina_123']!.prayerDays
            .any((d) => d.prayerDayKey == '2026-12-03'),
        isTrue,
      );

      // Sign out reverts to local guest mode without deleting local logs.
      await service.signOut();
      expect(service.currentUser, isNull);
      var profile = await db.ensureProfile();
      expect(profile.isGuest, isTrue);
      expect(profile.linkedAccountId, isNull);
      expect(await db.getPrayerDayLog('2026-12-03'), isNotNull);

      // Sign back in and delete cloud account & data.
      await service.signInWithGoogleAndMerge();
      expect(cloud.bundles.containsKey('uid_amina_123'), isTrue);

      await service.deleteCloudAccountAndData();
      expect(auth.deleted, isTrue);
      expect(service.currentUser, isNull);
      expect(cloud.bundles.containsKey('uid_amina_123'), isFalse);
      profile = await db.ensureProfile();
      expect(profile.isGuest, isTrue);
      expect(await db.getPrayerDayLog('2026-12-03'), isNotNull);
    },
  );

  test(
    'chunkBatchItems splits >500 Firestore writes into <= 400-op chunks and syncs 550 days',
    () async {
      final items = List<int>.generate(950, (i) => i);
      final chunks = chunkBatchItems(items);
      expect(chunks.length, 3);
      expect(chunks[0].length, 400);
      expect(chunks[1].length, 400);
      expect(chunks[2].length, 150);
      expect(chunks.every((c) => c.length <= kFirestoreMaxBatchWrites), isTrue);

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final auth = _FakeAuthGateway();
      addTearDown(auth.dispose);
      final cloud = _InMemoryCloudSyncStore();

      final t0 = DateTime.utc(2025, 1, 1);
      final manyDays = List<CloudPrayerDaySnapshot>.generate(550, (i) {
        final day = t0.add(Duration(days: i));
        final key =
            '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
        return CloudPrayerDaySnapshot(
          prayerDayKey: key,
          fajrStatus: 'onTime',
          dhuhrStatus: 'onTime',
          asrStatus: 'onTime',
          maghribStatus: 'onTime',
          ishaStatus: 'onTime',
          witrLogged: false,
          tahajjudLogged: false,
          sunnahLogged: false,
          isExempt: false,
          totalPointsTenths: 90,
          isCompletedDay: true,
          loggedAt: day,
          updatedAt: day,
          slotUpdatedAt: {'fajr': day},
        );
      });
      cloud.bundles['uid_amina_123'] = CloudUserBundle(prayerDays: manyDays);

      final service = AuthSyncService(
        database: db,
        authGateway: auth,
        cloudStore: cloud,
      );
      addTearDown(service.dispose);

      await service.signInWithGoogleAndMerge();
      expect(service.syncStatus.phase, SyncPhase.synced);
      expect(cloud.bundles['uid_amina_123']!.prayerDays.length, 550);
    },
  );

  test(
    'automatically flushes pendingOffline changes when connectivity returns',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final auth = _FakeAuthGateway();
      addTearDown(auth.dispose);
      final cloud = _InMemoryCloudSyncStore();
      final connectivityController = StreamController<bool>.broadcast();
      addTearDown(connectivityController.close);

      final service = AuthSyncService(
        database: db,
        authGateway: auth,
        cloudStore: cloud,
        connectivityChanges: connectivityController.stream,
      );
      addTearDown(service.dispose);

      await service.signInWithGoogleAndMerge();

      cloud.shouldFail = true;
      await db.upsertPrayerDayLog(
        prayerDay: DateTime(2026, 12, 4),
        obligatoryLogs: {ObligatoryPrayer.fajr: PrayerLogStatus.onTime},
      );
      await service.notifyLocalChange();
      expect(service.syncStatus.phase, SyncPhase.pendingOffline);
      expect(service.syncStatus.pendingChanges, greaterThan(0));

      // Connectivity recovers; stream event alone flushes pending sync.
      cloud.shouldFail = false;
      connectivityController.add(false);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(service.syncStatus.phase, SyncPhase.pendingOffline);

      connectivityController.add(true);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(service.syncStatus.phase, SyncPhase.synced);
      expect(service.syncStatus.pendingChanges, 0);
      expect(
        cloud.bundles['uid_amina_123']!.prayerDays
            .any((d) => d.prayerDayKey == '2026-12-04'),
        isTrue,
      );
    },
  );

  testWidgets(
    'ProfileScreen triggers cloud sync when profileType or asrSchool changes',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final auth = _FakeAuthGateway();
      addTearDown(auth.dispose);
      final cloud = _InMemoryCloudSyncStore();
      final syncService = AuthSyncService(
        database: db,
        authGateway: auth,
        cloudStore: cloud,
      );
      addTearDown(syncService.dispose);

      await syncService.signInWithGoogleAndMerge();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            authSyncServiceProvider.overrideWithValue(syncService),
          ],
          child: MaterialApp(
            theme: NoorTheme.light,
            home: const Scaffold(body: ProfileScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch Brother -> Sister and verify cloud profile syncs.
      await tester.tap(find.text('Sister'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      expect(cloud.bundles['uid_amina_123']?.profile?.profileType, 'sister');

      // Switch Asr school Hanafi -> Standard and verify cloud profile syncs.
      await tester.ensureVisible(find.text('Hanafi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hanafi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Standard').last);
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      expect(cloud.bundles['uid_amina_123']?.profile?.asrSchool, 0);
    },
  );
}
