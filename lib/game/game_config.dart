import 'dart:math' as math;
import 'dart:ui';

enum DifficultyLevel {
  easy,
  normal,
  hard,
}

extension DifficultyLevelConfig on DifficultyLevel {
  String get label => switch (this) {
        DifficultyLevel.easy => 'Easy',
        DifficultyLevel.normal => 'Normal',
        DifficultyLevel.hard => 'Hard',
      };

  double get speedDelta => switch (this) {
        DifficultyLevel.easy => -30.0,
        DifficultyLevel.normal => 0.0,
        DifficultyLevel.hard => 38.0,
      };

  double get gapDelta => switch (this) {
        DifficultyLevel.easy => 24.0,
        DifficultyLevel.normal => 0.0,
        DifficultyLevel.hard => -22.0,
      };

  Color get accentColor => switch (this) {
        DifficultyLevel.easy => const Color(0xFF10B981),
        DifficultyLevel.normal => const Color(0xFF0EA5E9),
        DifficultyLevel.hard => const Color(0xFFE53E3E),
      };
}

enum RankCategory {
  bronze,
  silver,
  gold,
  platinum,
  diamond,
  heroic,
  grandmaster,
}

extension RankCategoryConfig on RankCategory {
  String get title => switch (this) {
        RankCategory.bronze => 'Bronze',
        RankCategory.silver => 'Silver',
        RankCategory.gold => 'Gold',
        RankCategory.platinum => 'Platinum',
        RankCategory.diamond => 'Diamond',
        RankCategory.heroic => 'Heroic',
        RankCategory.grandmaster => 'Grandmaster',
      };

  Color get primaryColor => switch (this) {
        RankCategory.bronze => const Color(0xFFCD7F32),
        RankCategory.silver => const Color(0xFF94A3B8),
        RankCategory.gold => const Color(0xFFF59E0B),
        RankCategory.platinum => const Color(0xFFCBD5E1),
        RankCategory.diamond => const Color(0xFF38BDF8),
        RankCategory.heroic => const Color(0xFFE11D48),
        RankCategory.grandmaster => const Color(0xFFEA580C),
      };

  Color get darkColor => switch (this) {
        RankCategory.bronze => const Color(0xFF78350F),
        RankCategory.silver => const Color(0xFF334155),
        RankCategory.gold => const Color(0xFF92400E),
        RankCategory.platinum => const Color(0xFF334155),
        RankCategory.diamond => const Color(0xFF0369A1),
        RankCategory.heroic => const Color(0xFF881337),
        RankCategory.grandmaster => const Color(0xFF7F1D1D),
      };

  Color get highlightColor => switch (this) {
        RankCategory.bronze => const Color(0xFFFDE68A),
        RankCategory.silver => const Color(0xFFF8FAFC),
        RankCategory.gold => const Color(0xFFFEF08A),
        RankCategory.platinum => const Color(0xFFFFFFFF),
        RankCategory.diamond => const Color(0xFFE0F2FE),
        RankCategory.heroic => const Color(0xFFFDE047),
        RankCategory.grandmaster => const Color(0xFFFEF08A),
      };

  Color get badgeBgColor => switch (this) {
        RankCategory.bronze => const Color(0xFFFFFBEB),
        RankCategory.silver => const Color(0xFFF8FAFC),
        RankCategory.gold => const Color(0xFFFEF3C7),
        RankCategory.platinum => const Color(0xFFF8FAFC),
        RankCategory.diamond => const Color(0xFFF0F9FF),
        RankCategory.heroic => const Color(0xFFFFF1F2),
        RankCategory.grandmaster => const Color(0xFFFFF7ED),
      };
}

class RankBadge {
  const RankBadge._({
    required this.index,
    required this.id,
    required this.category,
    required this.label,
    required this.shortLabel,
    required this.romanSubrank,
    required this.requiredGoldenHearts,
    required this.speedScale,
    required this.gapDelta,
    required this.motionScale,
    required this.hazardChance,
  });

  final int index;
  final String id;
  final RankCategory category;
  final String label;
  final String shortLabel;
  final String romanSubrank;
  final int requiredGoldenHearts;
  final double speedScale;
  final double gapDelta;
  final double motionScale;
  final double hazardChance;

  String get difficultySummary {
    if (index == 0) return 'Base Speed · Standard Gap';
    final String spd = '${speedScale.toStringAsFixed(2)}x Spd';
    final String gap = '${gapDelta.round()}px Gap';
    final int hazPct = (hazardChance * 100).round();
    return hazPct > 0 ? '$spd · $gap · +$hazPct% Hazards' : '$spd · $gap';
  }

  static const List<RankBadge> values = <RankBadge>[
    RankBadge._(
      index: 0,
      id: 'bronze1',
      category: RankCategory.bronze,
      label: 'Bronze I',
      shortLabel: 'BRZ I',
      romanSubrank: 'I',
      requiredGoldenHearts: 0,
      speedScale: 1.00,
      gapDelta: 0.0,
      motionScale: 1.00,
      hazardChance: 0.00,
    ),
    RankBadge._(
      index: 1,
      id: 'bronze2',
      category: RankCategory.bronze,
      label: 'Bronze II',
      shortLabel: 'BRZ II',
      romanSubrank: 'II',
      requiredGoldenHearts: 2,
      speedScale: 1.01,
      gapDelta: -1.0,
      motionScale: 1.02,
      hazardChance: 0.00,
    ),
    RankBadge._(
      index: 2,
      id: 'bronze3',
      category: RankCategory.bronze,
      label: 'Bronze III',
      shortLabel: 'BRZ III',
      romanSubrank: 'III',
      requiredGoldenHearts: 5,
      speedScale: 1.02,
      gapDelta: -3.0,
      motionScale: 1.05,
      hazardChance: 0.04,
    ),
    RankBadge._(
      index: 3,
      id: 'silver1',
      category: RankCategory.silver,
      label: 'Silver I',
      shortLabel: 'SLV I',
      romanSubrank: 'I',
      requiredGoldenHearts: 9,
      speedScale: 1.04,
      gapDelta: -5.0,
      motionScale: 1.08,
      hazardChance: 0.08,
    ),
    RankBadge._(
      index: 4,
      id: 'silver2',
      category: RankCategory.silver,
      label: 'Silver II',
      shortLabel: 'SLV II',
      romanSubrank: 'II',
      requiredGoldenHearts: 14,
      speedScale: 1.055,
      gapDelta: -7.0,
      motionScale: 1.11,
      hazardChance: 0.12,
    ),
    RankBadge._(
      index: 5,
      id: 'silver3',
      category: RankCategory.silver,
      label: 'Silver III',
      shortLabel: 'SLV III',
      romanSubrank: 'III',
      requiredGoldenHearts: 20,
      speedScale: 1.07,
      gapDelta: -9.0,
      motionScale: 1.14,
      hazardChance: 0.16,
    ),
    RankBadge._(
      index: 6,
      id: 'gold1',
      category: RankCategory.gold,
      label: 'Gold I',
      shortLabel: 'GLD I',
      romanSubrank: 'I',
      requiredGoldenHearts: 28,
      speedScale: 1.09,
      gapDelta: -11.0,
      motionScale: 1.17,
      hazardChance: 0.20,
    ),
    RankBadge._(
      index: 7,
      id: 'gold2',
      category: RankCategory.gold,
      label: 'Gold II',
      shortLabel: 'GLD II',
      romanSubrank: 'II',
      requiredGoldenHearts: 37,
      speedScale: 1.11,
      gapDelta: -13.0,
      motionScale: 1.20,
      hazardChance: 0.24,
    ),
    RankBadge._(
      index: 8,
      id: 'gold3',
      category: RankCategory.gold,
      label: 'Gold III',
      shortLabel: 'GLD III',
      romanSubrank: 'III',
      requiredGoldenHearts: 47,
      speedScale: 1.125,
      gapDelta: -15.0,
      motionScale: 1.23,
      hazardChance: 0.28,
    ),
    RankBadge._(
      index: 9,
      id: 'gold4',
      category: RankCategory.gold,
      label: 'Gold IV',
      shortLabel: 'GLD IV',
      romanSubrank: 'IV',
      requiredGoldenHearts: 58,
      speedScale: 1.14,
      gapDelta: -17.0,
      motionScale: 1.26,
      hazardChance: 0.31,
    ),
    RankBadge._(
      index: 10,
      id: 'platinum1',
      category: RankCategory.platinum,
      label: 'Platinum I',
      shortLabel: 'PLT I',
      romanSubrank: 'I',
      requiredGoldenHearts: 72,
      speedScale: 1.16,
      gapDelta: -19.0,
      motionScale: 1.28,
      hazardChance: 0.34,
    ),
    RankBadge._(
      index: 11,
      id: 'platinum2',
      category: RankCategory.platinum,
      label: 'Platinum II',
      shortLabel: 'PLT II',
      romanSubrank: 'II',
      requiredGoldenHearts: 88,
      speedScale: 1.18,
      gapDelta: -21.0,
      motionScale: 1.30,
      hazardChance: 0.37,
    ),
    RankBadge._(
      index: 12,
      id: 'platinum3',
      category: RankCategory.platinum,
      label: 'Platinum III',
      shortLabel: 'PLT III',
      romanSubrank: 'III',
      requiredGoldenHearts: 106,
      speedScale: 1.20,
      gapDelta: -23.0,
      motionScale: 1.32,
      hazardChance: 0.40,
    ),
    RankBadge._(
      index: 13,
      id: 'platinum4',
      category: RankCategory.platinum,
      label: 'Platinum IV',
      shortLabel: 'PLT IV',
      romanSubrank: 'IV',
      requiredGoldenHearts: 126,
      speedScale: 1.22,
      gapDelta: -25.0,
      motionScale: 1.34,
      hazardChance: 0.43,
    ),
    RankBadge._(
      index: 14,
      id: 'platinum5',
      category: RankCategory.platinum,
      label: 'Platinum V',
      shortLabel: 'PLT V',
      romanSubrank: 'V',
      requiredGoldenHearts: 148,
      speedScale: 1.24,
      gapDelta: -27.0,
      motionScale: 1.36,
      hazardChance: 0.46,
    ),
    RankBadge._(
      index: 15,
      id: 'diamond1',
      category: RankCategory.diamond,
      label: 'Diamond I',
      shortLabel: 'DIA I',
      romanSubrank: 'I',
      requiredGoldenHearts: 175,
      speedScale: 1.26,
      gapDelta: -29.0,
      motionScale: 1.38,
      hazardChance: 0.49,
    ),
    RankBadge._(
      index: 16,
      id: 'diamond2',
      category: RankCategory.diamond,
      label: 'Diamond II',
      shortLabel: 'DIA II',
      romanSubrank: 'II',
      requiredGoldenHearts: 205,
      speedScale: 1.28,
      gapDelta: -31.0,
      motionScale: 1.40,
      hazardChance: 0.52,
    ),
    RankBadge._(
      index: 17,
      id: 'diamond3',
      category: RankCategory.diamond,
      label: 'Diamond III',
      shortLabel: 'DIA III',
      romanSubrank: 'III',
      requiredGoldenHearts: 238,
      speedScale: 1.30,
      gapDelta: -33.0,
      motionScale: 1.42,
      hazardChance: 0.55,
    ),
    RankBadge._(
      index: 18,
      id: 'diamond4',
      category: RankCategory.diamond,
      label: 'Diamond IV',
      shortLabel: 'DIA IV',
      romanSubrank: 'IV',
      requiredGoldenHearts: 275,
      speedScale: 1.32,
      gapDelta: -35.0,
      motionScale: 1.44,
      hazardChance: 0.58,
    ),
    RankBadge._(
      index: 19,
      id: 'diamond5',
      category: RankCategory.diamond,
      label: 'Diamond V',
      shortLabel: 'DIA V',
      romanSubrank: 'V',
      requiredGoldenHearts: 315,
      speedScale: 1.34,
      gapDelta: -37.0,
      motionScale: 1.46,
      hazardChance: 0.61,
    ),
    RankBadge._(
      index: 20,
      id: 'heroic',
      category: RankCategory.heroic,
      label: 'Heroic',
      shortLabel: 'HERO',
      romanSubrank: '★',
      requiredGoldenHearts: 365,
      speedScale: 1.38,
      gapDelta: -40.0,
      motionScale: 1.50,
      hazardChance: 0.65,
    ),
    RankBadge._(
      index: 21,
      id: 'grandmaster',
      category: RankCategory.grandmaster,
      label: 'Grandmaster',
      shortLabel: 'GM',
      romanSubrank: '♛',
      requiredGoldenHearts: 425,
      speedScale: 1.44,
      gapDelta: -44.0,
      motionScale: 1.56,
      hazardChance: 0.72,
    ),
  ];

  static RankBadge fromGoldenHearts(int goldenHearts) {
    final int gh = math.max(0, goldenHearts);
    for (int i = values.length - 1; i >= 0; i--) {
      if (gh >= values[i].requiredGoldenHearts) {
        return values[i];
      }
    }
    return values.first;
  }

  static RankBadge? nextAfter(RankBadge current) {
    if (current.index + 1 >= values.length) return null;
    return values[current.index + 1];
  }

  static double progressInRank(int goldenHearts) {
    final RankBadge cur = fromGoldenHearts(goldenHearts);
    final RankBadge? nxt = nextAfter(cur);
    if (nxt == null) return 1.0;
    final int span = math.max(1, nxt.requiredGoldenHearts - cur.requiredGoldenHearts);
    return ((goldenHearts - cur.requiredGoldenHearts) / span).clamp(0.0, 1.0);
  }

  static RankBadge? promotedBetween(int prevGoldenHearts, int newGoldenHearts) {
    final RankBadge prev = fromGoldenHearts(prevGoldenHearts);
    final RankBadge next = fromGoldenHearts(newGoldenHearts);
    if (next.index > prev.index) return next;
    return null;
  }
}

enum GameMode {
  heartRun,
  classic,
  speedUp,
  dailyChallenge,
}

extension GameModeConfig on GameMode {
  String get label => switch (this) {
        GameMode.heartRun => 'Heart Run',
        GameMode.classic => 'Classic',
        GameMode.speedUp => 'Speed Up',
        GameMode.dailyChallenge => 'Daily Challenge',
      };

  String get subtitle => switch (this) {
        GameMode.heartRun =>
          '3D moving gates & collectible hearts (Max ♥ every 10 pts)',
        GameMode.classic => 'Pure 1-life arcade run through 3D sky pillars',
        GameMode.speedUp =>
          'Speed ramps up every point + shield hearts (Max ♥ every 10 pts)',
        GameMode.dailyChallenge =>
          'Fixed 24h seeded layout — compare your daily scores',
      };

  double get pipeSpeed => switch (this) {
        GameMode.heartRun => 215.0,
        GameMode.classic => 220.0,
        GameMode.speedUp => 210.0,
        GameMode.dailyChallenge => 220.0,
      };

  double get pipeGap => switch (this) {
        GameMode.heartRun => 156.0,
        GameMode.classic => 148.0,
        GameMode.speedUp => 152.0,
        GameMode.dailyChallenge => 148.0,
      };

  double pipeSpeedFor(DifficultyLevel difficulty) =>
      this == GameMode.dailyChallenge
          ? pipeSpeed
          : pipeSpeed + difficulty.speedDelta;

  double pipeGapFor(DifficultyLevel difficulty) =>
      this == GameMode.dailyChallenge
          ? pipeGap
          : pipeGap + difficulty.gapDelta;

  double get pipeSpacing => switch (this) {
        GameMode.heartRun => 268.0,
        GameMode.classic => 256.0,
        GameMode.speedUp => 262.0,
        GameMode.dailyChallenge => 256.0,
      };

  bool get heartsEnabled => switch (this) {
        GameMode.heartRun => true,
        GameMode.classic => false,
        GameMode.speedUp => true,
        GameMode.dailyChallenge => true,
      };

  bool get accelerates => switch (this) {
        GameMode.heartRun => false,
        GameMode.classic => false,
        GameMode.speedUp => true,
        GameMode.dailyChallenge => false,
      };
}

enum BirdHeadgear {
  fedora,
  goggles,
  flameCrest,
  beanie,
  cyberVisor,
  cosmicHalo,
  royalCrown,
  phantomCowl,
  seraphHalo,
  prismTiara,
}

enum BirdRarity {
  common,
  rare,
  epic,
  legendary,
}

extension BirdRarityConfig on BirdRarity {
  String get label => switch (this) {
        BirdRarity.common => 'Common',
        BirdRarity.rare => 'Rare',
        BirdRarity.epic => 'Epic',
        BirdRarity.legendary => 'Legendary',
      };

  Color get color => switch (this) {
        BirdRarity.common => const Color(0xFF475569),
        BirdRarity.rare => const Color(0xFF0369A1),
        BirdRarity.epic => const Color(0xFF7E22CE),
        BirdRarity.legendary => const Color(0xFFB45309),
      };

  Color get bgColor => switch (this) {
        BirdRarity.common => const Color(0xFFF1F5F9),
        BirdRarity.rare => const Color(0xFFE0F2FE),
        BirdRarity.epic => const Color(0xFFF3E8FF),
        BirdRarity.legendary => const Color(0xFFFEF3C7),
      };

  Color get borderColor => switch (this) {
        BirdRarity.common => const Color(0xFF94A3B8),
        BirdRarity.rare => const Color(0xFF38BDF8),
        BirdRarity.epic => const Color(0xFFC084FC),
        BirdRarity.legendary => const Color(0xFFF59E0B),
      };
}

enum BirdSkin {
  skyCap,
  solarAce,
  emeraldJet,
  auroraOwl,
  emberPhoenix,
  frostGlider,
  duneSwift,
  coralDiver,
  neonCyber,
  cosmicVoid,
}

extension BirdSkinConfig on BirdSkin {
  String get label => switch (this) {
        BirdSkin.skyCap => 'Sky Cap',
        BirdSkin.solarAce => 'Solar Ace',
        BirdSkin.emeraldJet => 'Emerald Jet',
        BirdSkin.auroraOwl => 'Aurora Owl',
        BirdSkin.emberPhoenix => 'Ember Phoenix',
        BirdSkin.frostGlider => 'Frost Penguin',
        BirdSkin.duneSwift => 'Dune Swift',
        BirdSkin.coralDiver => 'Coral Pelagic',
        BirdSkin.neonCyber => 'Neon Cyber',
        BirdSkin.cosmicVoid => 'Cosmic Void',
      };

  String get role => switch (this) {
        BirdSkin.skyCap => 'Balanced All-Rounder',
        BirdSkin.solarAce => 'Canyon Thermal Glider',
        BirdSkin.emeraldJet => 'Canopy Turbo Dart',
        BirdSkin.auroraOwl => 'Polar Magnet Seeker',
        BirdSkin.emberPhoenix => 'Armored Firebird',
        BirdSkin.frostGlider => 'Arctic Wind Stabilizer',
        BirdSkin.duneSwift => 'Desert Micro-Sprinter',
        BirdSkin.coralDiver => 'Abyssal Buoyant Flyer',
        BirdSkin.neonCyber => 'Heart Overdrive Drone',
        BirdSkin.cosmicVoid => 'Apex Starlight Champion',
      };

  BirdRarity get rarity => switch (this) {
        BirdSkin.skyCap => BirdRarity.common,
        BirdSkin.solarAce => BirdRarity.common,
        BirdSkin.emeraldJet => BirdRarity.common,
        BirdSkin.auroraOwl => BirdRarity.rare,
        BirdSkin.emberPhoenix => BirdRarity.rare,
        BirdSkin.frostGlider => BirdRarity.rare,
        BirdSkin.duneSwift => BirdRarity.epic,
        BirdSkin.coralDiver => BirdRarity.epic,
        BirdSkin.neonCyber => BirdRarity.legendary,
        BirdSkin.cosmicVoid => BirdRarity.legendary,
      };

  String get capabilitySummary => switch (this) {
        BirdSkin.skyCap =>
          'Steady lift & crisp control across calm valley winds',
        BirdSkin.solarAce =>
          'Low-gravity glide & +8% lift to master deep canyons',
        BirdSkin.emeraldJet =>
          '+12% cruise speed & 10% slimmer frame for tight gates',
        BirdSkin.auroraOwl =>
          '1.55x wide Heart Magnet + 2 starting shield hearts',
        BirdSkin.emberPhoenix =>
          '4 Max Shields, 2 starting ♥ & 2.0s Flame Shield aura',
        BirdSkin.frostGlider =>
          'Heavy wind-cutting stability & 1.85s Frost Barrier',
        BirdSkin.duneSwift =>
          'Smallest hitbox (0.84x) & crisp micro-tap agility',
        BirdSkin.coralDiver =>
          '0.80x ultra-buoyant float, 1.35x magnet & 4 Max Shields',
        BirdSkin.neonCyber =>
          'Fast heart-pillar charge (+33%) & 0.88x precision hull',
        BirdSkin.cosmicVoid =>
          'Apex stats: 0.86x glide, 0.86x hitbox, 1.5x magnet, 4 Max ♥',
      };

  int get homeBiomeIndex => index;

  String get homeBiomeName => GameMap.biomeNames[homeBiomeIndex];

  int get diamondPrice => switch (this) {
        BirdSkin.skyCap => 0,
        BirdSkin.solarAce => 40,
        BirdSkin.emeraldJet => 75,
        BirdSkin.auroraOwl => 140,
        BirdSkin.emberPhoenix => 220,
        BirdSkin.frostGlider => 310,
        BirdSkin.duneSwift => 460,
        BirdSkin.coralDiver => 620,
        BirdSkin.neonCyber => 980,
        BirdSkin.cosmicVoid => 1350,
      };

  double get gravityScale => switch (this) {
        BirdSkin.skyCap => 1.0,
        BirdSkin.solarAce => 0.88,
        BirdSkin.emeraldJet => 1.05,
        BirdSkin.auroraOwl => 0.92,
        BirdSkin.emberPhoenix => 1.02,
        BirdSkin.frostGlider => 1.06,
        BirdSkin.duneSwift => 0.94,
        BirdSkin.coralDiver => 0.80,
        BirdSkin.neonCyber => 0.96,
        BirdSkin.cosmicVoid => 0.86,
      };

  double get flapScale => switch (this) {
        BirdSkin.skyCap => 1.0,
        BirdSkin.solarAce => 1.08,
        BirdSkin.emeraldJet => 1.04,
        BirdSkin.auroraOwl => 1.02,
        BirdSkin.emberPhoenix => 1.06,
        BirdSkin.frostGlider => 1.08,
        BirdSkin.duneSwift => 0.95,
        BirdSkin.coralDiver => 0.96,
        BirdSkin.neonCyber => 1.02,
        BirdSkin.cosmicVoid => 1.04,
      };

  double get speedScale => switch (this) {
        BirdSkin.skyCap => 1.0,
        BirdSkin.solarAce => 1.0,
        BirdSkin.emeraldJet => 1.12,
        BirdSkin.auroraOwl => 1.0,
        BirdSkin.emberPhoenix => 1.04,
        BirdSkin.frostGlider => 0.98,
        BirdSkin.duneSwift => 1.08,
        BirdSkin.coralDiver => 0.98,
        BirdSkin.neonCyber => 1.10,
        BirdSkin.cosmicVoid => 1.08,
      };

  double get hitRadiusScale => switch (this) {
        BirdSkin.skyCap => 1.0,
        BirdSkin.solarAce => 0.96,
        BirdSkin.emeraldJet => 0.90,
        BirdSkin.auroraOwl => 0.95,
        BirdSkin.emberPhoenix => 0.96,
        BirdSkin.frostGlider => 0.94,
        BirdSkin.duneSwift => 0.84,
        BirdSkin.coralDiver => 0.90,
        BirdSkin.neonCyber => 0.88,
        BirdSkin.cosmicVoid => 0.86,
      };

  double get heartMagnetScale => switch (this) {
        BirdSkin.skyCap => 1.0,
        BirdSkin.solarAce => 1.10,
        BirdSkin.emeraldJet => 1.05,
        BirdSkin.auroraOwl => 1.55,
        BirdSkin.emberPhoenix => 1.15,
        BirdSkin.frostGlider => 1.20,
        BirdSkin.duneSwift => 1.20,
        BirdSkin.coralDiver => 1.35,
        BirdSkin.neonCyber => 1.35,
        BirdSkin.cosmicVoid => 1.50,
      };

  int get startingHearts => switch (this) {
        BirdSkin.auroraOwl => 2,
        BirdSkin.emberPhoenix => 2,
        BirdSkin.frostGlider => 2,
        BirdSkin.coralDiver => 2,
        BirdSkin.neonCyber => 2,
        BirdSkin.cosmicVoid => 2,
        _ => 1,
      };

  int get maxHearts => switch (this) {
        BirdSkin.emberPhoenix => 4,
        BirdSkin.coralDiver => 4,
        BirdSkin.neonCyber => 4,
        BirdSkin.cosmicVoid => 4,
        _ => 3,
      };

  double get invulnDuration => switch (this) {
        BirdSkin.skyCap => 1.35,
        BirdSkin.solarAce => 1.45,
        BirdSkin.emeraldJet => 1.35,
        BirdSkin.auroraOwl => 1.55,
        BirdSkin.emberPhoenix => 2.0,
        BirdSkin.frostGlider => 1.85,
        BirdSkin.duneSwift => 1.50,
        BirdSkin.coralDiver => 1.75,
        BirdSkin.neonCyber => 1.75,
        BirdSkin.cosmicVoid => 2.0,
      };

  int get heartChargeBonusEvery => switch (this) {
        BirdSkin.neonCyber => 3,
        BirdSkin.cosmicVoid => 3,
        BirdSkin.duneSwift => 4,
        BirdSkin.coralDiver => 4,
        BirdSkin.auroraOwl => 5,
        BirdSkin.frostGlider => 5,
        _ => 0,
      };

  double get pitchScale => switch (this) {
        BirdSkin.skyCap => 1.0,
        BirdSkin.solarAce => 0.90,
        BirdSkin.emeraldJet => 1.12,
        BirdSkin.auroraOwl => 0.95,
        BirdSkin.emberPhoenix => 0.86,
        BirdSkin.frostGlider => 0.92,
        BirdSkin.duneSwift => 1.18,
        BirdSkin.coralDiver => 1.04,
        BirdSkin.neonCyber => 1.22,
        BirdSkin.cosmicVoid => 1.08,
      };

  BirdHeadgear get headgear => switch (this) {
        BirdSkin.skyCap => BirdHeadgear.fedora,
        BirdSkin.solarAce => BirdHeadgear.fedora,
        BirdSkin.emeraldJet => BirdHeadgear.fedora,
        BirdSkin.auroraOwl => BirdHeadgear.goggles,
        BirdSkin.emberPhoenix => BirdHeadgear.flameCrest,
        BirdSkin.frostGlider => BirdHeadgear.beanie,
        BirdSkin.duneSwift => BirdHeadgear.goggles,
        BirdSkin.coralDiver => BirdHeadgear.goggles,
        BirdSkin.neonCyber => BirdHeadgear.cyberVisor,
        BirdSkin.cosmicVoid => BirdHeadgear.cosmicHalo,
      };

  Color get primaryLight => switch (this) {
        BirdSkin.skyCap => const Color(0xFFA8ECFF),
        BirdSkin.solarAce => const Color(0xFFFFF099),
        BirdSkin.emeraldJet => const Color(0xFFA7F3D0),
        BirdSkin.auroraOwl => const Color(0xFFC7D2FE),
        BirdSkin.emberPhoenix => const Color(0xFFFED7AA),
        BirdSkin.frostGlider => const Color(0xFFF0F9FF),
        BirdSkin.duneSwift => const Color(0xFFFEF3C7),
        BirdSkin.coralDiver => const Color(0xFFCCFBF1),
        BirdSkin.neonCyber => const Color(0xFFF5D0FE),
        BirdSkin.cosmicVoid => const Color(0xFFE9D5FF),
      };

  Color get primaryMid => switch (this) {
        BirdSkin.skyCap => const Color(0xFF42C2FA),
        BirdSkin.solarAce => const Color(0xFFF59E0B),
        BirdSkin.emeraldJet => const Color(0xFF10B981),
        BirdSkin.auroraOwl => const Color(0xFF6366F1),
        BirdSkin.emberPhoenix => const Color(0xFFEF4444),
        BirdSkin.frostGlider => const Color(0xFF38BDF8),
        BirdSkin.duneSwift => const Color(0xFFD97706),
        BirdSkin.coralDiver => const Color(0xFF14B8A6),
        BirdSkin.neonCyber => const Color(0xFFD946EF),
        BirdSkin.cosmicVoid => const Color(0xFF8B5CF6),
      };

  Color get primaryDark => switch (this) {
        BirdSkin.skyCap => const Color(0xFF177BB8),
        BirdSkin.solarAce => const Color(0xFFB45309),
        BirdSkin.emeraldJet => const Color(0xFF047857),
        BirdSkin.auroraOwl => const Color(0xFF312E81),
        BirdSkin.emberPhoenix => const Color(0xFF991B1B),
        BirdSkin.frostGlider => const Color(0xFF0369A1),
        BirdSkin.duneSwift => const Color(0xFF78350F),
        BirdSkin.coralDiver => const Color(0xFF0F766E),
        BirdSkin.neonCyber => const Color(0xFF701A75),
        BirdSkin.cosmicVoid => const Color(0xFF3B0764),
      };

  Color get hatCrown => switch (this) {
        BirdSkin.skyCap => const Color(0xFFA8703C),
        BirdSkin.solarAce => const Color(0xFF334155),
        BirdSkin.emeraldJet => const Color(0xFFB91C1C),
        BirdSkin.auroraOwl => const Color(0xFF14B8A6),
        BirdSkin.emberPhoenix => const Color(0xFFF59E0B),
        BirdSkin.frostGlider => const Color(0xFFEC4899),
        BirdSkin.duneSwift => const Color(0xFF06B6D4),
        BirdSkin.coralDiver => const Color(0xFFF43F5E),
        BirdSkin.neonCyber => const Color(0xFF22D3EE),
        BirdSkin.cosmicVoid => const Color(0xFFFDE047),
      };

  Color get hatShade => switch (this) {
        BirdSkin.skyCap => const Color(0xFF6B411C),
        BirdSkin.solarAce => const Color(0xFF1E293B),
        BirdSkin.emeraldJet => const Color(0xFF7F1D1D),
        BirdSkin.auroraOwl => const Color(0xFF0F766E),
        BirdSkin.emberPhoenix => const Color(0xFFB45309),
        BirdSkin.frostGlider => const Color(0xFF9D174D),
        BirdSkin.duneSwift => const Color(0xFF0E7490),
        BirdSkin.coralDiver => const Color(0xFF9F1239),
        BirdSkin.neonCyber => const Color(0xFF0E7490),
        BirdSkin.cosmicVoid => const Color(0xFFCA8A04),
      };

  Color get accentGlow => switch (this) {
        BirdSkin.skyCap => const Color(0xFF56C8FA),
        BirdSkin.solarAce => const Color(0xFFFBBF24),
        BirdSkin.emeraldJet => const Color(0xFF34D399),
        BirdSkin.auroraOwl => const Color(0xFF2DD4BF),
        BirdSkin.emberPhoenix => const Color(0xFFFB923C),
        BirdSkin.frostGlider => const Color(0xFFBAE6FD),
        BirdSkin.duneSwift => const Color(0xFFFDE68A),
        BirdSkin.coralDiver => const Color(0xFF5EEAD4),
        BirdSkin.neonCyber => const Color(0xFF22D3EE),
        BirdSkin.cosmicVoid => const Color(0xFFC084FC),
      };
}

enum PremiumBirdSkin {
  royalSovereign,
  shadowPhantom,
  heartSeraph,
  prismaticApex,
}

extension PremiumBirdSkinConfig on PremiumBirdSkin {
  String get label => switch (this) {
        PremiumBirdSkin.royalSovereign => 'Royal Sovereign',
        PremiumBirdSkin.shadowPhantom => 'Shadow Phantom',
        PremiumBirdSkin.heartSeraph => 'Heart Seraph',
        PremiumBirdSkin.prismaticApex => 'Prismatic Apex',
      };

  String get role => switch (this) {
        PremiumBirdSkin.royalSovereign => 'Gilded Shield Guardian',
        PremiumBirdSkin.shadowPhantom => 'Stealth Precision Flyer',
        PremiumBirdSkin.heartSeraph => 'Radiant Heart Harvester',
        PremiumBirdSkin.prismaticApex => 'Diamond Prism Champion',
      };

  String get capabilitySummary => switch (this) {
        PremiumBirdSkin.royalSovereign =>
          '+1 Starting ♥, 1.80s Golden Shield, 1.20x Magnet & +4% Lift',
        PremiumBirdSkin.shadowPhantom =>
          '-14% Precision Hitbox (0.86x), +8% Speed & fast heart charge',
        PremiumBirdSkin.heartSeraph =>
          '1.50x Heart Magnet, 4 Max Shields, 2 Start ♥ & rapid ♥ spawn',
        PremiumBirdSkin.prismaticApex =>
          '0.84x Feather Glide, 0.85x Hitbox, 4 Max ♥ & 2.10s Prism Shield',
      };

  List<String> get modifierBadges => switch (this) {
        PremiumBirdSkin.royalSovereign => const <String>[
            '+1 Start ♥',
            '1.80s Shield',
            '1.20x Magnet',
            '+4% Lift',
          ],
        PremiumBirdSkin.shadowPhantom => const <String>[
            '-14% Hitbox',
            '+8% Speed',
            '0.94x Glide',
            'Bonus ♥/4p',
          ],
        PremiumBirdSkin.heartSeraph => const <String>[
            '1.50x Magnet',
            '4 Max ♥',
            '2 Start ♥',
            'Bonus ♥/3p',
          ],
        PremiumBirdSkin.prismaticApex => const <String>[
            '0.84x Glide',
            '-15% Hitbox',
            '4 Max ♥',
            '2.10s Shield',
          ],
      };

  BirdRarity get rarity => switch (this) {
        PremiumBirdSkin.royalSovereign => BirdRarity.epic,
        PremiumBirdSkin.shadowPhantom => BirdRarity.epic,
        PremiumBirdSkin.heartSeraph => BirdRarity.legendary,
        PremiumBirdSkin.prismaticApex => BirdRarity.legendary,
      };

  int get diamondPrice => switch (this) {
        PremiumBirdSkin.royalSovereign => 750,
        PremiumBirdSkin.shadowPhantom => 880,
        PremiumBirdSkin.heartSeraph => 1550,
        PremiumBirdSkin.prismaticApex => 2100,
      };

  double get gravityScale => switch (this) {
        PremiumBirdSkin.royalSovereign => 0.96,
        PremiumBirdSkin.shadowPhantom => 0.94,
        PremiumBirdSkin.heartSeraph => 0.90,
        PremiumBirdSkin.prismaticApex => 0.84,
      };

  double get flapScale => switch (this) {
        PremiumBirdSkin.royalSovereign => 1.04,
        PremiumBirdSkin.shadowPhantom => 1.02,
        PremiumBirdSkin.heartSeraph => 1.04,
        PremiumBirdSkin.prismaticApex => 1.05,
      };

  double get speedScale => switch (this) {
        PremiumBirdSkin.royalSovereign => 1.0,
        PremiumBirdSkin.shadowPhantom => 1.08,
        PremiumBirdSkin.heartSeraph => 1.02,
        PremiumBirdSkin.prismaticApex => 1.06,
      };

  double get hitRadiusScale => switch (this) {
        PremiumBirdSkin.royalSovereign => 0.94,
        PremiumBirdSkin.shadowPhantom => 0.86,
        PremiumBirdSkin.heartSeraph => 0.90,
        PremiumBirdSkin.prismaticApex => 0.85,
      };

  double get heartMagnetScale => switch (this) {
        PremiumBirdSkin.royalSovereign => 1.20,
        PremiumBirdSkin.shadowPhantom => 1.25,
        PremiumBirdSkin.heartSeraph => 1.50,
        PremiumBirdSkin.prismaticApex => 1.45,
      };

  int get startingHearts => switch (this) {
        PremiumBirdSkin.royalSovereign => 2,
        PremiumBirdSkin.shadowPhantom => 1,
        PremiumBirdSkin.heartSeraph => 2,
        PremiumBirdSkin.prismaticApex => 2,
      };

  int get maxHearts => switch (this) {
        PremiumBirdSkin.royalSovereign => 3,
        PremiumBirdSkin.shadowPhantom => 3,
        PremiumBirdSkin.heartSeraph => 4,
        PremiumBirdSkin.prismaticApex => 4,
      };

  double get invulnDuration => switch (this) {
        PremiumBirdSkin.royalSovereign => 1.80,
        PremiumBirdSkin.shadowPhantom => 1.65,
        PremiumBirdSkin.heartSeraph => 1.90,
        PremiumBirdSkin.prismaticApex => 2.10,
      };

  int get heartChargeBonusEvery => switch (this) {
        PremiumBirdSkin.royalSovereign => 5,
        PremiumBirdSkin.shadowPhantom => 4,
        PremiumBirdSkin.heartSeraph => 3,
        PremiumBirdSkin.prismaticApex => 3,
      };

  double get pitchScale => switch (this) {
        PremiumBirdSkin.royalSovereign => 0.96,
        PremiumBirdSkin.shadowPhantom => 1.14,
        PremiumBirdSkin.heartSeraph => 1.06,
        PremiumBirdSkin.prismaticApex => 1.10,
      };

  BirdHeadgear get headgear => switch (this) {
        PremiumBirdSkin.royalSovereign => BirdHeadgear.royalCrown,
        PremiumBirdSkin.shadowPhantom => BirdHeadgear.phantomCowl,
        PremiumBirdSkin.heartSeraph => BirdHeadgear.seraphHalo,
        PremiumBirdSkin.prismaticApex => BirdHeadgear.prismTiara,
      };

  Color get primaryLight => switch (this) {
        PremiumBirdSkin.royalSovereign => const Color(0xFFFEF08A),
        PremiumBirdSkin.shadowPhantom => const Color(0xFFDDD6FE),
        PremiumBirdSkin.heartSeraph => const Color(0xFFFFE4E6),
        PremiumBirdSkin.prismaticApex => const Color(0xFFCFFAFE),
      };

  Color get primaryMid => switch (this) {
        PremiumBirdSkin.royalSovereign => const Color(0xFFF59E0B),
        PremiumBirdSkin.shadowPhantom => const Color(0xFF6D28D9),
        PremiumBirdSkin.heartSeraph => const Color(0xFFFB7185),
        PremiumBirdSkin.prismaticApex => const Color(0xFF06B6D4),
      };

  Color get primaryDark => switch (this) {
        PremiumBirdSkin.royalSovereign => const Color(0xFF92400E),
        PremiumBirdSkin.shadowPhantom => const Color(0xFF1E1B4B),
        PremiumBirdSkin.heartSeraph => const Color(0xFF9F1239),
        PremiumBirdSkin.prismaticApex => const Color(0xFF164E63),
      };

  Color get hatCrown => switch (this) {
        PremiumBirdSkin.royalSovereign => const Color(0xFFFDE047),
        PremiumBirdSkin.shadowPhantom => const Color(0xFFF43F5E),
        PremiumBirdSkin.heartSeraph => const Color(0xFFFDE047),
        PremiumBirdSkin.prismaticApex => const Color(0xFF67E8F9),
      };

  Color get hatShade => switch (this) {
        PremiumBirdSkin.royalSovereign => const Color(0xFFB45309),
        PremiumBirdSkin.shadowPhantom => const Color(0xFF0F172A),
        PremiumBirdSkin.heartSeraph => const Color(0xFFE11D48),
        PremiumBirdSkin.prismaticApex => const Color(0xFF0E7490),
      };

  Color get accentGlow => switch (this) {
        PremiumBirdSkin.royalSovereign => const Color(0xFFFBBF24),
        PremiumBirdSkin.shadowPhantom => const Color(0xFFA855F7),
        PremiumBirdSkin.heartSeraph => const Color(0xFFFDA4AF),
        PremiumBirdSkin.prismaticApex => const Color(0xFF22D3EE),
      };
}

class ActiveBirdProfile {
  const ActiveBirdProfile({
    required this.label,
    required this.role,
    required this.capabilitySummary,
    required this.gravityScale,
    required this.flapScale,
    required this.speedScale,
    required this.hitRadiusScale,
    required this.heartMagnetScale,
    required this.startingHearts,
    required this.maxHearts,
    required this.invulnDuration,
    required this.heartChargeBonusEvery,
    required this.pitchScale,
    required this.headgear,
    required this.primaryLight,
    required this.primaryMid,
    required this.primaryDark,
    required this.hatCrown,
    required this.hatShade,
    required this.accentGlow,
    this.upgradeLevel = 0,
    this.heartMasteryTier = 0,
  });

  factory ActiveBirdProfile.fromBird(BirdSkin bird) => ActiveBirdProfile(
        label: bird.label,
        role: bird.role,
        capabilitySummary: bird.capabilitySummary,
        gravityScale: bird.gravityScale,
        flapScale: bird.flapScale,
        speedScale: bird.speedScale,
        hitRadiusScale: bird.hitRadiusScale,
        heartMagnetScale: bird.heartMagnetScale,
        startingHearts: bird.startingHearts,
        maxHearts: bird.maxHearts,
        invulnDuration: bird.invulnDuration,
        heartChargeBonusEvery: bird.heartChargeBonusEvery,
        pitchScale: bird.pitchScale,
        headgear: bird.headgear,
        primaryLight: bird.primaryLight,
        primaryMid: bird.primaryMid,
        primaryDark: bird.primaryDark,
        hatCrown: bird.hatCrown,
        hatShade: bird.hatShade,
        accentGlow: bird.accentGlow,
      );

  factory ActiveBirdProfile.fromPremium(PremiumBirdSkin skin) =>
      ActiveBirdProfile(
        label: skin.label,
        role: skin.role,
        capabilitySummary: skin.capabilitySummary,
        gravityScale: skin.gravityScale,
        flapScale: skin.flapScale,
        speedScale: skin.speedScale,
        hitRadiusScale: skin.hitRadiusScale,
        heartMagnetScale: skin.heartMagnetScale,
        startingHearts: skin.startingHearts,
        maxHearts: skin.maxHearts,
        invulnDuration: skin.invulnDuration,
        heartChargeBonusEvery: skin.heartChargeBonusEvery,
        pitchScale: skin.pitchScale,
        headgear: skin.headgear,
        primaryLight: skin.primaryLight,
        primaryMid: skin.primaryMid,
        primaryDark: skin.primaryDark,
        hatCrown: skin.hatCrown,
        hatShade: skin.hatShade,
        accentGlow: skin.accentGlow,
      );

  static int masteryTierForHearts(int totalHearts) {
    if (totalHearts >= 300) return 5;
    if (totalHearts >= 150) return 4;
    if (totalHearts >= 75) return 3;
    if (totalHearts >= 30) return 2;
    if (totalHearts >= 10) return 1;
    return 0;
  }

  factory ActiveBirdProfile.resolve(
    BirdSkin baseBird, [
    PremiumBirdSkin? premiumSkin,
    int totalHearts = 0,
    int upgradeLevel = 0,
  ]) {
    final ActiveBirdProfile base = premiumSkin != null
        ? ActiveBirdProfile.fromPremium(premiumSkin)
        : ActiveBirdProfile.fromBird(baseBird);
    final int clampedUpgrade = upgradeLevel.clamp(0, 5);
    final int masteryTier = masteryTierForHearts(totalHearts);
    if (clampedUpgrade == 0 && masteryTier == 0) {
      return base;
    }

    final int bonusMaxHearts =
        (clampedUpgrade >= 5 ? 2 : (clampedUpgrade >= 2 ? 1 : 0)) +
            (masteryTier >= 3 ? 1 : 0);
    final int nextMaxHearts =
        math.max(GamePhysics.maxHearts, base.maxHearts) + bonusMaxHearts;
    final int bonusStartHearts =
        (clampedUpgrade >= 4 ? 1 : 0) + (masteryTier >= 4 ? 1 : 0);
    final int nextStartingHearts =
        (base.startingHearts + bonusStartHearts).clamp(1, nextMaxHearts);

    final double nextGravityScale =
        (base.gravityScale - clampedUpgrade * 0.02 - masteryTier * 0.01)
            .clamp(0.70, 1.25);
    final double nextFlapScale =
        (base.flapScale + clampedUpgrade * 0.015 + masteryTier * 0.008)
            .clamp(0.85, 1.30);
    final double nextSpeedScale =
        (base.speedScale + clampedUpgrade * 0.02 + masteryTier * 0.01)
            .clamp(0.85, 1.30);
    final double nextHitRadiusScale =
        (base.hitRadiusScale - clampedUpgrade * 0.02 - masteryTier * 0.015)
            .clamp(0.72, 1.10);
    final double nextMagnetScale =
        (base.heartMagnetScale + clampedUpgrade * 0.08 + masteryTier * 0.05)
            .clamp(1.0, 2.25);
    final double nextInvuln =
        base.invulnDuration + clampedUpgrade * 0.15 + masteryTier * 0.08;

    int nextChargeEvery = base.heartChargeBonusEvery;
    if (clampedUpgrade >= 5 || masteryTier >= 5) {
      nextChargeEvery = nextChargeEvery == 0
          ? 4
          : math.max(2, nextChargeEvery - 1);
    } else if ((clampedUpgrade >= 3 || masteryTier >= 2) &&
        nextChargeEvery == 0) {
      nextChargeEvery = 5;
    }

    return ActiveBirdProfile(
      label: base.label,
      role: base.role,
      capabilitySummary: base.capabilitySummary,
      gravityScale: nextGravityScale,
      flapScale: nextFlapScale,
      speedScale: nextSpeedScale,
      hitRadiusScale: nextHitRadiusScale,
      heartMagnetScale: nextMagnetScale,
      startingHearts: nextStartingHearts,
      maxHearts: nextMaxHearts,
      invulnDuration: nextInvuln,
      heartChargeBonusEvery: nextChargeEvery,
      pitchScale: base.pitchScale,
      headgear: base.headgear,
      primaryLight: base.primaryLight,
      primaryMid: base.primaryMid,
      primaryDark: base.primaryDark,
      hatCrown: base.hatCrown,
      hatShade: base.hatShade,
      accentGlow: base.accentGlow,
      upgradeLevel: clampedUpgrade,
      heartMasteryTier: masteryTier,
    );
  }

  final String label;
  final String role;
  final String capabilitySummary;
  final double gravityScale;
  final double flapScale;
  final double speedScale;
  final double hitRadiusScale;
  final double heartMagnetScale;
  final int startingHearts;
  final int maxHearts;
  final double invulnDuration;
  final int heartChargeBonusEvery;
  final double pitchScale;
  final BirdHeadgear headgear;
  final Color primaryLight;
  final Color primaryMid;
  final Color primaryDark;
  final Color hatCrown;
  final Color hatShade;
  final Color accentGlow;
  final int upgradeLevel;
  final int heartMasteryTier;
}

enum ObstacleKind {
  emeraldCylinder,
  hoverPropellerGate,
  beaconTower,
  crystalSpire,
  teslaCoil,
  skyDrone,
}

extension ObstacleKindConfig on ObstacleKind {
  int get damageHearts => switch (this) {
        ObstacleKind.teslaCoil => 2,
        ObstacleKind.skyDrone => 2,
        _ => 1,
      };

  String get hazardLabel => switch (this) {
        ObstacleKind.teslaCoil => '⚡ 2♥',
        ObstacleKind.skyDrone => '● 2♥',
        _ => '1♥',
      };
}

enum CelestialTheme {
  dayNightCycle,
  goldenSunset,
  mintDaylight,
  auroraNight,
  volcanicEclipse,
  glacierSun,
  desertMirage,
  abyssGlow,
  neonGridMoon,
  cosmicNebula,
}

enum TerrainStyle {
  rollingHills,
  alpinePeaks,
  canyonMesas,
  pineRidges,
  sandDunes,
  volcanicCaldera,
  coralArches,
  cyberSkyline,
  floatingIslands,
  pyramidMonoliths,
}

extension TerrainStyleMeta on TerrainStyle {
  String get label => switch (this) {
        TerrainStyle.rollingHills => 'Rolling Hills',
        TerrainStyle.alpinePeaks => 'Alpine Peaks',
        TerrainStyle.canyonMesas => 'Mesa Cliffs',
        TerrainStyle.pineRidges => 'Pine Ridges',
        TerrainStyle.sandDunes => 'Dune Waves',
        TerrainStyle.volcanicCaldera => 'Caldera Crags',
        TerrainStyle.coralArches => 'Coral Arches',
        TerrainStyle.cyberSkyline => 'Cyber Towers',
        TerrainStyle.floatingIslands => 'Sky Islands',
        TerrainStyle.pyramidMonoliths => 'Temple Ruins',
      };
}

enum AtmosphereKind {
  sunlitSparkles,
  driftingPetals,
  rainShowers,
  snowfall,
  volcanicEmbers,
  fireflies,
  abyssBubbles,
  sandHaze,
  neonDataRain,
  meteorShower,
}

extension AtmosphereKindMeta on AtmosphereKind {
  String get label => switch (this) {
        AtmosphereKind.sunlitSparkles => 'Sunlit Air',
        AtmosphereKind.driftingPetals => 'Petal Breeze',
        AtmosphereKind.rainShowers => 'Sky Rain',
        AtmosphereKind.snowfall => 'Snowfall',
        AtmosphereKind.volcanicEmbers => 'Ember Plumes',
        AtmosphereKind.fireflies => 'Fireflies',
        AtmosphereKind.abyssBubbles => 'Sea Bubbles',
        AtmosphereKind.sandHaze => 'Sand Mist',
        AtmosphereKind.neonDataRain => 'Neon Pulse',
        AtmosphereKind.meteorShower => 'Meteors',
      };
}

enum GroundPattern {
  classicTurf,
  canyonBricks,
  mossCobble,
  frostedIce,
  duneRipples,
  basaltPlates,
  coralBed,
  cyberCircuit,
}

class _BiomeBlueprint {
  const _BiomeBlueprint({
    required this.name,
    required this.recommendedBird,
    required this.celestialTheme,
    required this.gravityScale,
    required this.speedScale,
    required this.gapDelta,
    required this.baseStarIntensity,
    required this.skyColors,
    required this.hillBack,
    required this.hillFront,
    required this.cloudHalo,
    required this.cloudFill,
    required this.grassBright,
    required this.grassShadow,
    required this.soilTop,
    required this.soilMid,
    required this.soilBottom,
    required this.soilPebble,
    required this.pillarGradient,
    required this.pillarSideShadow,
    required this.pillarRim,
    required this.pillarBorder,
    required this.swatchPrimary,
    required this.swatchSecondary,
    required this.stageNames,
    required this.stageFlavor,
  });

  final String name;
  final BirdSkin recommendedBird;
  final CelestialTheme celestialTheme;
  final double gravityScale;
  final double speedScale;
  final double gapDelta;
  final double baseStarIntensity;
  final List<Color> skyColors;
  final Color hillBack;
  final Color hillFront;
  final Color cloudHalo;
  final Color cloudFill;
  final Color grassBright;
  final Color grassShadow;
  final Color soilTop;
  final Color soilMid;
  final Color soilBottom;
  final Color soilPebble;
  final List<Color> pillarGradient;
  final Color pillarSideShadow;
  final Color pillarRim;
  final Color pillarBorder;
  final Color swatchPrimary;
  final Color swatchSecondary;
  final List<String> stageNames;
  final List<String> stageFlavor;
}

enum MapTier {
  bronze,
  silver,
  gold,
  diamond,
  platinum,
}

extension MapTierConfig on MapTier {
  String get label => switch (this) {
        MapTier.bronze => 'Bronze Map',
        MapTier.silver => 'Silver Map',
        MapTier.gold => 'Gold Map',
        MapTier.diamond => 'Diamond Map',
        MapTier.platinum => 'Platinum Map',
      };

  String get shortLabel => switch (this) {
        MapTier.bronze => 'Bronze',
        MapTier.silver => 'Silver',
        MapTier.gold => 'Gold',
        MapTier.diamond => 'Diamond',
        MapTier.platinum => 'Platinum',
      };

  String get stageRange => switch (this) {
        MapTier.bronze => '1 – 20',
        MapTier.silver => '21 – 40',
        MapTier.gold => '41 – 60',
        MapTier.diamond => '61 – 80',
        MapTier.platinum => '81 – 100',
      };

  Color get color => switch (this) {
        MapTier.bronze => const Color(0xFFB45309),
        MapTier.silver => const Color(0xFF475569),
        MapTier.gold => const Color(0xFFD97706),
        MapTier.diamond => const Color(0xFF0284C7),
        MapTier.platinum => const Color(0xFF334155),
      };

  Color get bgColor => switch (this) {
        MapTier.bronze => const Color(0xFFFEF3C7),
        MapTier.silver => const Color(0xFFF1F5F9),
        MapTier.gold => const Color(0xFFFEF9C3),
        MapTier.diamond => const Color(0xFFE0F2FE),
        MapTier.platinum => const Color(0xFFF8FAFC),
      };

  Color get borderColor => switch (this) {
        MapTier.bronze => const Color(0xFFD97706),
        MapTier.silver => const Color(0xFF94A3B8),
        MapTier.gold => const Color(0xFFF59E0B),
        MapTier.diamond => const Color(0xFF38BDF8),
        MapTier.platinum => const Color(0xFF94A3B8),
      };
}

class GameMap {
  const GameMap._({
    required this.id,
    required this.index,
    required this.stageNumber,
    required this.biomeIndex,
    required this.biomeName,
    required this.mapTier,
    required this.label,
    required this.description,
    required this.traitLabel,
    required this.diamondPrice,
    required this.recommendedBird,
    required this.gravityScale,
    required this.speedScale,
    required this.gapDelta,
    required this.swatchPrimary,
    required this.swatchSecondary,
    required this.celestialTheme,
    required this.celestialX,
    required this.celestialY,
    required this.celestialScale,
    required this.hasRainbow,
    required this.hasAurora,
    required this.hasRingedPlanet,
    required this.terrainStyle,
    required this.atmosphereKind,
    required this.groundPattern,
    required this.obstacleMix,
    required this.skyBaseColors,
    required this.hillBack,
    required this.hillFront,
    required this.cloudHalo,
    required this.cloudFill,
    required this.grassBright,
    required this.grassShadow,
    required this.soilTop,
    required this.soilMid,
    required this.soilBottom,
    required this.soilPebble,
    required this.primaryPillarGradient,
    required this.primaryPillarSideShadow,
    required this.primaryPillarRim,
    required this.primaryPillarBorder,
    required this.baseStarIntensity,
  });

  final String id;
  final int index;
  final int stageNumber;
  final int biomeIndex;
  final String biomeName;
  final MapTier mapTier;
  final String label;
  final String description;
  final String traitLabel;
  final int diamondPrice;
  final BirdSkin recommendedBird;
  final double gravityScale;
  final double speedScale;
  final double gapDelta;
  final Color swatchPrimary;
  final Color swatchSecondary;
  final CelestialTheme celestialTheme;
  final double celestialX;
  final double celestialY;
  final double celestialScale;
  final bool hasRainbow;
  final bool hasAurora;
  final bool hasRingedPlanet;
  final TerrainStyle terrainStyle;
  final AtmosphereKind atmosphereKind;
  final GroundPattern groundPattern;
  final List<ObstacleKind> obstacleMix;
  final List<Color> skyBaseColors;
  final Color hillBack;
  final Color hillFront;
  final Color cloudHalo;
  final Color cloudFill;
  final Color grassBright;
  final Color grassShadow;
  final Color soilTop;
  final Color soilMid;
  final Color soilBottom;
  final Color soilPebble;
  final List<Color> primaryPillarGradient;
  final Color primaryPillarSideShadow;
  final Color primaryPillarRim;
  final Color primaryPillarBorder;
  final double baseStarIntensity;

  String get name => id;

  static const List<String> biomeNames = <String>[
    'Sunny Skylands',
    'Sunset Canyons',
    'Emerald Canopy',
    'Aurora Night',
    'Ember Peaks',
    'Glacier Tundra',
    'Golden Dunes',
    'Coral Abyss',
    'Neon Skyline',
    'Cosmic Void',
  ];

  static final List<GameMap> values = _buildAllMaps();

  static GameMap get skyPastel => values[0];
  static GameMap get sunsetCanyon => values[10];
  static GameMap get emeraldForest => values[20];
  static GameMap get midnightAurora => values[30];
  static GameMap get volcanicEmber => values[40];

  static GameMap? byId(String id) {
    for (final GameMap m in values) {
      if (m.id == id) return m;
    }
    return null;
  }

  static MapTier mapTierForIndex(int idx) {
    if (idx < 20) return MapTier.bronze;
    if (idx < 40) return MapTier.silver;
    if (idx < 60) return MapTier.gold;
    if (idx < 80) return MapTier.diamond;
    return MapTier.platinum;
  }

  static int diamondPriceForIndex(int idx) {
    if (idx <= 0) return 0;
    if (idx < 20) return 25 + (idx - 1) * 10;
    if (idx < 40) return 300 + (idx - 20) * 25;
    if (idx < 60) return 950 + (idx - 40) * 55;
    if (idx < 80) return 2400 + (idx - 60) * 110;
    return 5200 + (idx - 80) * 200;
  }

  static Color _shiftHslColor(
    Color c,
    double hueDelta, [
    double satDelta = 0.0,
    double lightDelta = 0.0,
    double minSat = 0.0,
  ]) {
    final double rn = c.r;
    final double gn = c.g;
    final double bn = c.b;
    final double maxC = math.max(rn, math.max(gn, bn));
    final double minC = math.min(rn, math.min(gn, bn));
    final double l = (maxC + minC) * 0.5;
    double h = 0.0;
    double s = 0.0;
    if (maxC != minC) {
      final double d = maxC - minC;
      s = l > 0.5 ? d / (2.0 - maxC - minC) : d / (maxC + minC);
      if (maxC == rn) {
        h = (gn - bn) / d + (gn < bn ? 6.0 : 0.0);
      } else if (maxC == gn) {
        h = (bn - rn) / d + 2.0;
      } else {
        h = (rn - gn) / d + 4.0;
      }
      h *= 60.0;
    }

    final double nh = ((h + hueDelta) % 360.0 + 360.0) % 360.0;
    final double ns = (s + satDelta).clamp(minSat, 0.96);
    final double nl = (l + lightDelta).clamp(0.05, 0.95);

    if (ns <= 0.0001) {
      final int v = (nl * 255).round().clamp(0, 255);
      return Color.fromARGB(255, v, v, v);
    }
    final double hn = nh / 360.0;
    final double q = nl < 0.5 ? nl * (1.0 + ns) : nl + ns - nl * ns;
    final double p = 2.0 * nl - q;
    double hue2rgb(double t) {
      double tn = t;
      if (tn < 0.0) tn += 1.0;
      if (tn > 1.0) tn -= 1.0;
      if (tn < 1.0 / 6.0) return p + (q - p) * 6.0 * tn;
      if (tn < 1.0 / 2.0) return q;
      if (tn < 2.0 / 3.0) return p + (q - p) * (2.0 / 3.0 - tn) * 6.0;
      return p;
    }

    return Color.fromARGB(
      255,
      (hue2rgb(hn + 1.0 / 3.0) * 255).round().clamp(0, 255),
      (hue2rgb(hn) * 255).round().clamp(0, 255),
      (hue2rgb(hn - 1.0 / 3.0) * 255).round().clamp(0, 255),
    );
  }

  static List<GameMap> _buildAllMaps() {
    const Map<int, String> legacyIds = <int, String>{
      0: 'skyPastel',
      10: 'sunsetCanyon',
      20: 'emeraldForest',
      30: 'midnightAurora',
      40: 'volcanicEmber',
    };

    const List<List<ObstacleKind>> obstacleMixes = <List<ObstacleKind>>[
      [ObstacleKind.emeraldCylinder, ObstacleKind.crystalSpire, ObstacleKind.hoverPropellerGate, ObstacleKind.skyDrone, ObstacleKind.teslaCoil, ObstacleKind.beaconTower],
      [ObstacleKind.crystalSpire, ObstacleKind.crystalSpire, ObstacleKind.emeraldCylinder, ObstacleKind.skyDrone, ObstacleKind.crystalSpire, ObstacleKind.beaconTower],
      [ObstacleKind.hoverPropellerGate, ObstacleKind.emeraldCylinder, ObstacleKind.hoverPropellerGate, ObstacleKind.beaconTower, ObstacleKind.skyDrone, ObstacleKind.hoverPropellerGate],
      [ObstacleKind.teslaCoil, ObstacleKind.beaconTower, ObstacleKind.teslaCoil, ObstacleKind.skyDrone, ObstacleKind.crystalSpire, ObstacleKind.teslaCoil],
      [ObstacleKind.skyDrone, ObstacleKind.emeraldCylinder, ObstacleKind.skyDrone, ObstacleKind.hoverPropellerGate, ObstacleKind.skyDrone, ObstacleKind.teslaCoil],
      [ObstacleKind.beaconTower, ObstacleKind.beaconTower, ObstacleKind.hoverPropellerGate, ObstacleKind.emeraldCylinder, ObstacleKind.teslaCoil, ObstacleKind.beaconTower],
      [ObstacleKind.crystalSpire, ObstacleKind.teslaCoil, ObstacleKind.skyDrone, ObstacleKind.crystalSpire, ObstacleKind.teslaCoil, ObstacleKind.hoverPropellerGate],
      [ObstacleKind.skyDrone, ObstacleKind.teslaCoil, ObstacleKind.crystalSpire, ObstacleKind.hoverPropellerGate, ObstacleKind.beaconTower, ObstacleKind.skyDrone],
    ];
    const List<int> terrainPerm = <int>[0, 3, 1, 7, 4, 8, 2, 9, 5, 6];
    const List<int> atmosPerm = <int>[0, 1, 5, 2, 9, 6, 3, 7, 4, 8];
    const List<int> celestialPerm = <int>[0, 2, 6, 1, 5, 8, 3, 7, 4, 9];
    const List<double> skyHueShifts = <double>[0, 26, -34, 52, -62, 84, -92, 118, -138, 164];
    const List<double> hillHueShifts = <double>[0, -28, 38, -54, 68, -82, 102, -118, 144, -156];
    const List<double> pillarHueShifts = <double>[0, 42, -48, 86, -96, 128, -134, 166, -172, 196];
    const List<double> skyLightShifts = <double>[0, 0.03, -0.05, 0.04, -0.08, 0.02, -0.10, 0.01, -0.12, -0.15];

    const List<_BiomeBlueprint> blueprints = <_BiomeBlueprint>[
      _BiomeBlueprint(
        name: 'Sunny Skylands',
        recommendedBird: BirdSkin.skyCap,
        celestialTheme: CelestialTheme.dayNightCycle,
        gravityScale: 1.0,
        speedScale: 1.0,
        gapDelta: 0.0,
        baseStarIntensity: 0.22,
        skyColors: [
          Color(0xFF56C8FA),
          Color(0xFF86DAFC),
          Color(0xFFBCEDFF),
          Color(0xFFE5F8FF),
        ],
        hillBack: GameColors.hillBack,
        hillFront: GameColors.hillFront,
        cloudHalo: GameColors.cloudHalo,
        cloudFill: GameColors.cloudFill,
        grassBright: GameColors.grassBright,
        grassShadow: GameColors.grassShadow,
        soilTop: GameColors.soilTop,
        soilMid: GameColors.soilMid,
        soilBottom: GameColors.soilBottom,
        soilPebble: GameColors.soilPebble,
        pillarGradient: [
          GameColors.pipeShadowLeft,
          GameColors.pipeMid,
          GameColors.pipeSpecular,
          GameColors.pipeMid,
          GameColors.pipeShadowRight,
        ],
        pillarSideShadow: GameColors.pipeDarkEdge,
        pillarRim: GameColors.pipeSpecular,
        pillarBorder: GameColors.pipeBorder,
        swatchPrimary: Color(0xFF56C8FA),
        swatchSecondary: Color(0xFFF5C3D3),
        stageNames: [
          'Sunny Sky',
          'Breeze Meadow',
          'Clover Valley',
          'Pastel Ridge',
          'Daisy Basin',
          'Cloudstep Hill',
          'Rainbow Terrace',
          'Zephyr Plains',
          'Dewdrop Crest',
          'Skyline Spire',
        ],
        stageFlavor: [
          'Pastel daytime valley with smooth breeze',
          'Rolling meadow thermals & crisp gates',
          'Sweet clover fields beneath high cumulus',
          'Soft pink ridges at midday glow',
          'Sunlit flower basin & gentle gusts',
          'Elevated cloud terraces above the hills',
          'Prismatic horizon after spring rain',
          'Open wind plains built for clean rhythm',
          'Cool morning mist along green cliffs',
          'High citadel towers of the Skylands',
        ],
      ),
      _BiomeBlueprint(
        name: 'Sunset Canyons',
        recommendedBird: BirdSkin.solarAce,
        celestialTheme: CelestialTheme.goldenSunset,
        gravityScale: 1.06,
        speedScale: 1.03,
        gapDelta: 0.0,
        baseStarIntensity: 0.45,
        skyColors: [
          Color(0xFF7C3AED),
          Color(0xFFE1646B),
          Color(0xFFFB923C),
          Color(0xFFFDE68A),
        ],
        hillBack: Color(0xFFE07A5F),
        hillFront: Color(0xFFB5493A),
        cloudHalo: Color(0xFFFDBA74),
        cloudFill: Color(0xFFFFEDD5),
        grassBright: Color(0xFFF59E0B),
        grassShadow: Color(0xFFB45309),
        soilTop: Color(0xFF9A3412),
        soilMid: Color(0xFFD97706),
        soilBottom: Color(0xFF7C2D12),
        soilPebble: Color(0xFF431407),
        pillarGradient: [
          Color(0xFF9A3412),
          Color(0xFFEA580C),
          Color(0xFFFED7AA),
          Color(0xFFEA580C),
          Color(0xFF7C2D12),
        ],
        pillarSideShadow: Color(0xFF431407),
        pillarRim: Color(0xFFFDE68A),
        pillarBorder: Color(0xFF2A0C04),
        swatchPrimary: Color(0xFFFF7E5F),
        swatchSecondary: Color(0xFFFFD166),
        stageNames: [
          'Sunset Canyon',
          'Copper Mesa',
          'Amber Gorge',
          'Saffron Cliffs',
          'Redrock Arch',
          'Dusk Ravine',
          'Crimson Butte',
          'Sunflare Pass',
          'Cinnabar Gap',
          'Horizon Overlook',
        ],
        stageFlavor: [
          'Warm canyon ridges at golden dusk',
          'Steep copper plateaus & warm downdrafts',
          'Glowing amber stone towers over the gorge',
          'Saffron-lit cliffs requiring steady lift',
          'Ancient sandstone arches in low sun',
          'Narrow evening ravine with heavy air',
          'Towering crimson spires in twilight haze',
          'Blazing pass right below the setting sun',
          'Deep red canyon bends & pulsing gates',
          'Summit edge overlooking the dusk sea',
        ],
      ),
      _BiomeBlueprint(
        name: 'Emerald Canopy',
        recommendedBird: BirdSkin.emeraldJet,
        celestialTheme: CelestialTheme.mintDaylight,
        gravityScale: 1.0,
        speedScale: 1.02,
        gapDelta: -6.0,
        baseStarIntensity: 0.14,
        skyColors: [
          Color(0xFF0EA5E9),
          Color(0xFF34D399),
          Color(0xFFA7F3D0),
          Color(0xFFECFDF5),
        ],
        hillBack: Color(0xFF6EE7B7),
        hillFront: Color(0xFF10B981),
        cloudHalo: Color(0xFFA7F3D0),
        cloudFill: Color(0xFFF0FDF4),
        grassBright: Color(0xFF10B981),
        grassShadow: Color(0xFF047857),
        soilTop: Color(0xFF5C4033),
        soilMid: Color(0xFF8B5E3C),
        soilBottom: Color(0xFF3E2723),
        soilPebble: Color(0xFF271812),
        pillarGradient: [
          Color(0xFF065F46),
          Color(0xFF059669),
          Color(0xFF6EE7B7),
          Color(0xFF059669),
          Color(0xFF064E3B),
        ],
        pillarSideShadow: Color(0xFF022C22),
        pillarRim: Color(0xFFA7F3D0),
        pillarBorder: Color(0xFF052E16),
        swatchPrimary: Color(0xFF10B981),
        swatchSecondary: Color(0xFFA7F3D0),
        stageNames: [
          'Emerald Canopy',
          'Jade Fernwood',
          'Mossy Hollow',
          'Bamboo Corridor',
          'Rainforest Mist',
          'Verdant Falls',
          'Vinewood Trail',
          'Dewleaf Crown',
          'Malachite Deep',
          'Worldtree Summit',
        ],
        stageFlavor: [
          'Lush canopy skies & misty peaks',
          'Tight fern gaps demanding agile flight',
          'Shaded timber arches & hovering gates',
          'Slender bamboo pillars in quick succession',
          'Humid waterfall haze & brisk currents',
          'Emerald cascades beside ancient ruins',
          'Tangled canopy lanes built for slim flyers',
          'Sunbeams piercing high jungle leaves',
          'Dense green heartland with nimble turns',
          'Crown of the ancient forest colossus',
        ],
      ),
      _BiomeBlueprint(
        name: 'Aurora Night',
        recommendedBird: BirdSkin.auroraOwl,
        celestialTheme: CelestialTheme.auroraNight,
        gravityScale: 0.96,
        speedScale: 1.02,
        gapDelta: -2.0,
        baseStarIntensity: 1.0,
        skyColors: [
          Color(0xFF06081F),
          Color(0xFF151946),
          Color(0xFF271B5B),
          Color(0xFF3B1F6E),
        ],
        hillBack: Color(0xFF312E81),
        hillFront: Color(0xFF1E1B4B),
        cloudHalo: Color(0xFF4338CA),
        cloudFill: Color(0xFFC7D2FE),
        grassBright: Color(0xFF2DD4BF),
        grassShadow: Color(0xFF0F766E),
        soilTop: Color(0xFF312E81),
        soilMid: Color(0xFF4338CA),
        soilBottom: Color(0xFF1E1B4B),
        soilPebble: Color(0xFF6366F1),
        pillarGradient: [
          Color(0xFF115E59),
          Color(0xFF14B8A6),
          Color(0xFF99F6E4),
          Color(0xFF14B8A6),
          Color(0xFF134E4A),
        ],
        pillarSideShadow: Color(0xFF042F2E),
        pillarRim: Color(0xFF5EEAD4),
        pillarBorder: Color(0xFF082F49),
        swatchPrimary: Color(0xFF4F46E5),
        swatchSecondary: Color(0xFF2DD4BF),
        stageNames: [
          'Aurora Night',
          'Polar Twilight',
          'Starlight Fjord',
          'Borealis Veil',
          'Moonlit Ridge',
          'Comet Drift',
          'Cobalt Horizon',
          'Nocturne Basin',
          'Prism Zenith',
          'Midnight Crown',
        ],
        stageFlavor: [
          'Starlit polar sky & glowing ribbons',
          'Faint northern lights over indigo hills',
          'Mirror-still fjords under crescent moon',
          'Rippling teal ribbons across dark skies',
          'Silvery peaks where drifting hearts shine',
          'Streaking meteor trails in calm night air',
          'Electric indigo clouds & crystal towers',
          'Deep polar valley favoring wide magnets',
          'Radiant violet bands overhead',
          'Highest midnight observatory of the North',
        ],
      ),
      _BiomeBlueprint(
        name: 'Ember Peaks',
        recommendedBird: BirdSkin.emberPhoenix,
        celestialTheme: CelestialTheme.volcanicEclipse,
        gravityScale: 1.04,
        speedScale: 1.07,
        gapDelta: -4.0,
        baseStarIntensity: 0.65,
        skyColors: [
          Color(0xFF1E0A14),
          Color(0xFF6B1426),
          Color(0xFFC2410C),
          Color(0xFFFDBA74),
        ],
        hillBack: Color(0xFF581C2C),
        hillFront: Color(0xFF320E19),
        cloudHalo: Color(0xFF9A3412),
        cloudFill: Color(0xFFFED7AA),
        grassBright: Color(0xFFEA580C),
        grassShadow: Color(0xFF9A3412),
        soilTop: Color(0xFF3F1D2B),
        soilMid: Color(0xFF572638),
        soilBottom: Color(0xFF260E17),
        soilPebble: Color(0xFFFB923C),
        pillarGradient: [
          Color(0xFF3F1D2B),
          Color(0xFF7F1D1D),
          Color(0xFFFCA5A5),
          Color(0xFF7F1D1D),
          Color(0xFF270F1B),
        ],
        pillarSideShadow: Color(0xFF180810),
        pillarRim: Color(0xFFFDBA74),
        pillarBorder: Color(0xFF1F0910),
        swatchPrimary: Color(0xFFDC2626),
        swatchSecondary: Color(0xFFF97316),
        stageNames: [
          'Ember Peaks',
          'Basalt Caldera',
          'Magma Vent',
          'Ashfall Ridge',
          'Obsidian Spire',
          'Sulfur Basin',
          'Pyroclast Gorge',
          'Cinder Crown',
          'Eclipse Crater',
          'Inferno Citadel',
        ],
        stageFlavor: [
          'Blazing caldera horizon & ash winds',
          'Cracked volcanic rim above molten pools',
          'Rising heat plumes & heavy armor tests',
          'Smoldering skies thick with glowing embers',
          'Sharp obsidian monoliths in red eclipse',
          'Golden-orange vents beneath dark ash',
          'Fast thermal streams through basalt walls',
          'Fiery ring peak demanding shield endurance',
          'Solar eclipse over the volcano heart',
          'Citadel forged inside the final crater',
        ],
      ),
      _BiomeBlueprint(
        name: 'Glacier Tundra',
        recommendedBird: BirdSkin.frostGlider,
        celestialTheme: CelestialTheme.glacierSun,
        gravityScale: 1.05,
        speedScale: 1.04,
        gapDelta: -4.0,
        baseStarIntensity: 0.35,
        skyColors: [
          Color(0xFF0284C7),
          Color(0xFF7DD3FC),
          Color(0xFFE0F2FE),
          Color(0xFFF8FAFC),
        ],
        hillBack: Color(0xFFBAE6FD),
        hillFront: Color(0xFF7DD3FC),
        cloudHalo: Color(0xFFE0F2FE),
        cloudFill: Color(0xFFFFFFFF),
        grassBright: Color(0xFF38BDF8),
        grassShadow: Color(0xFF0284C7),
        soilTop: Color(0xFF64748B),
        soilMid: Color(0xFF94A3B8),
        soilBottom: Color(0xFF334155),
        soilPebble: Color(0xFFE2E8F0),
        pillarGradient: [
          Color(0xFF075985),
          Color(0xFF0EA5E9),
          Color(0xFFE0F2FE),
          Color(0xFF0EA5E9),
          Color(0xFF0C4A6E),
        ],
        pillarSideShadow: Color(0xFF082F49),
        pillarRim: Color(0xFFF0F9FF),
        pillarBorder: Color(0xFF0F172A),
        swatchPrimary: Color(0xFF38BDF8),
        swatchSecondary: Color(0xFFE0F2FE),
        stageNames: [
          'Frostfang Pass',
          'Crystal Iceberg',
          'Snowdrift Shelf',
          'Permafrost Gorge',
          'Glacial Vault',
          'Whiteout Ridge',
          'Icicle Cavern',
          'Rimewind Plain',
          'Diamond Crevasse',
          'Absolute Zero',
        ],
        stageFlavor: [
          'Crisp frozen pass with bracing headwinds',
          'Translucent ice monoliths gleaming bright',
          'Deep polar snowfields & icy currents',
          'Carved blue ice canyons at high noon',
          'Sparkling frost chambers in Arctic sun',
          'Sweeping snow squalls over tundra hills',
          'Hanging crystal stalactites & slick gates',
          'Sub-zero gales favoring armored stability',
          'Refracted glacier prisms in clear air',
          'Frozen summit at the pole of the world',
        ],
      ),
      _BiomeBlueprint(
        name: 'Golden Dunes',
        recommendedBird: BirdSkin.duneSwift,
        celestialTheme: CelestialTheme.desertMirage,
        gravityScale: 1.0,
        speedScale: 1.06,
        gapDelta: -8.0,
        baseStarIntensity: 0.18,
        skyColors: [
          Color(0xFF0369A1),
          Color(0xFF38BDF8),
          Color(0xFFFDE68A),
          Color(0xFFFEF3C7),
        ],
        hillBack: Color(0xFFFCD34D),
        hillFront: Color(0xFFD97706),
        cloudHalo: Color(0xFFFDE68A),
        cloudFill: Color(0xFFFFFBEB),
        grassBright: Color(0xFFFBBF24),
        grassShadow: Color(0xFFB45309),
        soilTop: Color(0xFFB45309),
        soilMid: Color(0xFFF59E0B),
        soilBottom: Color(0xFF78350F),
        soilPebble: Color(0xFF451A03),
        pillarGradient: [
          Color(0xFF92400E),
          Color(0xFFD97706),
          Color(0xFFFEF3C7),
          Color(0xFFD97706),
          Color(0xFF78350F),
        ],
        pillarSideShadow: Color(0xFF451A03),
        pillarRim: Color(0xFFFDE68A),
        pillarBorder: Color(0xFF290E02),
        swatchPrimary: Color(0xFFF59E0B),
        swatchSecondary: Color(0xFFFEF3C7),
        stageNames: [
          'Golden Dunes',
          'Mirage Oasis',
          'Sandstone Gate',
          'Sirocco Trail',
          'Sunbeam Obelisk',
          'Dune Sea',
          'Pharaoh Vault',
          'Dustdevil Canyon',
          'Sphinx Horizon',
          'Solar Pyramid',
        ],
        stageFlavor: [
          'Endless sculpted dunes & narrow stone gates',
          'Palm mirage shimmering above hot sand',
          'Carved desert columns with tight precision',
          'Swift desert winds rushing over golden crests',
          'Tall sun-baked obelisks casting sharp shadows',
          'Rolling waves of gold beneath clear blue sky',
          'Gilded sandstone pillars guarding treasure',
          'Swirling sand currents through tight gaps',
          'Ancient desert monument at noon blaze',
          'Apex temple spire rising above the sands',
        ],
      ),
      _BiomeBlueprint(
        name: 'Coral Abyss',
        recommendedBird: BirdSkin.coralDiver,
        celestialTheme: CelestialTheme.abyssGlow,
        gravityScale: 1.10,
        speedScale: 0.98,
        gapDelta: -4.0,
        baseStarIntensity: 0.72,
        skyColors: [
          Color(0xFF042F2E),
          Color(0xFF0F766E),
          Color(0xFF14B8A6),
          Color(0xFF5EEAD4),
        ],
        hillBack: Color(0xFF0D9488),
        hillFront: Color(0xFF115E59),
        cloudHalo: Color(0xFF2DD4BF),
        cloudFill: Color(0xFF99F6E4),
        grassBright: Color(0xFFFB7185),
        grassShadow: Color(0xFFBE123C),
        soilTop: Color(0xFF0F766E),
        soilMid: Color(0xFF14B8A6),
        soilBottom: Color(0xFF042F2E),
        soilPebble: Color(0xFFFDE047),
        pillarGradient: [
          Color(0xFF881337),
          Color(0xFFE11D48),
          Color(0xFFFECDD3),
          Color(0xFFE11D48),
          Color(0xFF4C0519),
        ],
        pillarSideShadow: Color(0xFF4C0519),
        pillarRim: Color(0xFFFDA4AF),
        pillarBorder: Color(0xFF2D0310),
        swatchPrimary: Color(0xFF14B8A6),
        swatchSecondary: Color(0xFFFB7185),
        stageNames: [
          'Coral Reef',
          'Lagoon Trench',
          'Pearl Grotto',
          'Kelp Cathedral',
          'Tidepool Arch',
          'Anemone Spire',
          'Sunken Temple',
          'Biolume Shelf',
          'Leviathan Deep',
          'Abyssal Crown',
        ],
        stageFlavor: [
          'Vibrant coral spires beneath teal currents',
          'Heavy ocean pull testing buoyant flyers',
          'Luminous pearls & rising sea bubbles',
          'Swaying emerald kelp & glowing reef gates',
          'Sun-dappled ocean shallows & drifting hearts',
          'Rose-coral pillars pulsing with sea light',
          'Forgotten marble ruins under blue depths',
          'Glowing deep-sea plankton & drifting rays',
          'High-pressure trench requiring smooth float',
          'Deepest glowing sanctum of the reef',
        ],
      ),
      _BiomeBlueprint(
        name: 'Neon Skyline',
        recommendedBird: BirdSkin.neonCyber,
        celestialTheme: CelestialTheme.neonGridMoon,
        gravityScale: 1.02,
        speedScale: 1.10,
        gapDelta: -4.0,
        baseStarIntensity: 0.90,
        skyColors: [
          Color(0xFF0F0728),
          Color(0xFF3B0764),
          Color(0xFFA21CAF),
          Color(0xFFEC4899),
        ],
        hillBack: Color(0xFF4C1D95),
        hillFront: Color(0xFF1E1B4B),
        cloudHalo: Color(0xFFE879F9),
        cloudFill: Color(0xFFFAE8FF),
        grassBright: Color(0xFF22D3EE),
        grassShadow: Color(0xFF0891B2),
        soilTop: Color(0xFF1E1B4B),
        soilMid: Color(0xFF312E81),
        soilBottom: Color(0xFF09090B),
        soilPebble: Color(0xFFF472B6),
        pillarGradient: [
          Color(0xFF164E63),
          Color(0xFF06B6D4),
          Color(0xFFA5F3FC),
          Color(0xFF06B6D4),
          Color(0xFF083344),
        ],
        pillarSideShadow: Color(0xFF042F2E),
        pillarRim: Color(0xFF67E8F9),
        pillarBorder: Color(0xFF020617),
        swatchPrimary: Color(0xFFD946EF),
        swatchSecondary: Color(0xFF22D3EE),
        stageNames: [
          'Neon Boulevard',
          'Synthwave Rooftops',
          'Cyber Monorail',
          'Laser Grid',
          'Holo Plaza',
          'Hyperloop Tower',
          'Chrome Overpass',
          'Circuit District',
          'Pulse Core',
          'Mainframe Spire',
        ],
        stageFlavor: [
          'Electric magenta sunset & high-speed lanes',
          'Synthwave skyline glowing in laser cyan',
          'Rapid cyber towers built for overdrive flyers',
          'Precision grid pillars humming with voltage',
          'Holographic billboards over violet haze',
          'Superfast skyway with pulsing tesla arcs',
          'Mirrored chrome skyscrapers at midnight',
          'Neon circuit boards beneath glowing moon',
          'Charged energy sector for fast heart farming',
          'Pinnacle spire of the digital metropolis',
        ],
      ),
      _BiomeBlueprint(
        name: 'Cosmic Void',
        recommendedBird: BirdSkin.cosmicVoid,
        celestialTheme: CelestialTheme.cosmicNebula,
        gravityScale: 0.95,
        speedScale: 1.12,
        gapDelta: -6.0,
        baseStarIntensity: 1.0,
        skyColors: [
          Color(0xFF02010A),
          Color(0xFF1E103C),
          Color(0xFF4C1D95),
          Color(0xFF7C3AED),
        ],
        hillBack: Color(0xFF2E1065),
        hillFront: Color(0xFF170B3B),
        cloudHalo: Color(0xFFA855F7),
        cloudFill: Color(0xFFF3E8FF),
        grassBright: Color(0xFFC084FC),
        grassShadow: Color(0xFF7E22CE),
        soilTop: Color(0xFF1E103C),
        soilMid: Color(0xFF3B0764),
        soilBottom: Color(0xFF090314),
        soilPebble: Color(0xFFFDE047),
        pillarGradient: [
          Color(0xFF3B0764),
          Color(0xFF7C3AED),
          Color(0xFFDDD6FE),
          Color(0xFF7C3AED),
          Color(0xFF1E103C),
        ],
        pillarSideShadow: Color(0xFF0F0524),
        pillarRim: Color(0xFFE9D5FF),
        pillarBorder: Color(0xFF050112),
        swatchPrimary: Color(0xFF8B5CF6),
        swatchSecondary: Color(0xFFFDE047),
        stageNames: [
          'Starlight Rift',
          'Nebula Drift',
          'Pulsar Belt',
          'Quasar Gate',
          'Astral Horizon',
          'Meteor Halo',
          'Supernova Rim',
          'Eclipse Crown',
          'Celestial Vault',
          'Omega Singularity',
        ],
        stageFlavor: [
          'Deep cosmic rift lit by distant galaxies',
          'Violet nebula clouds & swift astral gates',
          'Spinning pulsar beacons in zero-dust void',
          'Radiant energy columns across starfields',
          'Event horizon edge built for apex flyers',
          'Golden asteroid ribbons & narrow portals',
          'Exploding starlight casting prism hues',
          'Shadowed crown of twin eclipsing moons',
          'Ancient starforge at the edge of space',
          'Stage 100 — ultimate test of mastery',
        ],
      ),
    ];

    final List<GameMap> result = <GameMap>[];
    for (int b = 0; b < blueprints.length; b++) {
      final _BiomeBlueprint bp = blueprints[b];
      for (int s = 0; s < 10; s++) {
        final int idx = b * 10 + s;
        final int stageNumber = idx + 1;
        final String id = legacyIds[idx] ??
            'map_${stageNumber.toString().padLeft(3, '0')}';

        final TerrainStyle terrainStyle = idx == 0
            ? TerrainStyle.rollingHills
            : TerrainStyle.values[(b * 3 + terrainPerm[s]) % 10];
        final AtmosphereKind atmosphereKind = idx == 0
            ? AtmosphereKind.sunlitSparkles
            : AtmosphereKind.values[(b * 7 + atmosPerm[s]) % 10];
        final GroundPattern groundPattern = idx == 0
            ? GroundPattern.classicTurf
            : GroundPattern.values[(b * 3 + s) % 8];
        final CelestialTheme celestialTheme = idx == 0
            ? CelestialTheme.dayNightCycle
            : CelestialTheme.values[(b + celestialPerm[s] + (s >= 5 ? 1 : 0)) % 10];
        final List<ObstacleKind> obstacleMix =
            obstacleMixes[(idx * 3 + s) % obstacleMixes.length];

        final double skyHue =
            idx == 0 ? 0.0 : skyHueShifts[s] + ((idx * 11) % 24) - 12.0;
        final double skyLight = idx == 0 ? 0.0 : skyLightShifts[s];
        final double hillHue =
            idx == 0 ? 0.0 : hillHueShifts[s] + ((idx * 7) % 20) - 10.0;
        final double pillarHue =
            idx == 0 ? 0.0 : pillarHueShifts[s] + ((idx * 13) % 22) - 11.0;
        final double groundHue =
            idx == 0 ? 0.0 : (hillHue * 0.6 + pillarHue * 0.4);

        final List<Color> skyColors = idx == 0
            ? List<Color>.from(bp.skyColors)
            : <Color>[
                _shiftHslColor(bp.skyColors[0], skyHue, 0.08, skyLight * 0.9, 0.22),
                _shiftHslColor(bp.skyColors[1], skyHue + 8, 0.06, skyLight * 0.7, 0.22),
                _shiftHslColor(bp.skyColors[2], skyHue - 6, 0.04, skyLight * 0.5, 0.18),
                _shiftHslColor(bp.skyColors[3], skyHue + 14, 0.04, skyLight * 0.35, 0.16),
              ];

        final double starIntensity = idx == 0
            ? bp.baseStarIntensity
            : (bp.baseStarIntensity +
                    (skyLight < -0.05 ? 0.35 : -0.1) +
                    (atmosphereKind == AtmosphereKind.meteorShower ||
                            celestialTheme == CelestialTheme.cosmicNebula
                        ? 0.25
                        : 0.0))
                .clamp(0.08, 1.0);

        final double celestialX = idx == 0
            ? 0.14
            : 0.14 + (((idx * 37 + s * 17) % 72) / 100.0);
        final double celestialY = idx == 0
            ? 0.18
            : 0.14 + (((idx * 23 + b * 11) % 22) / 100.0);
        final double celestialScale = idx == 0
            ? 1.0
            : 0.8 + (((idx * 19 + s * 7) % 42) / 100.0);

        final bool hasRainbow = idx > 0 &&
            (s == 6 || (atmosphereKind == AtmosphereKind.rainShowers && b < 4));
        final bool hasAurora =
            celestialTheme == CelestialTheme.auroraNight ||
                (idx > 0 &&
                    (s == 8 || atmosphereKind == AtmosphereKind.meteorShower) &&
                    starIntensity > 0.42);
        final bool hasRingedPlanet =
            celestialTheme == CelestialTheme.cosmicNebula ||
                (idx > 0 && (s == 5 || s == 9));

        final double speedScale = idx == 0
            ? 1.0
            : bp.speedScale + ((s % 5) - 1.5) * 0.025 + (idx ~/ 20) * 0.012;
        final double gravityScale = idx == 0
            ? 1.0
            : bp.gravityScale + (((s * 3) % 5) - 2) * 0.022;
        final double gapDelta =
            idx == 0 ? 0.0 : bp.gapDelta - (s ~/ 3) * 2.0;

        result.add(
          GameMap._(
            id: id,
            index: idx,
            stageNumber: stageNumber,
            biomeIndex: b,
            biomeName: bp.name,
            mapTier: mapTierForIndex(idx),
            label: bp.stageNames[s],
            description: bp.stageFlavor[s],
            traitLabel: '${terrainStyle.label} · ${atmosphereKind.label}',
            diamondPrice: diamondPriceForIndex(idx),
            recommendedBird: bp.recommendedBird,
            gravityScale: gravityScale,
            speedScale: speedScale,
            gapDelta: gapDelta,
            swatchPrimary: skyColors[0],
            swatchSecondary: idx == 0
                ? bp.swatchSecondary
                : _shiftHslColor(bp.hillFront, hillHue, 0.14, 0.04, 0.25),
            celestialTheme: celestialTheme,
            celestialX: celestialX,
            celestialY: celestialY,
            celestialScale: celestialScale,
            hasRainbow: hasRainbow,
            hasAurora: hasAurora,
            hasRingedPlanet: hasRingedPlanet,
            terrainStyle: terrainStyle,
            atmosphereKind: atmosphereKind,
            groundPattern: groundPattern,
            obstacleMix: obstacleMix,
            skyBaseColors: skyColors,
            hillBack: idx == 0
                ? bp.hillBack
                : _shiftHslColor(bp.hillBack, hillHue, 0.1, skyLight * 0.45, 0.2),
            hillFront: idx == 0
                ? bp.hillFront
                : _shiftHslColor(bp.hillFront, hillHue + 10, 0.12, skyLight * 0.45, 0.22),
            cloudHalo: idx == 0
                ? bp.cloudHalo
                : _shiftHslColor(bp.cloudHalo, skyHue * 0.7, 0.06, skyLight * 0.3),
            cloudFill: idx == 0
                ? bp.cloudFill
                : _shiftHslColor(bp.cloudFill, skyHue * 0.4, 0.04, skyLight * 0.2),
            grassBright: idx == 0
                ? bp.grassBright
                : _shiftHslColor(bp.grassBright, groundHue, 0.1, 0.02, 0.25),
            grassShadow: idx == 0
                ? bp.grassShadow
                : _shiftHslColor(bp.grassShadow, groundHue, 0.08, -0.02, 0.22),
            soilTop: idx == 0
                ? bp.soilTop
                : _shiftHslColor(bp.soilTop, groundHue * 0.5, 0.05, skyLight * 0.2),
            soilMid: idx == 0
                ? bp.soilMid
                : _shiftHslColor(bp.soilMid, groundHue * 0.5, 0.05, skyLight * 0.2),
            soilBottom: idx == 0
                ? bp.soilBottom
                : _shiftHslColor(bp.soilBottom, groundHue * 0.5, 0.04, skyLight * 0.15),
            soilPebble: idx == 0
                ? bp.soilPebble
                : _shiftHslColor(bp.soilPebble, groundHue * 0.5, 0.06, 0.03),
            primaryPillarGradient: idx == 0
                ? List<Color>.from(bp.pillarGradient)
                : <Color>[
                    _shiftHslColor(bp.pillarGradient[0], pillarHue, 0.08, -0.02, 0.24),
                    _shiftHslColor(bp.pillarGradient[1], pillarHue, 0.12, 0, 0.28),
                    _shiftHslColor(bp.pillarGradient[2], pillarHue, 0.08, 0.04, 0.2),
                    _shiftHslColor(bp.pillarGradient[3], pillarHue, 0.12, 0, 0.28),
                    _shiftHslColor(bp.pillarGradient[4], pillarHue, 0.08, -0.02, 0.24),
                  ],
            primaryPillarSideShadow: idx == 0
                ? bp.pillarSideShadow
                : _shiftHslColor(bp.pillarSideShadow, pillarHue, 0.06, 0, 0.2),
            primaryPillarRim: idx == 0
                ? bp.pillarRim
                : _shiftHslColor(bp.pillarRim, pillarHue, 0.08, 0.02, 0.22),
            primaryPillarBorder: idx == 0
                ? bp.pillarBorder
                : _shiftHslColor(bp.pillarBorder, pillarHue, 0.04, 0),
            baseStarIntensity: starIntensity,
          ),
        );
      }
    }
    return List<GameMap>.unmodifiable(result);
  }
}

class GameColors {
  // Daytime Pastel Sky & Hills
  static const Color skyTop = Color(0xFF56C8FA);
  static const Color skyMid = Color(0xFF9EE3FD);
  static const Color skyHorizon = Color(0xFFE5F8FF);

  static const Color sunCore = Color(0xFFFFF8BA);
  static const Color sunGlow = Color(0xFFFFE761);

  static const Color cloudHalo = Color(0xFFB8E6FA);
  static const Color cloudFill = Color(0xFFFFFFFF);

  static const Color hillBack = Color(0xFFFADDE6);
  static const Color hillFront = Color(0xFFF5C3D3);

  // 3D Obstacle Palettes
  static const Color pipeBorder = Color(0xFF1A2D0C);
  static const Color pipeDarkEdge = Color(0xFF2B4D12);
  static const Color pipeShadowLeft = Color(0xFF47721E);
  static const Color pipeMid = Color(0xFF7FB836);
  static const Color pipeSpecular = Color(0xFFDCFA8E);
  static const Color pipeShadowRight = Color(0xFF365915);

  static const Color gateBlueDark = Color(0xFF1D4ED8);
  static const Color gateBlueMid = Color(0xFF3B82F6);
  static const Color gateBlueLight = Color(0xFF93C5FD);
  static const Color gateGold = Color(0xFFFBBF24);
  static const Color gateGoldDark = Color(0xFFB45309);

  static const Color towerCoralDark = Color(0xFF9F1239);
  static const Color towerCoralMid = Color(0xFFE11D48);
  static const Color towerCoralLight = Color(0xFFFDA4AF);

  static const Color crystalDeep = Color(0xFF4C1D95);
  static const Color crystalMid = Color(0xFF8B5CF6);
  static const Color crystalBright = Color(0xFFC4B5FD);
  static const Color crystalEdge = Color(0xFF22D3EE);

  static const Color teslaDark = Color(0xFF1E293B);
  static const Color teslaMid = Color(0xFF475569);
  static const Color teslaLight = Color(0xFF94A3B8);
  static const Color teslaArc = Color(0xFF38BDF8);

  static const Color droneHullDark = Color(0xFF312E81);
  static const Color droneHullMid = Color(0xFF4338CA);
  static const Color droneHullLight = Color(0xFFA5B4FC);
  static const Color droneCoreGlow = Color(0xFFFB7185);

  // Segmented Grass & Soil Tile Ground
  static const Color groundDivider = Color(0xFF1A140E);
  static const Color grassBright = Color(0xFF18CA00);
  static const Color grassShadow = Color(0xFF0A8F00);
  static const Color soilTop = Color(0xFF8C5D32);
  static const Color soilMid = Color(0xFFCFA774);
  static const Color soilBottom = Color(0xFF6B421D);
  static const Color soilPebble = Color(0xFF472A10);

  // Bird Common Accents
  static const Color birdOutline = Color(0xFF141820);
  static const Color birdBeakTop = Color(0xFFFFB424);
  static const Color birdBeakBottom = Color(0xFFE26800);
  static const Color hatBand = Color(0xFF281B12);

  // Collectible Heart
  static const Color heartBright = Color(0xFFFF8096);
  static const Color heartRed = Color(0xFFE5253A);
  static const Color heartDeep = Color(0xFF9E0F21);

  // UI & Score Palette
  static const Color scoreRed = Color(0xFFE53E3E);
  static const Color panelSurface = Color(0xFFFCFDFF);
  static const Color panelBorder = Color(0xFF1E3A5F);
  static const Color accentCoral = Color(0xFFE53E3E);
  static const Color accentCoralDark = Color(0xFFB91C1C);
  static const Color accentSky = Color(0xFF0EA5E9);
  static const Color accentSkyDark = Color(0xFF0369A1);
  static const Color accentGold = Color(0xFFF59E0B);
  static const Color brandNavy = Color(0xFF15325B);
}

class GamePhysics {
  static const double gravity = 1480.0;
  static const double flapVelocity = -455.0;
  static const double maxFallSpeed = 620.0;
  static const double groundHeight = 82.0;
  static const double birdVisualWidth = 58.0;
  static const double birdVisualHeight = 48.0;
  static const double birdHitRadius = 15.0;
  static const double pipeWidth = 72.0;
  static const double pipeCapOverhang = 6.0;
  static const double pipeCapHeight = 28.0;
  static const double obstacle3dDepth = 12.0;
  static const int maxHearts = 3;
  static const int maxHeartsMilestoneScore = 10;
  static const int goldenHeartSpawnInterval = 4;
  static const int classicGoldenHeartPillars = 40;
  static const int goldenHeartMilestoneScore = 25;

  static bool isGoldenHeartSpawnIndex(int spawnIndex) =>
      spawnIndex > 0 && spawnIndex % goldenHeartSpawnInterval == 0;

  static int effectiveMaxHearts(BirdSkin bird) =>
      math.max(maxHearts, bird.maxHearts);

  static int effectiveMaxHeartsForProfile(ActiveBirdProfile profile) =>
      math.max(maxHearts, profile.maxHearts);
}
