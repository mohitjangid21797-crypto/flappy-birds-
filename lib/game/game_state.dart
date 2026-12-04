import 'dart:math' as math;
import 'dart:ui';

import 'game_config.dart';

enum GamePhase {
  ready,
  playing,
  paused,
  dying,
  gameOver,
}

enum MedalTier {
  none,
  bronze,
  silver,
  gold,
  diamond,
  platinum,
}

extension MedalTierConfig on MedalTier {
  String get label => switch (this) {
        MedalTier.none => 'No Medal',
        MedalTier.bronze => 'Bronze',
        MedalTier.silver => 'Silver',
        MedalTier.gold => 'Gold',
        MedalTier.diamond => 'Diamond',
        MedalTier.platinum => 'Platinum',
      };

  String get rankRequirement => switch (this) {
        MedalTier.platinum => '1st Place',
        MedalTier.diamond => '2nd Place',
        MedalTier.gold => '3rd Place',
        MedalTier.silver => '4th Place',
        MedalTier.bronze => '5th Place',
        MedalTier.none => '6th Place onwards',
      };

  static MedalTier fromLeaderboardRank(int rank) {
    return switch (rank) {
      1 => MedalTier.platinum,
      2 => MedalTier.diamond,
      3 => MedalTier.gold,
      4 => MedalTier.silver,
      5 => MedalTier.bronze,
      _ => MedalTier.none,
    };
  }

  static MedalTier fromScore(int score) {
    if (score >= 40) return MedalTier.platinum;
    if (score >= 30) return MedalTier.gold;
    if (score >= 20) return MedalTier.silver;
    if (score >= 10) return MedalTier.bronze;
    return MedalTier.none;
  }
}

class PipePair {
  PipePair({
    required this.x,
    required this.baseGapCenterY,
    required this.gapHeight,
    required this.kind,
    required this.hoverAmplitude,
    required this.hoverSpeed,
    required this.phase,
    this.gapPulseAmplitude = 0.0,
    this.gapPulseSpeed = 0.0,
    this.passed = false,
  });

  static const double skyDroneHitRadius = 24.0;

  double x;
  double baseGapCenterY;
  double gapHeight;
  final ObstacleKind kind;
  final double hoverAmplitude;
  final double hoverSpeed;
  final double phase;
  final double gapPulseAmplitude;
  final double gapPulseSpeed;
  bool passed;

  double currentGapCenterY(double elapsedTime) {
    if (hoverAmplitude <= 0.01) return baseGapCenterY;
    return baseGapCenterY +
        math.sin(elapsedTime * hoverSpeed + phase) * hoverAmplitude;
  }

  double currentGapHeight(double elapsedTime) {
    if (gapPulseAmplitude <= 0.01) return gapHeight;
    return gapHeight +
        math.sin(elapsedTime * gapPulseSpeed + phase) * gapPulseAmplitude;
  }

  double topPipeBottomAt(double elapsedTime) =>
      currentGapCenterY(elapsedTime) - currentGapHeight(elapsedTime) / 2;

  double bottomPipeTopAt(double elapsedTime) =>
      currentGapCenterY(elapsedTime) + currentGapHeight(elapsedTime) / 2;
}

class HeartPickup {
  HeartPickup({
    required this.x,
    required this.baseY,
    required this.phase,
    this.bobAmplitude = 6.0,
    this.bobSpeed = 4.2,
    this.collectRadius = 33.0,
    this.collected = false,
    this.isGolden = false,
  });

  double x;
  double baseY;
  final double phase;
  final double bobAmplitude;
  final double bobSpeed;
  final double collectRadius;
  bool collected;
  final bool isGolden;
}

class DiamondPickup {
  DiamondPickup({
    required this.x,
    required this.baseY,
    required this.phase,
    this.bobAmplitude = 8.0,
    this.bobSpeed = 4.8,
    this.collectRadius = 25.0,
    this.value = 1,
    this.collected = false,
  });

  double x;
  double baseY;
  final double phase;
  final double bobAmplitude;
  final double bobSpeed;
  final double collectRadius;
  final int value;
  bool collected;
}

class SkyCloud {
  SkyCloud({
    required this.x,
    required this.y,
    required this.scale,
    required this.speedFactor,
  });

  double x;
  double y;
  final double scale;
  final double speedFactor;
}

class FloatingFeedback {
  FloatingFeedback({
    required this.x,
    required this.y,
    required this.text,
    required this.color,
    required this.life,
    required this.maxLife,
  });

  double x;
  double y;
  final String text;
  final Color color;
  double life;
  final double maxLife;

  double get alpha => (life / maxLife).clamp(0.0, 1.0);
}

enum ParticleKind {
  burst,
  trail,
  feather,
}

class FlapParticle {
  FlapParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.life,
    required this.maxLife,
    required this.color,
    this.kind = ParticleKind.burst,
    this.gravity = 320.0,
    this.drag = 0.0,
    this.rotation = 0.0,
    this.spin = 0.0,
  });

  double x;
  double y;
  double vx;
  double vy;
  double size;
  double life;
  final double maxLife;
  final Color color;
  final ParticleKind kind;
  final double gravity;
  final double drag;
  double rotation;
  final double spin;

  double get alpha => (life / maxLife).clamp(0.0, 1.0);
}

class DiamondPurchaseResult<T> {
  const DiamondPurchaseResult({
    required this.ok,
    required this.diamonds,
    required this.unlockedIds,
    this.reason,
  });

  final bool ok;
  final int diamonds;
  final List<T> unlockedIds;
  final String? reason;
}

class BirdUpgradeResult {
  const BirdUpgradeResult({
    required this.ok,
    required this.diamonds,
    required this.upgrades,
    required this.newLevel,
    this.reason,
  });

  final bool ok;
  final int diamonds;
  final Map<String, int> upgrades;
  final int newLevel;
  final String? reason;
}

class AchievementStats {
  const AchievementStats({
    required this.totalPillars,
    required this.bestScore,
    required this.goldenHearts,
    required this.unlockedBirdsCount,
    required this.unlockedMapsCount,
  });

  final int totalPillars;
  final int bestScore;
  final int goldenHearts;
  final int unlockedBirdsCount;
  final int unlockedMapsCount;
}

class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.diamondReward,
    required this.check,
  });

  final String id;
  final String title;
  final String description;
  final int diamondReward;
  final bool Function(AchievementStats stats) check;

  static final List<AchievementDef> all = <AchievementDef>[
    AchievementDef(
      id: 'first_flight',
      title: 'First Flight',
      description: 'Clear 10 total pillars',
      diamondReward: 15,
      check: (AchievementStats s) => s.totalPillars >= 10,
    ),
    AchievementDef(
      id: 'level_two_pilot',
      title: 'Sky Climber',
      description: 'Reach Level 2 (50 pillars cleared)',
      diamondReward: 25,
      check: (AchievementStats s) => s.totalPillars >= 50,
    ),
    AchievementDef(
      id: 'centurion_pillars',
      title: 'Centurion Flyer',
      description: 'Clear 100 total pillars',
      diamondReward: 40,
      check: (AchievementStats s) => s.totalPillars >= 100,
    ),
    AchievementDef(
      id: 'level_four_ace',
      title: 'Horizon Master',
      description: 'Reach Level 4 (225 pillars cleared)',
      diamondReward: 65,
      check: (AchievementStats s) => s.totalPillars >= 225,
    ),
    AchievementDef(
      id: 'sharpshooter_25',
      title: 'Sharpshooter',
      description: 'Score 25+ in a single run',
      diamondReward: 30,
      check: (AchievementStats s) => s.bestScore >= 25,
    ),
    AchievementDef(
      id: 'ace_pilot_50',
      title: 'Ace Pilot',
      description: 'Score 50+ in a single run',
      diamondReward: 60,
      check: (AchievementStats s) => s.bestScore >= 50,
    ),
    AchievementDef(
      id: 'golden_seeker',
      title: 'Golden Seeker',
      description: 'Collect 5 Golden Hearts',
      diamondReward: 35,
      check: (AchievementStats s) => s.goldenHearts >= 5,
    ),
    AchievementDef(
      id: 'collector_bird',
      title: 'Flock Collector',
      description: 'Unlock 3 birds with Diamonds',
      diamondReward: 30,
      check: (AchievementStats s) => s.unlockedBirdsCount >= 3,
    ),
    AchievementDef(
      id: 'explorer_maps',
      title: 'World Explorer',
      description: 'Unlock 5 maps with Diamonds',
      diamondReward: 45,
      check: (AchievementStats s) => s.unlockedMapsCount >= 5,
    ),
  ];
}

class EconomyLeaderboardEntry {
  const EconomyLeaderboardEntry({
    required this.id,
    required this.name,
    required this.level,
    required this.heartsRemaining,
    required this.diamonds,
    required this.achievementsCount,
    required this.bestScore,
    required this.totalPillars,
    required this.isPlayer,
  });

  final String id;
  final String name;
  final int level;
  final int heartsRemaining;
  final int diamonds;
  final int achievementsCount;
  final int bestScore;
  final int totalPillars;
  final bool isPlayer;

  static int compare(EconomyLeaderboardEntry a, EconomyLeaderboardEntry b) {
    if (b.level != a.level) return b.level.compareTo(a.level);
    if (a.heartsRemaining != b.heartsRemaining) {
      return a.heartsRemaining.compareTo(b.heartsRemaining);
    }
    if (b.diamonds != a.diamonds) return b.diamonds.compareTo(a.diamonds);
    if (b.achievementsCount != a.achievementsCount) {
      return b.achievementsCount.compareTo(a.achievementsCount);
    }
    if (b.bestScore != a.bestScore) return b.bestScore.compareTo(a.bestScore);
    if (b.totalPillars != a.totalPillars) {
      return b.totalPillars.compareTo(a.totalPillars);
    }
    if (a.isPlayer != b.isPlayer) return a.isPlayer ? -1 : 1;
    return a.id.compareTo(b.id);
  }
}

class HeartProgression {
  static const List<String> _rankTitles = <String>[
    'Rookie Pilot',
    'Sky Hopper',
    'Cloud Drifter',
    'Ridge Glider',
    'Canyon Flyer',
    'Gale Striker',
    'Storm Chaser',
    'Solar Ace',
    'Aurora Legend',
    'Sky Monarch',
  ];

  static String rankTitleForLevel(int level) {
    final int idx = (level - 1).clamp(0, _rankTitles.length - 1);
    return _rankTitles[idx];
  }

  /// Pillar-based progression:
  /// Lv1: 50, Lv2: 75, Lv3: 100, Lv4: 125, Lv5: 150, Lv6+: +25 per level.
  static int pillarsRequiredForLevel(int level) {
    final int safeLevel = math.max(1, level);
    return 50 + (safeLevel - 1) * 25;
  }

  static int cumulativePillarsForLevel(int level) {
    final int safeLevel = math.max(1, level);
    if (safeLevel <= 1) return 0;
    int total = 0;
    for (int l = 1; l < safeLevel; l++) {
      total += pillarsRequiredForLevel(l);
    }
    return total;
  }

  static int levelFromTotalPillars(int totalPillars) {
    final int pillars = math.max(0, totalPillars);
    int level = 1;
    int threshold = 0;
    while (true) {
      final int span = pillarsRequiredForLevel(level);
      if (pillars < threshold + span) {
        return level;
      }
      threshold += span;
      level += 1;
    }
  }

  static int pillarsIntoCurrentLevel(int totalPillars) {
    final int lvl = levelFromTotalPillars(totalPillars);
    return math.max(0, math.max(0, totalPillars) - cumulativePillarsForLevel(lvl));
  }

  static int pillarsSpanForCurrentLevel(int totalPillars) {
    final int lvl = levelFromTotalPillars(totalPillars);
    return pillarsRequiredForLevel(lvl);
  }

  static double progressInCurrentLevel(int totalPillars) {
    final int into = pillarsIntoCurrentLevel(totalPillars);
    final int span = pillarsSpanForCurrentLevel(totalPillars);
    return (into / span).clamp(0.0, 1.0);
  }

  static int pillarsRemainingToNextLevel(int totalPillars) {
    final int lvl = levelFromTotalPillars(totalPillars);
    return math.max(0, cumulativePillarsForLevel(lvl + 1) - math.max(0, totalPillars));
  }

  static int pillarsPerHeartForLevel(int level) {
    if (level <= 1) return 25;
    return 25 + (level - 1) * 10 + (((level - 1) * (level - 2) * 3) ~/ 2);
  }

  static double heartBobAmplitudeForLevel(int level) {
    return 6.0 + math.min(28.0, math.max(0, level - 1) * 5.0);
  }

  static double heartBobSpeedForLevel(int level) {
    return 4.2 + math.min(3.8, math.max(0, level - 1) * 0.65);
  }

  static double heartCollectRadiusForLevel(int level) {
    return math.max(22.0, 33.0 - math.max(0, level - 1) * 1.5);
  }

  static double heartVerticalOffsetForLevel(int level, int spawnIndex) {
    if (level <= 1) return 0.0;
    final double dir = spawnIndex.isEven ? 1.0 : -1.0;
    return dir * math.min(34.0, (level - 1) * 7.0);
  }

  static int distanceMetersFromScroll(double worldScroll) {
    if (!worldScroll.isFinite || worldScroll <= 0) return 0;
    return (worldScroll / 36.0).floor();
  }

  // Free Fire-style rare Diamond logic: rare drop intervals & level-scaling difficulty.
  static int pillarsPerDiamondForLevel(int level) {
    final int lv = math.max(1, level);
    if (lv <= 1) return 12;
    return 12 + (lv - 1) * 5 + (((lv - 1) * (lv - 2) * 3) ~/ 2);
  }

  static double diamondDropChanceForLevel(int level) {
    final int lv = math.max(1, level);
    return math.max(0.15, 0.68 - (lv - 1) * 0.09);
  }

  static double diamondBobAmplitudeForLevel(int level) {
    final int lv = math.max(1, level);
    return 8.0 + math.min(30.0, (lv - 1) * 5.0);
  }

  static double diamondBobSpeedForLevel(int level) {
    final int lv = math.max(1, level);
    return 4.8 + math.min(4.2, (lv - 1) * 0.7);
  }

  static double diamondCollectRadiusForLevel(int level) {
    final int lv = math.max(1, level);
    return math.max(17.0, 25.0 - (lv - 1) * 1.6);
  }

  static double diamondVerticalOffsetForLevel(int level, int spawnIndex) {
    final int lv = math.max(1, level);
    final double dir = spawnIndex.isEven ? 1.0 : -1.0;
    return dir * math.min(38.0, 12.0 + (lv - 1) * 6.0);
  }

  static double diamondJackpotChanceForLevel(int level) {
    final int lv = math.max(1, level);
    return math.max(0.05, 0.22 - (lv - 1) * 0.03);
  }

  static bool isMapUnlocked(GameMap map, List<String> unlockedMapIds) =>
      map.diamondPrice == 0 || unlockedMapIds.contains(map.id);

  static bool isBirdUnlocked(
    BirdSkin bird, {
    List<String> purchasedIds = const <String>[],
  }) =>
      bird.diamondPrice == 0 || purchasedIds.contains(bird.name);

  static bool isPremiumSkinUnlocked(
    PremiumBirdSkin skin,
    List<String> purchasedIds,
  ) =>
      purchasedIds.contains(skin.name);

  static bool isHomeTurfMatch(BirdSkin bird, GameMap map) =>
      map.recommendedBird == bird;

  static GameMap? nextLockedMap(List<String> unlockedMapIds) {
    for (final GameMap map in GameMap.values) {
      if (!isMapUnlocked(map, unlockedMapIds)) return map;
    }
    return null;
  }

  static DiamondPurchaseResult<String> unlockMapWithDiamonds(
    GameMap map,
    int diamonds,
    List<String> unlockedMapIds,
  ) {
    if (isMapUnlocked(map, unlockedMapIds)) {
      return DiamondPurchaseResult<String>(
        ok: false,
        diamonds: diamonds,
        unlockedIds: List<String>.from(unlockedMapIds),
        reason: 'already_unlocked',
      );
    }
    final int safeDiamonds = math.max(0, diamonds);
    if (safeDiamonds < map.diamondPrice) {
      return DiamondPurchaseResult<String>(
        ok: false,
        diamonds: safeDiamonds,
        unlockedIds: List<String>.from(unlockedMapIds),
        reason: 'insufficient_diamonds',
      );
    }
    final Set<String> next = Set<String>.from(unlockedMapIds)..add(map.id);
    return DiamondPurchaseResult<String>(
      ok: true,
      diamonds: safeDiamonds - map.diamondPrice,
      unlockedIds: next.toList(),
    );
  }

  static DiamondPurchaseResult<String> unlockBirdWithDiamonds(
    String birdId,
    int price,
    int diamonds,
    List<String> purchasedBirdIds,
  ) {
    if (price <= 0 || purchasedBirdIds.contains(birdId)) {
      return DiamondPurchaseResult<String>(
        ok: false,
        diamonds: diamonds,
        unlockedIds: List<String>.from(purchasedBirdIds),
        reason: 'already_unlocked',
      );
    }
    final int safeDiamonds = math.max(0, diamonds);
    if (safeDiamonds < price) {
      return DiamondPurchaseResult<String>(
        ok: false,
        diamonds: safeDiamonds,
        unlockedIds: List<String>.from(purchasedBirdIds),
        reason: 'insufficient_diamonds',
      );
    }
    final Set<String> next = Set<String>.from(purchasedBirdIds)..add(birdId);
    return DiamondPurchaseResult<String>(
      ok: true,
      diamonds: safeDiamonds - price,
      unlockedIds: next.toList(),
    );
  }

  static const int maxBirdUpgradeLevel = 5;

  static const List<int> birdUpgradeCosts = <int>[25, 50, 90, 140, 210];

  static int birdUpgradeCost(int currentLevel) {
    if (currentLevel < 0 || currentLevel >= maxBirdUpgradeLevel) return 0;
    return birdUpgradeCosts[currentLevel];
  }

  static int birdUpgradeLevelFor(
    String birdId,
    Map<String, int> upgrades,
  ) =>
      (upgrades[birdId] ?? 0).clamp(0, maxBirdUpgradeLevel);

  static BirdUpgradeResult upgradeBirdWithDiamonds(
    String birdId,
    int diamonds,
    Map<String, int> upgrades,
  ) {
    final int curLv = birdUpgradeLevelFor(birdId, upgrades);
    if (curLv >= maxBirdUpgradeLevel) {
      return BirdUpgradeResult(
        ok: false,
        diamonds: diamonds,
        upgrades: Map<String, int>.from(upgrades),
        newLevel: curLv,
        reason: 'max_level',
      );
    }
    final int cost = birdUpgradeCost(curLv);
    final int safeDiamonds = math.max(0, diamonds);
    if (safeDiamonds < cost) {
      return BirdUpgradeResult(
        ok: false,
        diamonds: safeDiamonds,
        upgrades: Map<String, int>.from(upgrades),
        newLevel: curLv,
        reason: 'insufficient_diamonds',
      );
    }
    final Map<String, int> next = Map<String, int>.from(upgrades)
      ..[birdId] = curLv + 1;
    return BirdUpgradeResult(
      ok: true,
      diamonds: safeDiamonds - cost,
      upgrades: next,
      newLevel: curLv + 1,
    );
  }

  static List<AchievementDef> evaluateNewAchievements(
    AchievementStats stats,
    List<String> unlockedAchievementIds,
  ) {
    final List<AchievementDef> newly = <AchievementDef>[];
    for (final AchievementDef ach in AchievementDef.all) {
      if (!unlockedAchievementIds.contains(ach.id) && ach.check(stats)) {
        newly.add(ach);
      }
    }
    return newly;
  }

  static int heartMasteryTier(int totalHearts) =>
      ActiveBirdProfile.masteryTierForHearts(totalHearts);

  static int? nextHeartMasteryThreshold(int totalHearts) {
    const List<int> thresholds = <int>[10, 30, 75, 150, 300];
    for (final int t in thresholds) {
      if (totalHearts < t) return t;
    }
    return null;
  }
}


