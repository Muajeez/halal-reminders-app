/// Fast, non-blocking Splash initialization view styled with NoorTheme.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/services/notification_service.dart';
import '../../theme/noor_theme_barrel.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key, this.autoAdvanceDelay = const Duration(milliseconds: 250)});

  final Duration autoAdvanceDelay;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrapLocalOnly();
  }

  Future<void> _bootstrapLocalOnly() async {
    // Fast local-only initialization: never blocks on network calls.
    await ref.read(appDatabaseProvider).ensureProfile();
    final prefs = await ref.read(appPreferencesServiceProvider).load();
    if (!mounted) return;

    if (prefs.displayName != null && prefs.displayName!.trim().isNotEmpty) {
      ref.read(displayNameProvider.notifier).state = prefs.displayName!.trim();
    }
    if (prefs.manualCity != null && prefs.manualCity!.trim().isNotEmpty) {
      ref.read(manualCityProvider.notifier).state = (
        city: prefs.manualCity!.trim(),
        country: prefs.manualCountry,
      );
    }
    if (prefs.eveningCheckInHour != null && prefs.eveningCheckInMinute != null) {
      ref.read(eveningCheckInTimeProvider.notifier).state = TimeOfDay(
        hour: prefs.eveningCheckInHour!,
        minute: prefs.eveningCheckInMinute!,
      );
    }
    if (prefs.tahajjudEnabled != null) {
      ref.read(tahajjudEnabledProvider.notifier).state = prefs.tahajjudEnabled!;
    }
    if (prefs.prayerToneMode != null) {
      ref.read(prayerToneProvider.notifier).state =
          PrayerToneMode.fromStorage(prefs.prayerToneMode);
    }

    if (prefs.onboardingCompleted) {
      ref.read(onboardingCompletedProvider.notifier).state = true;
      ref.read(splashCompletedProvider.notifier).state = true;
      return;
    }

    await Future<void>.delayed(widget.autoAdvanceDelay);
    if (!mounted) return;
    ref.read(splashCompletedProvider.notifier).state = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: NoorSpacing.cardPadding,
            child: Container(
              width: double.infinity,
              padding: NoorSpacing.cardPadding,
              decoration: BoxDecoration(
                borderRadius: NoorRadii.cardLarge,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    NoorColors.neutral01,
                    NoorColors.neutral06,
                    NoorColors.neutral02,
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HALAL REMINDERS',
                    style: NoorTypography.labelOverline.copyWith(
                      color: NoorColors.textInverseMuted,
                    ),
                  ),
                  const SizedBox(height: NoorSpacing.s12),
                  Text(
                    'Begin where you are.',
                    style: NoorTypography.headingHero.copyWith(
                      color: NoorColors.textInverse,
                    ),
                  ),
                  const SizedBox(height: NoorSpacing.s8),
                  Text(
                    'A personal journey through your daily prayers.',
                    style: NoorTypography.bodySmall.copyWith(
                      color: NoorColors.textInverseMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
