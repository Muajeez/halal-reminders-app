/// View-models and offline placeholder data for the Reports tab.
/// Designed so real local Drift queries can replace [ReportsMockData]
/// later without changing [ReportsScreen].
library;

import 'package:flutter/foundation.dart';

import '../../core/utils/prayer_day_utils.dart';

enum ReportPeriod {
  days7,
  days14,
  days30,
  total,
}

enum ReportSlotStatus {
  onTime,
  late,
  qada,
  exemptOrUnlogged,
}

@immutable
class PrayerRhythmStat {
  const PrayerRhythmStat({
    required this.prayer,
    required this.onTimePct,
    required this.latePct,
    required this.qadaPct,
    required this.onTimeCount,
    required this.lateCount,
    required this.qadaCount,
    this.isAnchor = false,
    this.isFocusTarget = false,
  });

  final ObligatoryPrayer prayer;
  final int onTimePct;
  final int latePct;
  final int qadaPct;
  final int onTimeCount;
  final int lateCount;
  final int qadaCount;
  final bool isAnchor;
  final bool isFocusTarget;
}

@immutable
class FocusPatternItem {
  const FocusPatternItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.hadithQuote,
    required this.hadithSource,
    required this.actionLabel,
    required this.actionMessage,
  });

  final String id;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final String hadithQuote;
  final String hadithSource;
  final String actionLabel;
  final String actionMessage;
}

@immutable
class ContextualHadith {
  const ContextualHadith({
    required this.contextLabel,
    required this.translation,
    required this.source,
    required this.arabicText,
  });

  final String contextLabel;
  final String translation;
  final String source;
  final String arabicText;
}

@immutable
class MatrixDayColumn {
  const MatrixDayColumn({
    required this.date,
    required this.statuses,
    this.isExempt = false,
    this.isPerfectDay = false,
    this.noorPointsTenths = 0,
  });

  final DateTime date;
  final Map<ObligatoryPrayer, ReportSlotStatus> statuses;
  final bool isExempt;
  final bool isPerfectDay;
  final int noorPointsTenths;

  int get onTimeCount => statuses.values
      .where((s) => s == ReportSlotStatus.onTime)
      .length;

  int get loggedCount => statuses.values
      .where((s) => s != ReportSlotStatus.exemptOrUnlogged)
      .length;
}

@immutable
class ReportsViewModel {
  const ReportsViewModel({
    required this.period,
    required this.loggedDaysCount,
    required this.exemptDaysExcluded,
    required this.onTimePct,
    required this.latePct,
    required this.qadaPct,
    required this.deltaVsPreviousPct,
    required this.currentStreakDays,
    required this.bestStreakDays,
    required this.allFiveDaysCount,
    required this.totalWindowDays,
    required this.weekdayOnTimePct,
    required this.weekendOnTimePct,
    required this.prayerStats,
    required this.focusPatterns,
    required this.hadiths,
    required this.matrixDays,
  });

  final ReportPeriod period;
  final int loggedDaysCount;
  final int exemptDaysExcluded;
  final int onTimePct;
  final int latePct;
  final int qadaPct;
  final int deltaVsPreviousPct;
  final int currentStreakDays;
  final int bestStreakDays;
  final int allFiveDaysCount;
  final int totalWindowDays;
  final int weekdayOnTimePct;
  final int weekendOnTimePct;
  final List<PrayerRhythmStat> prayerStats;
  final List<FocusPatternItem> focusPatterns;
  final List<ContextualHadith> hadiths;
  final List<MatrixDayColumn> matrixDays;

  bool get isEarlyState => loggedDaysCount < 3;

  String get headlineMetric =>
      '$onTimePct% On Time · $latePct% Late · $qadaPct% Qada';
}

abstract final class ReportsMockData {
  static const List<ContextualHadith> _contextualHadiths = [
    ContextualHadith(
      contextLabel: 'Relevant to your recent rhythm',
      translation:
          'The most beloved deeds to Allah are those that are most consistent, even if they are small.',
      source: 'Sahih al-Bukhari 6464 · Sahih Muslim 783',
      arabicText:
          'أَحَبُّ الأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ',
    ),
    ContextualHadith(
      contextLabel: 'Steady care for the middle prayers',
      translation:
          'Whoever prays the two cool prayers (Fajr and Asr) will enter Paradise.',
      source: 'Sahih al-Bukhari 574 · Sahih Muslim 635',
      arabicText:
          'مَنْ صَلَّى الْبَرْدَيْنِ دَخَلَ الْجَنَّةَ',
    ),
    ContextualHadith(
      contextLabel: 'Gentleness when catching up',
      translation:
          'If one of you forgets a prayer or sleeps through it, let him pray it as soon as he remembers it.',
      source: 'Sahih Muslim 684',
      arabicText:
          'مَنْ نَسِيَ صَلَاةً أَوْ نَامَ عَنْهَا فَكَفَّارَتُهَا أَنْ يُصَلِّيَهَا إِذَا ذَكَرَهَا',
    ),
  ];

  static ReportsViewModel forPeriod(
    ReportPeriod period, {
    bool earlyState = false,
  }) {
    final matrix = _build28DayMatrix(earlyState: earlyState);
    if (earlyState) {
      return ReportsViewModel(
        period: period,
        loggedDaysCount: 2,
        exemptDaysExcluded: 0,
        onTimePct: 0,
        latePct: 0,
        qadaPct: 0,
        deltaVsPreviousPct: 0,
        currentStreakDays: 2,
        bestStreakDays: 2,
        allFiveDaysCount: 1,
        totalWindowDays: 14,
        weekdayOnTimePct: 0,
        weekendOnTimePct: 0,
        prayerStats: const [],
        focusPatterns: const [],
        hadiths: _contextualHadiths,
        matrixDays: matrix,
      );
    }

    if (period == ReportPeriod.days7) {
      return ReportsViewModel(
        period: period,
        loggedDaysCount: 7,
        exemptDaysExcluded: 0,
        onTimePct: 83,
        latePct: 11,
        qadaPct: 6,
        deltaVsPreviousPct: 8,
        currentStreakDays: 6,
        bestStreakDays: 7,
        allFiveDaysCount: 6,
        totalWindowDays: 7,
        weekdayOnTimePct: 86,
        weekendOnTimePct: 75,
        prayerStats: const [
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.fajr,
            onTimePct: 80,
            latePct: 14,
            qadaPct: 6,
            onTimeCount: 5,
            lateCount: 1,
            qadaCount: 1,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.dhuhr,
            onTimePct: 86,
            latePct: 14,
            qadaPct: 0,
            onTimeCount: 6,
            lateCount: 1,
            qadaCount: 0,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.asr,
            onTimePct: 72,
            latePct: 14,
            qadaPct: 14,
            onTimeCount: 5,
            lateCount: 1,
            qadaCount: 1,
            isFocusTarget: true,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.maghrib,
            onTimePct: 95,
            latePct: 5,
            qadaPct: 0,
            onTimeCount: 7,
            lateCount: 0,
            qadaCount: 0,
            isAnchor: true,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.isha,
            onTimePct: 82,
            latePct: 12,
            qadaPct: 6,
            onTimeCount: 6,
            lateCount: 1,
            qadaCount: 0,
          ),
        ],
        focusPatterns: const [
          FocusPatternItem(
            id: 'asr_week',
            title: 'Protecting Asr mid-week',
            subtitle:
                'One late and one missed Asr this week occurred between afternoon tasks.',
            badgeLabel: 'Asr Care',
            hadithQuote:
                'Whoever prays the two cool prayers (Fajr and Asr) will enter Paradise.',
            hadithSource: 'Sahih al-Bukhari 574 · Sahih Muslim 635',
            actionLabel: 'Set 15m nudge',
            actionMessage:
                'Preview: Gentle 15-minute mid-Asr reminder set.',
          ),
          FocusPatternItem(
            id: 'fajr_week',
            title: 'Keep Fajr steady this week',
            subtitle:
                '5 of 7 Fajr prayers on time — keeping a consistent sleep wind-down protects the morning.',
            badgeLabel: 'Fajr Care',
            hadithQuote:
                'Whoever prays the morning prayer (Fajr) is under the protection of Allah.',
            hadithSource: 'Sahih Muslim 657',
            actionLabel: 'Save Fajr niyyah',
            actionMessage:
                'Preview: Fajr intention note saved.',
          ),
        ],
        hadiths: _contextualHadiths,
        matrixDays: matrix,
      );
    }

    if (period == ReportPeriod.total) {
      return ReportsViewModel(
        period: period,
        loggedDaysCount: 86,
        exemptDaysExcluded: 5,
        onTimePct: 76,
        latePct: 15,
        qadaPct: 9,
        deltaVsPreviousPct: 5,
        currentStreakDays: 6,
        bestStreakDays: 18,
        allFiveDaysCount: 68,
        totalWindowDays: 86,
        weekdayOnTimePct: 80,
        weekendOnTimePct: 64,
        prayerStats: const [
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.fajr,
            onTimePct: 70,
            latePct: 18,
            qadaPct: 12,
            onTimeCount: 60,
            lateCount: 15,
            qadaCount: 11,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.dhuhr,
            onTimePct: 83,
            latePct: 12,
            qadaPct: 5,
            onTimeCount: 71,
            lateCount: 10,
            qadaCount: 5,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.asr,
            onTimePct: 65,
            latePct: 21,
            qadaPct: 14,
            onTimeCount: 56,
            lateCount: 18,
            qadaCount: 12,
            isFocusTarget: true,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.maghrib,
            onTimePct: 88,
            latePct: 9,
            qadaPct: 3,
            onTimeCount: 76,
            lateCount: 8,
            qadaCount: 2,
            isAnchor: true,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.isha,
            onTimePct: 74,
            latePct: 16,
            qadaPct: 10,
            onTimeCount: 64,
            lateCount: 14,
            qadaCount: 8,
          ),
        ],
        focusPatterns: const [
          FocusPatternItem(
            id: 'asr_total',
            title: 'Long-term Asr consistency',
            subtitle:
                'Across 86 days, Asr has the most late logs — a midday wudu habit lifts your whole afternoon.',
            badgeLabel: 'Asr Care',
            hadithQuote:
                'Whoever misses the Asr prayer, it is as if he lost his family and property.',
            hadithSource: 'Sahih al-Bukhari 552',
            actionLabel: 'Set 15m nudge',
            actionMessage:
                'Preview: Gentle 15-minute mid-Asr reminder set.',
          ),
          FocusPatternItem(
            id: 'qada_total',
            title: 'Steady all-time Qada follow-through',
            subtitle:
                'Most missed prayers were followed up promptly — keep praying Qada as soon as you remember.',
            badgeLabel: 'Qada Care',
            hadithQuote:
                'If one of you forgets a prayer or sleeps through it, let him pray it as soon as he remembers it.',
            hadithSource: 'Sahih Muslim 684',
            actionLabel: 'View Qada tip',
            actionMessage:
                'Preview: Offer missed prayer calmly upon remembering.',
          ),
        ],
        hadiths: _contextualHadiths,
        matrixDays: matrix,
      );
    }

    if (period == ReportPeriod.days30) {
      return ReportsViewModel(
        period: period,
        loggedDaysCount: 28,
        exemptDaysExcluded: 2,
        onTimePct: 74,
        latePct: 17,
        qadaPct: 9,
        deltaVsPreviousPct: 4,
        currentStreakDays: 6,
        bestStreakDays: 14,
        allFiveDaysCount: 21,
        totalWindowDays: 28,
        weekdayOnTimePct: 78,
        weekendOnTimePct: 63,
        prayerStats: const [
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.fajr,
            onTimePct: 68,
            latePct: 20,
            qadaPct: 12,
            onTimeCount: 19,
            lateCount: 6,
            qadaCount: 3,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.dhuhr,
            onTimePct: 82,
            latePct: 14,
            qadaPct: 4,
            onTimeCount: 23,
            lateCount: 4,
            qadaCount: 1,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.asr,
            onTimePct: 64,
            latePct: 22,
            qadaPct: 14,
            onTimeCount: 18,
            lateCount: 6,
            qadaCount: 4,
            isFocusTarget: true,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.maghrib,
            onTimePct: 86,
            latePct: 10,
            qadaPct: 4,
            onTimeCount: 24,
            lateCount: 3,
            qadaCount: 1,
            isAnchor: true,
          ),
          PrayerRhythmStat(
            prayer: ObligatoryPrayer.isha,
            onTimePct: 70,
            latePct: 19,
            qadaPct: 11,
            onTimeCount: 20,
            lateCount: 5,
            qadaCount: 3,
          ),
        ],
        focusPatterns: const [
          FocusPatternItem(
            id: 'asr_late',
            title: 'Protecting Asr before Maghrib',
            subtitle:
                '22% of Asr prayers were prayed near sunset. Making wudu 15 minutes early helps protect its window.',
            badgeLabel: 'Asr Care',
            hadithQuote:
                'Whoever prays the two cool prayers (Fajr and Asr) will enter Paradise.',
            hadithSource: 'Sahih al-Bukhari 574 · Sahih Muslim 635',
            actionLabel: 'Set 15m nudge',
            actionMessage:
                'Preview: Gentle 15-minute mid-Asr reminder set.',
          ),
          FocusPatternItem(
            id: 'weekend_dip',
            title: 'Strengthening weekend Fajr',
            subtitle:
                'Weekend Fajr softens slightly (54%). Keeping a consistent sleep time and dua before bed helps.',
            badgeLabel: 'Fajr Care',
            hadithQuote:
                'Whoever prays the morning prayer (Fajr) is under the protection of Allah.',
            hadithSource: 'Sahih Muslim 657',
            actionLabel: 'Save Fajr niyyah',
            actionMessage:
                'Preview: Fajr intention & wake-up reminder saved.',
          ),
          FocusPatternItem(
            id: 'qada_gentle',
            title: 'Making up missed prayers promptly',
            subtitle:
                'Offering Qada as soon as you remember keeps your heart light and avoids a backlog.',
            badgeLabel: 'Qada Care',
            hadithQuote:
                'If one of you forgets a prayer or sleeps through it, let him pray it as soon as he remembers it.',
            hadithSource: 'Sahih Muslim 684',
            actionLabel: 'View Qada tip',
            actionMessage:
                'Preview: Offer missed prayer before or right after the next Fard.',
          ),
        ],
        hadiths: _contextualHadiths,
        matrixDays: matrix,
      );
    }

    return ReportsViewModel(
      period: period,
      loggedDaysCount: 13,
      exemptDaysExcluded: 1,
      onTimePct: 78,
      latePct: 14,
      qadaPct: 8,
      deltaVsPreviousPct: 6,
      currentStreakDays: 6,
      bestStreakDays: 12,
      allFiveDaysCount: 11,
      totalWindowDays: 13,
      weekdayOnTimePct: 82,
      weekendOnTimePct: 66,
      prayerStats: const [
        PrayerRhythmStat(
          prayer: ObligatoryPrayer.fajr,
          onTimePct: 72,
          latePct: 16,
          qadaPct: 12,
          onTimeCount: 9,
          lateCount: 2,
          qadaCount: 2,
        ),
        PrayerRhythmStat(
          prayer: ObligatoryPrayer.dhuhr,
          onTimePct: 85,
          latePct: 10,
          qadaPct: 5,
          onTimeCount: 11,
          lateCount: 1,
          qadaCount: 1,
        ),
        PrayerRhythmStat(
          prayer: ObligatoryPrayer.asr,
          onTimePct: 66,
          latePct: 22,
          qadaPct: 12,
          onTimeCount: 8,
          lateCount: 3,
          qadaCount: 2,
          isFocusTarget: true,
        ),
        PrayerRhythmStat(
          prayer: ObligatoryPrayer.maghrib,
          onTimePct: 90,
          latePct: 8,
          qadaPct: 2,
          onTimeCount: 12,
          lateCount: 1,
          qadaCount: 0,
          isAnchor: true,
        ),
        PrayerRhythmStat(
          prayer: ObligatoryPrayer.isha,
          onTimePct: 77,
          latePct: 14,
          qadaPct: 9,
          onTimeCount: 10,
          lateCount: 2,
          qadaCount: 1,
        ),
      ],
      focusPatterns: const [
        FocusPatternItem(
          id: 'asr_rushed',
          title: 'Protecting Asr before sunset',
          subtitle:
              'Most late Asr logs happen in the final 20 minutes. A brief pause mid-afternoon helps you pray calmly.',
          badgeLabel: 'Asr Care',
          hadithQuote:
              'Whoever prays the two cool prayers (Fajr and Asr) will enter Paradise.',
          hadithSource: 'Sahih al-Bukhari 574 · Sahih Muslim 635',
          actionLabel: 'Set mid-window nudge',
          actionMessage:
              'Preview: Gentle mid-Asr reminder set.',
        ),
        FocusPatternItem(
          id: 'fajr_missed',
          title: 'Guarding Fajr with early rest',
          subtitle:
              'Missed Fajr days often follow late nights. Reciting Ayat al-Kursi and sleeping early supports waking up.',
          badgeLabel: 'Fajr Care',
          hadithQuote:
              'Whoever prays the morning prayer (Fajr) is under the protection of Allah.',
          hadithSource: 'Sahih Muslim 657',
          actionLabel: 'Save Fajr niyyah',
          actionMessage:
              'Preview: Fajr intention note saved.',
        ),
        FocusPatternItem(
          id: 'qada_recovery',
          title: 'Gentle Qada follow-through',
          subtitle:
              'You caught up on missed prayers within 24 hours — keep praying Qada immediately upon remembering.',
          badgeLabel: 'Qada Care',
          hadithQuote:
              'If one of you forgets a prayer or sleeps through it, let him pray it as soon as he remembers it.',
          hadithSource: 'Sahih Muslim 684',
          actionLabel: 'View Qada tip',
          actionMessage:
              'Preview: Pray Qada calmly as soon as you remember.',
        ),
      ],
      hadiths: _contextualHadiths,
      matrixDays: matrix,
    );
  }

  static List<MatrixDayColumn> _build28DayMatrix({required bool earlyState}) {
    final today = PrayerDayUtils.normalizeDate(DateTime.now());
    return List<MatrixDayColumn>.generate(28, (index) {
      final date = today.subtract(Duration(days: 27 - index));
      if (earlyState) {
        final isRecentLogged = index >= 26;
        return MatrixDayColumn(
          date: date,
          statuses: {
            for (final prayer in ObligatoryPrayer.values)
              prayer: isRecentLogged
                  ? (prayer == ObligatoryPrayer.asr
                      ? ReportSlotStatus.late
                      : ReportSlotStatus.onTime)
                  : ReportSlotStatus.exemptOrUnlogged,
          },
          noorPointsTenths: isRecentLogged ? 85 : 0,
        );
      }

      final isExemptDay = index == 10 || index == 11;
      if (isExemptDay) {
        return MatrixDayColumn(
          date: date,
          isExempt: true,
          statuses: {
            for (final prayer in ObligatoryPrayer.values)
              prayer: ReportSlotStatus.exemptOrUnlogged,
          },
          noorPointsTenths: 0,
        );
      }

      final statuses = <ObligatoryPrayer, ReportSlotStatus>{
        ObligatoryPrayer.fajr: (index % 7 == 5)
            ? ReportSlotStatus.qada
            : (index % 4 == 0
                ? ReportSlotStatus.late
                : ReportSlotStatus.onTime),
        ObligatoryPrayer.dhuhr: (index % 9 == 0)
            ? ReportSlotStatus.late
            : ReportSlotStatus.onTime,
        ObligatoryPrayer.asr: (index % 5 == 0)
            ? ReportSlotStatus.qada
            : (index % 3 == 0
                ? ReportSlotStatus.late
                : ReportSlotStatus.onTime),
        ObligatoryPrayer.maghrib: (index == 15)
            ? ReportSlotStatus.late
            : ReportSlotStatus.onTime,
        ObligatoryPrayer.isha: (index % 8 == 2)
            ? ReportSlotStatus.late
            : (index == 6
                ? ReportSlotStatus.qada
                : ReportSlotStatus.onTime),
      };
      final isPerfect = statuses.values.every(
        (s) => s == ReportSlotStatus.onTime,
      );
      final onTimeCount = statuses.values
          .where((s) => s == ReportSlotStatus.onTime)
          .length;
      final lateCount = statuses.values
          .where((s) => s == ReportSlotStatus.late)
          .length;
      final tenths = (onTimeCount * 14) + (lateCount * 5) + (isPerfect ? 20 : 0);

      return MatrixDayColumn(
        date: date,
        statuses: statuses,
        isPerfectDay: isPerfect,
        noorPointsTenths: tenths,
      );
    }, growable: false);
  }
}
