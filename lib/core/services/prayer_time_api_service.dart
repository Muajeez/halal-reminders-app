/// AlAdhan prayer time API service with GPS-first resolution, manual city
/// fallback, Hanafi default (`school = 1`), and Drift caching.
library;

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/local/app_database.dart';
import '../utils/prayer_day_utils.dart';

/// Geographic coordinates with an optional city label.
class LocationCoordinates {
  const LocationCoordinates({
    required this.latitude,
    required this.longitude,
    this.cityLabel,
  });

  final double latitude;
  final double longitude;
  final String? cityLabel;
}

/// Resolved daily prayer times with Jumu'ah and cache metadata.
class PrayerTimeResolution {
  const PrayerTimeResolution({
    required this.prayerDayKey,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.isFridayJumah,
    required this.asrSchool,
    required this.fromCache,
    required this.latitude,
    required this.longitude,
    this.cityLabel,
  });

  final String prayerDayKey;
  final DateTime fajr;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final bool isFridayJumah;
  final int asrSchool;
  final bool fromCache;
  final double latitude;
  final double longitude;
  final String? cityLabel;

  DateTime timeFor(ObligatoryPrayer prayer) {
    return switch (prayer) {
      ObligatoryPrayer.fajr => fajr,
      ObligatoryPrayer.dhuhr => dhuhr,
      ObligatoryPrayer.asr => asr,
      ObligatoryPrayer.maghrib => maghrib,
      ObligatoryPrayer.isha => isha,
    };
  }
}

/// Surfaced when prayer times cannot be loaded from cache or AlAdhan.
class PrayerTimeFetchException implements Exception {
  const PrayerTimeFetchException({
    required this.message,
    this.requiresManualCitySelection = true,
  });

  final String message;
  final bool requiresManualCitySelection;

  @override
  String toString() => 'PrayerTimeFetchException($message)';
}

typedef GpsLocationLookup = Future<LocationCoordinates?> Function();

/// Fetches daily prayer times from AlAdhan and caches them in Drift.
class PrayerTimeApiService {
  PrayerTimeApiService({
    required AppDatabase database,
    Dio? dio,
    GpsLocationLookup? gpsLookup,
  })  : _db = database,
        _dio = dio ?? Dio(BaseOptions(baseUrl: 'https://api.aladhan.com/v1')),
        _gpsLookup = gpsLookup ?? _defaultGpsLookup;

  final AppDatabase _db;
  final Dio _dio;
  final GpsLocationLookup _gpsLookup;

  /// Default Asr juristic school (`1` = Hanafi).
  static const int defaultHanafiSchool = 1;

  /// Resolves prayer times for [date], preferring local Drift cache unless
  /// [forceRefresh] is `true`, then GPS, then manual city fallback.
  Future<PrayerTimeResolution> getPrayerTimesForDay({
    required DateTime date,
    int asrSchool = defaultHanafiSchool,
    String? manualCity,
    String? manualCountry,
    bool forceRefresh = false,
  }) async {
    final normalizedDay = PrayerDayUtils.normalizeDate(date);
    final dayKey = PrayerDayUtils.formatPrayerDayKey(normalizedDay);
    final isFriday = PrayerDayUtils.isFridayPrayerDay(normalizedDay);

    if (!forceRefresh) {
      final cached = await (_db.select(_db.cachedPrayerTimes)
            ..where(
              (t) =>
                  t.prayerDayKey.equals(dayKey) & t.asrSchool.equals(asrSchool),
            ))
          .getSingleOrNull();
      if (cached != null) {
        return PrayerTimeResolution(
          prayerDayKey: cached.prayerDayKey,
          fajr: cached.fajrTime,
          dhuhr: cached.dhuhrTime,
          asr: cached.asrTime,
          maghrib: cached.maghribTime,
          isha: cached.ishaTime,
          isFridayJumah: isFriday,
          asrSchool: cached.asrSchool,
          fromCache: true,
          latitude: cached.latitude,
          longitude: cached.longitude,
        );
      }
    }

    final formattedDate =
        '${normalizedDay.day.toString().padLeft(2, '0')}-'
        '${normalizedDay.month.toString().padLeft(2, '0')}-'
        '${normalizedDay.year}';

    try {
      LocationCoordinates? coords;
      try {
        coords = await _gpsLookup();
      } catch (_) {
        coords = null;
      }

      Response<Map<String, dynamic>> response;
      String? cityLabel = coords?.cityLabel;

      if (coords != null) {
        response = await _dio.get<Map<String, dynamic>>(
          '/timings/$formattedDate',
          queryParameters: {
            'latitude': coords.latitude,
            'longitude': coords.longitude,
            'school': asrSchool,
          },
        );
      } else if (manualCity != null && manualCity.trim().isNotEmpty) {
        cityLabel = manualCountry != null && manualCountry.trim().isNotEmpty
            ? '${manualCity.trim()}, ${manualCountry.trim()}'
            : manualCity.trim();
        response = await _dio.get<Map<String, dynamic>>(
          '/timingsByCity/$formattedDate',
          queryParameters: {
            'city': manualCity.trim(),
            if (manualCountry != null && manualCountry.trim().isNotEmpty)
              'country': manualCountry.trim(),
            'school': asrSchool,
          },
        );
      } else {
        throw const PrayerTimeFetchException(
          message:
              'Location unavailable. Please select your city manually to load prayer times.',
          requiresManualCitySelection: true,
        );
      }

      final payload = response.data;
      if (payload == null) {
        throw const PrayerTimeFetchException(
          message: 'Empty response from prayer time service. Select a city.',
          requiresManualCitySelection: true,
        );
      }

      final parsed = parseAlAdhanResponse(
        payload,
        date: normalizedDay,
        asrSchool: asrSchool,
        fallbackCoords: coords,
        cityLabel: cityLabel,
      );

      await _db.into(_db.cachedPrayerTimes).insertOnConflictUpdate(
            CachedPrayerTimesCompanion.insert(
              prayerDayKey: parsed.prayerDayKey,
              asrSchool: Value(parsed.asrSchool),
              latitude: parsed.latitude,
              longitude: parsed.longitude,
              fajrTime: parsed.fajr,
              dhuhrTime: parsed.dhuhr,
              asrTime: parsed.asr,
              maghribTime: parsed.maghrib,
              ishaTime: parsed.isha,
            ),
          );

      return parsed;
    } on PrayerTimeFetchException {
      rethrow;
    } on DioException catch (e) {
      throw PrayerTimeFetchException(
        message:
            'Unable to reach prayer time service (${e.message ?? 'offline'}). Please select a city or retry when online.',
        requiresManualCitySelection: true,
      );
    } catch (e) {
      throw PrayerTimeFetchException(
        message: 'Failed to load prayer times: $e',
        requiresManualCitySelection: true,
      );
    }
  }

  /// Parses an AlAdhan `/timings` or `/timingsByCity` JSON response into a
  /// [PrayerTimeResolution].
  static PrayerTimeResolution parseAlAdhanResponse(
    Map<String, dynamic> payload, {
    required DateTime date,
    int asrSchool = defaultHanafiSchool,
    LocationCoordinates? fallbackCoords,
    String? cityLabel,
  }) {
    final normalizedDay = PrayerDayUtils.normalizeDate(date);
    final data = payload['data'] as Map<String, dynamic>?;
    final timings = data?['timings'] as Map<String, dynamic>?;
    if (timings == null) {
      throw const PrayerTimeFetchException(
        message: 'Invalid prayer times payload from AlAdhan.',
        requiresManualCitySelection: true,
      );
    }

    final meta = data?['meta'] as Map<String, dynamic>?;
    final lat = (meta?['latitude'] as num?)?.toDouble() ??
        fallbackCoords?.latitude ??
        0.0;
    final lng = (meta?['longitude'] as num?)?.toDouble() ??
        fallbackCoords?.longitude ??
        0.0;

    return PrayerTimeResolution(
      prayerDayKey: PrayerDayUtils.formatPrayerDayKey(normalizedDay),
      fajr: _parseClockTime(normalizedDay, timings['Fajr'] as String?),
      dhuhr: _parseClockTime(normalizedDay, timings['Dhuhr'] as String?),
      asr: _parseClockTime(normalizedDay, timings['Asr'] as String?),
      maghrib: _parseClockTime(normalizedDay, timings['Maghrib'] as String?),
      isha: _parseClockTime(normalizedDay, timings['Isha'] as String?),
      isFridayJumah: PrayerDayUtils.isFridayPrayerDay(normalizedDay),
      asrSchool: asrSchool,
      fromCache: false,
      latitude: lat,
      longitude: lng,
      cityLabel: cityLabel,
    );
  }

  static DateTime _parseClockTime(DateTime date, String? raw) {
    if (raw == null) {
      throw const PrayerTimeFetchException(
        message: 'Missing prayer time field in AlAdhan response.',
        requiresManualCitySelection: true,
      );
    }
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw);
    if (match == null) {
      throw PrayerTimeFetchException(
        message: 'Unrecognized prayer time format: $raw',
        requiresManualCitySelection: true,
      );
    }
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  static Future<LocationCoordinates?> _defaultGpsLookup() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 8),
      ),
    );

    String? cityLabel;
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = [p.locality, p.country]
            .where((s) => s != null && s.trim().isNotEmpty)
            .cast<String>()
            .toList();
        if (parts.isNotEmpty) {
          cityLabel = parts.join(', ');
        }
      }
    } catch (_) {
      cityLabel = null;
    }

    return LocationCoordinates(
      latitude: position.latitude,
      longitude: position.longitude,
      cityLabel: cityLabel,
    );
  }
}
