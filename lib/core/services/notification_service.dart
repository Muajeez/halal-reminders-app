/// Local notification scheduling for start-of-prayer alerts and evening
/// check-in, honoring Women's Exempt Days 1-week mute & resume-on-log.
library;

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../utils/prayer_day_utils.dart';
import 'prayer_time_api_service.dart';
import 'prayer_whispers_data.dart';

enum PrayerToneMode {
  chime,
  systemDefault,
  silent;

  String get label => switch (this) {
        PrayerToneMode.chime => 'Soft Noor Chime',
        PrayerToneMode.systemDefault => 'System Default',
        PrayerToneMode.silent => 'Vibrate Only',
      };

  static PrayerToneMode fromStorage(String? raw) {
    return PrayerToneMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => PrayerToneMode.chime,
    );
  }
}

/// Abstraction over platform notification scheduling for testability.
abstract interface class NotificationScheduler {
  Future<void> initialize();

  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String payload,
    PrayerToneMode toneMode = PrayerToneMode.chime,
  });

  Future<void> cancelAll();

  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required String payload,
    PrayerToneMode toneMode = PrayerToneMode.chime,
  });
}

/// Default `flutter_local_notifications` + `timezone` implementation.
class FlutterNotificationScheduler implements NotificationScheduler {
  FlutterNotificationScheduler([
    FlutterLocalNotificationsPlugin? plugin,
    this.onNotificationTap,
  ]) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  void Function(String? payload)? onNotificationTap;
  bool _initialized = false;
  String? _pendingLaunchPayload;
  bool _launchPayloadDispatched = false;

  static const _channelDescription =
      'Start-of-prayer alerts and evening check-in reminders.';

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      var tzName = await FlutterTimezone.getLocalTimezone();
      if (tzName == 'Asia/Calcutta') {
        tzName = 'Asia/Kolkata';
      }
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        onNotificationTap?.call(response.payload);
      },
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _pendingLaunchPayload = launchDetails?.notificationResponse?.payload;
      if (_pendingLaunchPayload != null &&
          onNotificationTap != null &&
          !_launchPayloadDispatched) {
        _launchPayloadDispatched = true;
        onNotificationTap!(_pendingLaunchPayload);
      }
    }

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    try {
      await androidImpl?.requestExactAlarmsPermission();
    } catch (_) {
      // Exact alarm prompt may be unsupported on older Android versions.
    }
    _initialized = true;
  }

  void setOnTapHandler(void Function(String? payload) handler) {
    onNotificationTap = handler;
    if (_pendingLaunchPayload != null && !_launchPayloadDispatched) {
      _launchPayloadDispatched = true;
      handler(_pendingLaunchPayload);
    }
  }

  NotificationDetails _detailsFor(PrayerToneMode toneMode) {
    final androidDetails = switch (toneMode) {
      PrayerToneMode.chime => const AndroidNotificationDetails(
          'halal_reminders_prayers_chime',
          'Prayer Reminders (Soft Chime)',
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound('noor_chime'),
          playSound: true,
        ),
      PrayerToneMode.systemDefault => const AndroidNotificationDetails(
          'halal_reminders_prayers_default',
          'Prayer Reminders (Default)',
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        ),
      PrayerToneMode.silent => const AndroidNotificationDetails(
          'halal_reminders_prayers_silent',
          'Prayer Reminders (Vibrate Only)',
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          playSound: false,
          enableVibration: true,
        ),
    };
    return NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String payload,
    PrayerToneMode toneMode = PrayerToneMode.chime,
  }) async {
    await initialize();
    final tzDateTime = tz.TZDateTime.from(scheduledAt, tz.local);
    final details = _detailsFor(toneMode);

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzDateTime,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    } on PlatformException {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzDateTime,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  @override
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required String payload,
    PrayerToneMode toneMode = PrayerToneMode.chime,
  }) async {
    await initialize();
    final details = _detailsFor(toneMode);
    await _plugin.show(id, title, body, details, payload: payload);
  }
}

/// Schedules Halal Reminders prayer and check-in notifications.
class NotificationService {
  NotificationService({NotificationScheduler? scheduler})
      : _scheduler = scheduler ?? FlutterNotificationScheduler();

  final NotificationScheduler _scheduler;

  static const int defaultEveningCheckInHour = 21;
  static const int defaultEveningCheckInMinute = 30;
  static const int defaultDailySunnahHour = 10;
  static const int defaultDailySunnahMinute = 0;
  static const String prayerNotificationBody = 'Prepare for your namaz.';

  static const int _eveningCheckInNotificationId = 900;
  static const int _dailySunnahNotificationId = 901;
  static const String quickDayPayloadPrefix = 'quick-day:';
  static const String sunnahPayloadPrefix = 'sunnah:';

  static String? parseQuickDayKeyFromPayload(String? payload) {
    if (payload == null || !payload.startsWith(quickDayPayloadPrefix)) {
      return null;
    }
    final key = payload.substring(quickDayPayloadPrefix.length).trim();
    return key.isEmpty ? null : key;
  }

  static String? parseSunnahIdFromPayload(String? payload) {
    if (payload == null || !payload.startsWith(sunnahPayloadPrefix)) {
      return null;
    }
    final id = payload.substring(sunnahPayloadPrefix.length).trim();
    return id.isEmpty ? null : id;
  }

  void setOnNotificationTap(void Function(String? payload) handler) {
    final scheduler = _scheduler;
    if (scheduler is FlutterNotificationScheduler) {
      scheduler.setOnTapHandler(handler);
    }
  }

  Future<void> initialize() => _scheduler.initialize();

  /// Schedules start-of-prayer notifications and the evening check-in for
  /// [timings]. Returns `false` and cancels all notifications when [exemptState]
  /// is currently paused (Women's 1-week Exempt Days mute).
  Future<bool> schedulePrayerDayNotifications({
    required PrayerTimeResolution timings,
    required ExemptMuteState exemptState,
    int eveningCheckInHour = defaultEveningCheckInHour,
    int eveningCheckInMinute = defaultEveningCheckInMinute,
    PrayerToneMode toneMode = PrayerToneMode.chime,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    if (PrayerDayUtils.isNotificationPaused(exemptState, currentTime)) {
      await _scheduler.cancelAll();
      return false;
    }
    await _scheduler.initialize();

    final prayerDay = DateTime.parse(timings.prayerDayKey);
    for (final prayer in ObligatoryPrayer.values) {
      final rawScheduledAt = timings.timeFor(prayer);
      final scheduledAt = rawScheduledAt.isAfter(currentTime)
          ? rawScheduledAt
          : rawScheduledAt.add(const Duration(days: 1));
      final scheduledDay =
          rawScheduledAt.isAfter(currentTime)
              ? prayerDay
              : prayerDay.add(const Duration(days: 1));
      final displayName = PrayerDayUtils.obligatoryPrayerDisplayName(
        prayer,
        prayerDay: scheduledDay,
      );
      await _scheduler.schedule(
        id: 100 + prayer.index,
        title: 'Time for $displayName',
        body: PrayerWhispersCatalog.whisperFor(
          prayer,
          prayerDay: scheduledDay,
        ),
        scheduledAt: scheduledAt,
        payload: PrayerDayUtils.formatPrayerDayKey(scheduledDay),
        toneMode: toneMode,
      );
    }

    final rawCheckInAt = DateTime(
      prayerDay.year,
      prayerDay.month,
      prayerDay.day,
      eveningCheckInHour,
      eveningCheckInMinute,
    );
    final checkInAt = rawCheckInAt.isAfter(currentTime)
        ? rawCheckInAt
        : rawCheckInAt.add(const Duration(days: 1));
    final checkInDayKey = PrayerDayUtils.formatPrayerDayKey(checkInAt);
    await _scheduler.schedule(
      id: _eveningCheckInNotificationId,
      title: 'Evening Prayer Check-in',
      body: "Take a moment to record today's prayers.",
      scheduledAt: checkInAt,
      payload: '$quickDayPayloadPrefix$checkInDayKey',
      toneMode: toneMode,
    );

    return true;
  }

  /// Schedules **one** daily Forgotten Sunnah reminder at [hour]:[minute]
  /// (or tomorrow at that time if today's slot has already passed).
  /// Returns `false` when [exemptState] is currently paused.
  Future<bool> scheduleDailySunnahNotification({
    required String habitId,
    required String habitTitle,
    required ExemptMuteState exemptState,
    int hour = defaultDailySunnahHour,
    int minute = defaultDailySunnahMinute,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    if (PrayerDayUtils.isNotificationPaused(exemptState, currentTime)) {
      return false;
    }
    await _scheduler.initialize();

    final todaySlot = DateTime(
      currentTime.year,
      currentTime.month,
      currentTime.day,
      hour,
      minute,
    );
    final scheduledAt = todaySlot.isAfter(currentTime)
        ? todaySlot
        : todaySlot.add(const Duration(days: 1));

    await _scheduler.schedule(
      id: _dailySunnahNotificationId,
      title: "Today's Forgotten Sunnah",
      body: '$habitTitle — tap to open and revive this Sunnah.',
      scheduledAt: scheduledAt,
      payload: '$sunnahPayloadPrefix$habitId',
    );
    return true;
  }

  /// Immediately resumes notifications when a prayer is logged during an
  /// active Exempt Day mute, and re-schedules [activeTimings] if provided.
  Future<ExemptMuteState> onPrayerLogged({
    required ExemptMuteState currentState,
    PrayerTimeResolution? activeTimings,
    DateTime? now,
  }) async {
    final nextState = PrayerDayUtils.onPrayerLoggedDuringExempt(currentState);
    if (activeTimings != null) {
      await schedulePrayerDayNotifications(
        timings: activeTimings,
        exemptState: nextState,
        now: now,
      );
    }
    return nextState;
  }

  Future<void> cancelAll() => _scheduler.cancelAll();

  Future<void> showTestNotification({
    PrayerToneMode toneMode = PrayerToneMode.chime,
    DateTime? now,
  }) async {
    final dayKey = PrayerDayUtils.formatPrayerDayKey(now ?? DateTime.now());
    await _scheduler.showNow(
      id: 999,
      title: 'Halal Reminders',
      body: 'Prayer notifications are enabled. Tap to log all 5 prayers.',
      payload: '$quickDayPayloadPrefix$dayKey',
      toneMode: toneMode,
    );
  }
}
