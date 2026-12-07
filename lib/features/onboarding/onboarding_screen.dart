/// 3-Card Onboarding, Quick Profile Setup (Brother/Sister + conditional Exempt
/// Days), and Location/Reminder Setup with manual city fallback.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/services/prayer_time_api_service.dart';
import '../../core/utils/prayer_day_utils.dart';
import '../../theme/noor_theme_barrel.dart';

enum _OnboardingStage { cards, profile, reminders }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController(
    text: 'Amina',
  );
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();

  _OnboardingStage _stage = _OnboardingStage.cards;
  int _cardIndex = 0;
  UserProfileType _profileType = UserProfileType.sister;
  bool _enableExemptDays = false;
  TimeOfDay _checkInTime = const TimeOfDay(hour: 21, minute: 30);
  bool _showManualCityInput = false;
  bool _isDetectingLocation = false;
  bool _locationDetectedOk = false;
  String? _locationStatus;
  bool _isFinishing = false;

  static const _introCards = [
    (
      overline: '01 · DAILY CHECK-IN',
      title: 'Track prayers gently',
      body:
          'Log your 5 daily prayers on a Fajr-to-Fajr day. Earn integer-tenth Noor Points with Friday Jumu\'ah and daily completion bonuses.',
    ),
    (
      overline: '02 · CONSISTENCY & TITLES',
      title: 'Medals & Jamaat Titles',
      body:
          'Build a 7-day completed prayer cadence to earn permanent Effort Points, consistency medals, and Brother Jamaat titles.',
    ),
    (
      overline: '03 · YOUR CHOICE',
      title: 'Unlock Sahaba Cards',
      body:
          'Spend 1 Effort Point to unlock any Sahaba Card you choose, starting with Abu Bakr and Umar, and explore their stories.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding({required bool requestNotifications}) async {
    if (_isFinishing) return;
    setState(() => _isFinishing = true);

    final settingsRepo = ref.read(settingsRepositoryProvider);
    await settingsRepo.updateProfilePreferences(
      profileType: _profileType,
      asrSchool: PrayerTimeApiService.defaultHanafiSchool,
    );

    if (_profileType == UserProfileType.sister && _enableExemptDays) {
      await settingsRepo.enableExemptMute();
    }

    final displayName = _nameController.text.trim();
    if (displayName.isNotEmpty) {
      ref.read(displayNameProvider.notifier).state = displayName;
    }
    ref.read(eveningCheckInTimeProvider.notifier).state = _checkInTime;

    final city = _cityController.text.trim();
    final country = _countryController.text.trim();
    if (city.isNotEmpty) {
      ref.read(manualCityProvider.notifier).state = (
        city: city,
        country: country.isEmpty ? null : country,
      );
    }

    if (requestNotifications) {
      try {
        await ref.read(notificationServiceProvider).initialize();
      } catch (_) {
        // Setup still completes if notification permission is unavailable.
      }
    }

    await ref.read(appPreferencesServiceProvider).update(
          (current) => current.copyWith(
            onboardingCompleted: true,
            displayName: displayName.isNotEmpty ? displayName : null,
            manualCity: city.isNotEmpty ? city : null,
            manualCountry: country.isNotEmpty ? country : null,
            eveningCheckInHour: _checkInTime.hour,
            eveningCheckInMinute: _checkInTime.minute,
          ),
        );

    if (!mounted) return;
    ref.read(onboardingCompletedProvider.notifier).state = true;
  }

  Future<void> _detectLocationOrFallback() async {
    if (_isDetectingLocation) return;
    setState(() {
      _isDetectingLocation = true;
      _locationDetectedOk = false;
      _locationStatus = 'Detecting your location and prayer times...';
    });
    try {
      final manualCity = _cityController.text.trim();
      final manualCountry = _countryController.text.trim();
      final res = await ref
          .read(prayerRepositoryProvider)
          .loadTimingsForDay(
            date: DateTime.now(),
            manualCity: manualCity.isEmpty ? null : manualCity,
            manualCountry: manualCountry.isEmpty ? null : manualCountry,
          )
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      final detectedLabel = res.cityLabel?.trim();
      final locationText = (detectedLabel != null && detectedLabel.isNotEmpty)
          ? detectedLabel
          : (manualCity.isNotEmpty
              ? manualCity
              : '${res.latitude.toStringAsFixed(2)}, ${res.longitude.toStringAsFixed(2)}');
      setState(() {
        _isDetectingLocation = false;
        _locationDetectedOk = true;
        _locationStatus = 'Location detected: $locationText · Prayer times ready';
        _showManualCityInput = false;
      });
    } on PrayerTimeFetchException catch (e) {
      if (!mounted) return;
      setState(() {
        _isDetectingLocation = false;
        _locationDetectedOk = false;
        _showManualCityInput = e.requiresManualCitySelection;
        _locationStatus = e.message;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _isDetectingLocation = false;
        _locationDetectedOk = false;
        _showManualCityInput = true;
        _locationStatus =
            'Location lookup timed out. Please enter your city manually.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDetectingLocation = false;
        _locationDetectedOk = false;
        _showManualCityInput = true;
        _locationStatus =
            'Could not detect location. Please enter your city manually.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: NoorSpacing.cardPadding,
          child: switch (_stage) {
            _OnboardingStage.cards => _buildCardsStage(),
            _OnboardingStage.profile => _buildProfileStage(),
            _OnboardingStage.reminders => _buildRemindersStage(),
          },
        ),
      ),
    );
  }

  Widget _buildCardsStage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('HALAL REMINDERS', style: NoorTypography.labelOverline),
        const SizedBox(height: NoorSpacing.s12),
        Text('Begin where you are.', style: NoorTypography.headingHero),
        const SizedBox(height: NoorSpacing.s4),
        Text(
          'A personal journey through your daily prayers.',
          style: NoorTypography.bodySmall,
        ),
        const SizedBox(height: NoorSpacing.s20),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _introCards.length,
            onPageChanged: (index) => setState(() => _cardIndex = index),
            itemBuilder: (context, index) {
              final card = _introCards[index];
              return Container(
                padding: NoorSpacing.cardPadding,
                decoration: BoxDecoration(
                  borderRadius: NoorRadii.card,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      card.overline,
                      style: NoorTypography.labelOverline.copyWith(
                        color: NoorColors.accentSubtle,
                      ),
                    ),
                    const SizedBox(height: NoorSpacing.s12),
                    Text(
                      card.title,
                      style: NoorTypography.headingHero.copyWith(
                        color: NoorColors.textInverse,
                      ),
                    ),
                    const SizedBox(height: NoorSpacing.s12),
                    Text(
                      card.body,
                      style: NoorTypography.bodyStory.copyWith(
                        color: NoorColors.textInverseMuted,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: NoorSpacing.s16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _introCards.length; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: NoorSpacing.s4),
                width: i == _cardIndex ? NoorSpacing.s20 : NoorSpacing.s8,
                height: NoorSpacing.s8,
                decoration: BoxDecoration(
                  color: i == _cardIndex
                      ? NoorColors.accentPrimary
                      : NoorColors.borderSubtle,
                  borderRadius: NoorRadii.pill,
                ),
              ),
          ],
        ),
        const SizedBox(height: NoorSpacing.s20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (_cardIndex < _introCards.length - 1) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                );
              } else {
                setState(() => _stage = _OnboardingStage.profile);
              }
            },
            style: ElevatedButton.styleFrom(
              shape: const RoundedRectangleBorder(borderRadius: NoorRadii.pill),
            ),
            child: Text(
              _cardIndex < _introCards.length - 1
                  ? 'Next'
                  : 'Continue as guest →',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileStage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: NoorRadii.control,
          onTap: () => setState(() => _stage = _OnboardingStage.cards),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: NoorSpacing.s12,
              horizontal: NoorSpacing.s4,
            ),
            child: Text(
              '‹ Back  /  HALAL REMINDERS',
              style: NoorTypography.labelOverline.copyWith(
                color: NoorColors.accentPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: NoorSpacing.s8),
        Text('A little about you', style: NoorTypography.headingHero),
        const SizedBox(height: NoorSpacing.s4),
        Text('Quick setup · 1 of 2', style: NoorTypography.bodySmall),
        const SizedBox(height: NoorSpacing.s24),
        Text('Display name', style: NoorTypography.labelPrayer),
        const SizedBox(height: NoorSpacing.s8),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(hintText: 'Your name'),
        ),
        const SizedBox(height: NoorSpacing.s20),
        Text('Profile type', style: NoorTypography.labelPrayer),
        const SizedBox(height: NoorSpacing.s8),
        Row(
          children: [
            Expanded(
              child: _ProfileTypeTile(
                label: 'Brother',
                selected: _profileType == UserProfileType.brother,
                onTap: () => setState(() {
                  _profileType = UserProfileType.brother;
                  _enableExemptDays = false;
                }),
              ),
            ),
            const SizedBox(width: NoorSpacing.s12),
            Expanded(
              child: _ProfileTypeTile(
                label: 'Sister',
                selected: _profileType == UserProfileType.sister,
                onTap: () => setState(() {
                  _profileType = UserProfileType.sister;
                }),
              ),
            ),
          ],
        ),
        if (_profileType == UserProfileType.sister) ...[
          const SizedBox(height: NoorSpacing.s16),
          Card(
            child: SwitchListTile(
              value: _enableExemptDays,
              onChanged: (v) => setState(() => _enableExemptDays = v),
              activeThumbColor: NoorColors.accentPrimary,
              title: Text('Exempt Days mode', style: NoorTypography.labelPrayer),
              subtitle: Text(
                '1-week gentle mute; resumes automatically when you log a prayer.',
                style: NoorTypography.bodySmall,
              ),
            ),
          ),
        ],
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => setState(() => _stage = _OnboardingStage.reminders),
            style: ElevatedButton.styleFrom(
              shape: const RoundedRectangleBorder(borderRadius: NoorRadii.pill),
            ),
            child: const Text('Continue →'),
          ),
        ),
      ],
    );
  }

  Widget _buildRemindersStage() {
    final formattedTime = _checkInTime.format(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: NoorRadii.control,
            onTap: () => setState(() => _stage = _OnboardingStage.profile),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: NoorSpacing.s12,
                horizontal: NoorSpacing.s4,
              ),
              child: Text(
                '‹ Back  /  HALAL REMINDERS',
                style: NoorTypography.labelOverline.copyWith(
                  color: NoorColors.accentPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: NoorSpacing.s8),
          Text('A reminder, if helpful', style: NoorTypography.headingHero),
          const SizedBox(height: NoorSpacing.s4),
          Text('Quick setup · 2 of 2', style: NoorTypography.bodySmall),
          const SizedBox(height: NoorSpacing.s16),
          Container(
            width: double.infinity,
            padding: NoorSpacing.cardPadding,
            decoration: BoxDecoration(
              borderRadius: NoorRadii.card,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prayer Check-in',
                  style: NoorTypography.labelPrayer.copyWith(
                    color: NoorColors.textInverse,
                  ),
                ),
                const SizedBox(height: NoorSpacing.s8),
                Text(
                  'A gentle reminder to record your prayers, only if something remains unlogged.',
                  style: NoorTypography.bodySmall.copyWith(
                    color: NoorColors.textInverseMuted,
                  ),
                ),
                const SizedBox(height: NoorSpacing.s12),
                InkWell(
                  borderRadius: NoorRadii.control,
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _checkInTime,
                    );
                    if (picked != null) {
                      setState(() => _checkInTime = picked);
                    }
                  },
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: NoorSpacing.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: NoorSpacing.s8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Evening check-in time',
                          style: NoorTypography.bodySmall.copyWith(
                            color: NoorColors.textInverse,
                          ),
                        ),
                        Text(
                          '$formattedTime  ›',
                          style: NoorTypography.bodySmall.copyWith(
                            color: NoorColors.textInverse,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: NoorSpacing.s12),
          Card(
            child: Padding(
              padding: NoorSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Location for prayer times', style: NoorTypography.labelPrayer),
                  const SizedBox(height: NoorSpacing.s8),
                  Text(
                    _locationStatus ??
                        'Uses GPS by default (Hanafi Asr), or enter a city manually.',
                    style: NoorTypography.bodySmall.copyWith(
                      color: _locationStatus == null
                          ? NoorColors.textSecondary
                          : _locationDetectedOk
                              ? NoorColors.statusSuccess
                              : _isDetectingLocation
                                  ? NoorColors.textSecondary
                                  : NoorColors.statusError,
                    ),
                  ),
                  const SizedBox(height: NoorSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isDetectingLocation
                              ? null
                              : _detectLocationOrFallback,
                          child: _isDetectingLocation
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    SizedBox(width: NoorSpacing.s8),
                                    Text('Detecting...'),
                                  ],
                                )
                              : const Text('Detect location'),
                        ),
                      ),
                      const SizedBox(width: NoorSpacing.s8),
                      TextButton(
                        onPressed: () => setState(
                          () => _showManualCityInput = !_showManualCityInput,
                        ),
                        child: const Text('Enter city'),
                      ),
                    ],
                  ),
                  if (_showManualCityInput) ...[
                    const SizedBox(height: NoorSpacing.s12),
                    TextField(
                      controller: _cityController,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        hintText: 'e.g. Chennai',
                      ),
                    ),
                    const SizedBox(height: NoorSpacing.s8),
                    TextField(
                      controller: _countryController,
                      decoration: const InputDecoration(
                        labelText: 'Country (optional)',
                        hintText: 'e.g. India',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: NoorSpacing.s12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isFinishing
                  ? null
                  : () => _finishOnboarding(requestNotifications: true),
              style: ElevatedButton.styleFrom(
                shape: const RoundedRectangleBorder(
                  borderRadius: NoorRadii.pill,
                ),
              ),
              child: const Text('Enable reminder & finish'),
            ),
          ),
          const SizedBox(height: NoorSpacing.s8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _isFinishing
                  ? null
                  : () => _finishOnboarding(requestNotifications: false),
              style: OutlinedButton.styleFrom(
                shape: const RoundedRectangleBorder(
                  borderRadius: NoorRadii.pill,
                ),
              ),
              child: const Text('Not now — continue'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTypeTile extends StatelessWidget {
  const _ProfileTypeTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: NoorRadii.control,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: NoorSpacing.controlPadding,
        decoration: BoxDecoration(
          color: NoorColors.surfaceCard,
          borderRadius: NoorRadii.control,
          border: Border.all(
            color: selected ? NoorColors.accentPrimary : NoorColors.borderSubtle,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 20,
              color: selected ? NoorColors.accentPrimary : NoorColors.textMuted,
            ),
            const SizedBox(width: NoorSpacing.s8),
            Text(label, style: NoorTypography.labelPrayer),
          ],
        ),
      ),
    );
  }
}
