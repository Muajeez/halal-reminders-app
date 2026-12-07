/// Home Screen with Salam greeting, Noor Journey hero card, 7-day strip,
/// inline prayer check-in (Fajr-to-Fajr, Jumu'ah, Witr, Tahajjud), manual city
/// fallback prompt, and 2-day Welcome Back state.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/services/prayer_time_api_service.dart';
import '../../core/utils/prayer_day_utils.dart';
import '../../core/widgets/city_search_sheet.dart';
import '../../data/local/app_database.dart';
import '../../theme/noor_custom_painters.dart';
import '../../theme/noor_theme_barrel.dart';
import '../journey/prophetic_habits_data.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.initialPrayerDay});

  final DateTime? initialPrayerDay;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late DateTime _todayPrayerDay;
  late DateTime _selectedDay;
  Map<ObligatoryPrayer, PrayerLogStatus> _logs = {
    for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.missed,
  };
  Set<ExtraPrayer> _extras = {};
  Map<String, PrayerDayLog> _weekLogs = {};

  int _completedDays = 0;
  bool _isSisterProfile = true;
  bool _isGuestProfile = true;
  Set<String> _unlockedSunnahIds = {};
  Set<String> _performedSunnahIds = {};
  ({String prayerName, String statusLabel})? _lastLoggedFeedback;

  PrayerTimeResolution? _timings;
  bool _requiresManualCity = false;
  String? _cityErrorMessage;
  bool _showWelcomeBack = false;
  bool _celebrationActive = false;
  bool _authBusy = false;

  ObligatoryPrayer? _expandedPrayer;

  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _todayPrayerDay = PrayerDayUtils.normalizeDate(
      widget.initialPrayerDay ?? DateTime.now(),
    );
    _selectedDay = _todayPrayerDay;
    _loadDashboard();
  }

  @override
  void dispose() {
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboard() async {
    await _loadLogsAndJourney();
    await _loadTimings();
  }

  Future<void> _scheduleTodayNotifications(PrayerTimeResolution res) async {
    try {
      final profile = await ref.read(settingsRepositoryProvider).getProfile();
      if (!mounted) return;
      final checkIn = ref.read(eveningCheckInTimeProvider);
      final exemptState = ExemptMuteState(
        isExemptActive: profile.isExemptActive,
        mutedAt: profile.exemptMutedAt,
        pauseUntil: profile.exemptPauseUntil,
        repromptAt: profile.exemptRepromptAt,
      );
      final notificationService = ref.read(notificationServiceProvider);
      await notificationService.schedulePrayerDayNotifications(
        timings: res,
        exemptState: exemptState,
        eveningCheckInHour: checkIn.hour,
        eveningCheckInMinute: checkIn.minute,
        toneMode: ref.read(prayerToneProvider),
      );
      final dailyHabit = PropheticHabitsCatalog.pickDailySunnah(
        unlockedIds: _unlockedSunnahIds,
        performedIds: _performedSunnahIds,
        now: DateTime.now(),
      );
      await notificationService.scheduleDailySunnahNotification(
        habitId: dailyHabit.id,
        habitTitle: dailyHabit.title,
        exemptState: exemptState,
      );
    } catch (_) {
      // Ignore in test/headless environments without notification channels.
    }
  }

  Future<void> _loadLogsAndJourney() async {
    final prayerRepo = ref.read(prayerRepositoryProvider);
    final journeyRepo = ref.read(journeyRepositoryProvider);
    final settingsRepo = ref.read(settingsRepositoryProvider);

    final dayLog = await prayerRepo.getLogForDay(_selectedDay);
    final journey = await journeyRepo.getJourneySummary();
    final profile = await settingsRepo.getProfile();
    final welcomeBack = await settingsRepo.shouldShowWelcomeBack(
      currentPrayerDay: _selectedDay,
    );

    final weekMap = <String, PrayerDayLog>{};
    for (var i = 0; i < 7; i++) {
      final d = _todayPrayerDay.subtract(Duration(days: 6 - i));
      final log = await prayerRepo.getLogForDay(d);
      if (log != null) {
        weekMap[log.prayerDayKey] = log;
      }
    }

      final prefs = await ref.read(appPreferencesServiceProvider).load();

      if (!mounted) return;
      setState(() {
        _logs = _logsFromRow(dayLog);
        _extras = _extrasFromRow(dayLog);
        _weekLogs = weekMap;
        _completedDays = journey.completedDays;
        _unlockedSunnahIds = prefs.unlockedSunnahIds.toSet();
        _performedSunnahIds = prefs.performedSunnahIds.toSet();
        _isSisterProfile =
            profile.profileType == UserProfileType.sister.name;
        _isGuestProfile = profile.isGuest;
        _showWelcomeBack = welcomeBack;
      });
  }

  Future<void> _loadTimings({
    String? manualCity,
    String? manualCountry,
  }) async {
    final savedCity = ref.read(manualCityProvider);
    try {
      final res = await ref.read(prayerRepositoryProvider).loadTimingsForDay(
            date: _selectedDay,
            manualCity: manualCity ?? savedCity?.city,
            manualCountry: manualCountry ?? savedCity?.country,
          );
      if (!mounted) return;
      final resolvedToday = widget.initialPrayerDay == null
          ? PrayerDayUtils.resolvePrayerDay(DateTime.now(), res.fajr)
          : _todayPrayerDay;
      final wasOnToday = PrayerDayUtils.formatPrayerDayKey(_selectedDay) ==
          PrayerDayUtils.formatPrayerDayKey(_todayPrayerDay);
      final dayChanged = wasOnToday && resolvedToday != _selectedDay;
      setState(() {
        _timings = res;
        _todayPrayerDay = resolvedToday;
        if (wasOnToday) {
          _selectedDay = resolvedToday;
        }
        _requiresManualCity = false;
        _cityErrorMessage = null;
      });
      if (dayChanged) {
        await _loadLogsAndJourney();
      }
      if (wasOnToday) {
        unawaited(_scheduleTodayNotifications(res));
      }
    } on PrayerTimeFetchException catch (e) {
      if (!mounted) return;
      setState(() {
        _requiresManualCity = e.requiresManualCitySelection;
        _cityErrorMessage = e.message;
      });
    }
  }

  Map<ObligatoryPrayer, PrayerLogStatus> _logsFromRow(PrayerDayLog? row) {
    if (row == null) {
      return {for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.missed};
    }
    PrayerLogStatus parse(String raw) => PrayerLogStatus.values.firstWhere(
          (s) => s.name == raw,
          orElse: () => PrayerLogStatus.missed,
        );
    return {
      ObligatoryPrayer.fajr: parse(row.fajrStatus),
      ObligatoryPrayer.dhuhr: parse(row.dhuhrStatus),
      ObligatoryPrayer.asr: parse(row.asrStatus),
      ObligatoryPrayer.maghrib: parse(row.maghribStatus),
      ObligatoryPrayer.isha: parse(row.ishaStatus),
    };
  }

  Set<ExtraPrayer> _extrasFromRow(PrayerDayLog? row) {
    if (row == null) return {};
    return {
      if (row.witrLogged) ExtraPrayer.witr,
      if (row.tahajjudLogged) ExtraPrayer.tahajjud,
      if (row.sunnahLogged) ExtraPrayer.sunnahOrNawafil,
    };
  }

  bool get _isSelectedDayEditable => PrayerDayUtils.isPrayerDayEditable(
        selectedDay: _selectedDay,
        todayPrayerDay: _todayPrayerDay,
      );

  void _openInlineEditor(ObligatoryPrayer prayer) {
    if (!_isSelectedDayEditable) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Editing is limited to today and the last 6 days.'),
          ),
        );
      return;
    }
    setState(() {
      _expandedPrayer = _expandedPrayer == prayer ? null : prayer;
    });
  }

  Future<void> _selectPrayerStatus(
    ObligatoryPrayer prayer,
    PrayerLogStatus status,
  ) async {
    if (!_isSelectedDayEditable) return;
    final wasCompletedBefore = _logs.values.every(
      (s) => s != PrayerLogStatus.missed,
    );
    final updatedLogs = Map<ObligatoryPrayer, PrayerLogStatus>.from(_logs)
      ..[prayer] = status;

    final savedLog = await ref.read(prayerRepositoryProvider).logPrayerDay(
          prayerDay: _selectedDay,
          obligatoryLogs: updatedLogs,
          extraPrayers: _extras,
          activeTimings: _timings,
        );

    final prayerName = PrayerDayUtils.obligatoryPrayerDisplayName(
      prayer,
      prayerDay: _selectedDay,
    );
    final statusText = switch (status) {
      PrayerLogStatus.inJamaat => 'With Jamaat',
      PrayerLogStatus.onTime => 'On Time',
      PrayerLogStatus.late => 'Prayed Late',
      PrayerLogStatus.missed => 'Not Prayed',
    };

    if (!mounted) return;
    setState(() {
      _expandedPrayer = null;
      _lastLoggedFeedback = status == PrayerLogStatus.missed
          ? null
          : (prayerName: prayerName, statusLabel: statusText);
      if (!wasCompletedBefore && savedLog.isCompletedDay) {
        _celebrationActive = true;
      }
    });
    await _loadLogsAndJourney();
    unawaited(ref.read(authSyncServiceProvider).notifyLocalChange());
  }

  Future<void> _toggleExtraPrayer(ExtraPrayer extra) async {
    if (!_isSelectedDayEditable) return;
    final updatedExtras = Set<ExtraPrayer>.from(_extras);
    if (updatedExtras.contains(extra)) {
      updatedExtras.remove(extra);
    } else {
      updatedExtras.add(extra);
    }
    await ref.read(prayerRepositoryProvider).logPrayerDay(
          prayerDay: _selectedDay,
          obligatoryLogs: _logs,
          extraPrayers: updatedExtras,
          activeTimings: _timings,
        );
    await _loadLogsAndJourney();
    unawaited(ref.read(authSyncServiceProvider).notifyLocalChange());
  }

  Future<void> _handleGuestGoogleSignIn() async {
    if (_authBusy) return;
    setState(() => _authBusy = true);
    try {
      final user = await ref
          .read(authSyncServiceProvider)
          .signInWithGoogleAndMerge();
      if (!mounted) return;
      if (user != null) {
        await _loadLogsAndJourney();
        if (!mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              'Signed in as ${user.email ?? user.displayName ?? user.uid}. Progress backed up!',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text('Sign-in failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(syncRevisionProvider, (_, __) => _loadLogsAndJourney());
    final loggedCount = _logs.values
        .where((s) => s != PrayerLogStatus.missed)
        .length;
    final completionPct = (loggedCount * 100) ~/ ObligatoryPrayer.values.length;
    final isViewingToday = PrayerDayUtils.formatPrayerDayKey(_selectedDay) ==
        PrayerDayUtils.formatPrayerDayKey(_todayPrayerDay);
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final selectedDateLabel =
        '${_selectedDay.day} ${months[_selectedDay.month - 1]}';

    final isSignedIn = ref.watch(authUserProvider).valueOrNull != null;
    final showGuestCard = !isSignedIn && _isGuestProfile;
    final isEditable = _isSelectedDayEditable;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        child: ListView(
        padding: NoorSpacing.cardPadding,
        children: [
          _buildGreetingHeader(),
          if (_showWelcomeBack) ...[
            const SizedBox(height: NoorSpacing.s12),
            _buildWelcomeBackCard(),
          ],
          if (_requiresManualCity) ...[
            const SizedBox(height: NoorSpacing.s12),
            _buildManualCityPromptCard(),
          ],
          const SizedBox(height: NoorSpacing.s12),
          _buildNoorJourneyHeroCard(),
          if (showGuestCard) ...[
            const SizedBox(height: NoorSpacing.s12),
            _buildGuestBackupCard(),
          ],
          const SizedBox(height: NoorSpacing.s16),
          _buildSevenDayStrip(),
          if (!isEditable) ...[
            const SizedBox(height: NoorSpacing.s12),
            _buildPastEditWindowBanner(),
          ],
          if (_lastLoggedFeedback != null) ...[
            const SizedBox(height: NoorSpacing.s12),
            _buildPrayerFeedbackCard(_lastLoggedFeedback!),
          ],
          if (loggedCount == ObligatoryPrayer.values.length) ...[
            const SizedBox(height: NoorSpacing.s12),
            _buildDayCompletionBanner(selectedDateLabel),
          ],
          const SizedBox(height: NoorSpacing.s16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isViewingToday
                    ? "Today's prayers"
                    : 'Prayers · $selectedDateLabel',
                style: NoorTypography.headingSection,
              ),
              Text(
                '$loggedCount / 5 · $completionPct%',
                style: NoorTypography.captionDefault.copyWith(
                  color: NoorColors.statusSuccess,
                ),
              ),
            ],
          ),
          const SizedBox(height: NoorSpacing.s12),
          Container(
            decoration: BoxDecoration(
              color: NoorColors.surfaceCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: NoorColors.borderSubtle),
              boxShadow: NoorShadows.card,
            ),
            child: Column(
              children: [
                for (var i = 0; i < ObligatoryPrayer.values.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: NoorColors.borderSubtle,
                    ),
                  _buildPrayerRow(i + 1, ObligatoryPrayer.values[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: NoorSpacing.s16),
          _buildExtrasCard(),
        ],
      ),
      ),
    );
  }

  ObligatoryPrayer? _currentPrayer() {
    final timings = _timings;
    if (timings == null) return null;
    final selectedKey = PrayerDayUtils.formatPrayerDayKey(_selectedDay);
    final todayKey = PrayerDayUtils.formatPrayerDayKey(_todayPrayerDay);
    if (selectedKey != todayKey) return null;

    return PrayerDayUtils.currentActivePrayer(
      startTimes: {
        for (final p in ObligatoryPrayer.values) p: timings.timeFor(p),
      },
      now: DateTime.now(),
    );
  }


  Widget _buildGreetingHeader() {
    final loggedCount = _logs.values
        .where((s) => s != PrayerLogStatus.missed)
        .length;

    return Row(
          children: [
            NoorPressScale(
              child: InkWell(
                borderRadius: NoorRadii.pill,
                onTap: () => StatefulNavigationShell.maybeOf(context)?.goBranch(3),
                child: Container(
                  width: 52,
                  height: 52,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: NoorColors.surfaceCard.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: CustomPaint(
                      painter: NoorGirlAvatarPainter(isSister: _isSisterProfile),
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            NoorPressScale(
              child: InkWell(
                borderRadius: NoorRadii.pill,
                onTap: () => StatefulNavigationShell.maybeOf(context)?.goBranch(1),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: NoorColors.surfaceCard.withValues(alpha: 0.82),
                    borderRadius: NoorRadii.pill,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                        color: Color(0xFFE67E22),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$_completedDays',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: NoorColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            NoorPressScale(
              child: InkWell(
                borderRadius: NoorRadii.pill,
                onTap: () => StatefulNavigationShell.maybeOf(context)?.goBranch(1),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: NoorColors.surfaceCard.withValues(alpha: 0.82),
                    borderRadius: NoorRadii.pill,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 17,
                        color: NoorColors.statusSuccess,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$loggedCount / 5',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: NoorColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
  }

  Widget _buildPrayerFeedbackCard(
    ({String prayerName, String statusLabel}) feedback,
  ) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('feedback_${feedback.prayerName}_${feedback.statusLabel}'),
      tween: Tween<double>(begin: 0.94, end: 1.0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: NoorColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: NoorColors.accentPrimary.withValues(alpha: 0.45),
          ),
          boxShadow: NoorShadows.card,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: NoorColors.accentPrimary,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alhamdulillah · ${feedback.prayerName} marked ${feedback.statusLabel}',
                    style: NoorTypography.labelTab,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'May Allah accept your salah and bless your day.',
                    style: NoorTypography.captionDefault,
                  ),
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: NoorColors.textSecondary,
              ),
              onPressed: () => setState(() => _lastLoggedFeedback = null),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCompletionBanner(String dateLabel) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('celebrate_${dateLabel}_$_celebrationActive'),
      tween: Tween<double>(
        begin: _celebrationActive ? 0.92 : 1.0,
        end: 1.0,
      ),
      duration: const Duration(milliseconds: 420),
      curve: Curves.elasticOut,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE9F4CE),
              NoorColors.statusSuccessSurface,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: NoorColors.accentPrimary.withValues(alpha: 0.45),
          ),
          boxShadow: NoorShadows.card,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: NoorColors.accentPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: NoorColors.textOnActive,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alhamdulillah! All 5 prayers offered',
                    style: NoorTypography.labelPrayer.copyWith(
                      color: NoorColors.textOnActive,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'All 5 prayers recorded for $dateLabel — may Allah keep your heart steadfast.',
                    style: NoorTypography.captionDefault.copyWith(
                      color: NoorColors.textOnActive.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            if (_celebrationActive)
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: NoorColors.textOnActive,
                ),
                onPressed: () => setState(() => _celebrationActive = false),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestBackupCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: NoorColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: NoorColors.borderSubtle),
        boxShadow: NoorShadows.card,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: Color(0xFF92400E),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Guest mode · data stays on this device',
                  style: NoorTypography.labelTab,
                ),
                const SizedBox(height: 2),
                Text(
                  'Your namaz logs can be lost if you uninstall. Sign in to back up and earn medals.',
                  style: NoorTypography.captionDefault,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _authBusy ? null : _handleGuestGoogleSignIn,
            child: Text(_authBusy ? '...' : 'Sign in'),
          ),
        ],
      ),
    );
  }

  Widget _buildPastEditWindowBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: NoorColors.surfaceControl,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NoorColors.borderSubtle),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.history_toggle_off_rounded,
            size: 18,
            color: NoorColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Editing is limited to today and the last 6 days.',
              style: NoorTypography.captionDefault.copyWith(
                color: NoorColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeBackCard() {
    return Card(
      color: NoorColors.statusSuccessSurface,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NoorSpacing.s16,
          vertical: NoorSpacing.s12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome back', style: NoorTypography.labelPrayer),
                  const SizedBox(height: 2),
                  Text(
                    'Every prayer is a fresh beginning. Pick up gently from today.',
                    style: NoorTypography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: NoorSpacing.s8),
            TextButton(
              onPressed: () => setState(() => _showWelcomeBack = false),
              child: const Text('Dismiss'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualCityPromptCard() {
    return Card(
      child: Padding(
        padding: NoorSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select your city', style: NoorTypography.labelPrayer),
            const SizedBox(height: NoorSpacing.s4),
            Text(
              _cityErrorMessage ??
                  'Location unavailable. Enter your city to load Hanafi prayer times.',
              style: NoorTypography.bodySmall.copyWith(
                color: NoorColors.statusError,
              ),
            ),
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
            const SizedBox(height: NoorSpacing.s12),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showCitySearchSheet(
                      context,
                      initialCity: _cityController.text.trim(),
                      initialCountry: _countryController.text.trim(),
                    );
                    if (picked == null) return;
                    _cityController.text = picked.city;
                    _countryController.text = picked.country ?? '';
                    ref.read(manualCityProvider.notifier).state = picked;
                    await _loadTimings(
                      manualCity: picked.city,
                      manualCountry: picked.country,
                    );
                  },
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: const Text('Search city'),
                ),
                const SizedBox(width: NoorSpacing.s8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final city = _cityController.text.trim();
                      final country = _countryController.text.trim();
                      if (city.isEmpty) return;
                      ref.read(manualCityProvider.notifier).state = (
                        city: city,
                        country: country.isEmpty ? null : country,
                      );
                      await _loadTimings(
                        manualCity: city,
                        manualCountry: country.isEmpty ? null : country,
                      );
                    },
                    child: const Text('Load prayer times'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoorJourneyHeroCard() {
    final habits = PropheticHabitsCatalog.habits;
    final unlockedCount = _unlockedSunnahIds.length;
    final performedCount = _performedSunnahIds.length;
    final openHabit = habits
        .where(
          (h) =>
              _unlockedSunnahIds.contains(h.id) &&
              !_performedSunnahIds.contains(h.id),
        )
        .firstOrNull;
    final heroHabit = openHabit ??
        habits.where((h) => !_performedSunnahIds.contains(h.id)).firstOrNull ??
        habits.last;
    final allDone = performedCount == habits.length;

    return NoorPressScale(
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => StatefulNavigationShell.maybeOf(context)?.goBranch(1),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF182712),
                Color(0xFF223419),
                Color(0xFF192414),
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x221B2118),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              openHabit != null
                                  ? 'OPEN SUNNAH'
                                  : 'FORGOTTEN SUNNAH',
                              style: NoorTypography.labelOverline.copyWith(
                                color: openHabit != null
                                    ? const Color(0xFFE5B84B)
                                    : const Color(0xFFBDDA87),
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Tap to open',
                              style: NoorTypography.captionCompact.copyWith(
                                color: const Color(0xFFAAB8A0),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          allDone
                              ? 'All 9 Sunnahs Performed'
                              : heroHabit.title,
                          style: NoorTypography.headingHero.copyWith(
                            color: NoorColors.textInverse,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Unlocked: $unlockedCount / ${habits.length} · Performed: $performedCount / ${habits.length}',
                          style: NoorTypography.captionDefault.copyWith(
                            color: const Color(0xFFC2CEBA),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 68,
                    height: 76,
                    child: CustomPaint(
                      painter: NoorHexLanternMedalPainter(
                        locked: false,
                        isNext: openHabit != null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (var i = 0; i < habits.length; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        height: 6,
                        margin: EdgeInsets.only(
                          right: i < habits.length - 1 ? 4 : 0,
                        ),
                        decoration: BoxDecoration(
                          color: _performedSunnahIds.contains(habits[i].id)
                              ? NoorColors.accentPrimary
                              : _unlockedSunnahIds.contains(habits[i].id)
                                  ? const Color(0xFFE5B84B)
                                  : Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                openHabit != null
                    ? 'Perform "${openHabit.title}" and mark Done in the Sunnah tab.'
                    : 'Revive a forgotten Sunnah from your Sunnah tab.',
                style: NoorTypography.captionDefault.copyWith(
                  color: const Color(0xFFAAB8A0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _loggedCountForRow(PrayerDayLog? row) {
    if (row == null) return 0;
    final statuses = [
      row.fajrStatus,
      row.dhuhrStatus,
      row.asrStatus,
      row.maghribStatus,
      row.ishaStatus,
    ];
    return statuses.where((s) => s != PrayerLogStatus.missed.name).length;
  }

  Widget _buildSevenDayStrip() {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final todayKey = PrayerDayUtils.formatPrayerDayKey(_todayPrayerDay);
    final selectedKey = PrayerDayUtils.formatPrayerDayKey(_selectedDay);

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: NoorColors.surfaceControl,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 6 ? 4 : 0),
                child: Builder(
                  builder: (context) {
                    final d = _todayPrayerDay.subtract(Duration(days: 6 - i));
                    final key = PrayerDayUtils.formatPrayerDayKey(d);
                    final isSelected = key == selectedKey;
                    final isToday = key == todayKey;
                    final row = _weekLogs[key];
                    final completed = row?.isCompletedDay ?? false;
                    final partialCount = _loggedCountForRow(row);
                    final isPartial = !completed && partialCount > 0;

                    return NoorPressScale(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          setState(() {
                            _selectedDay = d;
                            _expandedPrayer = null;
                          });
                          await _loadDashboard();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? NoorColors.surfaceInverse
                                : isToday
                                    ? NoorColors.statusSuccessSurface
                                    : NoorColors.surfaceCard,
                            borderRadius: BorderRadius.circular(14),
                            border: isToday && !isSelected
                                ? Border.all(
                                    color: NoorColors.accentPrimary,
                                    width: 1.2,
                                  )
                                : null,
                          ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  weekdays[d.weekday - 1],
                                  style: NoorTypography.captionDefault.copyWith(
                                    fontSize: 10.5,
                                    color: isSelected
                                        ? NoorColors.textInverseMuted
                                        : isToday
                                            ? NoorColors.textOnActive
                                            : NoorColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${d.day}',
                                  style: NoorTypography.labelDate.copyWith(
                                    fontSize: 13,
                                    color: isSelected
                                        ? NoorColors.textInverse
                                        : NoorColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                if (completed)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: NoorColors.accentPrimary,
                                  )
                                else if (isPartial)
                                  Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: NoorColors.accentPrimary,
                                        width: 2,
                                      ),
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 4,
                                        height: 4,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: NoorColors.accentPrimary,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? NoorColors.textInverseMuted
                                              .withValues(alpha: 0.5)
                                          : NoorColors.textMuted
                                              .withValues(alpha: 0.45),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
    );
  }

  Widget _buildPrayerRow(int index, ObligatoryPrayer prayer) {
    final status = _logs[prayer] ?? PrayerLogStatus.missed;
    final isExpanded = _expandedPrayer == prayer;
    final isCurrent = _currentPrayer() == prayer;
    final name = PrayerDayUtils.obligatoryPrayerDisplayName(
      prayer,
      prayerDay: _selectedDay,
    );
    final time = _timings?.timeFor(prayer);
    final timeText = time != null
        ? TimeOfDay.fromDateTime(time).format(context)
        : '—';

    final statusLabel = switch (status) {
      PrayerLogStatus.inJamaat => 'In Jamaat',
      PrayerLogStatus.onTime => 'On Time',
      PrayerLogStatus.late => 'Prayed Late',
      PrayerLogStatus.missed => isCurrent ? 'Current' : 'Tap to log',
    };

    const lateSurface = Color(0xFFFEF3C7);
    const lateText = Color(0xFF92400E);

    final pillBg = isExpanded
        ? NoorColors.surfaceInverse
        : switch (status) {
            PrayerLogStatus.inJamaat ||
            PrayerLogStatus.onTime =>
              NoorColors.statusSuccessSurface,
            PrayerLogStatus.late => lateSurface,
            PrayerLogStatus.missed => isCurrent
                ? NoorColors.statusSuccessSurface
                : NoorColors.surfaceControl,
          };

    final pillFg = isExpanded
        ? NoorColors.textInverse
        : switch (status) {
            PrayerLogStatus.inJamaat ||
            PrayerLogStatus.onTime =>
              NoorColors.statusSuccess,
            PrayerLogStatus.late => lateText,
            PrayerLogStatus.missed =>
              isCurrent ? NoorColors.statusSuccess : NoorColors.textSecondary,
          };

    final iconData = switch (prayer) {
      ObligatoryPrayer.fajr => Icons.wb_twilight_rounded,
      ObligatoryPrayer.dhuhr => Icons.wb_sunny_rounded,
      ObligatoryPrayer.asr => Icons.light_mode_outlined,
      ObligatoryPrayer.maghrib => Icons.nights_stay_outlined,
      ObligatoryPrayer.isha => Icons.bedtime_rounded,
    };
    final isLogged = status != PrayerLogStatus.missed;

    return Column(
      children: [
        NoorPressScale(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _openInlineEditor(prayer),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: NoorSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      isLogged ? Icons.check_circle_rounded : iconData,
                      size: 21,
                      color: isLogged
                          ? (status == PrayerLogStatus.late
                              ? const Color(0xFFD08C00)
                              : NoorColors.accentPrimary)
                          : (isCurrent
                              ? NoorColors.accentPrimary
                              : NoorColors.textMuted),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: NoorTypography.labelPrayer),
                          Text(timeText, style: NoorTypography.captionDefault),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: NoorRadii.pill,
                      ),
                      child: Text(
                        isExpanded ? 'Editing  −' : statusLabel,
                        style: NoorTypography.captionDefault.copyWith(
                          fontWeight: FontWeight.w600,
                          color: pillFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: isExpanded
                ? _buildInlineEditor()
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _buildInlineEditor() {
    final prayer = _expandedPrayer;
    if (prayer == null) return const SizedBox.shrink();
    final currentStatus = _logs[prayer] ?? PrayerLogStatus.missed;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NoorSpacing.s16,
        0,
        NoorSpacing.s16,
        NoorSpacing.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: NoorSpacing.s8),
          Text(
            'TAP STATUS TO SAVE',
            style: NoorTypography.labelOverline,
          ),
          const SizedBox(height: NoorSpacing.s8),
          Wrap(
            spacing: NoorSpacing.s8,
            runSpacing: NoorSpacing.s8,
            children: [
              _buildStatusChip(
                prayer: prayer,
                status: PrayerLogStatus.inJamaat,
                label: 'With Jamaat',
                selected: currentStatus == PrayerLogStatus.inJamaat,
              ),
              _buildStatusChip(
                prayer: prayer,
                status: PrayerLogStatus.onTime,
                label: 'On Time',
                selected: currentStatus == PrayerLogStatus.onTime,
              ),
              _buildStatusChip(
                prayer: prayer,
                status: PrayerLogStatus.late,
                label: 'Prayed Late',
                selected: currentStatus == PrayerLogStatus.late,
              ),
              if (currentStatus != PrayerLogStatus.missed)
                _buildStatusChip(
                  prayer: prayer,
                  status: PrayerLogStatus.missed,
                  label: 'Not Prayed',
                  selected: false,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip({
    required ObligatoryPrayer prayer,
    required PrayerLogStatus status,
    required String label,
    required bool selected,
  }) {
    return NoorPressScale(
      child: InkWell(
        borderRadius: NoorRadii.pill,
        onTap: () => _selectPrayerStatus(prayer, status),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? NoorColors.surfaceInverse
                : NoorColors.surfaceControl,
            borderRadius: NoorRadii.pill,
            border: Border.all(
              color: selected
                  ? NoorColors.surfaceInverse
                  : NoorColors.borderSubtle,
            ),
          ),
          child: Text(
            label,
            style: NoorTypography.labelTab.copyWith(
              color: selected ? NoorColors.textInverse : NoorColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExtrasCard() {
    final showTahajjud = ref.watch(tahajjudEnabledProvider) ||
        _extras.contains(ExtraPrayer.tahajjud);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('OPTIONAL PRAYERS', style: NoorTypography.labelOverline),
        const SizedBox(height: NoorSpacing.s8),
        Row(
          children: [
            Expanded(
              child: _buildExtraBentoTile(
                icon: Icons.nights_stay_rounded,
                label: 'Witr',
                selected: _extras.contains(ExtraPrayer.witr),
                onTap: () => _toggleExtraPrayer(ExtraPrayer.witr),
              ),
            ),
            if (showTahajjud) ...[
              const SizedBox(width: 8),
              Expanded(
                child: _buildExtraBentoTile(
                  icon: Icons.auto_awesome_rounded,
                  label: 'Tahajjud',
                  selected: _extras.contains(ExtraPrayer.tahajjud),
                  onTap: () => _toggleExtraPrayer(ExtraPrayer.tahajjud),
                ),
              ),
            ],
            const SizedBox(width: 8),
            Expanded(
              child: _buildExtraBentoTile(
                icon: Icons.favorite_border_rounded,
                label: 'Sunnah',
                selected: _extras.contains(ExtraPrayer.sunnahOrNawafil),
                onTap: () => _toggleExtraPrayer(ExtraPrayer.sunnahOrNawafil),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExtraBentoTile({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return NoorPressScale(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? NoorColors.statusSuccessSurface
                : NoorColors.surfaceCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? NoorColors.accentPrimary
                  : NoorColors.borderSubtle,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: NoorShadows.card,
          ),
          child: Column(
            children: [
              Icon(
                selected ? Icons.check_circle_rounded : icon,
                size: 20,
                color: selected
                    ? NoorColors.accentPrimary
                    : NoorColors.textSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: NoorTypography.captionCompact.copyWith(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? NoorColors.textOnActive
                      : NoorColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
