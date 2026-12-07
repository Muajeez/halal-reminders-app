/// Google Sign-In, Firebase Auth, and offline-first Drift-to-Firestore
/// cloud sync with Guest-to-Account union merge.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' show Value;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../data/local/app_database.dart';
import '../constants/catalog_registry.dart';
import '../utils/prayer_day_utils.dart';
import 'app_preferences_service.dart';

/// Lightweight authenticated user representation (decoupled from FirebaseAuth
/// for clean unit testing).
@immutable
class AuthUserInfo {
  const AuthUserInfo({
    required this.uid,
    this.email,
    this.displayName,
  });

  final String uid;
  final String? email;
  final String? displayName;
}

/// Sync lifecycle phases surfaced to the UI.
enum SyncPhase {
  idle,
  syncing,
  synced,
  pendingOffline,
  error,
}

/// Reactive cloud sync state exposed via Riverpod.
@immutable
class SyncStatus {
  const SyncStatus({
    this.phase = SyncPhase.idle,
    this.lastSyncedAt,
    this.pendingChanges = 0,
    this.errorMessage,
  });

  final SyncPhase phase;
  final DateTime? lastSyncedAt;
  final int pendingChanges;
  final String? errorMessage;

  SyncStatus copyWith({
    SyncPhase? phase,
    DateTime? lastSyncedAt,
    int? pendingChanges,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SyncStatus(
      phase: phase ?? this.phase,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      pendingChanges: pendingChanges ?? this.pendingChanges,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Abstraction over Firebase Auth + Google Sign-In.
abstract interface class AuthGateway {
  AuthUserInfo? get currentUser;
  Stream<AuthUserInfo?> authStateChanges();
  Future<AuthUserInfo?> signInWithGoogle();
  Future<void> signOut();
  Future<void> deleteCurrentUser();
}

/// Production [AuthGateway] backed by [FirebaseAuth] and [GoogleSignIn].
class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _auth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  AuthUserInfo? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUserInfo(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }

  @override
  AuthUserInfo? get currentUser => _mapUser(_auth.currentUser);

  @override
  Stream<AuthUserInfo?> authStateChanges() =>
      _auth.authStateChanges().map(_mapUser);

  @override
  Future<AuthUserInfo?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCredential = await _auth.signInWithCredential(credential);
    return _mapUser(userCredential.user);
  }

  @override
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  @override
  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser != null) {
          final googleAuth = await googleUser.authentication;
          await user.reauthenticateWithCredential(
            GoogleAuthProvider.credential(
              accessToken: googleAuth.accessToken,
              idToken: googleAuth.idToken,
            ),
          );
          await user.delete();
          return;
        }
      }
      rethrow;
    } finally {
      await _googleSignIn.signOut();
    }
  }
}

/// Serializable snapshot of a user's cloud profile.
@immutable
class CloudProfileSnapshot {
  const CloudProfileSnapshot({
    required this.profileType,
    required this.asrSchool,
    required this.earnedEffortPoints,
    required this.spentEffortPoints,
    required this.updatedAt,
    this.lastLoggedPrayerDayKey,
    this.unlockedSunnahIds = const [],
    this.performedSunnahIds = const [],
    this.sunnahPracticeCounts = const {},
    this.routineSunnahIds = const [],
  });

  final String profileType;
  final int asrSchool;
  final int earnedEffortPoints;
  final int spentEffortPoints;
  final DateTime updatedAt;
  final String? lastLoggedPrayerDayKey;
  final List<String> unlockedSunnahIds;
  final List<String> performedSunnahIds;
  final Map<String, int> sunnahPracticeCounts;
  final List<String> routineSunnahIds;

  Map<String, dynamic> toMap() => {
        'profileType': profileType,
        'asrSchool': asrSchool,
        'earnedEffortPoints': earnedEffortPoints,
        'spentEffortPoints': spentEffortPoints,
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        'lastLoggedPrayerDayKey': lastLoggedPrayerDayKey,
        'unlockedSunnahIds': unlockedSunnahIds,
        'performedSunnahIds': performedSunnahIds,
        'sunnahPracticeCounts': sunnahPracticeCounts,
        'routineSunnahIds': routineSunnahIds,
      };

  factory CloudProfileSnapshot.fromMap(Map<String, dynamic> map) {
    final rawCounts = map['sunnahPracticeCounts'] as Map<String, dynamic>?;
    final parsedCounts = <String, int>{};
    if (rawCounts != null) {
      for (final entry in rawCounts.entries) {
        final v = entry.value;
        if (v is num) {
          parsedCounts[entry.key] = v.toInt();
        }
      }
    }
    return CloudProfileSnapshot(
      profileType: (map['profileType'] as String?) ?? 'brother',
      asrSchool: (map['asrSchool'] as num?)?.toInt() ?? 1,
      earnedEffortPoints: (map['earnedEffortPoints'] as num?)?.toInt() ?? 0,
      spentEffortPoints: (map['spentEffortPoints'] as num?)?.toInt() ?? 0,
      updatedAt: _parseTimestamp(map['updatedAt']),
      lastLoggedPrayerDayKey: map['lastLoggedPrayerDayKey'] as String?,
      unlockedSunnahIds: (map['unlockedSunnahIds'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
      performedSunnahIds: (map['performedSunnahIds'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
      sunnahPracticeCounts: parsedCounts,
      routineSunnahIds: (map['routineSunnahIds'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
    );
  }
}

/// Serializable snapshot of a prayer day log with per-slot timestamps.
@immutable
class CloudPrayerDaySnapshot {
  const CloudPrayerDaySnapshot({
    required this.prayerDayKey,
    required this.fajrStatus,
    required this.dhuhrStatus,
    required this.asrStatus,
    required this.maghribStatus,
    required this.ishaStatus,
    required this.witrLogged,
    required this.tahajjudLogged,
    required this.sunnahLogged,
    required this.isExempt,
    required this.totalPointsTenths,
    required this.isCompletedDay,
    required this.loggedAt,
    required this.updatedAt,
    this.slotUpdatedAt = const {},
  });

  final String prayerDayKey;
  final String fajrStatus;
  final String dhuhrStatus;
  final String asrStatus;
  final String maghribStatus;
  final String ishaStatus;
  final bool witrLogged;
  final bool tahajjudLogged;
  final bool sunnahLogged;
  final bool isExempt;
  final int totalPointsTenths;
  final bool isCompletedDay;
  final DateTime loggedAt;
  final DateTime updatedAt;

  /// Optional per-slot update timestamps (`fajr`, `dhuhr`, `asr`, `maghrib`,
  /// `isha`, `witr`, `tahajjud`, `sunnah`, `isExempt`). Falls back to [updatedAt].
  final Map<String, DateTime> slotUpdatedAt;

  DateTime timestampForSlot(String slot) => slotUpdatedAt[slot] ?? updatedAt;

  Map<String, dynamic> toMap() => {
        'prayerDayKey': prayerDayKey,
        'fajrStatus': fajrStatus,
        'dhuhrStatus': dhuhrStatus,
        'asrStatus': asrStatus,
        'maghribStatus': maghribStatus,
        'ishaStatus': ishaStatus,
        'witrLogged': witrLogged,
        'tahajjudLogged': tahajjudLogged,
        'sunnahLogged': sunnahLogged,
        'isExempt': isExempt,
        'totalPointsTenths': totalPointsTenths,
        'isCompletedDay': isCompletedDay,
        'loggedAt': loggedAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        'slotUpdatedAt': {
          for (final entry in slotUpdatedAt.entries)
            entry.key: entry.value.toUtc().toIso8601String(),
        },
      };

  factory CloudPrayerDaySnapshot.fromMap(Map<String, dynamic> map) {
    final rawSlots = map['slotUpdatedAt'];
    final parsedSlots = <String, DateTime>{};
    if (rawSlots is Map) {
      for (final entry in rawSlots.entries) {
        parsedSlots[entry.key.toString()] = _parseTimestamp(entry.value);
      }
    }
    return CloudPrayerDaySnapshot(
      prayerDayKey: map['prayerDayKey'] as String,
      fajrStatus: (map['fajrStatus'] as String?) ?? 'missed',
      dhuhrStatus: (map['dhuhrStatus'] as String?) ?? 'missed',
      asrStatus: (map['asrStatus'] as String?) ?? 'missed',
      maghribStatus: (map['maghribStatus'] as String?) ?? 'missed',
      ishaStatus: (map['ishaStatus'] as String?) ?? 'missed',
      witrLogged: (map['witrLogged'] as bool?) ?? false,
      tahajjudLogged: (map['tahajjudLogged'] as bool?) ?? false,
      sunnahLogged: (map['sunnahLogged'] as bool?) ?? false,
      isExempt: (map['isExempt'] as bool?) ?? false,
      totalPointsTenths: (map['totalPointsTenths'] as num?)?.toInt() ?? 0,
      isCompletedDay: (map['isCompletedDay'] as bool?) ?? false,
      loggedAt: _parseTimestamp(map['loggedAt']),
      updatedAt: _parseTimestamp(map['updatedAt']),
      slotUpdatedAt: parsedSlots,
    );
  }

  factory CloudPrayerDaySnapshot.fromLocal(PrayerDayLog log) {
    return CloudPrayerDaySnapshot(
      prayerDayKey: log.prayerDayKey,
      fajrStatus: log.fajrStatus,
      dhuhrStatus: log.dhuhrStatus,
      asrStatus: log.asrStatus,
      maghribStatus: log.maghribStatus,
      ishaStatus: log.ishaStatus,
      witrLogged: log.witrLogged,
      tahajjudLogged: log.tahajjudLogged,
      sunnahLogged: log.sunnahLogged,
      isExempt: log.isExempt,
      totalPointsTenths: log.totalPointsTenths,
      isCompletedDay: log.isCompletedDay,
      loggedAt: log.loggedAt,
      updatedAt: log.updatedAt,
    );
  }
}

/// Serializable unlocked Sahaba card snapshot.
@immutable
class CloudUnlockedCardSnapshot {
  const CloudUnlockedCardSnapshot({
    required this.cardId,
    required this.schemaVersion,
    required this.effortPointsSpent,
    required this.unlockedAt,
  });

  final String cardId;
  final int schemaVersion;
  final int effortPointsSpent;
  final DateTime unlockedAt;

  Map<String, dynamic> toMap() => {
        'cardId': cardId,
        'schemaVersion': schemaVersion,
        'effortPointsSpent': effortPointsSpent,
        'unlockedAt': unlockedAt.toUtc().toIso8601String(),
      };

  factory CloudUnlockedCardSnapshot.fromMap(Map<String, dynamic> map) {
    return CloudUnlockedCardSnapshot(
      cardId: map['cardId'] as String,
      schemaVersion: (map['schemaVersion'] as num?)?.toInt() ?? 1,
      effortPointsSpent: (map['effortPointsSpent'] as num?)?.toInt() ?? 1,
      unlockedAt: _parseTimestamp(map['unlockedAt']),
    );
  }
}

/// Serializable earned medal snapshot.
@immutable
class CloudEarnedMedalSnapshot {
  const CloudEarnedMedalSnapshot({
    required this.medalId,
    required this.schemaVersion,
    required this.category,
    required this.earnedAt,
  });

  final String medalId;
  final int schemaVersion;
  final String category;
  final DateTime earnedAt;

  Map<String, dynamic> toMap() => {
        'medalId': medalId,
        'schemaVersion': schemaVersion,
        'category': category,
        'earnedAt': earnedAt.toUtc().toIso8601String(),
      };

  factory CloudEarnedMedalSnapshot.fromMap(Map<String, dynamic> map) {
    return CloudEarnedMedalSnapshot(
      medalId: map['medalId'] as String,
      schemaVersion: (map['schemaVersion'] as num?)?.toInt() ?? 1,
      category: (map['category'] as String?) ?? 'consistency',
      earnedAt: _parseTimestamp(map['earnedAt']),
    );
  }
}

/// Full cloud state bundle for a signed-in user.
@immutable
class CloudUserBundle {
  const CloudUserBundle({
    this.profile,
    this.prayerDays = const [],
    this.unlockedCards = const [],
    this.medals = const [],
  });

  final CloudProfileSnapshot? profile;
  final List<CloudPrayerDaySnapshot> prayerDays;
  final List<CloudUnlockedCardSnapshot> unlockedCards;
  final List<CloudEarnedMedalSnapshot> medals;
}

/// Abstraction over Firestore cloud persistence.
abstract interface class CloudSyncStore {
  Future<CloudUserBundle> fetchUserBundle(String uid);
  Future<void> writeUserBundle(String uid, CloudUserBundle bundle);
  Future<void> deleteUserData(String uid);
}

/// Maximum number of operations per Firestore WriteBatch (strictly below
/// Firestore's 500-operation hard limit).
const int kFirestoreMaxBatchWrites = 400;

/// Splits [items] into consecutive chunks of at most [maxChunkSize] elements.
List<List<T>> chunkBatchItems<T>(
  List<T> items, {
  int maxChunkSize = kFirestoreMaxBatchWrites,
}) {
  assert(maxChunkSize > 0, 'maxChunkSize must be positive');
  if (items.isEmpty) return const [];
  final chunks = <List<T>>[];
  for (var i = 0; i < items.length; i += maxChunkSize) {
    final end = math.min(i + maxChunkSize, items.length);
    chunks.add(items.sublist(i, end));
  }
  return chunks;
}

/// Production [CloudSyncStore] backed by [FirebaseFirestore].
class FirestoreSyncStore implements CloudSyncStore {
  FirestoreSyncStore({
    FirebaseFirestore? firestore,
    this.maxBatchWrites = kFirestoreMaxBatchWrites,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final int maxBatchWrites;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Future<CloudUserBundle> fetchUserBundle(String uid) async {
    final userDoc = _userDoc(uid);
    final profileSnap = await userDoc.get();
    final prayerSnaps = await userDoc.collection('prayer_days').get();
    final cardSnaps = await userDoc.collection('unlocked_cards').get();
    final medalSnaps = await userDoc.collection('medals').get();

    return CloudUserBundle(
      profile: profileSnap.exists && profileSnap.data() != null
          ? CloudProfileSnapshot.fromMap(profileSnap.data()!)
          : null,
      prayerDays: prayerSnaps.docs
          .map((d) => CloudPrayerDaySnapshot.fromMap(d.data()))
          .toList(growable: false),
      unlockedCards: cardSnaps.docs
          .map((d) => CloudUnlockedCardSnapshot.fromMap(d.data()))
          .toList(growable: false),
      medals: medalSnaps.docs
          .map((d) => CloudEarnedMedalSnapshot.fromMap(d.data()))
          .toList(growable: false),
    );
  }

  @override
  Future<void> writeUserBundle(String uid, CloudUserBundle bundle) async {
    final userDoc = _userDoc(uid);
    final ops = <void Function(WriteBatch batch)>[
      if (bundle.profile != null)
        (batch) =>
            batch.set(userDoc, bundle.profile!.toMap(), SetOptions(merge: true)),
      for (final day in bundle.prayerDays)
        (batch) => batch.set(
              userDoc.collection('prayer_days').doc(day.prayerDayKey),
              day.toMap(),
              SetOptions(merge: true),
            ),
      for (final card in bundle.unlockedCards)
        (batch) => batch.set(
              userDoc.collection('unlocked_cards').doc(card.cardId),
              card.toMap(),
              SetOptions(merge: true),
            ),
      for (final medal in bundle.medals)
        (batch) => batch.set(
              userDoc.collection('medals').doc(medal.medalId),
              medal.toMap(),
              SetOptions(merge: true),
            ),
    ];

    for (final chunk in chunkBatchItems(ops, maxChunkSize: maxBatchWrites)) {
      final batch = _firestore.batch();
      for (final apply in chunk) {
        apply(batch);
      }
      await batch.commit();
    }
  }

  @override
  Future<void> deleteUserData(String uid) async {
    final userDoc = _userDoc(uid);
    for (final colName in ['prayer_days', 'unlocked_cards', 'medals']) {
      final snap = await userDoc.collection(colName).get();
      if (snap.docs.isEmpty) continue;
      for (final chunk in chunkBatchItems(
        snap.docs,
        maxChunkSize: maxBatchWrites,
      )) {
        final batch = _firestore.batch();
        for (final doc in chunk) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    }
    await userDoc.delete();
  }
}

/// Offline-first Guest-to-Account union merge & cloud sync coordinator.
class AuthSyncService {
  AuthSyncService({
    required AppDatabase database,
    required AuthGateway authGateway,
    required CloudSyncStore cloudStore,
    AppPreferencesService? preferencesService,
    Stream<bool>? connectivityChanges,
  })  : _db = database,
        _auth = authGateway,
        _cloud = cloudStore,
        _prefs = preferencesService {
    _syncStatusController.add(_syncStatus);
    _authSubscription = _auth.authStateChanges().listen((user) {
      _authController.add(user);
      if (user != null && _pendingChanges > 0) {
        unawaited(retryPendingSync());
      }
    });
    if (connectivityChanges != null) {
      _connectivitySubscription = connectivityChanges.listen((isOnline) {
        if (isOnline && _auth.currentUser != null && _pendingChanges > 0) {
          unawaited(retryPendingSync());
        }
      });
    }
  }

  final AppDatabase _db;
  final AuthGateway _auth;
  final CloudSyncStore _cloud;
  final AppPreferencesService? _prefs;

  final _authController = StreamController<AuthUserInfo?>.broadcast();
  final _syncStatusController = StreamController<SyncStatus>.broadcast();
  StreamSubscription<AuthUserInfo?>? _authSubscription;
  StreamSubscription<bool>? _connectivitySubscription;
  Future<void>? _activeSync;

  SyncStatus _syncStatus = const SyncStatus();
  int _pendingChanges = 0;

  AuthUserInfo? get currentUser => _auth.currentUser;
  Stream<AuthUserInfo?> authStateChanges() => _authController.stream;
  SyncStatus get syncStatus => _syncStatus;
  Stream<SyncStatus> syncStatusChanges() => _syncStatusController.stream;

  void _emitStatus(SyncStatus next) {
    _syncStatus = next;
    if (!_syncStatusController.isClosed) {
      _syncStatusController.add(next);
    }
  }

  /// Marks a local change for cloud sync; flushes immediately if signed in.
  Future<void> notifyLocalChange() async {
    _pendingChanges += 1;
    final user = _auth.currentUser;
    if (user == null) {
      _emitStatus(
        _syncStatus.copyWith(
          phase: SyncPhase.idle,
          pendingChanges: _pendingChanges,
          clearError: true,
        ),
      );
      return;
    }
    await retryPendingSync();
  }

  /// Signs in with Google and immediately runs Guest-to-Account union merge.
  Future<AuthUserInfo?> signInWithGoogleAndMerge() async {
    final user = await _auth.signInWithGoogle();
    if (user == null) return null;
    _authController.add(user);
    await syncNow(userOverride: user);
    return user;
  }

  /// Retries queued local changes when signed in and connectivity is available.
  Future<void> retryPendingSync() async {
    if (_auth.currentUser == null) return;
    await syncNow();
  }

  /// Performs bidirectional union merge between local Drift and Firestore.
  Future<void> syncNow({AuthUserInfo? userOverride}) {
    final inFlight = _activeSync;
    if (inFlight != null) return inFlight;
    final future = _runSync(userOverride: userOverride);
    _activeSync = future;
    return future.whenComplete(() {
      if (identical(_activeSync, future)) {
        _activeSync = null;
      }
    });
  }

  Future<void> _runSync({AuthUserInfo? userOverride}) async {
    final user = userOverride ?? _auth.currentUser;
    if (user == null) return;

    _emitStatus(
      _syncStatus.copyWith(
        phase: SyncPhase.syncing,
        pendingChanges: _pendingChanges,
        clearError: true,
      ),
    );

    try {
      final cloudBundle = await _cloud.fetchUserBundle(user.uid);
      final localProfile = await _db.ensureProfile();
      final localLogs = await _db.select(_db.prayerDayLogs).get();
      final localCards = await _db.getUnlockedSahabaCards();
      final localMedals = await _db.select(_db.earnedMedals).get();

      // 1. Resolve merged profile preferences (latest updatedAt wins).
      final cloudProfile = cloudBundle.profile;
      final useCloudPrefs = cloudProfile != null &&
          cloudProfile.updatedAt.isAfter(localProfile.updatedAt);
      final resolvedProfileTypeStr =
          useCloudPrefs ? cloudProfile.profileType : localProfile.profileType;
      final resolvedProfileType = UserProfileType.values.firstWhere(
        (t) => t.name == resolvedProfileTypeStr,
        orElse: () => UserProfileType.brother,
      );
      final resolvedAsrSchool =
          useCloudPrefs ? cloudProfile.asrSchool : localProfile.asrSchool;

      // 2. Union-merge PrayerDayLogs by prayerDayKey (latest updatedAt per slot).
      final localByKey = {for (final l in localLogs) l.prayerDayKey: l};
      final cloudByKey = {for (final c in cloudBundle.prayerDays) c.prayerDayKey: c};
      final allKeys = <String>{...localByKey.keys, ...cloudByKey.keys}.toList()
        ..sort();

      final mergedDays = <CloudPrayerDaySnapshot>[];
      var completedDaysCount = 0;

      for (final key in allKeys) {
        final local = localByKey[key];
        final cloud = cloudByKey[key];
        final merged = _mergePrayerDay(
          key: key,
          local: local != null ? CloudPrayerDaySnapshot.fromLocal(local) : null,
          cloud: cloud,
          profileType: resolvedProfileType,
        );
        if (merged.isCompletedDay) {
          completedDaysCount += 1;
        }
        mergedDays.add(merged);
      }

      // 3. Strict set union for Unlocked Sahaba Cards (never revocable).
      final mergedCardMap = <String, CloudUnlockedCardSnapshot>{};
      for (final c in localCards) {
        mergedCardMap[c.cardId] = CloudUnlockedCardSnapshot(
          cardId: c.cardId,
          schemaVersion: c.schemaVersion,
          effortPointsSpent: c.effortPointsSpent,
          unlockedAt: c.unlockedAt,
        );
      }
      for (final c in cloudBundle.unlockedCards) {
        final existing = mergedCardMap[c.cardId];
        if (existing == null || c.unlockedAt.isBefore(existing.unlockedAt)) {
          mergedCardMap[c.cardId] = c;
        }
      }
      final mergedCards = mergedCardMap.values.toList(growable: false);

      // 4. Strict set union for Earned Medals (never revocable).
      final mergedMedalMap = <String, CloudEarnedMedalSnapshot>{};
      for (final m in localMedals) {
        mergedMedalMap[m.medalId] = CloudEarnedMedalSnapshot(
          medalId: m.medalId,
          schemaVersion: m.schemaVersion,
          category: m.category,
          earnedAt: m.earnedAt,
        );
      }
      for (final m in cloudBundle.medals) {
        final existing = mergedMedalMap[m.medalId];
        if (existing == null || m.earnedAt.isBefore(existing.earnedAt)) {
          mergedMedalMap[m.medalId] = m;
        }
      }

      // Also award any consistency or Brother Jamaat medals earned across
      // the merged prayer day history.
      final jamaatName = PrayerLogStatus.inJamaat.name;
      var mergedJamaatCount = 0;
      for (final day in mergedDays) {
        if (day.fajrStatus == jamaatName) mergedJamaatCount++;
        if (day.dhuhrStatus == jamaatName) mergedJamaatCount++;
        if (day.asrStatus == jamaatName) mergedJamaatCount++;
        if (day.maghribStatus == jamaatName) mergedJamaatCount++;
        if (day.ishaStatus == jamaatName) mergedJamaatCount++;
      }
      final awardNow = DateTime.now().toUtc();
      for (final medal in CatalogRegistry.medalsForProfile(resolvedProfileType)) {
        if (mergedMedalMap.containsKey(medal.id)) continue;
        final qualified = switch (medal.category) {
          MedalCategory.consistency =>
            completedDaysCount >= medal.milestoneCount,
          MedalCategory.jamaat =>
            resolvedProfileType == UserProfileType.brother &&
                mergedJamaatCount >= medal.milestoneCount,
        };
        if (qualified) {
          mergedMedalMap[medal.id] = CloudEarnedMedalSnapshot(
            medalId: medal.id,
            schemaVersion: medal.schemaVersion,
            category: medal.category.name,
            earnedAt: awardNow,
          );
        }
      }
      final mergedMedals = mergedMedalMap.values.toList(growable: false);

      // 5. Preserve all Effort Points across devices without loss.
      final computedEarnedEffort =
          completedDaysCount ~/ PrayerDayUtils.completedDaysPerEffortPoint;
      final preservedEarnedEffort = math.max(
        computedEarnedEffort,
        math.max(
          localProfile.earnedEffortPoints,
          cloudProfile?.earnedEffortPoints ?? 0,
        ),
      );
      final totalSpentEffort = mergedCards.fold<int>(
        0,
        (sum, c) => sum + c.effortPointsSpent,
      );
      final finalEarnedEffort = math.max(
        preservedEarnedEffort,
        totalSpentEffort,
      );

      final latestKey = allKeys.isNotEmpty ? allKeys.last : null;
      final rawNow = DateTime.now().toUtc();
      // Align with Drift's unixepoch second precision so same-second local edits
      // are never treated as older than cloudProfile.updatedAt.
      final now = DateTime.utc(
        rawNow.year,
        rawNow.month,
        rawNow.day,
        rawNow.hour,
        rawNow.minute,
        rawNow.second,
      );

      final prefs = _prefs;
      final localPrefs = prefs != null ? await prefs.load() : null;
      final mergedUnlockedSunnah = <String>{
        ...?localPrefs?.unlockedSunnahIds,
        ...?cloudProfile?.unlockedSunnahIds,
      }.toList(growable: false);
      final mergedPerformedSunnah = <String>{
        ...?localPrefs?.performedSunnahIds,
        ...?cloudProfile?.performedSunnahIds,
      }.toList(growable: false);
      final mergedRoutineSunnah = <String>{
        ...?localPrefs?.routineSunnahIds,
        ...?cloudProfile?.routineSunnahIds,
      }.toList(growable: false);
      final mergedSunnahCounts = <String, int>{};
      if (localPrefs != null) {
        mergedSunnahCounts.addAll(localPrefs.sunnahPracticeCounts);
      }
      if (cloudProfile != null) {
        for (final entry in cloudProfile.sunnahPracticeCounts.entries) {
          final existing = mergedSunnahCounts[entry.key] ?? 0;
          mergedSunnahCounts[entry.key] = math.max(existing, entry.value);
        }
      }

      final mergedProfile = CloudProfileSnapshot(
        profileType: resolvedProfileType.name,
        asrSchool: resolvedAsrSchool,
        earnedEffortPoints: finalEarnedEffort,
        spentEffortPoints: totalSpentEffort,
        updatedAt: now,
        lastLoggedPrayerDayKey: latestKey ?? localProfile.lastLoggedPrayerDayKey,
        unlockedSunnahIds: mergedUnlockedSunnah,
        performedSunnahIds: mergedPerformedSunnah,
        sunnahPracticeCounts: mergedSunnahCounts,
        routineSunnahIds: mergedRoutineSunnah,
      );

      // 6. Persist merged state atomically to local Drift database.
      await _db.transaction(() async {
        for (final day in mergedDays) {
          await _db.into(_db.prayerDayLogs).insertOnConflictUpdate(
                PrayerDayLogsCompanion.insert(
                  prayerDayKey: day.prayerDayKey,
                  fajrStatus: Value(day.fajrStatus),
                  dhuhrStatus: Value(day.dhuhrStatus),
                  asrStatus: Value(day.asrStatus),
                  maghribStatus: Value(day.maghribStatus),
                  ishaStatus: Value(day.ishaStatus),
                  witrLogged: Value(day.witrLogged),
                  tahajjudLogged: Value(day.tahajjudLogged),
                  sunnahLogged: Value(day.sunnahLogged),
                  isExempt: Value(day.isExempt),
                  totalPointsTenths: Value(day.totalPointsTenths),
                  isCompletedDay: Value(day.isCompletedDay),
                  loggedAt: Value(day.loggedAt),
                  updatedAt: Value(day.updatedAt),
                ),
              );
        }

        for (final card in mergedCards) {
          await _db.into(_db.unlockedSahabaCards).insertOnConflictUpdate(
                UnlockedSahabaCardsCompanion.insert(
                  cardId: card.cardId,
                  schemaVersion: Value(card.schemaVersion),
                  effortPointsSpent: Value(card.effortPointsSpent),
                  unlockedAt: Value(card.unlockedAt),
                ),
              );
        }

        for (final medal in mergedMedals) {
          await _db.into(_db.earnedMedals).insertOnConflictUpdate(
                EarnedMedalsCompanion.insert(
                  medalId: medal.medalId,
                  schemaVersion: Value(medal.schemaVersion),
                  category: medal.category,
                  earnedAt: Value(medal.earnedAt),
                ),
              );
        }

        await (_db.update(_db.userProfiles)
              ..where((t) => t.id.equals('default')))
            .write(
          UserProfilesCompanion(
            profileType: Value(mergedProfile.profileType),
            asrSchool: Value(mergedProfile.asrSchool),
            earnedEffortPoints: Value(mergedProfile.earnedEffortPoints),
            spentEffortPoints: Value(mergedProfile.spentEffortPoints),
            lastLoggedPrayerDayKey: Value(mergedProfile.lastLoggedPrayerDayKey),
            isGuest: const Value(false),
            linkedAccountId: Value(user.uid),
            guestMergedAt: Value(localProfile.guestMergedAt ?? now),
            updatedAt: Value(now),
          ),
        );
      });

      if (prefs != null) {
        await prefs.update(
          (current) => current.copyWith(
            unlockedSunnahIds: mergedUnlockedSunnah,
            performedSunnahIds: mergedPerformedSunnah,
            sunnahPracticeCounts: mergedSunnahCounts,
            routineSunnahIds: mergedRoutineSunnah,
          ),
        );
      }

      // 7. Push merged union state to Firestore.
      await _cloud.writeUserBundle(
        user.uid,
        CloudUserBundle(
          profile: mergedProfile,
          prayerDays: mergedDays,
          unlockedCards: mergedCards,
          medals: mergedMedals,
        ),
      );

      _pendingChanges = 0;
      _emitStatus(
        SyncStatus(
          phase: SyncPhase.synced,
          lastSyncedAt: now,
          pendingChanges: 0,
        ),
      );
    } catch (e) {
      _pendingChanges = math.max(1, _pendingChanges);
      _emitStatus(
        _syncStatus.copyWith(
          phase: SyncPhase.pendingOffline,
          pendingChanges: _pendingChanges,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  /// Signs out cleanly and reverts profile mode to local-only guest storage.
  Future<void> signOut() async {
    await _auth.signOut();
    await (_db.update(_db.userProfiles)..where((t) => t.id.equals('default')))
        .write(
      UserProfilesCompanion(
        isGuest: const Value(true),
        linkedAccountId: const Value(null),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
    _pendingChanges = 0;
    _authController.add(null);
    _emitStatus(const SyncStatus(phase: SyncPhase.idle));
  }

  /// Deletes the user's cloud Firestore data and Firebase Auth account for
  /// Google Play account-deletion compliance, keeping local device storage intact.
  Future<void> deleteCloudAccountAndData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _emitStatus(_syncStatus.copyWith(phase: SyncPhase.syncing, clearError: true));
    try {
      await _cloud.deleteUserData(user.uid);
      await _auth.deleteCurrentUser();
      await (_db.update(_db.userProfiles)..where((t) => t.id.equals('default')))
          .write(
        UserProfilesCompanion(
          isGuest: const Value(true),
          linkedAccountId: const Value(null),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
      _pendingChanges = 0;
      _authController.add(null);
      _emitStatus(const SyncStatus(phase: SyncPhase.idle));
    } catch (e) {
      _emitStatus(
        _syncStatus.copyWith(
          phase: SyncPhase.error,
          errorMessage: e.toString(),
        ),
      );
      rethrow;
    }
  }

  CloudPrayerDaySnapshot _mergePrayerDay({
    required String key,
    required CloudPrayerDaySnapshot? local,
    required CloudPrayerDaySnapshot? cloud,
    required UserProfileType profileType,
  }) {
    if (local == null) return cloud!;
    if (cloud == null) return local;

    String pickStatus(String slot, String localVal, String cloudVal) {
      final lTime = local.timestampForSlot(slot);
      final cTime = cloud.timestampForSlot(slot);
      return cTime.isAfter(lTime) ? cloudVal : localVal;
    }

    bool pickBool(String slot, bool localVal, bool cloudVal) {
      final lTime = local.timestampForSlot(slot);
      final cTime = cloud.timestampForSlot(slot);
      return cTime.isAfter(lTime) ? cloudVal : localVal;
    }

    DateTime maxSlotTime(String slot) {
      final lTime = local.timestampForSlot(slot);
      final cTime = cloud.timestampForSlot(slot);
      return cTime.isAfter(lTime) ? cTime : lTime;
    }

    final fajr = pickStatus('fajr', local.fajrStatus, cloud.fajrStatus);
    final dhuhr = pickStatus('dhuhr', local.dhuhrStatus, cloud.dhuhrStatus);
    final asr = pickStatus('asr', local.asrStatus, cloud.asrStatus);
    final maghrib =
        pickStatus('maghrib', local.maghribStatus, cloud.maghribStatus);
    final isha = pickStatus('isha', local.ishaStatus, cloud.ishaStatus);
    final witr = pickBool('witr', local.witrLogged, cloud.witrLogged);
    final tahajjud =
        pickBool('tahajjud', local.tahajjudLogged, cloud.tahajjudLogged);
    final sunnah = pickBool('sunnah', local.sunnahLogged, cloud.sunnahLogged);
    final isExempt = pickBool('isExempt', local.isExempt, cloud.isExempt);

    PrayerLogStatus parseStatus(String raw) => PrayerLogStatus.values.firstWhere(
          (s) => s.name == raw,
          orElse: () => PrayerLogStatus.missed,
        );

    final obligatoryMap = <ObligatoryPrayer, PrayerLogStatus>{
      ObligatoryPrayer.fajr: parseStatus(fajr),
      ObligatoryPrayer.dhuhr: parseStatus(dhuhr),
      ObligatoryPrayer.asr: parseStatus(asr),
      ObligatoryPrayer.maghrib: parseStatus(maghrib),
      ObligatoryPrayer.isha: parseStatus(isha),
    };
    final extraSet = <ExtraPrayer>{
      if (witr) ExtraPrayer.witr,
      if (tahajjud) ExtraPrayer.tahajjud,
      if (sunnah) ExtraPrayer.sunnahOrNawafil,
    };

    final prayerDay = DateTime.tryParse(key) ?? DateTime.now();
    final totalTenths = isExempt
        ? 0
        : PrayerDayUtils.calculateDayTotalTenths(
            prayerDay: prayerDay,
            profile: profileType,
            obligatoryLogs: obligatoryMap,
            extraPrayers: extraSet,
          );
    final isCompleted = !isExempt &&
        obligatoryMap.values.every((s) => s != PrayerLogStatus.missed);

    final slotTimestamps = <String, DateTime>{
      for (final slot in [
        'fajr',
        'dhuhr',
        'asr',
        'maghrib',
        'isha',
        'witr',
        'tahajjud',
        'sunnah',
        'isExempt',
      ])
        slot: maxSlotTime(slot),
    };
    final latestUpdate = local.updatedAt.isAfter(cloud.updatedAt)
        ? local.updatedAt
        : cloud.updatedAt;
    final earliestLogged = local.loggedAt.isBefore(cloud.loggedAt)
        ? local.loggedAt
        : cloud.loggedAt;

    return CloudPrayerDaySnapshot(
      prayerDayKey: key,
      fajrStatus: fajr,
      dhuhrStatus: dhuhr,
      asrStatus: asr,
      maghribStatus: maghrib,
      ishaStatus: isha,
      witrLogged: witr,
      tahajjudLogged: tahajjud,
      sunnahLogged: sunnah,
      isExempt: isExempt,
      totalPointsTenths: totalTenths,
      isCompletedDay: isCompleted,
      loggedAt: earliestLogged,
      updatedAt: latestUpdate,
      slotUpdatedAt: slotTimestamps,
    );
  }

  void dispose() {
    unawaited(_authSubscription?.cancel());
    unawaited(_connectivitySubscription?.cancel());
    unawaited(_authController.close());
    unawaited(_syncStatusController.close());
  }
}

DateTime _parseTimestamp(dynamic raw) {
  if (raw is Timestamp) return raw.toDate().toUtc();
  if (raw is DateTime) return raw.toUtc();
  if (raw is String) {
    return DateTime.tryParse(raw)?.toUtc() ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }
  return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}
