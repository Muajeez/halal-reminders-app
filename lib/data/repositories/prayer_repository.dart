/// Repository coordinating prayer day logs, AlAdhan timings, and
/// notification scheduling / exempt-mute resume.
library;

import '../../core/services/notification_service.dart';
import '../../core/services/prayer_time_api_service.dart';
import '../../core/utils/prayer_day_utils.dart';
import '../local/app_database.dart';

class PrayerRepository {
  PrayerRepository({
    required AppDatabase database,
    required PrayerTimeApiService apiService,
    required NotificationService notificationService,
  })  : _db = database,
        _api = apiService,
        _notifications = notificationService;

  final AppDatabase _db;
  final PrayerTimeApiService _api;
  final NotificationService _notifications;

  Future<PrayerTimeResolution> loadTimingsForDay({
    required DateTime date,
    String? manualCity,
    String? manualCountry,
    bool forceRefresh = false,
  }) async {
    final profile = await _db.ensureProfile();
    return _api.getPrayerTimesForDay(
      date: date,
      asrSchool: profile.asrSchool,
      manualCity: manualCity,
      manualCountry: manualCountry,
      forceRefresh: forceRefresh,
    );
  }

  Future<PrayerDayLog> logPrayerDay({
    required DateTime prayerDay,
    required Map<ObligatoryPrayer, PrayerLogStatus> obligatoryLogs,
    Set<ExtraPrayer> extraPrayers = const {},
    bool isExempt = false,
    PrayerTimeResolution? activeTimings,
    DateTime? now,
    bool gateMilestoneForGuest = true,
  }) async {
    final beforeProfile = await _db.ensureProfile();
    final saved = await _db.upsertPrayerDayLog(
      prayerDay: prayerDay,
      obligatoryLogs: obligatoryLogs,
      extraPrayers: extraPrayers,
      isExempt: isExempt,
      now: now,
      gateMilestoneForGuest: gateMilestoneForGuest,
    );

    if (beforeProfile.isExemptActive && !isExempt) {
      await _notifications.onPrayerLogged(
        currentState: ExemptMuteState(
          isExemptActive: beforeProfile.isExemptActive,
          mutedAt: beforeProfile.exemptMutedAt,
          pauseUntil: beforeProfile.exemptPauseUntil,
          repromptAt: beforeProfile.exemptRepromptAt,
        ),
        activeTimings: activeTimings,
        now: now,
      );
    }

    return saved;
  }

  Future<PrayerDayLog?> getLogForDay(DateTime prayerDay) {
    final key = PrayerDayUtils.formatPrayerDayKey(prayerDay);
    return _db.getPrayerDayLog(key);
  }
}
