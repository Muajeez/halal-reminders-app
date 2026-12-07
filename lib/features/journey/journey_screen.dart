/// Sunnah Screen displaying Unlocked & Performed Forgotten Sunnahs
/// organized into packs of 9 with hexagonal lantern medals.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../theme/noor_custom_painters.dart';
import '../../theme/noor_theme_barrel.dart';
import 'prophetic_habits_data.dart';

class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key, this.initialHabitId});

  final String? initialHabitId;

  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen> {
  bool _loaded = false;
  Set<String> _unlockedIds = {};
  Set<String> _performedIds = {};
  Map<String, int> _practiceCounts = {};
  Set<String> _routineIds = {};
  String? _handledInitialHabitId;
  final GlobalKey _focusedItemKey = GlobalKey();
  final GlobalKey _cardViewportKey = GlobalKey();
  final ScrollController _listScrollController = ScrollController();
  final Set<String> _collapsedDoneChapters = {};
  bool _showJumpToCurrent = false;
  bool _hasScrolledPastTop = false;
  double? _lastFocusedOffset;

  bool _isHabitDone(String id) =>
      _performedIds.contains(id) ||
      _routineIds.contains(id) ||
      (_practiceCounts[id] ?? 0) > 0;

  @override
  void initState() {
    super.initState();
    _listScrollController.addListener(_onListScroll);
    _loadData();
  }

  @override
  void dispose() {
    _listScrollController.removeListener(_onListScroll);
    _listScrollController.dispose();
    super.dispose();
  }

  void _onListScroll() {
    final cardBox =
        _cardViewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (cardBox == null || !cardBox.attached) return;

    final focusedCtx = _focusedItemKey.currentContext;
    var isOutOfView = false;
    if (focusedCtx == null) {
      isOutOfView = true;
    } else {
      final focusedBox = focusedCtx.findRenderObject() as RenderBox?;
      if (focusedBox == null || !focusedBox.attached) {
        isOutOfView = true;
      } else {
        final cardTop = cardBox.localToGlobal(Offset.zero).dy;
        final cardBottom = cardTop + cardBox.size.height;
        final focusedTop = focusedBox.localToGlobal(Offset.zero).dy;
        final focusedBottom = focusedTop + focusedBox.size.height;
        if (_listScrollController.hasClients) {
          final target = _listScrollController.offset +
              (focusedTop - cardTop) -
              cardBox.size.height * 0.22;
          _lastFocusedOffset = target.clamp(
            0.0,
            _listScrollController.position.maxScrollExtent,
          );
        }
        isOutOfView = focusedBottom < cardTop + 12 || focusedTop > cardBottom - 12;
      }
    }

    final pastTop =
        _listScrollController.hasClients && _listScrollController.offset > 24;

    if ((isOutOfView != _showJumpToCurrent ||
            pastTop != _hasScrolledPastTop) &&
        mounted) {
      setState(() {
        _showJumpToCurrent = isOutOfView;
        _hasScrolledPastTop = pastTop;
      });
    }
  }

  @override
  void didUpdateWidget(covariant JourneyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextHabitId = widget.initialHabitId;
    if (nextHabitId != null &&
        nextHabitId != oldWidget.initialHabitId &&
        nextHabitId != _handledInitialHabitId) {
      _focusHabitFromNotification(nextHabitId);
    }
  }

  Future<void> _loadData() async {
    final prefs = await ref.read(appPreferencesServiceProvider).load();
    if (!mounted) return;
    final initialHabitId = widget.initialHabitId;
    setState(() {
      _loaded = true;
      _unlockedIds = prefs.unlockedSunnahIds.toSet();
      _performedIds = prefs.performedSunnahIds.toSet();
      _practiceCounts = Map<String, int>.from(prefs.sunnahPracticeCounts);
      _routineIds = prefs.routineSunnahIds.toSet();
    });
    if (initialHabitId != null && initialHabitId != _handledInitialHabitId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _focusHabitFromNotification(initialHabitId);
        }
      });
    } else if (_performedIds.isNotEmpty || _routineIds.isNotEmpty) {
      _scrollToFocusedHabit();
    }
  }

  void _scrollToFocusedHabit() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ctx = _focusedItemKey.currentContext;
      if (ctx != null) {
        await Scrollable.ensureVisible(
          ctx,
          alignment: 0.22,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        );
        return;
      }
      if (!_listScrollController.hasClients) return;
      final target = (_lastFocusedOffset ?? 0.0).clamp(
        0.0,
        _listScrollController.position.maxScrollExtent,
      );
      await _listScrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
      if (!mounted) return;
      final mountedCtx = _focusedItemKey.currentContext;
      if (mountedCtx != null) {
        await Scrollable.ensureVisible(
          mountedCtx,
          alignment: 0.22,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _scrollToTop() {
    if (!_listScrollController.hasClients) return;
    _listScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _focusHabitFromNotification(String habitId) {
    final habit = PropheticHabitsCatalog.byId(habitId);
    if (habit == null) return;
    _handledInitialHabitId = habitId;
    _openAndInspectHabit(habit);
  }

  Future<void> _persistSunnahProgress() async {
    await ref.read(appPreferencesServiceProvider).update(
          (current) => current.copyWith(
            unlockedSunnahIds: _unlockedIds.toList(growable: false),
            performedSunnahIds: _performedIds.toList(growable: false),
            sunnahPracticeCounts: Map<String, int>.from(_practiceCounts),
            routineSunnahIds: _routineIds.toList(growable: false),
          ),
        );
    unawaited(ref.read(authSyncServiceProvider).notifyLocalChange());
  }

  Future<void> _openAndInspectHabit(PropheticHabit habit) async {
    if (!_unlockedIds.contains(habit.id)) {
      setState(() {
        _unlockedIds = {..._unlockedIds, habit.id};
      });
      await _persistSunnahProgress();
    }
    if (!mounted) return;
    _showHabitDetailSheet(habit);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(syncRevisionProvider, (_, __) => _loadData());
    if (!_loaded) {
      return const SafeArea(child: Center(child: CircularProgressIndicator()));
    }

    final habits = PropheticHabitsCatalog.habits;
    final performedCount = habits.where((h) => _isHabitDone(h.id)).length;
    final openHabits = habits
        .where((h) => _unlockedIds.contains(h.id) && !_isHabitDone(h.id))
        .toList(growable: false);
    final openHabit = openHabits.firstOrNull;
    final heroHabit = openHabit ??
        habits.where((h) => !_isHabitDone(h.id)).firstOrNull ??
        habits.last;
    final allDone = performedCount == habits.length;

    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Column(
        children: [
          // Pinned Compact Mini Header with Medal Icon
          Container(
            padding: EdgeInsets.fromLTRB(20, topInset + 12, 20, 16),
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, -0.2),
                radius: 1.0,
                colors: [
                  Color(0xFF232B21),
                  Color(0xFF141813),
                  Color(0xFF0E100D),
                ],
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 28,
                      height: 32,
                      child: CustomPaint(
                        painter: NoorHexLanternMedalPainter(
                          locked: false,
                          isNext: openHabits.isNotEmpty,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Prophetic Habits',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: NoorTypography.headingSection.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.09),
                        borderRadius: NoorRadii.pill,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Text(
                        '$performedCount / ${habits.length} Revived',
                        style: NoorTypography.captionCompact.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _MiniHeaderStat(
                              label: 'Opened',
                              value: '${openHabits.length}',
                              valueColor: const Color(0xFFE5B84B),
                            ),
                          ),
                          Expanded(
                            child: _MiniHeaderStat(
                              label: 'Performed',
                              value: '$performedCount',
                              valueColor: NoorColors.accentPrimary,
                            ),
                          ),
                          Expanded(
                            child: _MiniHeaderStat(
                              label: 'Remaining',
                              value: '${habits.length - performedCount}',
                              valueColor: const Color(0xFFA7B0A2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (var i = 0; i < habits.length; i++)
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                                height: 4,
                                margin: EdgeInsets.only(
                                  right: i < habits.length - 1 ? 2 : 0,
                                ),
                                decoration: BoxDecoration(
                                  color: _isHabitDone(habits[i].id)
                                      ? NoorColors.accentPrimary
                                      : _unlockedIds.contains(habits[i].id)
                                          ? const Color(0xFFE5B84B)
                                          : Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Stationary White Card Frame; Only the Middle List Scrolls
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: BoxDecoration(
                color: NoorColors.surfaceCard,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: NoorColors.borderSubtle),
                boxShadow: NoorShadows.card,
              ),
              child: ClipRRect(
                key: _cardViewportKey,
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) {
                        return const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black,
                            Colors.black,
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.03, 0.96, 1.0],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.dstIn,
                      child: ListView(
                        controller: _listScrollController,
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                        children: [
                          for (var cIndex = 0;
                              cIndex < PropheticHabitsCatalog.packs.length;
                              cIndex++) ...[
                            Builder(
                              builder: (context) {
                                final chapter =
                                    PropheticHabitsCatalog.packs[cIndex];
                                final doneInChapter = chapter.habits
                                    .where((h) => _isHabitDone(h.id))
                                    .toList(growable: false);
                                final isDoneCollapsed =
                                    _collapsedDoneChapters.contains(chapter.id);
                                final orderedHabits = [
                                  if (!isDoneCollapsed) ...doneInChapter,
                                  ...chapter.habits.where(
                                    (h) =>
                                        !_isHabitDone(h.id) &&
                                        _unlockedIds.contains(h.id),
                                  ),
                                  ...chapter.habits.where(
                                    (h) =>
                                        !_isHabitDone(h.id) &&
                                        !_unlockedIds.contains(h.id),
                                  ),
                                ];
                                final chapterDoneCount = doneInChapter.length;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (cIndex > 0) ...[
                                      const SizedBox(height: 18),
                                      const Divider(
                                        height: 1,
                                        thickness: 1.5,
                                        color: NoorColors.borderSubtle,
                                      ),
                                      const SizedBox(height: 18),
                                    ],
                                    _buildSectionHeader(
                                      title:
                                          'Chapter ${chapter.order} · ${chapter.title}',
                                      badge:
                                          '$chapterDoneCount / ${chapter.habits.length} Done',
                                      canToggleDone: chapterDoneCount > 0,
                                      isDoneCollapsed: isDoneCollapsed,
                                      onToggleDone: chapterDoneCount > 0
                                          ? () {
                                              setState(() {
                                                if (isDoneCollapsed) {
                                                  _collapsedDoneChapters
                                                      .remove(chapter.id);
                                                } else {
                                                  _collapsedDoneChapters
                                                      .add(chapter.id);
                                                }
                                              });
                                            }
                                          : null,
                                    ),
                                    const SizedBox(height: 10),
                                    for (var i = 0;
                                        i < orderedHabits.length;
                                        i++) ...[
                                      if (i > 0)
                                        const Divider(
                                          height: 16,
                                          color: NoorColors.borderSubtle,
                                        ),
                                      _buildHabitRow(
                                        orderedHabits[i],
                                        isFocused: !allDone &&
                                            orderedHabits[i].id == heroHabit.id,
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: AnimatedOpacity(
                          opacity: _hasScrolledPastTop && performedCount > 0
                              ? 1.0
                              : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: IgnorePointer(
                            ignoring:
                                !_hasScrolledPastTop || performedCount == 0,
                            child: Material(
                              color: NoorColors.surfaceCanvas
                                  .withValues(alpha: 0.94),
                              borderRadius: NoorRadii.pill,
                              elevation: 2,
                              child: InkWell(
                                borderRadius: NoorRadii.pill,
                                onTap: _scrollToTop,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: NoorRadii.pill,
                                    border: Border.all(
                                      color: NoorColors.borderSubtle,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.arrow_upward_rounded,
                                        size: 13,
                                        color: NoorColors.statusSuccess,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        '$performedCount Completed Above',
                                        style: NoorTypography.captionCompact
                                            .copyWith(
                                          color: NoorColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 14,
                      bottom: 14,
                      child: AnimatedOpacity(
                        opacity: _showJumpToCurrent && !allDone ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: IgnorePointer(
                          ignoring: !_showJumpToCurrent || allDone,
                          child: Material(
                            color: NoorColors.surfaceInverse,
                            borderRadius: NoorRadii.pill,
                            elevation: 4,
                            child: InkWell(
                              borderRadius: NoorRadii.pill,
                              onTap: _scrollToFocusedHabit,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.my_location_rounded,
                                      size: 14,
                                      color: NoorColors.accentPrimary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Back to Current',
                                      style: NoorTypography.captionCompact
                                          .copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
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

  Widget _buildSectionHeader({
    required String title,
    required String badge,
    bool canToggleDone = false,
    bool isDoneCollapsed = false,
    VoidCallback? onToggleDone,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NoorTypography.labelPrayer.copyWith(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: NoorColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          borderRadius: NoorRadii.pill,
          onTap: onToggleDone,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: NoorColors.statusSuccessSurface,
              borderRadius: NoorRadii.pill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  badge,
                  style: NoorTypography.captionCompact.copyWith(
                    fontWeight: FontWeight.w600,
                    color: NoorColors.statusSuccess,
                  ),
                ),
                if (canToggleDone) ...[
                  const SizedBox(width: 3),
                  Icon(
                    isDoneCollapsed
                        ? Icons.expand_more_rounded
                        : Icons.expand_less_rounded,
                    size: 14,
                    color: NoorColors.statusSuccess,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHabitRow(PropheticHabit habit, {required bool isFocused}) {
    final isRoutine = _routineIds.contains(habit.id);
    final count =
        _practiceCounts[habit.id] ?? (_performedIds.contains(habit.id) ? 1 : 0);
    final isDone = _isHabitDone(habit.id);
    final isOpen = _unlockedIds.contains(habit.id) && !isDone;
    final isHighlighted = isDone || isOpen || isFocused;

    final statusLabel = isRoutine
        ? 'In routine'
        : count >= 2
            ? 'Done ${count}x'
            : isDone
                ? 'Done once'
                : isOpen
                    ? 'Open'
                    : 'Not yet';
    final statusIcon = isRoutine
        ? Icons.verified_rounded
        : isDone
            ? Icons.check_circle_rounded
            : isOpen
                ? Icons.hourglass_bottom_rounded
                : Icons.radio_button_unchecked_rounded;
    final statusColor = isDone
        ? NoorColors.statusSuccess
        : isOpen
            ? NoorColors.textSecondary
            : NoorColors.textMuted;
    final statusBg =
        isDone ? NoorColors.statusSuccessSurface : NoorColors.surfaceControl;

    return Opacity(
      opacity: isDone ? 0.52 : 1.0,
      child: Container(
        key: isFocused ? _focusedItemKey : null,
      decoration: isFocused
          ? BoxDecoration(
              color: NoorColors.accentPrimary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: NoorColors.accentPrimary.withValues(alpha: 0.45),
                width: 1.5,
              ),
            )
          : null,
      child: NoorPressScale(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openAndInspectHabit(habit),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isFocused ? 10 : 0,
              vertical: isFocused ? 8 : 4,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 50,
                  child: CustomPaint(
                    painter: NoorHexLanternMedalPainter(
                      locked: !isDone && !isOpen,
                      isNext: isOpen,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        habit.title,
                        style: NoorTypography.labelPrayer.copyWith(
                          color: isHighlighted
                              ? NoorColors.textPrimary
                              : NoorColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isFocused
                            ? 'Focused now · ${habit.timingLabel}'
                            : habit.timingLabel,
                        style: NoorTypography.captionDefault.copyWith(
                          color: isFocused
                              ? NoorColors.accentPrimary
                              : NoorColors.textSecondary,
                          fontWeight:
                              isFocused ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: NoorRadii.pill,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        statusIcon,
                        size: 14,
                        color: statusColor,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        statusLabel,
                        style: NoorTypography.captionCompact.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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

  void _showHabitDetailSheet(PropheticHabit habit) {
    final isRoutine = _routineIds.contains(habit.id);
    final currentCount = _practiceCounts[habit.id] ??
        (_performedIds.contains(habit.id) ? 1 : 0);
    final isPerformed = _performedIds.contains(habit.id) || currentCount > 0;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: NoorSpacing.cardPadding,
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
                        painter: NoorHexLanternMedalPainter(
                          locked: false,
                          isNext: !isPerformed,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isRoutine
                                ? 'IN ROUTINE · ${habit.timingLabel.toUpperCase()}'
                                : isPerformed
                                    ? 'PERFORMED ${currentCount >= 2 ? '${currentCount}X' : 'ONCE'} ✓'
                                    : 'OPEN TO PERFORM · ${habit.timingLabel.toUpperCase()}',
                            style: NoorTypography.labelOverline.copyWith(
                              color: isPerformed || isRoutine
                                  ? NoorColors.accentPrimary
                                  : const Color(0xFFB47800),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(habit.title, style: NoorTypography.headingSection),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'How to perform: ${habit.howToPerform}',
                  style: NoorTypography.bodySmall.copyWith(
                    color: NoorColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: NoorColors.surfaceControl,
                    borderRadius: BorderRadius.circular(14),
                    border: const Border(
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
                        '"${habit.hadithQuote}"',
                        style: NoorTypography.bodyStory,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        habit.hadithSource,
                        style: NoorTypography.captionCompact.copyWith(
                          color: NoorColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        _unlockedIds = {..._unlockedIds, habit.id};
                        _performedIds = {..._performedIds, habit.id};
                        _practiceCounts = {
                          ..._practiceCounts,
                          habit.id: currentCount + 1,
                        };
                      });
                      await _persistSunnahProgress();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                      _scrollToFocusedHabit();
                    },
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      isPerformed
                          ? 'Practiced again today'
                          : 'Done · I performed this Sunnah',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () async {
                      setState(() {
                        if (isRoutine) {
                          _routineIds = Set<String>.from(_routineIds)
                            ..remove(habit.id);
                        } else {
                          _unlockedIds = {..._unlockedIds, habit.id};
                          _performedIds = {..._performedIds, habit.id};
                          _routineIds = {..._routineIds, habit.id};
                          if ((_practiceCounts[habit.id] ?? 0) == 0) {
                            _practiceCounts = {
                              ..._practiceCounts,
                              habit.id: 1,
                            };
                          }
                        }
                      });
                      await _persistSunnahProgress();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                      _scrollToFocusedHabit();
                    },
                    child: Text(
                      isRoutine
                          ? 'Remove from routine'
                          : 'I already do this regularly',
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
}

class _MiniHeaderStat extends StatelessWidget {
  const _MiniHeaderStat({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: NoorTypography.headingSection.copyWith(
            color: valueColor,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: NoorTypography.captionCompact.copyWith(
            color: const Color(0xFF9EA899),
          ),
        ),
      ],
    );
  }
}
