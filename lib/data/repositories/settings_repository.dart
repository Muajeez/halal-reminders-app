/// Repository for user profile settings, Hanafi Asr school, Women's Exempt
/// Days mute/re-prompt, 2-day Welcome back trigger, and Guest-to-account merge.
library;

import 'package:drift/drift.dart';

import '../../core/services/notification_service.dart';
import '../../core/utils/prayer_day_utils.dart';
import '../local/app_database.dart';

class SettingsRepository {
  SettingsRepository({
    required AppDatabase database,
    required NotificationService notificationService,
  })  : _db = database,
        _notifications = notificationService;

  final AppDatabase _db;
  final NotificationService _notifications;

  Future<UserProfile> getProfile() => _db.ensureProfile();

  Future<UserProfile> updateProfilePreferences({
    UserProfileType? profileType,
    int? asrSchool,
  }) async {
    await _db.ensureProfile();
    await (_db.update(_db.userProfiles)
          ..where((t) => t.id.equals('default')))
        .write(
      UserProfilesCompanion(
        profileType:
            profileType != null ? Value(profileType.name) : const Value.absent(),
        asrSchool: asrSchool != null ? Value(asrSchool) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return _db.ensureProfile();
  }

  Future<UserProfile> enableExemptMute({DateTime? now}) async {
    final updated = await _db.startExemptMute(now: now);
    await _notifications.cancelAll();
    return updated;
  }

  Future<bool> shouldShowWelcomeBack({required DateTime currentPrayerDay}) async {
    final profile = await _db.ensureProfile();
    final lastKey = profile.lastLoggedPrayerDayKey;
    final lastDay = lastKey != null ? DateTime.tryParse(lastKey) : null;
    return PrayerDayUtils.shouldTriggerWelcomeBack(
      lastLoggedPrayerDay: lastDay,
      currentPrayerDay: currentPrayerDay,
      isCurrentlyExempt: profile.isExemptActive,
    );
  }

  Future<UserProfile> mergeGuestToAccount(String accountId) {
    return _db.markGuestMerged(accountId: accountId);
  }
}
