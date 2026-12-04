import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'diamond_icon.dart';
import 'game_config.dart';
import 'game_state.dart';
import 'pixel_sprites.dart';
import 'rank_medal_badge.dart';

class HomeDashboardView extends StatelessWidget {
  const HomeDashboardView({
    super.key,
    required this.playerLevel,
    required this.highestLevel,
    required this.bestScore,
    required this.bestDistance,
    required this.totalPillars,
    required this.diamonds,
    required this.totalDiamondsCollected,
    required this.totalHearts,
    required this.lastHeartsRemaining,
    required this.goldenHearts,
    required this.unlockedMaps,
    required this.purchasedBirds,
    required this.birdUpgrades,
    required this.selectedMap,
    required this.selectedBird,
    required this.selectedPremiumSkin,
    required this.leaderboardRank,
    required this.medal,
    required this.sfxEnabled,
    required this.muted,
    required this.difficulty,
    required this.onBack,
    required this.onOpenBirds,
    required this.onOpenLeaderboard,
    required this.onOpenRankLadder,
    required this.onToggleSfx,
    required this.onToggleMuted,
    required this.onSelectDifficulty,
  });

  final int playerLevel;
  final int highestLevel;
  final int bestScore;
  final int bestDistance;
  final int totalPillars;
  final int diamonds;
  final int totalDiamondsCollected;
  final int totalHearts;
  final int lastHeartsRemaining;
  final int goldenHearts;
  final List<String> unlockedMaps;
  final List<String> purchasedBirds;
  final Map<String, int> birdUpgrades;
  final GameMap selectedMap;
  final BirdSkin selectedBird;
  final PremiumBirdSkin? selectedPremiumSkin;
  final int leaderboardRank;
  final MedalTier medal;
  final bool sfxEnabled;
  final bool muted;
  final DifficultyLevel difficulty;
  final VoidCallback onBack;
  final VoidCallback onOpenBirds;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onOpenRankLadder;
  final VoidCallback onToggleSfx;
  final VoidCallback onToggleMuted;
  final ValueChanged<DifficultyLevel> onSelectDifficulty;

  @override
  Widget build(BuildContext context) {
    final String activeBirdKey =
        selectedPremiumSkin?.name ?? selectedBird.name;
    final int upgradeLv =
        HeartProgression.birdUpgradeLevelFor(activeBirdKey, birdUpgrades);
    final ActiveBirdProfile activeBird = ActiveBirdProfile.resolve(
      selectedBird,
      selectedPremiumSkin,
      totalHearts,
      upgradeLv,
    );
    final int maxLifelines =
        GamePhysics.effectiveMaxHeartsForProfile(activeBird);
    final bool isHomeMatch =
        HeartProgression.isHomeTurfMatch(selectedBird, selectedMap);

    final String rankTitle = HeartProgression.rankTitleForLevel(playerLevel);
    final int intoLevel = HeartProgression.pillarsIntoCurrentLevel(totalPillars);
    final int spanLevel = HeartProgression.pillarsSpanForCurrentLevel(totalPillars);
    final int remainingPillars =
        HeartProgression.pillarsRemainingToNextLevel(totalPillars);
    final double levelProgress =
        HeartProgression.progressInCurrentLevel(totalPillars);

    final RankBadge competitiveRank =
        RankBadge.fromGoldenHearts(goldenHearts);

    final int unlockedGarageCount = BirdSkin.values
        .where(
          (BirdSkin b) =>
              HeartProgression.isBirdUnlocked(b, purchasedIds: purchasedBirds),
        )
        .length;
    final int unlockedEliteCount = PremiumBirdSkin.values
        .where(
          (PremiumBirdSkin p) =>
              HeartProgression.isPremiumSkinUnlocked(p, purchasedBirds),
        )
        .length;
    final int totalUnlockedBirds = unlockedGarageCount + unlockedEliteCount;
    final int totalBirdsCount =
        BirdSkin.values.length + PremiumBirdSkin.values.length;

    final int unlockedMapsCount = GameMap.values
        .where((GameMap m) => HeartProgression.isMapUnlocked(m, unlockedMaps))
        .length;
    final int totalMapsCount = GameMap.values.length;

    return ColoredBox(
      color: const Color(0xFFEEF7FF),
      child: SafeArea(
        child: Column(
          children: [
            // Header Bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: GameColors.panelBorder.withValues(alpha: 0.12),
                  ),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0F0F2744),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Row(
                    children: [
                      Material(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: onBack,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_back_rounded,
                                  size: 16,
                                  color: GameColors.brandNavy,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Back',
                                  style: TextStyle(
                                    color: GameColors.brandNavy,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'PLAYER HOME',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: GameColors.brandNavy,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              'Profile · Resources · Birds · Leaderboard · Settings',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        constraints: const BoxConstraints(minHeight: 38),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF0284C7).withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const DiamondIcon(size: 15),
                            const SizedBox(width: 5),
                            Text(
                              '$diamonds',
                              style: const TextStyle(
                                color: Color(0xFF0369A1),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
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

            // Scrollable Dashboard Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints box) {
                        final bool wide = box.maxWidth >= 680;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // A. Player Profile Section
                            _DashboardSectionCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'PLAYER PROFILE',
                                        style: TextStyle(
                                          color: Color(0xFF0284C7),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(
                                          'Stage #${selectedMap.stageNumber} ${selectedMap.label}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF64748B),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  if (wide)
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: _buildProfileIdentity(
                                            activeBird: activeBird,
                                            upgradeLv: upgradeLv,
                                            isHomeMatch: isHomeMatch,
                                            rankTitle: rankTitle,
                                            intoLevel: intoLevel,
                                            spanLevel: spanLevel,
                                            remainingPillars: remainingPillars,
                                            levelProgress: levelProgress,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        _buildRankMedalChip(competitiveRank),
                                      ],
                                    )
                                  else ...[
                                    _buildProfileIdentity(
                                      activeBird: activeBird,
                                      upgradeLv: upgradeLv,
                                      isHomeMatch: isHomeMatch,
                                      rankTitle: rankTitle,
                                      intoLevel: intoLevel,
                                      spanLevel: spanLevel,
                                      remainingPillars: remainingPillars,
                                      levelProgress: levelProgress,
                                    ),
                                    const SizedBox(height: 10),
                                    _buildRankMedalChip(competitiveRank),
                                  ],
                                  const SizedBox(height: 14),
                                  GridView.count(
                                    crossAxisCount: wide ? 4 : 2,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    mainAxisSpacing: 8,
                                    crossAxisSpacing: 8,
                                    childAspectRatio: wide ? 2.5 : 2.35,
                                    children: [
                                      _StatCell(
                                        label: 'Highest Level',
                                        value: 'LV $highestLevel',
                                      ),
                                      _StatCell(
                                        label: 'High Score',
                                        value: '$bestScore',
                                      ),
                                      _StatCell(
                                        label: 'Best Distance',
                                        value: '$bestDistance m',
                                      ),
                                      _StatCell(
                                        label: 'Total Pillars',
                                        value: '$totalPillars',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // B. Game Resources Section
                            _DashboardSectionCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 2,
                                    children: const [
                                      Text(
                                        'GAME RESOURCES',
                                        style: TextStyle(
                                          color: Color(0xFF0284C7),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      Text(
                                        'Diamonds unlock maps & birds · Hearts are lifelines only',
                                        style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _ResourceTile(
                                        width: wide
                                            ? 160
                                            : (box.maxWidth - 40) / 2,
                                        bgColor: const Color(0xFFF0F9FF),
                                        borderColor: const Color(0xFF38BDF8)
                                            .withValues(alpha: 0.45),
                                        label: 'Available Diamonds',
                                        labelColor: const Color(0xFF0369A1),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const DiamondIcon(size: 14),
                                            const SizedBox(width: 5),
                                            Text(
                                              '$diamonds',
                                              style: const TextStyle(
                                                color: Color(0xFF0284C7),
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      _ResourceTile(
                                        width: wide
                                            ? 160
                                            : (box.maxWidth - 40) / 2,
                                        bgColor: const Color(0xFFFFF1F2),
                                        borderColor: const Color(0xFFFDA4AF)
                                            .withValues(alpha: 0.7),
                                        label: 'Hearts / Lifelines',
                                        labelColor: const Color(0xFF9F1239),
                                        child: Text(
                                          '♥ $totalHearts ($lastHeartsRemaining/$maxLifelines)',
                                          style: const TextStyle(
                                            color: GameColors.heartRed,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      _ResourceTile(
                                        width: wide
                                            ? 160
                                            : (box.maxWidth - 40) / 2,
                                        label: 'Diamonds Earned',
                                        child: Text(
                                          '$totalDiamondsCollected',
                                          style: const TextStyle(
                                            color: GameColors.brandNavy,
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      _ResourceTile(
                                        width: wide
                                            ? 160
                                            : (box.maxWidth - 40) / 2,
                                        label: 'Birds Unlocked',
                                        child: Text(
                                          '$totalUnlockedBirds/$totalBirdsCount',
                                          style: const TextStyle(
                                            color: GameColors.brandNavy,
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      _ResourceTile(
                                        width: wide
                                            ? 160
                                            : box.maxWidth - 32,
                                        label: 'Maps Unlocked',
                                        child: Text(
                                          '$unlockedMapsCount/$totalMapsCount',
                                          style: const TextStyle(
                                            color: GameColors.brandNavy,
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // C. Bird Collection Section
                            _DashboardSectionCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'BIRD COLLECTION',
                                              style: TextStyle(
                                                color: Color(0xFF0284C7),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 1.0,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '$totalUnlockedBirds of $totalBirdsCount unlocked · Unlock birds with Diamonds',
                                              style: const TextStyle(
                                                color: Color(0xFF64748B),
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Material(
                                        color: GameColors.accentSky,
                                        borderRadius: BorderRadius.circular(12),
                                        child: InkWell(
                                          onTap: onOpenBirds,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Container(
                                            constraints: const BoxConstraints(
                                              minHeight: 44,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 10,
                                            ),
                                            alignment: Alignment.center,
                                            child: const Text(
                                              'Open Bird Collection →',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: BirdSkin.values.length +
                                        PremiumBirdSkin.values.length,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: wide ? 5 : 2,
                                      crossAxisSpacing: 8,
                                      mainAxisSpacing: 8,
                                      childAspectRatio: wide ? 1.15 : 1.45,
                                    ),
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      if (index < BirdSkin.values.length) {
                                        final BirdSkin b =
                                            BirdSkin.values[index];
                                        final bool unlocked =
                                            HeartProgression.isBirdUnlocked(
                                          b,
                                          purchasedIds: purchasedBirds,
                                        );
                                        final bool equipped =
                                            selectedPremiumSkin == null &&
                                                selectedBird == b;
                                        return _BirdMiniCard(
                                          skin: b,
                                          label: b.label,
                                          rarity: b.rarity,
                                          diamondPrice: b.diamondPrice,
                                          unlocked: unlocked,
                                          equipped: equipped,
                                          onTap: onOpenBirds,
                                        );
                                      }
                                      final PremiumBirdSkin prem =
                                          PremiumBirdSkin.values[
                                              index - BirdSkin.values.length];
                                      final bool unlocked = HeartProgression
                                          .isPremiumSkinUnlocked(
                                        prem,
                                        purchasedBirds,
                                      );
                                      final bool equipped =
                                          selectedPremiumSkin == prem;
                                      return _BirdMiniCard(
                                        skin: selectedBird,
                                        premiumSkin: prem,
                                        label: prem.label,
                                        rarity: prem.rarity,
                                        diamondPrice: prem.diamondPrice,
                                        unlocked: unlocked,
                                        equipped: equipped,
                                        onTap: onOpenBirds,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // D. Leaderboard & E. Settings
                            if (wide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _buildLeaderboardCard()),
                                  const SizedBox(width: 12),
                                  Expanded(child: _buildSettingsCard()),
                                ],
                              )
                            else ...[
                              _buildLeaderboardCard(),
                              const SizedBox(height: 12),
                              _buildSettingsCard(),
                            ],
                          ],
                        );
                      },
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

  Widget _buildProfileIdentity({
    required ActiveBirdProfile activeBird,
    required int upgradeLv,
    required bool isHomeMatch,
    required String rankTitle,
    required int intoLevel,
    required int spanLevel,
    required int remainingPillars,
    required double levelProgress,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: isHomeMatch
                ? const Color(0xFFF0FDF4)
                : const Color(0xFFF0F9FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHomeMatch
                  ? const Color(0xFF22C55E).withValues(alpha: 0.6)
                  : const Color(0xFF38BDF8).withValues(alpha: 0.5),
              width: 1.4,
            ),
          ),
          padding: const EdgeInsets.all(6),
          child: CustomPaint(
            painter: BirdPreviewPainter(
              skin: selectedBird,
              premiumSkin: selectedPremiumSkin,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'You',
                    style: TextStyle(
                      color: GameColors.brandNavy,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: GameColors.brandNavy,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'LV $playerLevel',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    rankTitle,
                    style: const TextStyle(
                      color: Color(0xFF0284C7),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'Equipped: ${activeBird.label}${upgradeLv > 0 ? ' +$upgradeLv' : ''}${isHomeMatch ? ' · ★ Home Match' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Level Progress',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '$intoLevel/${spanLevel}p (${remainingPillars}p left)',
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: levelProgress,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF0284C7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRankMedalChip(RankBadge competitiveRank) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RankMedalBadge(tier: medal, size: 42),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'LEADERBOARD #$leaderboardRank',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                medal.label,
                style: const TextStyle(
                  color: GameColors.brandNavy,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              InkWell(
                onTap: onOpenRankLadder,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 15,
                        height: 15,
                        child: CustomPaint(
                          painter: RankBadgePainter(badge: competitiveRank),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${competitiveRank.label} ($goldenHearts Golden ♥)',
                        style: TextStyle(
                          color: competitiveRank.category.darkColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardCard() {
    return _DashboardSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'LEADERBOARD & RANK MEDALS',
            style: TextStyle(
              color: Color(0xFF0284C7),
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: GameColors.panelBorder.withValues(alpha: 0.10),
              ),
            ),
            child: Row(
              children: [
                RankMedalBadge(tier: medal, size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Position: #$leaderboardRank',
                        style: const TextStyle(
                          color: GameColors.brandNavy,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Medal: ${medal.label}',
                        style: const TextStyle(
                          color: Color(0xFF0284C7),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        '#1 Platinum · #2 Diamond · #3 Gold · #4 Silver · #5 Bronze',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: GameColors.brandNavy,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onOpenLeaderboard,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(minHeight: 46),
                alignment: Alignment.center,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: const Text(
                  'Open Leaderboard & Achievements →',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    return _DashboardSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'SETTINGS',
            style: TextStyle(
              color: Color(0xFF0284C7),
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: GameColors.panelBorder.withValues(alpha: 0.10),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sound Effects',
                        style: TextStyle(
                          color: GameColors.brandNavy,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Flaps, scores, purchases & milestones',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: sfxEnabled,
                  activeColor: const Color(0xFF0284C7),
                  onChanged: (_) => onToggleSfx(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: GameColors.panelBorder.withValues(alpha: 0.10),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Master Audio & Music',
                        style: TextStyle(
                          color: GameColors.brandNavy,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Background music & overall volume',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: !muted,
                  activeColor: const Color(0xFF10B981),
                  onChanged: (_) => onToggleMuted(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: GameColors.panelBorder.withValues(alpha: 0.10),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Arcade Difficulty',
                  style: TextStyle(
                    color: GameColors.brandNavy,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0).withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < DifficultyLevel.values.length; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        Expanded(
                          child: Builder(
                            builder: (BuildContext context) {
                              final DifficultyLevel diff =
                                  DifficultyLevel.values[i];
                              final bool active = diff == difficulty;
                              return Material(
                                color: active
                                    ? diff.accentColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                child: InkWell(
                                  onTap: () => onSelectDifficulty(diff),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    constraints:
                                        const BoxConstraints(minHeight: 38),
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    child: Text(
                                      diff.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: active
                                            ? Colors.white
                                            : GameColors.brandNavy,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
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
}

class _DashboardSectionCard extends StatelessWidget {
  const _DashboardSectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.12),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F2744),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GameColors.brandNavy,
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResourceTile extends StatelessWidget {
  const _ResourceTile({
    required this.width,
    required this.label,
    required this.child,
    this.bgColor = const Color(0xFFF8FAFC),
    this.borderColor,
    this.labelColor = const Color(0xFF64748B),
  });

  final double width;
  final String label;
  final Widget child;
  final Color bgColor;
  final Color? borderColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: math.max(120, width),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor ?? GameColors.panelBorder.withValues(alpha: 0.10),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: labelColor,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            child,
          ],
        ),
      ),
    );
  }
}

class _BirdMiniCard extends StatelessWidget {
  const _BirdMiniCard({
    required this.skin,
    required this.label,
    required this.rarity,
    required this.diamondPrice,
    required this.unlocked,
    required this.equipped,
    required this.onTap,
    this.premiumSkin,
  });

  final BirdSkin skin;
  final PremiumBirdSkin? premiumSkin;
  final String label;
  final BirdRarity rarity;
  final int diamondPrice;
  final bool unlocked;
  final bool equipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bgColor = equipped
        ? (premiumSkin != null
            ? const Color(0xFFFFFBEB)
            : const Color(0xFFEFF6FF))
        : const Color(0xFFF8FAFC);
    final Color borderColor = equipped
        ? (premiumSkin != null
            ? const Color(0xFFF59E0B)
            : const Color(0xFF0EA5E9))
        : GameColors.panelBorder.withValues(alpha: 0.12);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: equipped ? 1.5 : 1.0),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Opacity(
                opacity: unlocked ? 1.0 : 0.55,
                child: SizedBox(
                  width: 50,
                  height: 36,
                  child: CustomPaint(
                    painter: BirdPreviewPainter(
                      skin: skin,
                      premiumSkin: premiumSkin,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: GameColors.brandNavy,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                rarity.label,
                style: TextStyle(
                  color: rarity.color,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              if (equipped)
                const Text(
                  'Equipped',
                  style: TextStyle(
                    color: Color(0xFF0284C7),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                )
              else if (unlocked)
                const Text(
                  'Unlocked',
                  style: TextStyle(
                    color: Color(0xFF16A34A),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      size: 10,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '$diamondPrice',
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const DiamondIcon(size: 10),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
