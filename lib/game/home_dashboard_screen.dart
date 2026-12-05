import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'coin_icon.dart';
import 'diamond_icon.dart';
import 'game_config.dart';
import 'game_state.dart';
import 'pixel_sprites.dart';

class HomeDashboardView extends StatelessWidget {
  const HomeDashboardView({
    super.key,
    required this.playerLevel,
    required this.highestLevel,
    required this.bestScore,
    required this.bestDistance,
    required this.totalDistance,
    required this.totalPillars,
    required this.diamonds,
    required this.goldenCoins,
    required this.unlockedMaps,
    required this.purchasedBirds,
    required this.unlockedAchievements,
    required this.birdUpgrades,
    required this.selectedMap,
    required this.selectedBird,
    required this.selectedPremiumSkin,
    required this.sfxEnabled,
    required this.bgmEnabled,
    required this.muted,
    required this.difficulty,
    required this.graphicsQuality,
    required this.onBack,
    required this.onOpenBirds,
    required this.onOpenAchievements,
    required this.onOpenRankLadder,
    required this.onToggleSfx,
    required this.onToggleBgm,
    required this.onToggleMuted,
    required this.onSelectDifficulty,
    required this.onSelectGraphicsQuality,
  });

  final int playerLevel;
  final int highestLevel;
  final int bestScore;
  final int bestDistance;
  final int totalDistance;
  final int totalPillars;
  final int diamonds;
  final int goldenCoins;
  final List<String> unlockedMaps;
  final List<String> purchasedBirds;
  final List<String> unlockedAchievements;
  final Map<String, int> birdUpgrades;
  final GameMap selectedMap;
  final BirdSkin selectedBird;
  final PremiumBirdSkin? selectedPremiumSkin;
  final bool sfxEnabled;
  final bool bgmEnabled;
  final bool muted;
  final DifficultyLevel difficulty;
  final GraphicsQuality graphicsQuality;
  final VoidCallback onBack;
  final VoidCallback onOpenBirds;
  final VoidCallback onOpenAchievements;
  final VoidCallback onOpenRankLadder;
  final VoidCallback onToggleSfx;
  final VoidCallback onToggleBgm;
  final VoidCallback onToggleMuted;
  final ValueChanged<DifficultyLevel> onSelectDifficulty;
  final ValueChanged<GraphicsQuality> onSelectGraphicsQuality;

  @override
  Widget build(BuildContext context) {
    final String activeBirdKey =
        selectedPremiumSkin?.name ?? selectedBird.name;
    final int upgradeLv =
        CoinProgression.birdUpgradeLevelFor(activeBirdKey, birdUpgrades);
    final ActiveBirdProfile activeBird = ActiveBirdProfile.resolve(
      selectedBird,
      selectedPremiumSkin,
      upgradeLv,
    );
    final bool isHomeMatch =
        CoinProgression.isHomeTurfMatch(selectedBird, selectedMap);

    final String rankTitle = CoinProgression.rankTitleForLevel(playerLevel);
    final int intoLevel = CoinProgression.pillarsIntoCurrentLevel(totalPillars);
    final int spanLevel = CoinProgression.pillarsSpanForCurrentLevel(totalPillars);
    final int remainingPillars =
        CoinProgression.pillarsRemainingToNextLevel(totalPillars);
    final double levelProgress =
        CoinProgression.progressInCurrentLevel(totalPillars);

    final RankBadge competitiveRank = RankBadge.fromGoldenCoins(goldenCoins);
    final RankBadge? nextCompetitiveRank = RankBadge.nextAfter(competitiveRank);
    final double rankProgress = RankBadge.progressInRank(goldenCoins);

    final int unlockedGarageCount = BirdSkin.values
        .where(
          (BirdSkin b) =>
              CoinProgression.isBirdUnlocked(b, purchasedIds: purchasedBirds),
        )
        .length;
    final int unlockedEliteCount = PremiumBirdSkin.values
        .where(
          (PremiumBirdSkin p) =>
              CoinProgression.isPremiumSkinUnlocked(p, purchasedBirds),
        )
        .length;
    final int totalUnlockedBirds = unlockedGarageCount + unlockedEliteCount;
    final int totalBirdsCount =
        BirdSkin.values.length + PremiumBirdSkin.values.length;

    final int unlockedMapsCount = GameMap.values
        .where((GameMap m) => CoinProgression.isMapUnlocked(m, unlockedMaps))
        .length;
    final int totalMapsCount = GameMap.values.length;

    final int unlockedAchievementsCount = AchievementDef.all
        .where((AchievementDef a) => unlockedAchievements.contains(a.id))
        .length;

    return ColoredBox(
      color: const Color(0xFFEEF7FF),
      child: SafeArea(
        child: Column(
          children: [
            // Compact Top Navigation Utility Row (no redundant PLAYER HOME header)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        elevation: 1,
                        shadowColor: const Color(0x180F2744),
                        child: InkWell(
                          onTap: onBack,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 42),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: GameColors.panelBorder
                                    .withValues(alpha: 0.14),
                              ),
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
                    ],
                  ),
                ),
              ),
            ),

            // Scrollable Dashboard Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints box) {
                        final bool wide = box.maxWidth >= 680;
                        final double tileWidth = wide
                            ? (box.maxWidth - 24 - 24) / 4
                            : (box.maxWidth - 28 - 8) / 2;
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
                                        _buildRankBadgeCard(
                                          competitiveRank,
                                          nextCompetitiveRank,
                                        ),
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
                                    _buildRankBadgeCard(
                                      competitiveRank,
                                      nextCompetitiveRank,
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  if (wide)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _StatCell(
                                            label: 'Highest Level',
                                            value: 'LV $highestLevel',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _StatCell(
                                            label: 'High Score',
                                            value: '$bestScore',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _StatCell(
                                            label: 'Best Distance',
                                            value: '$bestDistance m',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _StatCell(
                                            label: 'Total Distance',
                                            value: '$totalDistance m',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _StatCell(
                                            label: 'Total Pillars',
                                            value: '$totalPillars',
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _StatCell(
                                                label: 'Highest Level',
                                                value: 'LV $highestLevel',
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _StatCell(
                                                label: 'High Score',
                                                value: '$bestScore',
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _StatCell(
                                                label: 'Best Distance',
                                                value: '$bestDistance m',
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _StatCell(
                                                label: 'Total Distance',
                                                value: '$totalDistance m',
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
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

                            // B. Game Resources Section (Strictly 4 unique cards)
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
                                        'Diamonds unlock maps & birds · Golden Coins advance your Rank',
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
                                        width: tileWidth,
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
                                        width: tileWidth,
                                        bgColor: const Color(0xFFFFFBEB),
                                        borderColor: const Color(0xFFF59E0B)
                                            .withValues(alpha: 0.45),
                                        label: 'Golden Coins',
                                        labelColor: const Color(0xFF92400E),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const CoinIcon(size: 14),
                                            const SizedBox(width: 5),
                                            Text(
                                              '$goldenCoins',
                                              style: const TextStyle(
                                                color: Color(0xFFB45309),
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      _ResourceTile(
                                        width: tileWidth,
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
                                        width: tileWidth,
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

                            // C. Bird Collection Section (routes to Store -> Birds tab)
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
                                              '$totalUnlockedBirds of $totalBirdsCount unlocked · Unlock & upgrade birds in Store with Diamonds',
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
                                              'Open Bird Store →',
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
                                            CoinProgression.isBirdUnlocked(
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
                                      final bool unlocked = CoinProgression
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

                            // D. Achievements & Rank Progression + E. Settings
                            if (wide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _buildAchievementsRankCard(
                                      competitiveRank,
                                      nextCompetitiveRank,
                                      rankProgress,
                                      unlockedAchievementsCount,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: _buildSettingsCard()),
                                ],
                              )
                            else ...[
                              _buildAchievementsRankCard(
                                competitiveRank,
                                nextCompetitiveRank,
                                rankProgress,
                                unlockedAchievementsCount,
                              ),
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
          child: _AnimatedHeroBirdPreview(
            skin: selectedBird,
            premiumSkin: selectedPremiumSkin,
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

  Widget _buildRankBadgeCard(
    RankBadge competitiveRank,
    RankBadge? nextCompetitiveRank,
  ) {
    return Material(
      color: competitiveRank.category.badgeBgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onOpenRankLadder,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: competitiveRank.category.primaryColor.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CustomPaint(
                  painter: RankBadgePainter(badge: competitiveRank),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'CURRENT RANK',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    competitiveRank.label,
                    style: TextStyle(
                      color: competitiveRank.category.darkColor,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CoinIcon(size: 12),
                      const SizedBox(width: 4),
                      Text(
                        nextCompetitiveRank != null
                            ? '$goldenCoins/${nextCompetitiveRank.requiredGoldenCoins} Coins → ${nextCompetitiveRank.label}'
                            : '$goldenCoins Coins · Max Rank',
                        style: const TextStyle(
                          color: Color(0xFF475569),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementsRankCard(
    RankBadge competitiveRank,
    RankBadge? nextCompetitiveRank,
    double rankProgress,
    int unlockedAchievementsCount,
  ) {
    return _DashboardSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'ACHIEVEMENTS & RANK PROGRESSION',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF0284C7),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$unlockedAchievementsCount/${AchievementDef.all.length} Unlocked',
                  style: const TextStyle(
                    color: Color(0xFF0369A1),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: competitiveRank.category.badgeBgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color:
                    competitiveRank.category.primaryColor.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: CustomPaint(
                        painter: RankBadgePainter(badge: competitiveRank),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${competitiveRank.label} Rank',
                            style: TextStyle(
                              color: competitiveRank.category.darkColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            nextCompetitiveRank != null
                                ? '${nextCompetitiveRank.requiredGoldenCoins - goldenCoins} Golden Coins to ${nextCompetitiveRank.label}'
                                : 'Grandmaster — Highest Rank Reached!',
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Bronze · Silver · Gold · Platinum · Diamond · Heroic · Grandmaster',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: rankProgress,
                    minHeight: 6,
                    backgroundColor: Colors.white,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      competitiveRank.category.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: GameColors.brandNavy,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: onOpenAchievements,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 46),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      child: const Text(
                        'Achievements →',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Material(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: onOpenRankLadder,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 46),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFF59E0B)
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      child: const Text(
                        '7-Rank Ladder ▸',
                        style: TextStyle(
                          color: Color(0xFF92400E),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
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
                        'Background Music',
                        style: TextStyle(
                          color: GameColors.brandNavy,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Ambient synth melody during flights',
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
                  value: bgmEnabled,
                  activeColor: const Color(0xFF0284C7),
                  onChanged: (_) => onToggleBgm(),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Master Audio',
                        style: TextStyle(
                          color: GameColors.brandNavy,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        muted
                            ? 'Global volume output (Muted)'
                            : 'Global volume output (Active)',
                        style: const TextStyle(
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Graphics Quality',
                      style: TextStyle(
                        color: GameColors.brandNavy,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      graphicsQuality.hint,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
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
                      for (int i = 0; i < GraphicsQuality.values.length; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        Expanded(
                          child: Builder(
                            builder: (BuildContext context) {
                              final GraphicsQuality q =
                                  GraphicsQuality.values[i];
                              final bool active = q == graphicsQuality;
                              return Material(
                                color: active
                                    ? const Color(0xFF0284C7)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                child: InkWell(
                                  onTap: () => onSelectGraphicsQuality(q),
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
                                      q.label,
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

class _AnimatedHeroBirdPreview extends StatefulWidget {
  const _AnimatedHeroBirdPreview({
    required this.skin,
    this.premiumSkin,
  });

  final BirdSkin skin;
  final PremiumBirdSkin? premiumSkin;

  @override
  State<_AnimatedHeroBirdPreview> createState() =>
      _AnimatedHeroBirdPreviewState();
}

class _AnimatedHeroBirdPreviewState extends State<_AnimatedHeroBirdPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool disableAnim = MediaQuery.disableAnimationsOf(context);
    if (disableAnim) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnim = MediaQuery.disableAnimationsOf(context);
    if (disableAnim) {
      return CustomPaint(
        painter: BirdPreviewPainter(
          skin: widget.skin,
          premiumSkin: widget.premiumSkin,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double t = _controller.value * math.pi * 2.0;
        final double floatY = math.sin(t * 2.0) * 2.2;
        return Transform.translate(
          offset: Offset(0, floatY),
          child: CustomPaint(
            painter: BirdPreviewPainter(
              skin: widget.skin,
              premiumSkin: widget.premiumSkin,
              wingPhase: t * 3.0 + 0.6,
              elapsedTime: _controller.value * 6.0,
              yaw3d: math.sin(t) * 0.24,
              pitch3d: math.cos(t) * 0.08,
            ),
          ),
        );
      },
    );
  }
}

