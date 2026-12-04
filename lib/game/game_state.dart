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
  platinum,
}

extension MedalTierConfig on MedalTier {
  String get label => switch (this) {
        MedalTier.none => 'NONE',
        MedalTier.bronze => 'BRONZE',
        MedalTier.silver => 'SILVER',
        MedalTier.gold => 'GOLD',
        MedalTier.platinum => 'PLATINUM',
      };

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

class HeartProgression {
  static const List<int> _levelThresholds = <int>[
    0,
    1,
    3,
    7,
    14,
    25,
    40,
    60,
    85,
    115,
    155,
    205,
    265,
    340,
    430,
    540,
    670,
    820,
  ];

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

  static int totalHeartsForLevel(int level) {
    if (level <= 1) return 0;
    if (level <= _levelThresholds.length) {
      return _levelThresholds[level - 1];
    }
    int total = _levelThresholds.last;
    for (int l = _levelThresholds.length + 1; l <= level; l++) {
      total += 150 + (l - _levelThresholds.length) * 35;
    }
    return total;
  }

  static int levelFromTotalHearts(int totalHearts) {
    if (totalHearts <= 0) return 1;
    for (int lvl = _levelThresholds.length; lvl >= 1; lvl--) {
      if (totalHearts >= _levelThresholds[lvl - 1]) {
        if (lvl == _levelThresholds.length &&
            totalHearts > _levelThresholds.last) {
          int curLvl = _levelThresholds.length;
          while (totalHearts >= totalHeartsForLevel(curLvl + 1)) {
            curLvl += 1;
          }
          return curLvl;
        }
        return lvl;
      }
    }
    return 1;
  }

  static int heartsIntoCurrentLevel(int totalHearts) {
    final int lvl = levelFromTotalHearts(totalHearts);
    return math.max(0, totalHearts - totalHeartsForLevel(lvl));
  }

  static int heartsSpanForCurrentLevel(int totalHearts) {
    final int lvl = levelFromTotalHearts(totalHearts);
    return math.max(1, totalHeartsForLevel(lvl + 1) - totalHeartsForLevel(lvl));
  }

  static double progressInCurrentLevel(int totalHearts) {
    final int into = heartsIntoCurrentLevel(totalHearts);
    final int span = heartsSpanForCurrentLevel(totalHearts);
    return (into / span).clamp(0.0, 1.0);
  }

  static int heartsRemainingToNextLevel(int totalHearts) {
    final int lvl = levelFromTotalHearts(totalHearts);
    return math.max(0, totalHeartsForLevel(lvl + 1) - totalHearts);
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

  static int availableHearts(int totalHearts, int spentHearts) =>
      math.max(0, totalHearts - math.max(0, spentHearts));

  static bool canAfford(int totalHearts, int spentHearts, int price) =>
      availableHearts(totalHearts, spentHearts) >= price;

  static bool isMapUnlocked(GameMap map, int totalHearts) =>
      totalHearts >= map.requiredHearts;

  static bool isBirdUnlocked(
    BirdSkin bird,
    int totalHearts, {
    List<String> purchasedIds = const <String>[],
  }) =>
      totalHearts >= bird.unlockHearts || purchasedIds.contains(bird.name);

  static bool isPremiumSkinUnlocked(
    PremiumBirdSkin skin,
    List<String> purchasedIds,
  ) =>
      purchasedIds.contains(skin.name);

  static bool isHomeTurfMatch(BirdSkin bird, GameMap map) =>
      map.recommendedBird == bird;

  static GameMap? mapUnlockedBetween(
      int prevTotalHearts, int newTotalHearts) {
    for (final GameMap map in GameMap.values) {
      final int req = map.requiredHearts;
      if (req > 0 && prevTotalHearts < req && newTotalHearts >= req) {
        return map;
      }
    }
    return null;
  }

  static BirdSkin? birdUnlockedBetween(
      int prevTotalHearts, int newTotalHearts) {
    for (final BirdSkin bird in BirdSkin.values) {
      final int req = bird.unlockHearts;
      if (req > 0 && prevTotalHearts < req && newTotalHearts >= req) {
        return bird;
      }
    }
    return null;
  }

  static GameMap? nextLockedMap(int totalHearts) {
    for (final GameMap map in GameMap.values) {
      if (map.requiredHearts > totalHearts) return map;
    }
    return null;
  }

  static const int maxBirdUpgradeLevel = 5;

  static const List<int> birdUpgradeCosts = <int>[10, 20, 35, 55, 80];

  static int birdUpgradeCost(int currentLevel) {
    if (currentLevel < 0 || currentLevel >= maxBirdUpgradeLevel) return 0;
    return birdUpgradeCosts[currentLevel];
  }

  static int birdUpgradeLevelFor(
    String birdId,
    Map<String, int> upgrades,
  ) =>
      (upgrades[birdId] ?? 0).clamp(0, maxBirdUpgradeLevel);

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


