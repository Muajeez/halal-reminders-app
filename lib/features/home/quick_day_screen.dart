/// Quick single-screen view for logging all 5 obligatory prayers together,
/// designed for opening from end-of-day / all-prayers-started notifications.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/utils/prayer_day_utils.dart';
import '../../theme/noor_theme_barrel.dart';

class QuickDayScreen extends ConsumerStatefulWidget {
  const QuickDayScreen({super.key, this.prayerDayKey});

  final String? prayerDayKey;

  @override
  ConsumerState<QuickDayScreen> createState() => _QuickDayScreenState();
}

class _QuickDayScreenState extends ConsumerState<QuickDayScreen> {
  late final DateTime _prayerDay;
  bool _loading = true;
  bool _saving = false;

  late Map<ObligatoryPrayer, PrayerLogStatus> _logs = {
    for (final p in ObligatoryPrayer.values) p: PrayerLogStatus.missed,
  };
  Set<ExtraPrayer> _extras = {};

  @override
  void initState() {
    super.initState();
    final parsed = widget.prayerDayKey != null
        ? DateTime.tryParse(widget.prayerDayKey!)
        : null;
    _prayerDay = PrayerDayUtils.normalizeDate(parsed ?? DateTime.now());
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final existing =
        await ref.read(prayerRepositoryProvider).getLogForDay(_prayerDay);

    if (!mounted) return;
    setState(() {
      if (existing != null) {
        PrayerLogStatus parse(String raw) => PrayerLogStatus.values.firstWhere(
              (s) => s.name == raw,
              orElse: () => PrayerLogStatus.missed,
            );
        _logs = {
          ObligatoryPrayer.fajr: parse(existing.fajrStatus),
          ObligatoryPrayer.dhuhr: parse(existing.dhuhrStatus),
          ObligatoryPrayer.asr: parse(existing.asrStatus),
          ObligatoryPrayer.maghrib: parse(existing.maghribStatus),
          ObligatoryPrayer.isha: parse(existing.ishaStatus),
        };
        _extras = {
          if (existing.witrLogged) ExtraPrayer.witr,
          if (existing.tahajjudLogged) ExtraPrayer.tahajjud,
          if (existing.sunnahLogged) ExtraPrayer.sunnahOrNawafil,
        };
      }
      _loading = false;
    });
  }

  int get _loggedCount => _logs.values
      .where((s) => s != PrayerLogStatus.missed)
      .length;

  Future<void> _saveAll() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final saved = await ref.read(prayerRepositoryProvider).logPrayerDay(
            prayerDay: _prayerDay,
            obligatoryLogs: _logs,
            extraPrayers: _extras,
          );
      unawaited(ref.read(authSyncServiceProvider).notifyLocalChange());
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            saved.isCompletedDay
                ? 'Alhamdulillah! All 5 prayers saved'
                : 'Prayers saved ($_loggedCount / 5 offered)',
          ),
          backgroundColor: NoorColors.surfaceInverse,
          behavior: SnackBarBehavior.floating,
        ),
      );
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        if (router.canPop()) {
          router.pop();
        } else {
          router.go(AppRoutes.home);
        }
      } else {
        await Navigator.of(context).maybePop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayKey = PrayerDayUtils.formatPrayerDayKey(_prayerDay);
    final offeredCount = _loggedCount;

    return Scaffold(
      backgroundColor: NoorColors.surfaceCanvas,
      appBar: AppBar(
        title: const Text('Quick 5-Prayer Check-in'),
        backgroundColor: NoorColors.surfaceCanvas,
        foregroundColor: NoorColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: NoorSpacing.cardPadding,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: NoorColors.statusSuccessSurface,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'All 5 prayers · $dayKey',
                                    style: NoorTypography.labelPrayer.copyWith(
                                      color: NoorColors.textOnActive,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Tap each status to record your day quickly.',
                                    style: NoorTypography.captionDefault.copyWith(
                                      color: NoorColors.textOnActive,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '$offeredCount / 5',
                                style: NoorTypography.headingSection.copyWith(
                                  color: NoorColors.textOnActive,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: NoorSpacing.s16),
                        for (final prayer in ObligatoryPrayer.values)
                          _buildQuickPrayerCard(prayer),
                      ],
                    ),
                  ),
                  Padding(
                    padding: NoorSpacing.cardPadding,
                    child: SizedBox(
                      width: double.infinity,
                      child: NoorPressScale(
                        child: ElevatedButton(
                          onPressed: _saving ? null : _saveAll,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                            shape: const RoundedRectangleBorder(
                              borderRadius: NoorRadii.pill,
                            ),
                          ),
                          child: Text(
                            _saving ? 'Saving...' : 'Save All 5 Prayers',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildQuickPrayerCard(ObligatoryPrayer prayer) {
    final name = PrayerDayUtils.obligatoryPrayerDisplayName(
      prayer,
      prayerDay: _prayerDay,
    );
    final current = _logs[prayer] ?? PrayerLogStatus.missed;

    return Card(
      margin: const EdgeInsets.only(bottom: NoorSpacing.s12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: NoorTypography.labelPrayer),
            const SizedBox(height: NoorSpacing.s8),
            Wrap(
              spacing: NoorSpacing.s8,
              runSpacing: NoorSpacing.s8,
              children: [
                _buildOptionChip(
                  prayer: prayer,
                  status: PrayerLogStatus.inJamaat,
                  label: 'With Jamaat',
                  selected: current == PrayerLogStatus.inJamaat,
                ),
                _buildOptionChip(
                  prayer: prayer,
                  status: PrayerLogStatus.onTime,
                  label: 'On Time',
                  selected: current == PrayerLogStatus.onTime,
                ),
                _buildOptionChip(
                  prayer: prayer,
                  status: PrayerLogStatus.late,
                  label: 'Prayed Late',
                  selected: current == PrayerLogStatus.late,
                ),
                _buildOptionChip(
                  prayer: prayer,
                  status: PrayerLogStatus.missed,
                  label: 'Not Prayed',
                  selected: current == PrayerLogStatus.missed,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionChip({
    required ObligatoryPrayer prayer,
    required PrayerLogStatus status,
    required String label,
    required bool selected,
  }) {
    return InkWell(
      borderRadius: NoorRadii.pill,
      onTap: () => setState(() => _logs[prayer] = status),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color:
              selected ? NoorColors.surfaceInverse : NoorColors.surfaceControl,
          borderRadius: NoorRadii.pill,
          border: Border.all(
            color:
                selected ? NoorColors.surfaceInverse : NoorColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: NoorTypography.captionDefault.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? NoorColors.textInverse : NoorColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
