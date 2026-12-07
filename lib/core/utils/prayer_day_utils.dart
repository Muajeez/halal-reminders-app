/// Pure Dart domain utilities for Fajr-to-Fajr prayer days, Jumu'ah detection,
/// integer-tenth point calculations, Effort Point cadence, and Exempt Day rules.
library;

/// User profile type for daily bonus and Jamaat milestone rules.
enum UserProfileType {
  brother,
  sister,
}

/// The five daily obligatory prayers.
enum ObligatoryPrayer {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha,
}

/// Optional / extra prayer categories.
enum ExtraPrayer {
  witr,
  tahajjud,
  sunnahOrNawafil,
}

/// Completion status for a logged obligatory prayer.
enum PrayerLogStatus {
  inJamaat,
  onTime,
  late,
  missed,
}

/// Exempt notification pause state for a user.
class ExemptMuteState {
  const ExemptMuteState({
    required this.isExemptActive,
    this.mutedAt,
    this.pauseUntil,
    this.repromptAt,
  });

  /// No active exempt mute.
  static const ExemptMuteState inactive = ExemptMuteState(
    isExemptActive: false,
  );

  final bool isExemptActive;
  final DateTime? mutedAt;
  final DateTime? pauseUntil;
  final DateTime? repromptAt;
}

/// Snapshot of a single Fajr-to-Fajr prayer day's logs.
class PrayerDayRecord {
  const PrayerDayRecord({
    required this.prayerDay,
    required this.obligatoryLogs,
    this.isExempt = false,
  });

  final DateTime prayerDay;
  final Map<ObligatoryPrayer, PrayerLogStatus> obligatoryLogs;
  final bool isExempt;
}

/// Pure domain helpers for Halal Reminders.
abstract final class PrayerDayUtils {
  /// 1.0 point represented in integer tenths.
  static const int tenthsPerPoint = 10;

  /// Daily bonus for completing all 5 obligatory prayers as required (+2.0 pts).
  static const int allFiveDailyBonusTenths = 20;

  /// Witr points (+1.0 pt, no Jamaat option).
  static const int witrPointsTenths = 10;

  /// Optional Tahajjud points (+3.0 pts).
  static const int tahajjudPointsTenths = 30;

  /// Sunnah / Nawafil points (0 pts).
  static const int sunnahNawafilPointsTenths = 0;

  /// Number of completed all-5 prayer days required for 1 Effort Point.
  static const int completedDaysPerEffortPoint = 7;

  /// Duration of the initial exempt notification pause.
  static const Duration exemptMuteDuration = Duration(days: 7);

  /// Duration after which an active exempt mute re-surfaces a prompt.
  static const Duration exemptRepromptDuration = Duration(days: 20);

  /// Inactivity threshold (in days) that triggers a "Welcome back" flow.
  static const int welcomeBackInactivityDays = 2;

  /// Normalizes a [DateTime] to midnight (00:00:00) of its calendar date.
  static DateTime normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Resolves the Fajr-to-Fajr prayer day for [timestamp].
  ///
  /// If [timestamp] occurs before [fajrTimeOnCalendarDate], it belongs to the
  /// preceding prayer day (e.g. post-midnight Isha belongs to yesterday).
  static DateTime resolvePrayerDay(
    DateTime timestamp,
    DateTime fajrTimeOnCalendarDate,
  ) {
    final calendarDay = normalizeDate(timestamp);
    if (timestamp.isBefore(fajrTimeOnCalendarDate)) {
      return calendarDay.subtract(const Duration(days: 1));
    }
    return calendarDay;
  }

  /// Convenience overload of [resolvePrayerDay] using [fajrHour] and [fajrMinute]
  /// on [timestamp]'s calendar date.
  static DateTime resolvePrayerDayWithTimeOfDay(
    DateTime timestamp, {
    required int fajrHour,
    required int fajrMinute,
  }) {
    final fajrOnDate = DateTime(
      timestamp.year,
      timestamp.month,
      timestamp.day,
      fajrHour,
      fajrMinute,
    );
    return resolvePrayerDay(timestamp, fajrOnDate);
  }

  /// Formats a normalized prayer day as `YYYY-MM-DD`.
  static String formatPrayerDayKey(DateTime prayerDay) {
    final d = normalizeDate(prayerDay);
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }

  /// Returns `true` when [prayerDay] is Friday (where Dhuhr becomes Jumu'ah).
  static bool isFridayPrayerDay(DateTime prayerDay) =>
      normalizeDate(prayerDay).weekday == DateTime.friday;

  /// Display name for an [ObligatoryPrayer] on [prayerDay].
  ///
  /// Returns `'Jumu\'ah'` for [ObligatoryPrayer.dhuhr] on Fridays.
  static String obligatoryPrayerDisplayName(
    ObligatoryPrayer prayer, {
    required DateTime prayerDay,
  }) {
    if (prayer == ObligatoryPrayer.dhuhr && isFridayPrayerDay(prayerDay)) {
      return "Jumu'ah";
    }
    return switch (prayer) {
      ObligatoryPrayer.fajr => 'Fajr',
      ObligatoryPrayer.dhuhr => 'Dhuhr',
      ObligatoryPrayer.asr => 'Asr',
      ObligatoryPrayer.maghrib => 'Maghrib',
      ObligatoryPrayer.isha => 'Isha',
    };
  }

  /// Returns the base integer-tenth points for [prayer] on [prayerDay].
  ///
  /// - Fajr = 20, Isha = 20
  /// - Non-Friday Dhuhr, Asr, Maghrib = 10
  /// - Friday Dhuhr (Jumu'ah) = 20 for Brother `inJamaat` or Sister `onTime`/`inJamaat`,
  ///   and 10 otherwise.
  static int basePointsTenths({
    required ObligatoryPrayer prayer,
    required DateTime prayerDay,
    required UserProfileType profile,
    required PrayerLogStatus status,
  }) {
    switch (prayer) {
      case ObligatoryPrayer.fajr:
      case ObligatoryPrayer.isha:
        return 20;
      case ObligatoryPrayer.asr:
      case ObligatoryPrayer.maghrib:
        return 10;
      case ObligatoryPrayer.dhuhr:
        if (!isFridayPrayerDay(prayerDay)) {
          return 10;
        }
        final qualifiesForJumahBonus =
            (profile == UserProfileType.brother &&
                status == PrayerLogStatus.inJamaat) ||
            (profile == UserProfileType.sister &&
                (status == PrayerLogStatus.onTime ||
                    status == PrayerLogStatus.inJamaat));
        return qualifiesForJumahBonus ? 20 : 10;
    }
  }

  /// Calculates earned integer-tenth points for a single obligatory prayer log.
  ///
  /// - `missed` => 0
  /// - `late` => halves base points (`10 -> 5`, `20 -> 10`)
  /// - `onTime` / `inJamaat` => full base points
  static int obligatoryPrayerPointsTenths({
    required ObligatoryPrayer prayer,
    required DateTime prayerDay,
    required UserProfileType profile,
    required PrayerLogStatus status,
  }) {
    if (status == PrayerLogStatus.missed) {
      return 0;
    }
    final base = basePointsTenths(
      prayer: prayer,
      prayerDay: prayerDay,
      profile: profile,
      status: status,
    );
    if (status == PrayerLogStatus.late) {
      return base ~/ 2;
    }
    return base;
  }

  /// Calculates integer-tenth points for an [ExtraPrayer].
  ///
  /// - Witr = +10 (no Jamaat option)
  /// - Tahajjud = +30
  /// - Sunnah / Nawafil = 0
  static int extraPrayerPointsTenths(ExtraPrayer prayer) {
    return switch (prayer) {
      ExtraPrayer.witr => witrPointsTenths,
      ExtraPrayer.tahajjud => tahajjudPointsTenths,
      ExtraPrayer.sunnahOrNawafil => sunnahNawafilPointsTenths,
    };
  }

  /// Returns `true` if the daily all-5 bonus (+20 tenths) is earned.
  ///
  /// - Brother: all 5 obligatory prayers logged as [PrayerLogStatus.inJamaat].
  /// - Sister: all 5 obligatory prayers logged as [PrayerLogStatus.onTime] or
  ///   [PrayerLogStatus.inJamaat].
  static bool qualifiesForAllFiveBonus({
    required UserProfileType profile,
    required Map<ObligatoryPrayer, PrayerLogStatus> obligatoryLogs,
  }) {
    for (final prayer in ObligatoryPrayer.values) {
      final status = obligatoryLogs[prayer];
      if (status == null) return false;
      final valid = switch (profile) {
        UserProfileType.brother => status == PrayerLogStatus.inJamaat,
        UserProfileType.sister =>
          status == PrayerLogStatus.onTime || status == PrayerLogStatus.inJamaat,
      };
      if (!valid) return false;
    }
    return true;
  }

  /// Calculates total integer-tenth points for a prayer day, including
  /// obligatory prayers, the all-5 daily bonus, and optional extra prayers.
  static int calculateDayTotalTenths({
    required DateTime prayerDay,
    required UserProfileType profile,
    required Map<ObligatoryPrayer, PrayerLogStatus> obligatoryLogs,
    Set<ExtraPrayer> extraPrayers = const {},
  }) {
    var total = 0;
    for (final prayer in ObligatoryPrayer.values) {
      final status = obligatoryLogs[prayer];
      if (status != null) {
        total += obligatoryPrayerPointsTenths(
          prayer: prayer,
          prayerDay: prayerDay,
          profile: profile,
          status: status,
        );
      }
    }
    if (qualifiesForAllFiveBonus(
      profile: profile,
      obligatoryLogs: obligatoryLogs,
    )) {
      total += allFiveDailyBonusTenths;
    }
    for (final extra in extraPrayers) {
      total += extraPrayerPointsTenths(extra);
    }
    return total;
  }

  /// Formats integer-tenth points into a human-readable string (e.g. `5 -> "0.5"`).
  static String formatTenthsAsPoints(int tenths) {
    final whole = tenths ~/ tenthsPerPoint;
    final remainder = tenths.abs() % tenthsPerPoint;
    return '$whole.$remainder';
  }

  /// Returns `true` when all 5 obligatory prayers are logged (not missed).
  ///
  /// Exempt days are excluded from completed/missed expectations unless the user
  /// explicitly logs all 5 prayers.
  static bool isCompletedPrayerDay(PrayerDayRecord record) {
    for (final prayer in ObligatoryPrayer.values) {
      final status = record.obligatoryLogs[prayer];
      if (status == null || status == PrayerLogStatus.missed) {
        return false;
      }
    }
    return true;
  }

  /// Counts missed/unprayed obligatory prayers for [record].
  ///
  /// Exempt days are excluded from missed/unprayed expectations and return `0`.
  static int countMissedObligatoryPrayers(PrayerDayRecord record) {
    if (record.isExempt) {
      return 0;
    }
    var missed = 0;
    for (final prayer in ObligatoryPrayer.values) {
      final status = record.obligatoryLogs[prayer];
      if (status == null || status == PrayerLogStatus.missed) {
        missed++;
      }
    }
    return missed;
  }

  /// Counts total completed all-5 prayer days across [records].
  static int countCompletedPrayerDays(Iterable<PrayerDayRecord> records) {
    var count = 0;
    for (final record in records) {
      if (isCompletedPrayerDay(record)) {
        count++;
      }
    }
    return count;
  }

  /// Computes total Effort Points earned from [completedDays], preserving
  /// [previouslyAwardedEffortPoints] since Effort Points are kept once awarded.
  static int totalEffortPoints({
    required int completedDays,
    int previouslyAwardedEffortPoints = 0,
  }) {
    final earnedFromCadence = completedDays ~/ completedDaysPerEffortPoint;
    return earnedFromCadence > previouslyAwardedEffortPoints
        ? earnedFromCadence
        : previouslyAwardedEffortPoints;
  }

  /// Computes newly awarded Effort Points given [completedDays] and
  /// [previouslyAwardedEffortPoints].
  static int newlyAwardedEffortPoints({
    required int completedDays,
    required int previouslyAwardedEffortPoints,
  }) {
    final total = totalEffortPoints(
      completedDays: completedDays,
      previouslyAwardedEffortPoints: previouslyAwardedEffortPoints,
    );
    return total - previouslyAwardedEffortPoints;
  }

  /// Starts a 1-week exempt notification mute at [now] with a 20-day re-prompt.
  static ExemptMuteState startExemptMute(DateTime now) {
    return ExemptMuteState(
      isExemptActive: true,
      mutedAt: now,
      pauseUntil: now.add(exemptMuteDuration),
      repromptAt: now.add(exemptRepromptDuration),
    );
  }

  /// Resumes notifications immediately when a prayer is logged during an
  /// active exempt mute.
  static ExemptMuteState onPrayerLoggedDuringExempt(ExemptMuteState state) {
    if (!state.isExemptActive) {
      return state;
    }
    return ExemptMuteState.inactive;
  }

  /// Returns `true` if notifications are currently paused under [state] at [now].
  static bool isNotificationPaused(ExemptMuteState state, DateTime now) {
    if (!state.isExemptActive || state.pauseUntil == null) {
      return false;
    }
    return now.isBefore(state.pauseUntil!);
  }

  /// Returns `true` if the 20-day exempt re-prompt should be shown at [now].
  static bool shouldShowExemptReprompt(ExemptMuteState state, DateTime now) {
    if (!state.isExemptActive || state.repromptAt == null) {
      return false;
    }
    return !now.isBefore(state.repromptAt!);
  }

  /// Returns `true` when inactivity since [lastLoggedPrayerDay] reaches or
  /// exceeds [welcomeBackInactivityDays] (2 days) relative to [currentPrayerDay],
  /// unless [isCurrentlyExempt] is `true`.
  static bool shouldTriggerWelcomeBack({
    required DateTime? lastLoggedPrayerDay,
    required DateTime currentPrayerDay,
    bool isCurrentlyExempt = false,
  }) {
    if (isCurrentlyExempt || lastLoggedPrayerDay == null) {
      return false;
    }
    final last = normalizeDate(lastLoggedPrayerDay);
    final current = normalizeDate(currentPrayerDay);
    final diffDays = current.difference(last).inDays;
    return diffDays >= welcomeBackInactivityDays;
  }

  /// Maximum number of past prayer days (prior to today) that remain editable.
  static const int maxPastEditableDays = 6;

  /// Returns `true` when [selectedDay] is within today and the previous
  /// [maxPastEditableDays] (6) Fajr-to-Fajr prayer days relative to [todayPrayerDay].
  static bool isPrayerDayEditable({
    required DateTime selectedDay,
    required DateTime todayPrayerDay,
  }) {
    final selected = normalizeDate(selectedDay);
    final today = normalizeDate(todayPrayerDay);
    final diffDays = today.difference(selected).inDays;
    return diffDays >= 0 && diffDays <= maxPastEditableDays;
  }

  /// Returns the currently active obligatory prayer at [now] — i.e., the
  /// latest prayer whose start time has arrived (`!startTime.isAfter(now)`).
  /// Remains on that prayer until the next prayer's start time arrives.
  static ObligatoryPrayer? currentActivePrayer({
    required Map<ObligatoryPrayer, DateTime> startTimes,
    required DateTime now,
  }) {
    ObligatoryPrayer? active;
    for (final prayer in ObligatoryPrayer.values) {
      final start = startTimes[prayer];
      if (start != null && !start.isAfter(now)) {
        active = prayer;
      }
    }
    return active;
  }
}
