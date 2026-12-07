/// Profile Screen supporting display name editing, Brother/Sister switching,
/// conditional Women's Exempt Days (1-week mute, resume-on-log, 20-day
/// re-prompt), GPS/manual city, Hanafi Asr school, Tahajjud toggle, evening
/// reminder time, and Guest-to-account union merge state.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/services/auth_sync_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/utils/prayer_day_utils.dart';
import '../../core/widgets/city_search_sheet.dart';
import '../../data/local/app_database.dart';
import '../../theme/noor_custom_painters.dart';
import '../../theme/noor_theme_barrel.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.currentTimeOverride});

  final DateTime? currentTimeOverride;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  UserProfile? _profile;
  bool _authBusy = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await ref.read(settingsRepositoryProvider).getProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
    });
  }

  Future<void> _editDisplayName() async {
    final controller = TextEditingController(
      text: ref.read(displayNameProvider),
    );
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Display name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (updated != null && updated.isNotEmpty) {
      ref.read(displayNameProvider.notifier).state = updated;
      await ref.read(appPreferencesServiceProvider).update(
            (current) => current.copyWith(displayName: updated),
          );
    }
  }

  Future<void> _editManualCity() async {
    final current = ref.read(manualCityProvider);
    final result = await showCitySearchSheet(
      context,
      initialCity: current?.city,
      initialCountry: current?.country,
    );

    if (result != null) {
      ref.read(manualCityProvider.notifier).state = result;
      await ref.read(appPreferencesServiceProvider).update(
            (current) => current.copyWith(
              manualCity: result.city,
              manualCountry: result.country,
            ),
          );
      final checkIn = ref.read(eveningCheckInTimeProvider);
      unawaited(
        _rescheduleTodayNotifications(
          hour: checkIn.hour,
          minute: checkIn.minute,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (profile == null) {
      return const SafeArea(child: Center(child: CircularProgressIndicator()));
    }

    final displayName = ref.watch(displayNameProvider);
    final manualCity = ref.watch(manualCityProvider);
    final checkInTime = ref.watch(eveningCheckInTimeProvider);
    final tahajjudEnabled = ref.watch(tahajjudEnabledProvider);

    final isSister = profile.profileType == UserProfileType.sister.name;
    final now = widget.currentTimeOverride ?? DateTime.now();
    final exemptState = ExemptMuteState(
      isExemptActive: profile.isExemptActive,
      mutedAt: profile.exemptMutedAt,
      pauseUntil: profile.exemptPauseUntil,
      repromptAt: profile.exemptRepromptAt,
    );
    final showExemptReprompt =
        isSister && PrayerDayUtils.shouldShowExemptReprompt(exemptState, now);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: NoorColors.surfaceCard,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: NoorColors.accentPrimary.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                    boxShadow: NoorShadows.card,
                  ),
                  child: ClipOval(
                    child: CustomPaint(
                      painter: NoorGirlAvatarPainter(isSister: isSister),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your profile', style: NoorTypography.headingHero),
                      const SizedBox(height: 2),
                      Text(
                        '$displayName · ${isSister ? 'Sister' : 'Brother'}',
                        style: NoorTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: NoorSpacing.s16),
          if (isSister) ...[
            const SizedBox(height: NoorSpacing.s16),
            _buildExemptDaysCard(
              profile: profile,
              showReprompt: showExemptReprompt,
            ),
          ],
          const SizedBox(height: NoorSpacing.s16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.badge_outlined,
                    color: NoorColors.textSecondary,
                  ),
                  title: Text('Display name', style: NoorTypography.labelPrayer),
                  subtitle: Text(displayName, style: NoorTypography.bodySmall),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: NoorColors.textMuted,
                  ),
                  onTap: _editDisplayName,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        color: NoorColors.textSecondary,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Profile type',
                          style: NoorTypography.labelPrayer,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: NoorColors.surfaceControl,
                          borderRadius: NoorRadii.pill,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildProfileTypeChip(
                              label: 'Brother',
                              selected: !isSister,
                              onTap: () => _updateProfilePreference(
                                profileType: UserProfileType.brother,
                              ),
                            ),
                            _buildProfileTypeChip(
                              label: 'Sister',
                              selected: isSister,
                              onTap: () => _updateProfilePreference(
                                profileType: UserProfileType.sister,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: NoorColors.textSecondary,
                  ),
                  title: Text('Location', style: NoorTypography.labelPrayer),
                  subtitle: Text(
                    manualCity != null
                        ? '${manualCity.city}${manualCity.country != null ? ', ${manualCity.country}' : ''}'
                        : 'GPS (auto) · Tap to set city',
                    style: NoorTypography.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: NoorColors.textMuted,
                  ),
                  onTap: _editManualCity,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.access_time_rounded,
                    color: NoorColors.textSecondary,
                  ),
                  title: Text(
                    'Asr calculation school',
                    style: NoorTypography.labelPrayer,
                  ),
                  subtitle: Text(
                    profile.asrSchool == 1
                        ? 'Hanafi (default)'
                        : 'Shafi / Standard',
                    style: NoorTypography.bodySmall,
                  ),
                  trailing: DropdownButton<int>(
                    underline: const SizedBox.shrink(),
                    value: profile.asrSchool,
                    onChanged: (val) {
                      if (val == null) return;
                      unawaited(_updateProfilePreference(asrSchool: val));
                    },
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Hanafi')),
                      DropdownMenuItem(value: 0, child: Text('Standard')),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.notifications_none_rounded,
                    color: NoorColors.textSecondary,
                  ),
                  title: Text(
                    'Evening check-in',
                    style: NoorTypography.labelPrayer,
                  ),
                  subtitle: Text(
                    checkInTime.format(context),
                    style: NoorTypography.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: NoorColors.textMuted,
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: checkInTime,
                    );
                    if (picked != null) {
                      ref.read(eveningCheckInTimeProvider.notifier).state =
                          picked;
                      await ref.read(appPreferencesServiceProvider).update(
                            (current) => current.copyWith(
                              eveningCheckInHour: picked.hour,
                              eveningCheckInMinute: picked.minute,
                            ),
                          );
                      await _rescheduleTodayNotifications(
                        hour: picked.hour,
                        minute: picked.minute,
                      );
                    }
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.music_note_outlined,
                    color: NoorColors.textSecondary,
                  ),
                  title: Text(
                    'Notification sound',
                    style: NoorTypography.labelPrayer,
                  ),
                  subtitle: Text(
                    ref.watch(prayerToneProvider).label,
                    style: NoorTypography.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: NoorColors.textMuted,
                  ),
                  onTap: _selectNotificationTone,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.notifications_active_outlined,
                    color: NoorColors.textSecondary,
                  ),
                  title: Text(
                    'Enable & test notifications',
                    style: NoorTypography.labelPrayer,
                  ),
                  subtitle: Text(
                    'Request permission, schedule today\'s prayers, and send a test alert.',
                    style: NoorTypography.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: NoorColors.textMuted,
                  ),
                  onTap: _enableAndTestNotifications,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.auto_awesome_outlined,
                    color: NoorColors.textSecondary,
                  ),
                  value: tahajjudEnabled,
                  onChanged: (val) async {
                    ref.read(tahajjudEnabledProvider.notifier).state = val;
                    await ref.read(appPreferencesServiceProvider).update(
                          (current) => current.copyWith(tahajjudEnabled: val),
                        );
                  },
                  activeThumbColor: NoorColors.accentPrimary,
                  title: Text(
                    'Optional Tahajjud',
                    style: NoorTypography.labelPrayer,
                  ),
                  subtitle: Text(
                    'Highlight Tahajjud tracking in your daily check-in.',
                    style: NoorTypography.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: NoorSpacing.s16),
          _buildAccountMergeCard(profile),
        ],
      ),
      ),
    );
  }

  Widget _buildProfileTypeChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? NoorColors.surfaceInverse : Colors.transparent,
          borderRadius: NoorRadii.pill,
        ),
        child: Text(
          label,
          style: NoorTypography.captionCompact.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : NoorColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildExemptDaysCard({
    required UserProfile profile,
    required bool showReprompt,
  }) {
    return Card(
      child: Padding(
        padding: NoorSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Resting / Exempt Days',
                  style: NoorTypography.labelPrayer,
                ),
                Text(
                  profile.isExemptActive ? 'Active (1-week mute)' : 'Off',
                  style: NoorTypography.captionDefault.copyWith(
                    color: profile.isExemptActive
                        ? NoorColors.statusSuccess
                        : NoorColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: NoorSpacing.s8),
            Text(
              'Pauses notifications for 1 week and resumes immediately when you log a prayer.',
              style: NoorTypography.bodySmall,
            ),
            if (showReprompt) ...[
              const SizedBox(height: NoorSpacing.s8),
              Container(
                padding: NoorSpacing.controlPadding,
                decoration: BoxDecoration(
                  color: NoorColors.statusSuccessSurface,
                  borderRadius: NoorRadii.control,
                ),
                child: Text(
                  '20-day check-in: Would you like to pause reminders for Exempt Days again or resume?',
                  style: NoorTypography.bodySmall.copyWith(
                    color: NoorColors.textOnActive,
                  ),
                ),
              ),
            ],
            const SizedBox(height: NoorSpacing.s12),
            SizedBox(
              width: double.infinity,
              child: NoorPressScale(
                child: ElevatedButton(
                  onPressed: () async {
                    await ref
                        .read(settingsRepositoryProvider)
                        .enableExemptMute(now: widget.currentTimeOverride);
                    await _loadProfile();
                  },
                  style: ElevatedButton.styleFrom(
                    shape: const RoundedRectangleBorder(
                      borderRadius: NoorRadii.pill,
                    ),
                  ),
                  child: Text(
                    profile.isExemptActive
                        ? 'Restart 1-week Exempt mute'
                        : 'Enable 1-week Exempt mute',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _rescheduleTodayNotifications({
    required int hour,
    required int minute,
  }) async {
    try {
      final profile = await ref.read(settingsRepositoryProvider).getProfile();
      final manualCity = ref.read(manualCityProvider);
      final timings = await ref.read(prayerRepositoryProvider).loadTimingsForDay(
            date: DateTime.now(),
            manualCity: manualCity?.city,
            manualCountry: manualCountryOrNull(manualCity?.country),
          );
      await ref.read(notificationServiceProvider).schedulePrayerDayNotifications(
            timings: timings,
            exemptState: ExemptMuteState(
              isExemptActive: profile.isExemptActive,
              mutedAt: profile.exemptMutedAt,
              pauseUntil: profile.exemptPauseUntil,
              repromptAt: profile.exemptRepromptAt,
            ),
            eveningCheckInHour: hour,
            eveningCheckInMinute: minute,
            toneMode: ref.read(prayerToneProvider),
          );
    } catch (_) {
      // Ignore if offline/location unavailable; scheduling retries on Home load.
    }
  }

  Future<void> _selectNotificationTone() async {
    final current = ref.read(prayerToneProvider);
    final selected = await showModalBottomSheet<PrayerToneMode>(
      context: context,
      backgroundColor: NoorColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notification sound',
                  style: NoorTypography.headingSection,
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose the tone played for prayer whispers and reminders.',
                  style: NoorTypography.bodySmall,
                ),
                const SizedBox(height: 12),
                for (final mode in PrayerToneMode.values)
                  ListTile(
                    leading: Icon(
                      switch (mode) {
                        PrayerToneMode.chime => Icons.music_note_rounded,
                        PrayerToneMode.systemDefault =>
                          Icons.notifications_outlined,
                        PrayerToneMode.silent => Icons.vibration_rounded,
                      },
                      color: mode == current
                          ? NoorColors.accentPrimary
                          : NoorColors.textSecondary,
                    ),
                    title: Text(mode.label, style: NoorTypography.labelPrayer),
                    trailing: mode == current
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: NoorColors.accentPrimary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(mode),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (selected == null || selected == current) return;
    ref.read(prayerToneProvider.notifier).state = selected;
    await ref.read(appPreferencesServiceProvider).update(
          (prefs) => prefs.copyWith(prayerToneMode: selected.name),
        );
    final checkIn = ref.read(eveningCheckInTimeProvider);
    await _rescheduleTodayNotifications(
      hour: checkIn.hour,
      minute: checkIn.minute,
    );
  }

  String? manualCountryOrNull(String? country) =>
      country != null && country.trim().isNotEmpty ? country.trim() : null;

  Future<void> _enableAndTestNotifications() async {
    try {
      final notif = ref.read(notificationServiceProvider);
      await notif.initialize();
      final checkIn = ref.read(eveningCheckInTimeProvider);
      await _rescheduleTodayNotifications(
        hour: checkIn.hour,
        minute: checkIn.minute,
      );
      await notif.showTestNotification(
        toneMode: ref.read(prayerToneProvider),
      );
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Notifications enabled and test alert sent.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text('Could not enable notifications: $e')),
      );
    }
  }

  Future<void> _updateProfilePreference({
    UserProfileType? profileType,
    int? asrSchool,
  }) async {
    await ref.read(settingsRepositoryProvider).updateProfilePreferences(
          profileType: profileType,
          asrSchool: asrSchool,
        );
    unawaited(ref.read(authSyncServiceProvider).notifyLocalChange());
    await _loadProfile();
  }

  Future<void> _handleGoogleSignIn() async {
    if (_authBusy) return;
    setState(() => _authBusy = true);
    try {
      final user = await ref
          .read(authSyncServiceProvider)
          .signInWithGoogleAndMerge();
      if (!mounted) return;
      if (user != null) {
        final name = user.displayName?.trim();
        if (name != null && name.isNotEmpty) {
          ref.read(displayNameProvider.notifier).state = name;
          await ref.read(appPreferencesServiceProvider).update(
                (c) => c.copyWith(displayName: name),
              );
        }
        await _loadProfile();
        ref.read(syncRevisionProvider.notifier).state++;
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Connected as ${user.email ?? user.displayName ?? user.uid}',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign-in failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  Future<void> _confirmAndDeleteCloudAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete cloud account & data?'),
        content: const Text(
          'This permanently deletes your cloud backup (prayer logs, unlocked cards, medals, and account). Your local device data will remain offline.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: NoorColors.statusError,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _authBusy = true);
    try {
      await ref.read(authSyncServiceProvider).deleteCloudAccountAndData();
      await _loadProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cloud account and data deleted.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete account: $e')),
      );
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  String _syncLabel(SyncStatus status) {
    return switch (status.phase) {
      SyncPhase.syncing => 'Syncing...',
      SyncPhase.synced => status.lastSyncedAt != null
          ? 'Last synced ${TimeOfDay.fromDateTime(status.lastSyncedAt!.toLocal()).format(context)}'
          : 'Synced',
      SyncPhase.pendingOffline =>
        'Pending offline (${status.pendingChanges} change${status.pendingChanges == 1 ? '' : 's'})',
      SyncPhase.error => 'Sync error · tap Sync now to retry',
      SyncPhase.idle => 'Ready to sync',
    };
  }

  Widget _buildAccountMergeCard(UserProfile profile) {
    final authUser = ref.watch(authUserProvider).valueOrNull;
    final syncStatus =
        ref.watch(syncStatusProvider).valueOrNull ?? const SyncStatus();
    final isConnected = authUser != null || !profile.isGuest;
    final accountLabel = authUser?.email ??
        authUser?.displayName ??
        profile.linkedAccountId ??
        'Connected account';

    return Card(
      child: Padding(
        padding: NoorSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isConnected
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined,
                  size: 20,
                  color: isConnected
                      ? NoorColors.accentPrimary
                      : NoorColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isConnected
                        ? (authUser?.displayName ?? 'Account connected')
                        : 'Guest · stored on this device',
                    style: NoorTypography.labelPrayer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: NoorSpacing.s4),
            Text(
              isConnected
                  ? '$accountLabel · ${_syncLabel(syncStatus)}'
                  : 'Connect an account to merge your local guest progress safely.',
              style: NoorTypography.bodySmall,
            ),
            const SizedBox(height: NoorSpacing.s12),
            if (!isConnected)
              SizedBox(
                width: double.infinity,
                child: NoorPressScale(
                  child: OutlinedButton.icon(
                    onPressed: _authBusy ? null : _handleGoogleSignIn,
                    icon: _authBusy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.login_rounded, size: 18),
                    style: OutlinedButton.styleFrom(
                      shape: const RoundedRectangleBorder(
                        borderRadius: NoorRadii.pill,
                      ),
                    ),
                    label: Text(
                      _authBusy ? 'Connecting...' : 'Connect an account',
                    ),
                  ),
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: NoorPressScale(
                      child: ElevatedButton.icon(
                        onPressed: _authBusy ||
                                syncStatus.phase == SyncPhase.syncing
                            ? null
                            : () async {
                                await ref
                                    .read(authSyncServiceProvider)
                                    .syncNow();
                                await _loadProfile();
                                ref.read(syncRevisionProvider.notifier).state++;
                              },
                        icon: const Icon(Icons.sync_rounded, size: 18),
                        style: ElevatedButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                            borderRadius: NoorRadii.pill,
                          ),
                        ),
                        label: const Text('Sync now'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: NoorPressScale(
                      child: OutlinedButton(
                        onPressed: _authBusy
                            ? null
                            : () async {
                                await ref
                                    .read(authSyncServiceProvider)
                                    .signOut();
                                await _loadProfile();
                              },
                        style: OutlinedButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                            borderRadius: NoorRadii.pill,
                          ),
                        ),
                        child: const Text('Sign out'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _authBusy ? null : _confirmAndDeleteCloudAccount,
                  style: TextButton.styleFrom(
                    foregroundColor: NoorColors.statusError,
                  ),
                  child: const Text('Delete cloud account & data'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
