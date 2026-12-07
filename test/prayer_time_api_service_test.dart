import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_reminders/core/services/notification_service.dart';
import 'package:halal_reminders/core/services/prayer_time_api_service.dart';
import 'package:halal_reminders/core/services/prayer_whispers_data.dart';
import 'package:halal_reminders/core/utils/prayer_day_utils.dart';
import 'package:halal_reminders/data/local/app_database.dart';
import 'package:halal_reminders/features/journey/prophetic_habits_data.dart';

class _StubHttpAdapter implements HttpClientAdapter {
  _StubHttpAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  int callCount = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    callCount++;
    return handler(options);
  }
}

class _ScheduledCall {
  _ScheduledCall({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final String payload;
}

class _FakeNotificationScheduler implements NotificationScheduler {
  final List<_ScheduledCall> scheduled = [];
  int cancelAllCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String payload,
    PrayerToneMode toneMode = PrayerToneMode.chime,
  }) async {
    scheduled.add(
      _ScheduledCall(
        id: id,
        title: title,
        body: body,
        scheduledAt: scheduledAt,
        payload: payload,
      ),
    );
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    scheduled.clear();
  }

  @override
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required String payload,
    PrayerToneMode toneMode = PrayerToneMode.chime,
  }) async {}
}

Map<String, dynamic> _sampleAlAdhanPayload() => {
      'code': 200,
      'status': 'OK',
      'data': {
        'timings': {
          'Fajr': '05:12 (IST)',
          'Dhuhr': '12:08 (IST)',
          'Asr': '15:42 (IST)',
          'Maghrib': '17:44 (IST)',
          'Isha': '19:01 (IST)',
        },
        'meta': {
          'latitude': 13.0827,
          'longitude': 80.2707,
        },
      },
    };

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('parses AlAdhan response, detects Friday Jumuah, and caches in Drift', () async {
    final friday = DateTime(2026, 12, 4); // Friday
    final adapter = _StubHttpAdapter((options) {
      expect(options.queryParameters['school'], 1); // Hanafi default
      return ResponseBody.fromString(
        jsonEncode(_sampleAlAdhanPayload()),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://api.aladhan.com/v1'))
      ..httpClientAdapter = adapter;

    final service = PrayerTimeApiService(
      database: db,
      dio: dio,
      gpsLookup: () async => const LocationCoordinates(
        latitude: 13.0827,
        longitude: 80.2707,
        cityLabel: 'Chennai, India',
      ),
    );

    final first = await service.getPrayerTimesForDay(date: friday);
    expect(first.fromCache, isFalse);
    expect(first.isFridayJumah, isTrue);
    expect(first.asrSchool, 1);
    expect(first.fajr, DateTime(2026, 12, 4, 5, 12));
    expect(first.asr, DateTime(2026, 12, 4, 15, 42));
    expect(adapter.callCount, 1);

    // Second call hits Drift cache without calling Dio.
    final second = await service.getPrayerTimesForDay(date: friday);
    expect(second.fromCache, isTrue);
    expect(second.isFridayJumah, isTrue);
    expect(adapter.callCount, 1);
  });

  test('offline or missing location without cache surfaces manual city prompt error', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.aladhan.com/v1'))
      ..httpClientAdapter = _StubHttpAdapter((options) {
        throw DioException(
          requestOptions: options,
          message: 'No internet connection',
        );
      });

    final service = PrayerTimeApiService(
      database: db,
      dio: dio,
      gpsLookup: () async => null,
    );

    await expectLater(
      service.getPrayerTimesForDay(date: DateTime(2026, 12, 5)),
      throwsA(
        isA<PrayerTimeFetchException>().having(
          (e) => e.requiresManualCitySelection,
          'requiresManualCitySelection',
          isTrue,
        ),
      ),
    );

    // Even with a manual city, offline Dio failure surfaces clear fallback error.
    await expectLater(
      service.getPrayerTimesForDay(
        date: DateTime(2026, 12, 5),
        manualCity: 'Chennai',
        manualCountry: 'India',
      ),
      throwsA(
        isA<PrayerTimeFetchException>().having(
          (e) => e.requiresManualCitySelection,
          'requiresManualCitySelection',
          isTrue,
        ),
      ),
    );
  });

  test('NotificationService schedules Jumuah + 21:30 check-in and honors Exempt mute', () async {
    final scheduler = _FakeNotificationScheduler();
    final notificationService = NotificationService(scheduler: scheduler);
    final friday = DateTime(2026, 12, 4);
    final timings = PrayerTimeApiService.parseAlAdhanResponse(
      _sampleAlAdhanPayload(),
      date: friday,
    );

    // Paused during Women's Exempt Days.
    final pausedState = PrayerDayUtils.startExemptMute(
      DateTime(2026, 12, 4, 4, 0),
    );
    final scheduledWhilePaused =
        await notificationService.schedulePrayerDayNotifications(
      timings: timings,
      exemptState: pausedState,
      now: DateTime(2026, 12, 4, 4, 30),
    );
    expect(scheduledWhilePaused, isFalse);
    expect(scheduler.cancelAllCount, 1);
    expect(scheduler.scheduled, isEmpty);

    // Logging a prayer resumes notifications immediately.
    final resumedState = await notificationService.onPrayerLogged(
      currentState: pausedState,
      activeTimings: timings,
      now: DateTime(2026, 12, 4, 4, 30),
    );
    expect(resumedState.isExemptActive, isFalse);
    expect(scheduler.scheduled.length, 6); // 5 prayers + 21:30 check-in
    expect(
      scheduler.scheduled.any(
        (n) =>
            n.title == "Time for Jumu'ah" &&
            n.body ==
                PrayerWhispersCatalog.whisperFor(
                  ObligatoryPrayer.dhuhr,
                  prayerDay: friday,
                ) &&
            n.payload == '2026-12-04',
      ),
      isTrue,
    );
    expect(
      scheduler.scheduled.any(
        (n) =>
            n.title == 'Evening Prayer Check-in' &&
            n.scheduledAt == DateTime(2026, 12, 4, 21, 30) &&
            n.payload == 'quick-day:2026-12-04',
      ),
      isTrue,
    );
  });

  test('PropheticHabitsCatalog packs and daily 1-Sunnah notification work cleanly', () async {
    expect(PropheticHabitsCatalog.packs.length, 3);
    for (final pack in PropheticHabitsCatalog.packs) {
      expect(pack.habits.length, 9);
    }
    expect(PropheticHabitsCatalog.habits.length, 27);

    // Prioritizes currently Open Sunnah (unlocked, not yet performed).
    final openPick = PropheticHabitsCatalog.pickDailySunnah(
      unlockedIds: {'habit_duha'},
      performedIds: const {},
      now: DateTime(2026, 12, 7, 9, 0),
    );
    expect(openPick.id, 'habit_duha');

    // On Friday, recommends Surah Al-Kahf if nothing is Open and it is not performed.
    final fridayPick = PropheticHabitsCatalog.pickDailySunnah(
      unlockedIds: const {},
      performedIds: const {},
      now: DateTime(2026, 12, 4, 9, 0),
    );
    expect(fridayPick.id, 'habit_kahf');

    final scheduler = _FakeNotificationScheduler();
    final notificationService = NotificationService(scheduler: scheduler);

    // Paused during Exempt Days.
    final pausedState = PrayerDayUtils.startExemptMute(
      DateTime(2026, 12, 4, 8, 0),
    );
    final pausedResult = await notificationService.scheduleDailySunnahNotification(
      habitId: fridayPick.id,
      habitTitle: fridayPick.title,
      exemptState: pausedState,
      now: DateTime(2026, 12, 4, 9, 0),
    );
    expect(pausedResult, isFalse);
    expect(scheduler.scheduled, isEmpty);

    // Schedules 1 notification at 10:00 with sunnah:<id> payload.
    final scheduledResult =
        await notificationService.scheduleDailySunnahNotification(
      habitId: fridayPick.id,
      habitTitle: fridayPick.title,
      exemptState: const ExemptMuteState(isExemptActive: false),
      now: DateTime(2026, 12, 4, 9, 0),
    );
    expect(scheduledResult, isTrue);
    expect(scheduler.scheduled.length, 1);
    expect(scheduler.scheduled.single.payload, 'sunnah:habit_kahf');
    expect(
      NotificationService.parseSunnahIdFromPayload(
        scheduler.scheduled.single.payload,
      ),
      'habit_kahf',
    );
  });

  test('PrayerWhispersCatalog provides 30 monthly-cycling whispers per prayer', () {
    expect(PrayerWhispersCatalog.fajrWhispers.length, 30);
    expect(PrayerWhispersCatalog.dhuhrWhispers.length, 30);
    expect(PrayerWhispersCatalog.asrWhispers.length, 30);
    expect(PrayerWhispersCatalog.maghribWhispers.length, 30);
    expect(PrayerWhispersCatalog.ishaWhispers.length, 30);

    for (final prayer in ObligatoryPrayer.values) {
      final day1 = PrayerWhispersCatalog.whisperFor(
        prayer,
        prayerDay: DateTime(2026, 12, 1),
      );
      final day15 = PrayerWhispersCatalog.whisperFor(
        prayer,
        prayerDay: DateTime(2026, 12, 15),
      );
      final day31 = PrayerWhispersCatalog.whisperFor(
        prayer,
        prayerDay: DateTime(2026, 12, 31),
      );
      final nextMonthDay1 = PrayerWhispersCatalog.whisperFor(
        prayer,
        prayerDay: DateTime(2027, 1, 1),
      );
      expect(day1, isNot(day15));
      expect(day31, day1);
      expect(nextMonthDay1, day1);
    }
  });
}
