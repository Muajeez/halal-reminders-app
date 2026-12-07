/// Reports Screen reusing JourneyScreen's visual language (dark radial hero
/// showcase, 28px surface cards, NoorTypography, and calm status tokens) with
/// gamified rings, streaks, interactive prayer bars, mini quests, and matrix.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/prayer_day_utils.dart';
import '../../theme/noor_theme_barrel.dart';
import 'reports_mock_data.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    this.initialPeriod = ReportPeriod.days14,
    this.previewEarlyState = false,
    this.onDayTap,
  });

  final ReportPeriod initialPeriod;
  final bool previewEarlyState;
  final ValueChanged<MatrixDayColumn>? onDayTap;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  static const Color _onTimeColor = NoorColors.accentPrimary;
  static const Color _lateColor = Color(0xFFE5B84B);
  static const Color _qadaColor = Color(0xFF7A8875);

  late ReportPeriod _period = widget.initialPeriod;
  int _hadithIndex = 0;
  bool _showArabic = false;
  ObligatoryPrayer? _expandedPrayer;

  ReportsViewModel get _vm => ReportsMockData.forPeriod(
        _period,
        earlyState: widget.previewEarlyState,
      );

  String _prayerShortName(ObligatoryPrayer prayer) => switch (prayer) {
        ObligatoryPrayer.fajr => 'Fajr',
        ObligatoryPrayer.dhuhr => 'Dhuhr',
        ObligatoryPrayer.asr => 'Asr',
        ObligatoryPrayer.maghrib => 'Maghrib',
        ObligatoryPrayer.isha => 'Isha',
      };

  Color _statusFillColor(ReportSlotStatus status, {required bool onDark}) {
    return switch (status) {
      ReportSlotStatus.onTime => _onTimeColor,
      ReportSlotStatus.late => _lateColor,
      ReportSlotStatus.qada => _qadaColor,
      ReportSlotStatus.exemptOrUnlogged => onDark
          ? Colors.white.withValues(alpha: 0.14)
          : NoorColors.surfaceControl,
    };
  }

  String _statusLabel(ReportSlotStatus status) => switch (status) {
        ReportSlotStatus.onTime => 'On Time',
        ReportSlotStatus.late => 'Late',
        ReportSlotStatus.qada => 'Qada',
        ReportSlotStatus.exemptOrUnlogged => 'Exempt / Unlogged',
      };

  void _showPatternActionFeedback(FocusPatternItem item) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(item.actionMessage),
        backgroundColor: NoorColors.surfaceInverse,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openDayInspectSheet(MatrixDayColumn day) {
    widget.onDayTap?.call(day);
    final key = PrayerDayUtils.formatPrayerDayKey(day.date);
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: NoorSpacing.cardPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      day.isExempt ? '$key · Exempt day' : key,
                      style: NoorTypography.headingSection,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: NoorColors.statusSuccessSurface,
                        borderRadius: NoorRadii.pill,
                      ),
                      child: Text(
                        day.isExempt
                            ? 'Resting'
                            : '${day.loggedCount}/5 offered',
                        style: NoorTypography.captionCompact.copyWith(
                          color: NoorColors.statusSuccess,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (day.isPerfectDay) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 14,
                        color: NoorColors.statusSuccess,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'All 5 prayers offered on time',
                        style: NoorTypography.captionDefault.copyWith(
                          color: NoorColors.statusSuccess,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: NoorSpacing.s12),
                for (final prayer in ObligatoryPrayer.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: _statusFillColor(
                              day.statuses[prayer] ??
                                  ReportSlotStatus.exemptOrUnlogged,
                              onDark: false,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _prayerShortName(prayer),
                            style: NoorTypography.labelPrayer,
                          ),
                        ),
                        Text(
                          _statusLabel(
                            day.statuses[prayer] ??
                                ReportSlotStatus.exemptOrUnlogged,
                          ),
                          style: NoorTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: NoorSpacing.s16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      shape: const RoundedRectangleBorder(
                        borderRadius: NoorRadii.pill,
                      ),
                    ),
                    child: const Text('Close preview'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = _vm;
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _buildHeroSummarySection(vm: vm, topInset: topInset),
          if (vm.isEarlyState) ...[
            _buildEarlyStateCard(vm),
          ] else ...[
            _buildPrayerRhythmCard(vm.prayerStats),
            _buildWhereToFocusSection(vm.focusPatterns),
            _buildWeekdayWeekendCard(vm),
            _buildContextualHadithCard(vm.hadiths),
            _buildDotMatrixCard(vm.matrixDays),
          ],
        ],
      ),
    );
  }

  Widget _buildHeroSummarySection({
    required ReportsViewModel vm,
    required double topInset,
  }) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, topInset + 18, 20, 26),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.0, -0.15),
          radius: 0.95,
          colors: [
            Color(0xFF232B21),
            Color(0xFF141813),
            Color(0xFF0E100D),
          ],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Header & Period Switcher
          Text(
            'Your reports',
            style: NoorTypography.headingSection.copyWith(
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          _buildPeriodSwitcher(),
          const SizedBox(height: 20),

          if (vm.isEarlyState) ...[
            Text(
              'EARLY RHYTHM PREVIEW',
              style: NoorTypography.labelOverline.copyWith(
                color: const Color(0xFF9EA899),
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${vm.loggedDaysCount} day${vm.loggedDaysCount == 1 ? '' : 's'} logged so far',
              style: NoorTypography.headingSection.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              'Log at least 3 days to see calm prayer patterns and insights.',
              style: NoorTypography.captionDefault.copyWith(
                color: const Color(0xFFA7B0A2),
              ),
            ),
          ] else ...[
            // 2. Spacious Gamified Round Chart + Rich Summary Info
            Center(
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        switch (_period) {
                          ReportPeriod.days7 => 'WEEKLY CONSISTENCY',
                          ReportPeriod.days14 => '14-DAY CONSISTENCY',
                          ReportPeriod.days30 => 'MONTHLY CONSISTENCY',
                          ReportPeriod.total => 'ALL-TIME CONSISTENCY',
                        },
                        style: NoorTypography.labelOverline.copyWith(
                          color: const Color(0xFF9EA899),
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: NoorColors.accentPrimary.withValues(
                            alpha: 0.18,
                          ),
                          borderRadius: NoorRadii.pill,
                        ),
                        child: Text(
                          '+${vm.deltaVsPreviousPct}% vs prev',
                          style: NoorTypography.captionCompact.copyWith(
                            color: NoorColors.accentPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              NoorColors.accentPrimary.withValues(alpha: 0.18),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        key: ValueKey('ring_${vm.period.name}'),
                        tween: Tween(begin: 0, end: vm.onTimePct / 100.0),
                        duration: const Duration(milliseconds: 520),
                        curve: Curves.easeOutCubic,
                        builder: (context, progress, _) {
                          return SizedBox(
                            width: 122,
                            height: 122,
                            child: CustomPaint(
                              painter: _ConsistencyRingPainter(
                                progress: progress,
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${vm.onTimePct}%',
                                      style: NoorTypography.headingHero
                                          .copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'On Time',
                                      style: NoorTypography.captionCompact
                                          .copyWith(
                                        color: const Color(0xFFA7B0A2),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    vm.headlineMetric,
                    textAlign: TextAlign.center,
                    style: NoorTypography.labelPrayer.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${vm.loggedDaysCount} days tracked · ${vm.exemptDaysExcluded} exempt day${vm.exemptDaysExcluded == 1 ? '' : 's'} excluded',
                    textAlign: TextAlign.center,
                    style: NoorTypography.captionDefault.copyWith(
                      color: const Color(0xFFA7B0A2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3 Dark-Glass Streak & Milestone Pills
            Row(
              children: [
                Expanded(
                  child: _buildHeroStatPill(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: const Color(0xFFE5B84B),
                    label: 'Streak',
                    value: '${vm.currentStreakDays}d',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildHeroStatPill(
                    icon: Icons.workspace_premium_outlined,
                    iconColor: NoorColors.accentPrimary,
                    label: 'Best',
                    value: '${vm.bestStreakDays}d',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildHeroStatPill(
                    icon: Icons.check_circle_outline_rounded,
                    iconColor: const Color(0xFFBDDA87),
                    label: 'All 5 Days',
                    value: '${vm.allFiveDaysCount}/${vm.totalWindowDays}',
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeroStatPill({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: NoorTypography.captionCompact.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NoorTypography.captionCompact.copyWith(
                    color: const Color(0xFF9EA899),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSwitcher() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.09),
        borderRadius: NoorRadii.pill,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPeriodChip(
              label: 'Week',
              selected: _period == ReportPeriod.days7,
              onTap: () => setState(() => _period = ReportPeriod.days7),
            ),
          ),
          Expanded(
            child: _buildPeriodChip(
              label: '14 Days',
              selected: _period == ReportPeriod.days14,
              onTap: () => setState(() => _period = ReportPeriod.days14),
            ),
          ),
          Expanded(
            child: _buildPeriodChip(
              label: 'Month',
              selected: _period == ReportPeriod.days30,
              onTap: () => setState(() => _period = ReportPeriod.days30),
            ),
          ),
          Expanded(
            child: _buildPeriodChip(
              label: 'Total',
              selected: _period == ReportPeriod.total,
              onTap: () => setState(() => _period = ReportPeriod.total),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? NoorColors.accentPrimary : Colors.transparent,
          borderRadius: NoorRadii.pill,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: NoorTypography.captionCompact.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? NoorColors.textOnActive : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildPrayerRhythmCard(List<PrayerRhythmStat> stats) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
        decoration: BoxDecoration(
          color: NoorColors.surfaceCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: NoorColors.borderSubtle),
          boxShadow: NoorShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '5-Prayer Rhythm',
                  style: NoorTypography.headingSection,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: NoorColors.statusSuccessSurface,
                    borderRadius: NoorRadii.pill,
                  ),
                  child: Text(
                    'Tap bar for counts',
                    style: NoorTypography.captionCompact.copyWith(
                      fontWeight: FontWeight.w600,
                      color: NoorColors.statusSuccess,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < stats.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _buildRhythmBarRow(stats[i]),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                _buildLegendItem('On Time', _onTimeColor, onDark: false),
                const SizedBox(width: 14),
                _buildLegendItem('Late', _lateColor, onDark: false),
                const SizedBox(width: 14),
                _buildLegendItem('Qada', _qadaColor, onDark: false),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRhythmBarRow(PrayerRhythmStat stat) {
    final expanded = _expandedPrayer == stat.prayer;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        setState(() {
          _expandedPrayer = expanded ? null : stat.prayer;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 96,
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        _prayerShortName(stat.prayer),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: NoorTypography.labelTab.copyWith(
                          color: NoorColors.textPrimary,
                        ),
                      ),
                    ),
                    if (stat.isAnchor) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: NoorColors.statusSuccess,
                      ),
                    ] else if (stat.isFocusTarget) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.flag_rounded,
                        size: 13,
                        color: Color(0xFFD08C00),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 10,
                    child: Row(
                      children: [
                        if (stat.onTimePct > 0)
                          Expanded(
                            flex: stat.onTimePct,
                            child: Container(color: _onTimeColor),
                          ),
                        if (stat.latePct > 0)
                          Expanded(
                            flex: stat.latePct,
                            child: Container(color: _lateColor),
                          ),
                        if (stat.qadaPct > 0)
                          Expanded(
                            flex: stat.qadaPct,
                            child: Container(color: _qadaColor),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 38,
                child: Text(
                  '${stat.onTimePct}%',
                  textAlign: TextAlign.end,
                  style: NoorTypography.captionCompact.copyWith(
                    color: NoorColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (expanded) ...[
            const SizedBox(height: 5),
            Padding(
              padding: const EdgeInsets.only(left: 96),
              child: Text(
                '${stat.onTimeCount} On Time · ${stat.lateCount} Late · ${stat.qadaCount} Qada',
                style: NoorTypography.captionCompact.copyWith(
                  color: NoorColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    String label,
    Color color, {
    required bool onDark,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: NoorTypography.captionCompact.copyWith(
            color: onDark
                ? const Color(0xFFA7B0A2)
                : NoorColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildEarlyStateCard(ReportsViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
        decoration: BoxDecoration(
          color: NoorColors.surfaceCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: NoorColors.borderSubtle),
          boxShadow: NoorShadows.card,
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: NoorColors.statusSuccessSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.spa_outlined,
                color: NoorColors.statusSuccess,
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Building your quiet rhythm',
              textAlign: TextAlign.center,
              style: NoorTypography.headingSection,
            ),
            const SizedBox(height: 6),
            Text(
              'You have ${vm.loggedDaysCount} of 3 initial days recorded. Once 3 days are logged, gentle prayer insights and your 4-week matrix will appear here.',
              textAlign: TextAlign.center,
              style: NoorTypography.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhereToFocusSection(List<FocusPatternItem> patterns) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
        decoration: BoxDecoration(
          color: NoorColors.surfaceCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: NoorColors.borderSubtle),
          boxShadow: NoorShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Where to Focus',
                  style: NoorTypography.headingSection,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: NoorColors.statusSuccessSurface,
                    borderRadius: NoorRadii.pill,
                  ),
                  child: Text(
                    '${patterns.length} Guides',
                    style: NoorTypography.captionDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: NoorColors.statusSuccess,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < patterns.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _buildPatternCard(patterns[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPatternCard(FocusPatternItem item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NoorColors.surfaceControl,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NoorColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: NoorColors.statusSuccessSurface,
              borderRadius: NoorRadii.pill,
            ),
            child: Text(
              item.badgeLabel,
              style: NoorTypography.captionCompact.copyWith(
                color: NoorColors.statusSuccess,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(item.title, style: NoorTypography.labelPrayer),
          const SizedBox(height: 4),
          Text(item.subtitle, style: NoorTypography.bodySmall),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              color: NoorColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(
                  color: NoorColors.accentPrimary,
                  width: 3,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"${item.hadithQuote}"',
                  style: NoorTypography.captionDefault.copyWith(
                    color: NoorColors.textPrimary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.hadithSource,
                  style: NoorTypography.captionCompact.copyWith(
                    color: NoorColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          NoorPressScale(
            child: InkWell(
              borderRadius: NoorRadii.pill,
              onTap: () => _showPatternActionFeedback(item),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: NoorColors.surfaceCard,
                  borderRadius: NoorRadii.pill,
                  border: Border.all(color: NoorColors.borderSubtle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.actionLabel,
                      style: NoorTypography.captionCompact.copyWith(
                        fontWeight: FontWeight.w600,
                        color: NoorColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: NoorColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayWeekendCard(ReportsViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        decoration: BoxDecoration(
          color: NoorColors.surfaceCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: NoorColors.borderSubtle),
          boxShadow: NoorShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weekday vs. Weekend', style: NoorTypography.headingSection),
            const SizedBox(height: 12),
            _buildSplitCompareBar(
              label: 'Weekdays (Mon–Fri)',
              pct: vm.weekdayOnTimePct,
              color: _onTimeColor,
            ),
            const SizedBox(height: 10),
            _buildSplitCompareBar(
              label: 'Weekends (Sat–Sun)',
              pct: vm.weekendOnTimePct,
              color: _lateColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSplitCompareBar({
    required String label,
    required int pct,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: NoorTypography.bodySmall),
            const Spacer(),
            Text(
              '$pct% On Time',
              style: NoorTypography.captionCompact.copyWith(
                fontWeight: FontWeight.w700,
                color: NoorColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: pct / 100.0,
            minHeight: 8,
            backgroundColor: NoorColors.surfaceControl,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildContextualHadithCard(List<ContextualHadith> hadiths) {
    final hadith = hadiths[_hadithIndex % hadiths.length];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
        decoration: BoxDecoration(
          color: NoorColors.surfaceCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: NoorColors.accentPrimary.withValues(alpha: 0.35),
          ),
          boxShadow: NoorShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  size: 16,
                  color: NoorColors.statusSuccess,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hadith.contextLabel.toUpperCase(),
                    style: NoorTypography.labelOverline.copyWith(
                      color: NoorColors.statusSuccess,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_showArabic) ...[
              Text(
                hadith.arabicText,
                textDirection: TextDirection.rtl,
                style: NoorTypography.headingSection.copyWith(
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              '"${hadith.translation}"',
              style: NoorTypography.bodyStory,
            ),
            const SizedBox(height: 8),
            Text(
              hadith.source,
              style: NoorTypography.captionDefault.copyWith(
                color: NoorColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _showArabic = !_showArabic),
                  icon: Icon(
                    _showArabic
                        ? Icons.visibility_off_outlined
                        : Icons.translate_rounded,
                    size: 16,
                  ),
                  label: Text(_showArabic ? 'Hide Arabic' : 'Show Arabic'),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _hadithIndex = (_hadithIndex + 1) % hadiths.length;
                    });
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Another hadith'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDotMatrixCard(List<MatrixDayColumn> days) {
    final perfectDaysCount = days.where((d) => d.isPerfectDay).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        decoration: BoxDecoration(
          color: NoorColors.surfaceCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: NoorColors.borderSubtle),
          boxShadow: NoorShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '4-Week Rhythm',
                  style: NoorTypography.headingSection,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: NoorColors.statusSuccessSurface,
                    borderRadius: NoorRadii.pill,
                  ),
                  child: Text(
                    '$perfectDaysCount Perfect · Tap day',
                    style: NoorTypography.captionCompact.copyWith(
                      fontWeight: FontWeight.w600,
                      color: NoorColors.statusSuccess,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const SizedBox(width: 18),
                for (var w = 1; w <= 4; w++)
                  Expanded(
                    child: Text(
                      'W$w',
                      textAlign: TextAlign.center,
                      style: NoorTypography.captionCompact.copyWith(
                        color: NoorColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    for (final prayer in ObligatoryPrayer.values)
                      Container(
                        height: 18,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          _prayerShortName(prayer).substring(0, 1),
                          style: NoorTypography.captionCompact.copyWith(
                            fontWeight: FontWeight.w600,
                            color: NoorColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final day in days)
                        Expanded(
                          child: InkWell(
                            key: ValueKey(
                              'matrix_day_${PrayerDayUtils.formatPrayerDayKey(day.date)}',
                            ),
                            borderRadius: BorderRadius.circular(4),
                            onTap: () => _openDayInspectSheet(day),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 12,
                                  child: day.isPerfectDay
                                      ? const Icon(
                                          Icons.star_rounded,
                                          size: 9,
                                          color: NoorColors.accentPrimary,
                                        )
                                      : null,
                                ),
                                for (final prayer in ObligatoryPrayer.values)
                                  Container(
                                    height: 18,
                                    alignment: Alignment.center,
                                    child: Container(
                                      width: 7,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: _statusFillColor(
                                          day.statuses[prayer] ??
                                              ReportSlotStatus.exemptOrUnlogged,
                                          onDark: false,
                                        ),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _buildLegendItem('On Time', _onTimeColor, onDark: false),
                _buildLegendItem('Late', _lateColor, onDark: false),
                _buildLegendItem('Qada', _qadaColor, onDark: false),
                _buildLegendItem(
                  'Exempt / Unlogged',
                  NoorColors.surfaceControl,
                  onDark: false,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsistencyRingPainter extends CustomPainter {
  const _ConsistencyRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 10) / 2;
    const strokeWidth = 10.0;

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final arcPaint = Paint()
      ..color = NoorColors.accentPrimary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ConsistencyRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
