/// Visual-only redesign concept for the Home screen ("Editorial Sanctuary").
/// Uses local mock state only (no Drift/Riverpod backend wiring).
library;

import 'package:flutter/material.dart';

import '../../core/constants/catalog_registry.dart';
import '../../theme/noor_press_scale.dart';

class HomeRedesignPreview extends StatefulWidget {
  const HomeRedesignPreview({super.key});

  @override
  State<HomeRedesignPreview> createState() => _HomeRedesignPreviewState();
}

class _HomeRedesignPreviewState extends State<HomeRedesignPreview> {
  static const _bgCanvas = Color(0xFFF7F7F2);
  static const _surfaceWhite = Color(0xFFFFFFFF);
  static const _surfaceMuted = Color(0xFFEEEEEC);
  static const _darkForest = Color(0xFF1B2118);
  static const _accentLime = Color(0xFF71AD00);
  static const _sageSurface = Color(0xFFE9F2DA);
  static const _textDark = Color(0xFF1B2118);
  static const _textMuted = Color(0xFF6B7366);
  static const _borderSoft = Color(0xFFE2E4DC);

  int _selectedDayIndex = 6; // Today
  int _selectedTabIndex = 0; // 0 = Home, 1 = Journey, 2 = Cards, 3 = Profile
  int _cardFilterIndex = 0; // 0 = All, 1 = Collected, 2 = To Unlock
  int _previewEffortPoints = 1;
  late final Set<String> _unlockedCardIds =
      CatalogRegistry.allSahabaCards.take(2).map((c) => c.id).toSet();
  final Set<String> _loggedPrayers = {'Fajr', 'Dhuhr'};
  final Set<String> _extras = {'Witr'};

  static const _days = [
    (day: 'Fri', date: 27, done: true),
    (day: 'Sat', date: 28, done: true),
    (day: 'Sun', date: 29, done: true),
    (day: 'Mon', date: 30, done: false),
    (day: 'Tue', date: 1, done: true),
    (day: 'Wed', date: 2, done: true),
    (day: 'Thu', date: 3, done: false),
  ];

  static const _prayers = [
    (name: 'Fajr', time: '5:14 AM', icon: Icons.wb_twilight_rounded, status: 'In Jamaat'),
    (name: 'Dhuhr', time: '12:18 PM', icon: Icons.wb_sunny_outlined, status: 'On Time'),
    (name: 'Asr', time: '3:42 PM', icon: Icons.wb_sunny_rounded, status: 'Now'),
    (name: 'Maghrib', time: '5:49 PM', icon: Icons.nights_stay_outlined, status: 'Upcoming'),
    (name: 'Isha', time: '7:08 PM', icon: Icons.bedtime_outlined, status: 'Upcoming'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgCanvas,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment(0.0, 0.38),
            colors: [
              Color(0xFFE4F2C4),
              Color(0xFFF3F7E6),
              _bgCanvas,
            ],
          ),
        ),
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            child: switch (_selectedTabIndex) {
              1 => _buildJourneyTabView(),
              2 => _buildCardsTabView(),
              3 => _buildProfileTabView(),
              _ => _buildHomeTabView(),
            },
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: _darkForest,
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F1B2118),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildPreviewNavTab(
                  index: 0,
                  label: 'Home',
                  icon: Icons.home_rounded,
                ),
                _buildPreviewNavTab(
                  index: 1,
                  label: 'Journey',
                  icon: Icons.auto_graph_rounded,
                ),
                _buildPreviewNavTab(
                  index: 2,
                  label: 'Cards',
                  icon: Icons.style_rounded,
                ),
                _buildPreviewNavTab(
                  index: 3,
                  label: 'Profile',
                  icon: Icons.person_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeTabView() {
    return ListView(
      key: const ValueKey('preview_home'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildTopPillBar(),
        const SizedBox(height: 18),
        _buildDarkMilestoneCard(),
        const SizedBox(height: 18),
        _buildCapsuleWeekStrip(),
        const SizedBox(height: 22),
        _buildSectionHeader(
          'Today\'s prayers',
          '${_loggedPrayers.length} of 5 logged',
        ),
        const SizedBox(height: 10),
        _buildPrayerTimeline(),
        const SizedBox(height: 22),
        _buildSectionHeader('Optional prayers', 'Extra reward'),
        const SizedBox(height: 10),
        _buildOptionalBentoRow(),
      ],
    );
  }

  Widget _buildJourneyTabView() {
    const currentPoints = 59;
    const nextTarget = 80;
    final remaining = nextTarget - currentPoints;

    final milestones = [
      (
        title: 'Keeper of Light',
        pointsLabel: 'Unlocked',
        targetPts: 0,
        desc: 'Seven completed days, with all five prayers recorded each day.',
        howTo: 'Earned! Keep logging your daily prayers to preserve your light.',
        locked: false,
        isNext: false,
      ),
      (
        title: 'First Light',
        pointsLabel: '80 Points',
        targetPts: 80,
        desc: 'Reach 80 Noor Points to ignite your first path milestone.',
        howTo: 'Need $remaining more pts. Earn +5/day for 5 prayers, +2 daily bonus, +1 Witr, +3 Tahajjud.',
        locked: false,
        isNext: true,
      ),
      (
        title: 'Dawn Keeper',
        pointsLabel: '160 Points',
        targetPts: 160,
        desc: 'Guard your Fajr & daily prayers consistently to reach 160 Noor Points.',
        howTo: 'Unlocks at 160 Noor Points (+101 pts from your current balance).',
        locked: true,
        isNext: false,
      ),
      (
        title: 'Steady Heart',
        pointsLabel: '240 Points',
        targetPts: 240,
        desc: 'Build unwavering rhythm across obligatory prayers and sunnah.',
        howTo: 'Unlocks at 240 Noor Points. Friday Jumu\'ah awards 2 pts.',
        locked: true,
        isNext: false,
      ),
      (
        title: 'Fajr Guardian',
        pointsLabel: '320 Points',
        targetPts: 320,
        desc: 'Rise before dawn and earn +1 Effort Point for Sahaba Cards.',
        howTo: 'Unlocks at 320 Noor Points alongside a new Sahaba Card unlock.',
        locked: true,
        isNext: false,
      ),
      (
        title: 'Night Seeker',
        pointsLabel: '400 Points',
        targetPts: 400,
        desc: 'Illuminate your nights with Witr (+1) and Tahajjud (+3).',
        howTo: 'Unlocks at 400 Noor Points through consistent day & night worship.',
        locked: true,
        isNext: false,
      ),
      (
        title: 'Jumu\'ah Light',
        pointsLabel: '500 Points',
        targetPts: 500,
        desc: 'Honour every Friday congregation on your steady spiritual path.',
        howTo: 'Unlocks at 500 Noor Points.',
        locked: true,
        isNext: false,
      ),
      (
        title: 'Sahaba Companion',
        pointsLabel: '650 Points',
        targetPts: 650,
        desc: 'Walk in the footsteps of the companions with steadfast devotion.',
        howTo: 'Unlocks at 650 Noor Points.',
        locked: true,
        isNext: false,
      ),
      (
        title: 'Steadfast Soul',
        pointsLabel: '800 Points',
        targetPts: 800,
        desc: 'A luminous milestone of long-term prayer consistency.',
        howTo: 'Unlocks at 800 Noor Points.',
        locked: true,
        isNext: false,
      ),
    ];

    return SingleChildScrollView(
      key: const ValueKey('preview_journey'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dark Hero Showcase
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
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
              children: [
                // Top Bar inside Hero
                Row(
                  children: [
                    NoorPressScale(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => setState(() => _selectedTabIndex = 0),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.09),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Amina\'s Journey',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 14,
                            color: _accentLime,
                          ),
                          SizedBox(width: 5),
                          Text(
                            '$currentPoints pts',
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'IDENTITY TITLE UNLOCKED',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.8,
                    color: Color(0xFF9EA899),
                  ),
                ),
                const SizedBox(height: 16),
                // Hero Hexagonal Lantern Medal with radial spotlight
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 132,
                      height: 132,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            _accentLime.withValues(alpha: 0.16),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 106,
                      height: 116,
                      child: CustomPaint(painter: _HexLanternMedalPainter()),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Keeper of Light',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const SizedBox(
                  width: 280,
                  child: Text(
                    'Seven completed days, with all five prayers recorded each day.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12.5,
                      height: 1.45,
                      color: Color(0xFFA7B0A2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Next Milestone Progress Strip
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text(
                            'Next: First Light (80 pts)',
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Spacer(),
                          Text(
                            '$currentPoints / $nextTarget pts',
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _accentLime,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: currentPoints / nextTarget,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            _accentLime,
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '$remaining more Noor Points to unlock · +5 prayers, +2 bonus, +1 Witr, +3 Tahajjud',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 10.5,
                          color: Color(0xFF9EA899),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Light Canvas: Upcoming Journey Grid Card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
              decoration: BoxDecoration(
                color: _surfaceWhite,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: _borderSoft),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A1B2118),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Upcoming Journey',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _textDark,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5E7),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          '1 / 9 Unlocked',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF476A00),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: milestones.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 8,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final m = milestones[index];
                      final isHighlighted = !m.locked || m.isNext;
                      return NoorPressScale(
                        child: GestureDetector(
                          onTap: () => _showJourneyMilestoneSheet(m),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 58,
                                height: 64,
                                child: CustomPaint(
                                  painter: _HexLanternMedalPainter(
                                    locked: m.locked,
                                    isNext: m.isNext,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                m.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: isHighlighted
                                      ? _textDark
                                      : const Color(0xFF8B9186),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                m.pointsLabel,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 10.5,
                                  fontWeight: m.isNext
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: m.isNext
                                      ? const Color(0xFF568000)
                                      : isHighlighted
                                          ? _textMuted
                                          : const Color(0xFFA6ACA1),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: isHighlighted
                                    ? const Color(0xFF6B9E00)
                                    : const Color(0xFFB3CA7B),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showJourneyMilestoneSheet(
    ({
      String title,
      String pointsLabel,
      int targetPts,
      String desc,
      String howTo,
      bool locked,
      bool isNext,
    }) milestone,
  ) {
    final ptsNeeded = (milestone.targetPts - 59).clamp(0, 999);
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 52,
                      height: 58,
                      child: CustomPaint(
                        painter: _HexLanternMedalPainter(
                          locked: milestone.locked,
                          isNext: milestone.isNext,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            milestone.targetPts == 0
                                ? 'UNLOCKED TITLE'
                                : 'MILESTONE · ${milestone.targetPts} NOOR POINTS',
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.3,
                              color: _accentLime,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            milestone.title,
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 21,
                              fontWeight: FontWeight.w600,
                              color: _textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  milestone.desc,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13.5,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  milestone.targetPts == 0
                      ? milestone.howTo
                      : 'Your balance: 59 Noor Points · Need $ptsNeeded more pts. ${milestone.howTo}',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 12.5,
                    color: _textMuted,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _darkForest,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Got it'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardsTabView() {
    final allCards = CatalogRegistry.allSahabaCards;
    final collectedCards = allCards
        .where((c) => _unlockedCardIds.contains(c.id))
        .toList(growable: false);
    final lockedCards = allCards
        .where((c) => !_unlockedCardIds.contains(c.id))
        .toList(growable: false);
    final visibleCards = switch (_cardFilterIndex) {
      1 => collectedCards,
      2 => lockedCards,
      _ => allCards,
    };

    return SingleChildScrollView(
      key: const ValueKey('preview_cards'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dark Collector Vault Hero (Progress + Effort Point Wallet)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, -0.2),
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
              children: [
                // Top Bar
                Row(
                  children: [
                    NoorPressScale(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => setState(() => _selectedTabIndex = 0),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.09),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Sahaba Cards',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: _previewEffortPoints > 0
                            ? _accentLime.withValues(alpha: 0.18)
                            : Colors.white.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: _previewEffortPoints > 0
                              ? _accentLime.withValues(alpha: 0.45)
                              : Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 15,
                            color: _previewEffortPoints > 0
                                ? _accentLime
                                : const Color(0xFF9EA899),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$_previewEffortPoints Effort Pt',
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // Collector Vault Summary (Fanned Deck + Collection Count)
                Row(
                  children: [
                    // Fanned 3-Card Deck Visual
                    SizedBox(
                      width: 86,
                      height: 86,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.rotate(
                            angle: -0.22,
                            child: Container(
                              width: 50,
                              height: 68,
                              decoration: BoxDecoration(
                                color: const Color(0xFF283125),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                              ),
                            ),
                          ),
                          Transform.rotate(
                            angle: 0.16,
                            child: Container(
                              width: 50,
                              height: 68,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2E392A),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _accentLime.withValues(alpha: 0.30),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 52,
                            height: 70,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF34442C), Color(0xFF1A2217)],
                              ),
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: _accentLime.withValues(alpha: 0.72),
                                width: 1.4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x40000000),
                                  blurRadius: 12,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.auto_stories_rounded,
                              size: 24,
                              color: _accentLime,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SAHABA CARD VAULT',
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.5,
                              color: Color(0xFF9EA899),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${collectedCards.length}',
                                style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                ' / ${allCards.length} Collected',
                                style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFFB5C0AE),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: collectedCards.length / allCards.length,
                              minHeight: 6,
                              backgroundColor: Colors.white.withValues(alpha: 0.12),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                _accentLime,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${lockedCards.length} stories waiting · Unlock in any order',
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 11,
                              color: Color(0xFF9EA899),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Effort Point Wallet Strip
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: _accentLime.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          size: 18,
                          color: _accentLime,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _previewEffortPoints > 0
                                  ? '$_previewEffortPoints Effort Point Ready to Spend'
                                  : 'Next Effort Point · 5 / 7 Days',
                              style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _previewEffortPoints > 0
                                  ? 'Tap any locked Sahabi below to unlock their story card'
                                  : 'Complete 2 more prayer days to earn +1 Effort Point',
                              style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 10.5,
                                color: Color(0xFF9EA899),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Filter Chips + 2-Column Collectible Deck
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCardFilterPill(
                        index: 0,
                        label: 'All (${allCards.length})',
                      ),
                      const SizedBox(width: 8),
                      _buildCardFilterPill(
                        index: 1,
                        label: 'Collected (${collectedCards.length})',
                      ),
                      const SizedBox(width: 8),
                      _buildCardFilterPill(
                        index: 2,
                        label: 'To Unlock (${lockedCards.length})',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: visibleCards.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.76,
                  ),
                  itemBuilder: (context, index) {
                    final card = visibleCards[index];
                    final unlocked = _unlockedCardIds.contains(card.id);
                    return _buildSahabaCardTile(card, unlocked: unlocked);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardFilterPill({required int index, required String label}) {
    final selected = _cardFilterIndex == index;
    return NoorPressScale(
      child: GestureDetector(
        onTap: () => setState(() => _cardFilterIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? _darkForest : _surfaceWhite,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? _darkForest : _borderSoft,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : _textMuted,
            ),
          ),
        ),
      ),
    );
  }

  ({IconData icon, Color tint}) _sahabaCardEmblem(int order) {
    const emblems = [
      (icon: Icons.wb_twilight_rounded, tint: Color(0xFFE6C567)),
      (icon: Icons.balance_rounded, tint: Color(0xFF8EC22D)),
      (icon: Icons.auto_awesome_rounded, tint: Color(0xFF7FD1B9)),
      (icon: Icons.menu_book_rounded, tint: Color(0xFFA7DA4B)),
      (icon: Icons.favorite_rounded, tint: Color(0xFFE69FA2)),
      (icon: Icons.mosque_rounded, tint: Color(0xFF95CE78)),
      (icon: Icons.shield_rounded, tint: Color(0xFF8EB8E5)),
      (icon: Icons.nights_stay_rounded, tint: Color(0xFFC5B4E3)),
      (icon: Icons.explore_rounded, tint: Color(0xFFE0B46B)),
      (icon: Icons.spa_rounded, tint: Color(0xFF7BC8A4)),
      (icon: Icons.volunteer_activism_rounded, tint: Color(0xFFE29B78)),
      (icon: Icons.light_mode_rounded, tint: Color(0xFFE6CE6A)),
      (icon: Icons.star_rounded, tint: Color(0xFF9AD45A)),
      (icon: Icons.workspace_premium_rounded, tint: Color(0xFFD9BE71)),
      (icon: Icons.eco_rounded, tint: Color(0xFF73C48F)),
    ];
    return emblems[(order - 1).clamp(0, emblems.length - 1)];
  }

  Widget _buildSahabaCardTile(
    SahabaCardItem card, {
    required bool unlocked,
  }) {
    final canUnlock = !unlocked && _previewEffortPoints > 0;
    final emblem = _sahabaCardEmblem(card.order);

    return NoorPressScale(
      child: GestureDetector(
        onTap: () {
          if (unlocked) {
            _showSahabaStorySheet(card);
          } else {
            _showUnlockCardSheet(card);
          }
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: unlocked
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF212A1E), Color(0xFF131712)],
                  )
                : null,
            color: unlocked ? null : _surfaceWhite,
            border: Border.all(
              color: unlocked
                  ? emblem.tint.withValues(alpha: 0.45)
                  : canUnlock
                      ? const Color(0xFFC5DF8B)
                      : _borderSoft,
              width: unlocked ? 1.3 : 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0B1B2118),
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? emblem.tint.withValues(alpha: 0.16)
                          : _surfaceMuted,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      unlocked ? 'COLLECTED' : 'LOCKED',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 8.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: unlocked ? emblem.tint : const Color(0xFF8D9488),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    unlocked
                        ? Icons.verified_rounded
                        : Icons.lock_outline_rounded,
                    size: 15,
                    color: unlocked ? emblem.tint : const Color(0xFF9EA599),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: SizedBox(
                  width: 60,
                  height: 72,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _SahabaArchCrestPainter(
                            unlocked: unlocked,
                            accentColor: emblem.tint,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Icon(
                          emblem.icon,
                          size: 23,
                          color: unlocked
                              ? emblem.tint
                              : const Color(0xFF8A9185),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Text(
                card.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: unlocked ? Colors.white : _textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                card.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 11,
                  color: unlocked
                      ? const Color(0xFFA7B0A2)
                      : _textMuted,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: unlocked
                      ? Colors.white.withValues(alpha: 0.08)
                      : canUnlock
                          ? _sageSurface
                          : _surfaceMuted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      unlocked
                          ? 'Read Story'
                          : canUnlock
                              ? 'Unlock · 1 Pt'
                              : '1 Effort Pt',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: unlocked
                            ? _accentLime
                            : canUnlock
                                ? const Color(0xFF476A00)
                                : _textMuted,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      unlocked
                          ? Icons.arrow_forward_rounded
                          : canUnlock
                              ? Icons.bolt_rounded
                              : Icons.lock_rounded,
                      size: 12,
                      color: unlocked
                          ? _accentLime
                          : canUnlock
                              ? const Color(0xFF476A00)
                              : _textMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSahabaStorySheet(SahabaCardItem card) {
    final orderLabel = card.order.toString().padLeft(2, '0');
    final emblem = _sahabaCardEmblem(card.order);
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 52,
                      height: 62,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _SahabaArchCrestPainter(
                                unlocked: true,
                                accentColor: emblem.tint,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Icon(
                              emblem.icon,
                              size: 20,
                              color: emblem.tint,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SAHABI  /  $orderLabel',
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.4,
                              color: _accentLime,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            card.name,
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 21,
                              fontWeight: FontWeight.w600,
                              color: _textDark,
                            ),
                          ),
                          Text(
                            card.title,
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF568000),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  card.summary,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13.5,
                    height: 1.55,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _darkForest,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUnlockCardSheet(SahabaCardItem card) {
    final canUnlock = _previewEffortPoints > 0;
    final orderLabel = card.order.toString().padLeft(2, '0');
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SAHABI  /  $orderLabel',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
                    color: _accentLime,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  card.name,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  card.title,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF568000),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  canUnlock
                      ? 'Spend 1 Effort Point to permanently unlock ${card.name}\'s story card.'
                      : 'You currently have 0 Effort Points. Complete 7 prayer days on the Journey path to earn +1 Effort Point.',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13,
                    color: _textMuted,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (canUnlock) {
                        setState(() {
                          _previewEffortPoints -= 1;
                          _unlockedCardIds.add(card.id);
                        });
                        _showSahabaStorySheet(card);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _darkForest,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      canUnlock ? 'Unlock with 1 Effort Point' : 'Got it',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileTabView() {
    return ListView(
      key: const ValueKey('preview_profile'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        _buildTopPillBar(),
        const SizedBox(height: 18),
        const Text(
          'Your Profile',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 25,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Amina · Sister · Hanafi Asr',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            color: _textMuted,
          ),
        ),
        const SizedBox(height: 18),
        _buildThreeStatCards(),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _surfaceWhite,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _borderSoft),
          ),
          child: const Column(
            children: [
              _PreviewSettingRow(
                icon: Icons.person_outline_rounded,
                title: 'Display name',
                value: 'Amina',
              ),
              Divider(height: 1, color: _borderSoft),
              _PreviewSettingRow(
                icon: Icons.location_on_outlined,
                title: 'Location',
                value: 'Chennai',
              ),
              Divider(height: 1, color: _borderSoft),
              _PreviewSettingRow(
                icon: Icons.notifications_none_rounded,
                title: 'Evening check-in',
                value: '9:30 PM',
              ),
              Divider(height: 1, color: _borderSoft),
              _PreviewSettingRow(
                icon: Icons.auto_awesome_outlined,
                title: 'Optional Tahajjud',
                value: 'On',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewNavTab({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final selected = _selectedTabIndex == index;
    return Expanded(
      child: NoorPressScale(
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => setState(() => _selectedTabIndex = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? _sageSurface : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? _darkForest : const Color(0xFFB7B8BC),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected ? _darkForest : const Color(0xFFB7B8BC),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopPillBar() {
    return Row(
      children: [
        NoorPressScale(
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => setState(() => _selectedTabIndex = 3),
            child: Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                color: _surfaceWhite.withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: CustomPaint(
                  painter: _GirlAvatarPainter(),
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _surfaceWhite.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: 18,
                color: Color(0xFFE67E22),
              ),
              SizedBox(width: 5),
              Text(
                '6',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
              SizedBox(width: 4),
              Text(
                'Streak',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 11,
                  color: _textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _surfaceWhite.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.diamond_rounded,
                size: 17,
                color: Color(0xFFE0A82E),
              ),
              SizedBox(width: 5),
              Text(
                '59',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
              SizedBox(width: 4),
              Text(
                'Noor',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 11,
                  color: _textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        NoorPressScale(
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _surfaceWhite.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 20,
                color: _textDark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThreeStatCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF0E0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_fire_department_rounded,
                size: 20,
                color: Color(0xFFE67E22),
              ),
            ),
            label: 'Streak',
            value: '6',
            sub: 'days',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: _sageSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 19,
                color: _accentLime,
              ),
            ),
            label: 'Noor Pts',
            value: '59',
            sub: 'Total pts',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: SizedBox(
              width: 36,
              height: 36,
              child: CustomPaint(painter: _HexLanternMedalPainter()),
            ),
            label: 'Medal',
            value: 'Light',
            sub: '1d left',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required Widget icon,
    required String label,
    required String value,
    required String sub,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1B2118),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          icon,
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 11,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: _textDark,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 10,
              color: _textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDarkMilestoneCard() {
    const completedDays = 6;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF172711),
            Color(0xFF24381A),
            Color(0xFF141E0F),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F1B2118),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT MILESTONE',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: Color(0xFFBDDA87),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Keeper of Light',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '6 / 7 days · 1d left for +1 Pt',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12,
                        color: Color(0xFFB7C5AE),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              SizedBox(
                width: 68,
                height: 72,
                child: CustomPaint(
                  painter: _HexLanternMedalPainter(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    height: 6,
                    margin: EdgeInsets.only(right: i < 6 ? 7 : 0),
                    decoration: BoxDecoration(
                      color: i < completedDays
                          ? _accentLime
                          : Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCapsuleWeekStrip() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: _surfaceMuted,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _days.length; i++)
            Expanded(
              child: NoorPressScale(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDayIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedDayIndex == i
                          ? _surfaceWhite
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: _selectedDayIndex == i
                          ? const [
                              BoxShadow(
                                color: Color(0x0F000000),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(
                          _days[i].day,
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 11,
                            fontWeight: _selectedDayIndex == i
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: _selectedDayIndex == i
                                ? _textDark
                                : _textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_days[i].date}',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _textDark,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: _days[i].done ? 14 : 5,
                          height: 4,
                          decoration: BoxDecoration(
                            color: _days[i].done
                                ? _accentLime
                                : _textMuted.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String trailing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _accentLime,
          ),
        ),
      ],
    );
  }

  Widget _buildPrayerTimeline() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _borderSoft),
      ),
      child: Column(
        children: [
          for (var i = 0; i < _prayers.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, color: _borderSoft),
            _buildTimelineRow(_prayers[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildTimelineRow(
    ({String name, String time, IconData icon, String status}) item,
  ) {
    final isLogged = _loggedPrayers.contains(item.name);
    return NoorPressScale(
      child: InkWell(
        onTap: () {
          setState(() {
            if (isLogged) {
              _loggedPrayers.remove(item.name);
            } else {
              _loggedPrayers.add(item.name);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 20,
                color: isLogged ? _accentLime : _textMuted,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _textDark,
                      ),
                    ),
                    Text(
                      item.time,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isLogged ? _sageSurface : _surfaceMuted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isLogged ? item.status : 'Tap to log',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isLogged ? const Color(0xFF476A00) : _textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionalBentoRow() {
    const items = [
      (id: 'Witr', title: 'Witr', pts: '+1 pt', icon: Icons.nights_stay_rounded),
      (id: 'Tahajjud', title: 'Tahajjud', pts: '+3 pts', icon: Icons.auto_awesome_rounded),
      (id: 'Sunnah', title: 'Sunnah', pts: 'Extra', icon: Icons.favorite_border_rounded),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < items.length - 1 ? 10 : 0),
              child: NoorPressScale(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (_extras.contains(items[i].id)) {
                        _extras.remove(items[i].id);
                      } else {
                        _extras.add(items[i].id);
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _extras.contains(items[i].id)
                          ? _darkForest
                          : _surfaceWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _extras.contains(items[i].id)
                            ? _darkForest
                            : _borderSoft,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              items[i].icon,
                              size: 20,
                              color: _extras.contains(items[i].id)
                                  ? _accentLime
                                  : _textMuted,
                            ),
                            if (_extras.contains(items[i].id))
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: _accentLime,
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          items[i].title,
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _extras.contains(items[i].id)
                                ? Colors.white
                                : _textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].pts,
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _extras.contains(items[i].id)
                                ? const Color(0xFFBDDA87)
                                : _textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HexLanternMedalPainter extends CustomPainter {
  const _HexLanternMedalPainter({
    this.locked = false,
    this.isNext = false,
  });

  final bool locked;
  final bool isNext;

  Path _roundedHex(Size size, double inset, double cornerRadius) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = (size.width / 2) - inset;
    final ry = (size.height / 2) - inset;

    final pts = <Offset>[
      Offset(cx, cy - ry),
      Offset(cx + rx * 0.92, cy - ry * 0.48),
      Offset(cx + rx * 0.92, cy + ry * 0.48),
      Offset(cx, cy + ry),
      Offset(cx - rx * 0.92, cy + ry * 0.48),
      Offset(cx - rx * 0.92, cy - ry * 0.48),
    ];

    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final prev = pts[(i - 1 + pts.length) % pts.length];
      final curr = pts[i];
      final next = pts[(i + 1) % pts.length];

      final v1 = (prev - curr);
      final v2 = (next - curr);
      final p1 = curr + v1 / v1.distance * cornerRadius;
      final p2 = curr + v2 / v2.distance * cornerRadius;

      if (i == 0) {
        path.moveTo(p1.dx, p1.dy);
      } else {
        path.lineTo(p1.dx, p1.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, p2.dx, p2.dy);
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const baseSize = Size(74, 82);
    canvas.save();
    canvas.scale(size.width / baseSize.width, size.height / baseSize.height);

    final outerPath = _roundedHex(baseSize, 2, 9);
    final innerPath = _roundedHex(baseSize, 9, 6);

    // Metallic outer bezel
    final outerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: locked
            ? const [Color(0xFFD2D5D0), Color(0xFFA7ABA5), Color(0xFFC2C5BF)]
            : isNext
                ? const [Color(0xFFC9EA7A), Color(0xFF7CA72A), Color(0xFFA5D14B)]
                : const [Color(0xFFA0A2A6), Color(0xFF5A5C60), Color(0xFF838589)],
      ).createShader(Offset.zero & baseSize);
    canvas.drawPath(outerPath, outerPaint);

    // Inner recessed hex
    final innerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: locked
            ? const [Color(0xFF8E928C), Color(0xFF7A7E78)]
            : const [Color(0xFF191A1C), Color(0xFF282A2D)],
      ).createShader(Offset.zero & baseSize);
    canvas.drawPath(innerPath, innerPaint);

    final innerBorder = Paint()
      ..color = Colors.white.withValues(alpha: locked ? 0.24 : 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(innerPath, innerBorder);

    // Lantern silhouette in center
    final cx = baseSize.width / 2;
    final cy = baseSize.height / 2 + 2;
    final silverPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: locked
            ? const [Color(0xFFDDE0DC), Color(0xFFB5B8B3)]
            : const [Color(0xFFC2C4C8), Color(0xFF7B7D81)],
      ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: 34, height: 48));

    // Top ring
    final ringPaint = Paint()
      ..color = locked ? const Color(0xFFD0D3CE) : const Color(0xFFB5B7BB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy - 17), width: 12, height: 12),
      3.14,
      3.14,
      false,
      ringPaint,
    );

    // Roof dome
    final roof = Path()
      ..moveTo(cx - 12, cy - 10)
      ..lineTo(cx + 12, cy - 10)
      ..lineTo(cx + 7, cy - 16)
      ..lineTo(cx - 7, cy - 16)
      ..close();
    canvas.drawPath(roof, silverPaint);

    // Lantern body frame
    final body = Path()
      ..moveTo(cx - 10, cy - 9)
      ..lineTo(cx + 10, cy - 9)
      ..lineTo(cx + 8, cy + 12)
      ..lineTo(cx - 8, cy + 12)
      ..close();
    canvas.drawPath(body, silverPaint);

    // Dark glass cutout inside lantern
    final glass = Path()
      ..moveTo(cx - 6.5, cy - 6)
      ..lineTo(cx + 6.5, cy - 6)
      ..lineTo(cx + 5, cy + 9)
      ..lineTo(cx - 5, cy + 9)
      ..close();
    canvas.drawPath(
      glass,
      Paint()..color = locked ? const Color(0xFF81857F) : const Color(0xFF1F2023),
    );

    // Warm gold diamond flame
    final flame = Path()
      ..moveTo(cx, cy - 3)
      ..lineTo(cx + 3.6, cy + 2)
      ..lineTo(cx, cy + 7)
      ..lineTo(cx - 3.6, cy + 2)
      ..close();
    canvas.drawPath(
      flame,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: locked
              ? const [Color(0xFFD6CBA5), Color(0xFFB2A67F)]
              : const [Color(0xFFE0CC8A), Color(0xFFA88F4A)],
        ).createShader(Rect.fromCenter(center: Offset(cx, cy + 2), width: 8, height: 10)),
    );

    // Lantern base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + 14.5), width: 22, height: 4),
        const Radius.circular(1.5),
      ),
      silverPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HexLanternMedalPainter oldDelegate) =>
      oldDelegate.locked != locked || oldDelegate.isNext != isNext;
}

class _PreviewSettingRow extends StatelessWidget {
  const _PreviewSettingRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF71AD00)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1B2118),
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 13,
              color: Color(0xFF6B7366),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: Color(0xFF6B7366),
          ),
        ],
      ),
    );
  }
}

class _GirlAvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Soft botanical sage backdrop
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFD8ECC0),
    );

    // Hijab / outer drape in deep olive-teal
    final hijabPaint = Paint()..color = const Color(0xFF355E3B);
    final hijabPath = Path()
      ..moveTo(cx, h * 0.14)
      ..cubicTo(w * 0.14, h * 0.16, w * 0.12, h * 0.62, w * 0.14, h * 1.02)
      ..lineTo(w * 0.86, h * 1.02)
      ..cubicTo(w * 0.88, h * 0.62, w * 0.86, h * 0.16, cx, h * 0.14)
      ..close();
    canvas.drawPath(hijabPath, hijabPaint);

    // Subtle inner hijab highlight
    canvas.drawCircle(
      Offset(cx, h * 0.45),
      w * 0.25,
      Paint()..color = const Color(0xFF4A7B4F),
    );

    // Face
    canvas.drawCircle(
      Offset(cx, h * 0.46),
      w * 0.21,
      Paint()..color = const Color(0xFFF6D2B8),
    );

    // Rosy cheeks
    final cheekPaint = Paint()..color = const Color(0xFFF29C9C).withValues(alpha: 0.45);
    canvas.drawCircle(Offset(cx - w * 0.11, h * 0.50), w * 0.045, cheekPaint);
    canvas.drawCircle(Offset(cx + w * 0.11, h * 0.50), w * 0.045, cheekPaint);

    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF242622);
    canvas.drawCircle(Offset(cx - w * 0.075, h * 0.44), w * 0.025, eyePaint);
    canvas.drawCircle(Offset(cx + w * 0.075, h * 0.44), w * 0.025, eyePaint);

    // Gentle smile
    final smilePaint = Paint()
      ..color = const Color(0xFF8C4A42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.51),
        width: w * 0.12,
        height: h * 0.08,
      ),
      0.15,
      2.84,
      false,
      smilePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SahabaArchCrestPainter extends CustomPainter {
  const _SahabaArchCrestPainter({
    required this.unlocked,
    required this.accentColor,
  });

  final bool unlocked;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Islamic pointed arch frame
    final arch = Path()
      ..moveTo(w * 0.14, h * 0.94)
      ..lineTo(w * 0.14, h * 0.42)
      ..quadraticBezierTo(w * 0.14, h * 0.14, cx, h * 0.06)
      ..quadraticBezierTo(w * 0.86, h * 0.14, w * 0.86, h * 0.42)
      ..lineTo(w * 0.86, h * 0.94)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: unlocked
            ? const [Color(0xFF2F3B2B), Color(0xFF1B2318)]
            : const [Color(0xFFF3F5EF), Color(0xFFE7EBE1)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(arch, fillPaint);

    final borderPaint = Paint()
      ..color = unlocked
          ? accentColor.withValues(alpha: 0.72)
          : const Color(0xFFCBD2C3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(arch, borderPaint);

    // Subtle 8-point star / diamond motif behind emblem
    final motifPaint = Paint()
      ..color = unlocked
          ? accentColor.withValues(alpha: 0.22)
          : const Color(0xFF9EA697).withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final starCenter = Offset(cx, h * 0.54);
    canvas.drawRect(
      Rect.fromCenter(center: starCenter, width: w * 0.40, height: w * 0.40),
      motifPaint,
    );
    canvas.save();
    canvas.translate(starCenter.dx, starCenter.dy);
    canvas.rotate(0.785398);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: w * 0.40, height: w * 0.40),
      motifPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SahabaArchCrestPainter oldDelegate) =>
      oldDelegate.unlocked != unlocked ||
      oldDelegate.accentColor != accentColor;
}
