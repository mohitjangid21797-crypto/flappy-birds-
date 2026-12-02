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
    this.collected = false,
  });

  double x;
  double baseY;
  final double phase;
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

class HeartProgression {
  static const List<int> _levelThresholds = <int>[0, 3, 7, 12, 18];

  static int totalHeartsForLevel(int level) {
    if (level <= 1) return 0;
    if (level <= _levelThresholds.length) {
      return _levelThresholds[level - 1];
    }
    return _levelThresholds.last + (level - _levelThresholds.length) * 7;
  }

  static int levelFromTotalHearts(int totalHearts) {
    if (totalHearts <= 0) return 1;
    for (int lvl = _levelThresholds.length; lvl >= 1; lvl--) {
      if (totalHearts >= _levelThresholds[lvl - 1]) {
        if (lvl == _levelThresholds.length && totalHearts > _levelThresholds.last) {
          return _levelThresholds.length +
              ((totalHearts - _levelThresholds.last) ~/ 7);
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

  static bool isMapUnlocked(GameMap map, int level) => level >= map.unlockLevel;

  static GameMap? mapUnlockedAtLevel(int level) {
    for (final GameMap map in GameMap.values) {
      if (map.unlockLevel == level) return map;
    }
    return null;
  }

  static GameMap? nextLockedMap(int level) {
    for (final GameMap map in GameMap.values) {
      if (map.unlockLevel > level) return map;
    }
    return null;
  }
}

