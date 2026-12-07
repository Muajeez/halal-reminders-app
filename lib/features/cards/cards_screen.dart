/// Sahaba Cards collection screen powered by CatalogRegistry and CardRepository.
/// Allows spending 1 Effort Point to unlock any chosen card or saving points.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/constants/catalog_registry.dart';
import '../../data/repositories/card_repository.dart';
import '../../theme/noor_custom_painters.dart';
import '../../theme/noor_theme_barrel.dart';

enum _CardFilter { all, collected, toUnlock }

class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key});

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<CardsScreen> {
  CardCatalogSnapshot? _snapshot;
  _CardFilter _filter = _CardFilter.all;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    final snapshot = await ref.read(cardRepositoryProvider).getCatalogSnapshot();
    if (!mounted) return;
    setState(() => _snapshot = snapshot);
  }

  Future<void> _unlockCard(SahabaCardItem card) async {
    final unlocked = await ref.read(cardRepositoryProvider).unlockCard(card.id);
    if (!mounted) return;
    if (unlocked) {
      unawaited(ref.read(authSyncServiceProvider).notifyLocalChange());
      await _loadCatalog();
      if (!mounted) return;
      _showStorySheet(card);
    }
  }

  void _showStorySheet(SahabaCardItem card) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: 0.94 + (0.06 * value),
                  child: child,
                ),
              );
            },
            child: Padding(
              padding: NoorSpacing.cardPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SAHABI  /  ${card.order.toString().padLeft(2, '0')}',
                    style: NoorTypography.labelOverline,
                  ),
                  const SizedBox(height: NoorSpacing.s8),
                  Text(card.name, style: NoorTypography.headingHero),
                  const SizedBox(height: NoorSpacing.s4),
                  Text(
                    card.title,
                    style: NoorTypography.labelPrayer.copyWith(
                      color: NoorColors.accentPrimary,
                    ),
                  ),
                  const SizedBox(height: NoorSpacing.s12),
                  Text(card.summary, style: NoorTypography.bodyStory),
                  const SizedBox(height: NoorSpacing.s20),
                  SizedBox(
                    width: double.infinity,
                    child: NoorPressScale(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          shape: const RoundedRectangleBorder(
                            borderRadius: NoorRadii.pill,
                          ),
                        ),
                        child: const Text('Close'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    if (snapshot == null) {
      return const SafeArea(child: Center(child: CircularProgressIndicator()));
    }

    final unlockedIds = snapshot.unlockedCardIds;
    final total = snapshot.cards.length;
    final unlockedCount = unlockedIds.length;
    final filteredCards = snapshot.cards.where((c) {
      final isUnlocked = unlockedIds.contains(c.id);
      return switch (_filter) {
        _CardFilter.all => true,
        _CardFilter.collected => isUnlocked,
        _CardFilter.toUnlock => !isUnlocked,
      };
    }).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _buildVaultHero(snapshot, unlockedCount: unlockedCount, total: total),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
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
                        'Sahaba Collection',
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
                          '$unlockedCount / $total Unlocked',
                          style: NoorTypography.captionDefault.copyWith(
                            fontWeight: FontWeight.w600,
                            color: NoorColors.statusSuccess,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterPill(
                          filter: _CardFilter.all,
                          label: 'All cards  $total',
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          filter: _CardFilter.collected,
                          label: 'Collected  $unlockedCount',
                        ),
                        const SizedBox(width: 8),
                        _buildFilterPill(
                          filter: _CardFilter.toUnlock,
                          label: 'To unlock  ${total - unlockedCount}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredCards.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    itemBuilder: (context, index) {
                      final card = filteredCards[index];
                      return _buildSahabaCardTile(
                        card: card,
                        unlocked: unlockedIds.contains(card.id),
                        canUnlock:
                            snapshot.availableEffortPoints >= card.effortPointCost,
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

  Widget _buildVaultHero(
    CardCatalogSnapshot snapshot, {
    required int unlockedCount,
    required int total,
  }) {
    final canSpend = snapshot.availableEffortPoints > 0;
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(20, topInset + 18, 20, 26),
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
          Row(
            children: [
              Text(
                'Sahaba Cards',
                style: NoorTypography.headingSection.copyWith(
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: canSpend
                      ? NoorColors.accentPrimary.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.09),
                  borderRadius: NoorRadii.pill,
                  border: Border.all(
                    color: canSpend
                        ? NoorColors.accentPrimary.withValues(alpha: 0.45)
                        : Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      size: 15,
                      color: NoorColors.accentPrimary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$total Stories',
                      style: NoorTypography.captionCompact.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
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
                            color:
                                NoorColors.accentPrimary.withValues(alpha: 0.30),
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
                          color:
                              NoorColors.accentPrimary.withValues(alpha: 0.72),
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
                        color: NoorColors.accentPrimary,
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
                    Text(
                      'SAHABA CARD VAULT',
                      style: NoorTypography.labelOverline.copyWith(
                        color: const Color(0xFF9EA899),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$unlockedCount / $total collected',
                      style: NoorTypography.headingSection.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: NoorRadii.pill,
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : unlockedCount / total,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          NoorColors.accentPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Small steps. Lasting inspiration.',
                      style: NoorTypography.captionDefault.copyWith(
                        color: const Color(0xFF9EA899),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
                    color: NoorColors.accentPrimary.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    size: 18,
                    color: NoorColors.accentPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        canSpend
                            ? '${snapshot.availableEffortPoints} Effort Point Ready to Spend'
                            : '1 Effort Point unlocks 1 Sahabi card',
                        style: NoorTypography.captionCompact.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        canSpend
                            ? 'Tap any locked Sahabi below to unlock by choice'
                            : 'Complete 7 prayer days on the Journey path to earn +1 Effort Pt',
                        style: NoorTypography.captionDefault.copyWith(
                          color: const Color(0xFF9EA899),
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
    );
  }

  Widget _buildFilterPill({
    required _CardFilter filter,
    required String label,
  }) {
    final selected = _filter == filter;
    return NoorPressScale(
      child: GestureDetector(
        onTap: () => setState(() => _filter = filter),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? NoorColors.surfaceInverse : NoorColors.surfaceCard,
            borderRadius: NoorRadii.pill,
            border: Border.all(
              color:
                  selected ? NoorColors.surfaceInverse : NoorColors.borderSubtle,
            ),
          ),
          child: Text(
            label,
            style: NoorTypography.captionCompact.copyWith(
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : NoorColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSahabaCardTile({
    required SahabaCardItem card,
    required bool unlocked,
    required bool canUnlock,
  }) {
    final emblem = sahabaCardEmblem(card.order);
    return NoorPressScale(
      child: Card(
        margin: EdgeInsets.zero,
        color: unlocked ? NoorColors.surfaceInverse : NoorColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: unlocked
                ? emblem.tint.withValues(alpha: 0.45)
                : canUnlock
                    ? NoorColors.accentPrimary.withValues(alpha: 0.55)
                    : NoorColors.borderSubtle,
            width: unlocked ? 1.3 : 1.0,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _showStorySheet(card),
          child: Padding(
            padding: const EdgeInsets.all(14),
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
                            : NoorColors.surfaceControl,
                        borderRadius: NoorRadii.pill,
                      ),
                      child: Text(
                        unlocked ? 'COLLECTED' : 'LOCKED',
                        style: NoorTypography.captionDefault.copyWith(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: unlocked ? emblem.tint : NoorColors.textMuted,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      unlocked
                          ? Icons.verified_rounded
                          : Icons.lock_outline_rounded,
                      size: 15,
                      color: unlocked ? emblem.tint : NoorColors.textMuted,
                    ),
                  ],
                ),
                const Spacer(),
                Center(
                  child: SizedBox(
                    width: 52,
                    height: 60,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: NoorSahabaArchCrestPainter(
                              unlocked: unlocked,
                              accentColor: emblem.tint,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Icon(
                            emblem.icon,
                            size: 20,
                            color: unlocked
                                ? emblem.tint
                                : NoorColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  card.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: NoorTypography.labelPrayer.copyWith(
                    fontSize: 13,
                    height: 1.2,
                    color: unlocked ? Colors.white : NoorColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  card.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NoorTypography.captionDefault.copyWith(
                    color: unlocked
                        ? const Color(0xFFA7B0A2)
                        : NoorColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 32,
                  child: unlocked
                      ? OutlinedButton(
                          onPressed: () => _showStorySheet(card),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: emblem.tint,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.08),
                            side: BorderSide.none,
                            padding: EdgeInsets.zero,
                            shape: const StadiumBorder(),
                          ),
                          child: const Text(
                            'Read story',
                            style: TextStyle(fontSize: 11),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: canUnlock ? () => _unlockCard(card) : null,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            canUnlock
                                ? 'Unlock (${card.effortPointCost} pt)'
                                : '1 pt to unlock',
                            style: const TextStyle(fontSize: 11),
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
}
