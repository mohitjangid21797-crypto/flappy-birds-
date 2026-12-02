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
          '3D moving gates & collectible hearts (Max ♥♥♥ every 10 pts)',
        GameMode.classic => 'Pure 1-life arcade run through 3D sky pillars',
        GameMode.speedUp =>
          'Speed ramps up every point + shield hearts (Max ♥♥♥ every 10 pts)',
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

enum BirdSkin {
  skyCap,
  solarAce,
  emeraldJet,
}

extension BirdSkinConfig on BirdSkin {
  String get label => switch (this) {
        BirdSkin.skyCap => 'Sky Cap',
        BirdSkin.solarAce => 'Solar Ace',
        BirdSkin.emeraldJet => 'Emerald Jet',
      };

  Color get primaryLight => switch (this) {
        BirdSkin.skyCap => const Color(0xFFA8ECFF),
        BirdSkin.solarAce => const Color(0xFFFFF099),
        BirdSkin.emeraldJet => const Color(0xFFA7F3D0),
      };

  Color get primaryMid => switch (this) {
        BirdSkin.skyCap => const Color(0xFF42C2FA),
        BirdSkin.solarAce => const Color(0xFFF59E0B),
        BirdSkin.emeraldJet => const Color(0xFF10B981),
      };

  Color get primaryDark => switch (this) {
        BirdSkin.skyCap => const Color(0xFF177BB8),
        BirdSkin.solarAce => const Color(0xFFB45309),
        BirdSkin.emeraldJet => const Color(0xFF047857),
      };

  Color get hatCrown => switch (this) {
        BirdSkin.skyCap => const Color(0xFFA8703C),
        BirdSkin.solarAce => const Color(0xFF334155),
        BirdSkin.emeraldJet => const Color(0xFFB91C1C),
      };

  Color get hatShade => switch (this) {
        BirdSkin.skyCap => const Color(0xFF6B411C),
        BirdSkin.solarAce => const Color(0xFF1E293B),
        BirdSkin.emeraldJet => const Color(0xFF7F1D1D),
      };
}

enum ObstacleKind {
  emeraldCylinder,
  hoverPropellerGate,
  beaconTower,
  crystalSpire,
  teslaCoil,
  skyDrone,
}

enum CelestialTheme {
  dayNightCycle,
  goldenSunset,
  mintDaylight,
  auroraNight,
  volcanicEclipse,
}

enum GameMap {
  skyPastel,
  sunsetCanyon,
  emeraldForest,
  midnightAurora,
  volcanicEmber,
}

extension GameMapConfig on GameMap {
  String get label => switch (this) {
        GameMap.skyPastel => 'Sunny Sky',
        GameMap.sunsetCanyon => 'Sunset Canyon',
        GameMap.emeraldForest => 'Emerald Canopy',
        GameMap.midnightAurora => 'Aurora Night',
        GameMap.volcanicEmber => 'Ember Peaks',
      };

  int get unlockLevel => switch (this) {
        GameMap.skyPastel => 1,
        GameMap.sunsetCanyon => 2,
        GameMap.emeraldForest => 3,
        GameMap.midnightAurora => 4,
        GameMap.volcanicEmber => 5,
      };

  Color get swatchPrimary => switch (this) {
        GameMap.skyPastel => const Color(0xFF56C8FA),
        GameMap.sunsetCanyon => const Color(0xFFFF7E5F),
        GameMap.emeraldForest => const Color(0xFF10B981),
        GameMap.midnightAurora => const Color(0xFF4F46E5),
        GameMap.volcanicEmber => const Color(0xFFDC2626),
      };

  Color get swatchSecondary => switch (this) {
        GameMap.skyPastel => const Color(0xFFF5C3D3),
        GameMap.sunsetCanyon => const Color(0xFFFFD166),
        GameMap.emeraldForest => const Color(0xFFA7F3D0),
        GameMap.midnightAurora => const Color(0xFF2DD4BF),
        GameMap.volcanicEmber => const Color(0xFFF97316),
      };

  CelestialTheme get celestialTheme => switch (this) {
        GameMap.skyPastel => CelestialTheme.dayNightCycle,
        GameMap.sunsetCanyon => CelestialTheme.goldenSunset,
        GameMap.emeraldForest => CelestialTheme.mintDaylight,
        GameMap.midnightAurora => CelestialTheme.auroraNight,
        GameMap.volcanicEmber => CelestialTheme.volcanicEclipse,
      };

  List<Color> get skyBaseColors => switch (this) {
        GameMap.skyPastel => const [
            Color(0xFF56C8FA),
            Color(0xFF86DAFC),
            Color(0xFFBCEDFF),
            Color(0xFFE5F8FF),
          ],
        GameMap.sunsetCanyon => const [
            Color(0xFF7C3AED),
            Color(0xFFE1646B),
            Color(0xFFFB923C),
            Color(0xFFFDE68A),
          ],
        GameMap.emeraldForest => const [
            Color(0xFF0EA5E9),
            Color(0xFF34D399),
            Color(0xFFA7F3D0),
            Color(0xFFECFDF5),
          ],
        GameMap.midnightAurora => const [
            Color(0xFF06081F),
            Color(0xFF151946),
            Color(0xFF271B5B),
            Color(0xFF3B1F6E),
          ],
        GameMap.volcanicEmber => const [
            Color(0xFF1E0A14),
            Color(0xFF6B1426),
            Color(0xFFC2410C),
            Color(0xFFFDBA74),
          ],
      };

  Color get hillBack => switch (this) {
        GameMap.skyPastel => GameColors.hillBack,
        GameMap.sunsetCanyon => const Color(0xFFE07A5F),
        GameMap.emeraldForest => const Color(0xFF6EE7B7),
        GameMap.midnightAurora => const Color(0xFF312E81),
        GameMap.volcanicEmber => const Color(0xFF581C2C),
      };

  Color get hillFront => switch (this) {
        GameMap.skyPastel => GameColors.hillFront,
        GameMap.sunsetCanyon => const Color(0xFFB5493A),
        GameMap.emeraldForest => const Color(0xFF10B981),
        GameMap.midnightAurora => const Color(0xFF1E1B4B),
        GameMap.volcanicEmber => const Color(0xFF320E19),
      };

  Color get cloudHalo => switch (this) {
        GameMap.skyPastel => GameColors.cloudHalo,
        GameMap.sunsetCanyon => const Color(0xFFFDBA74),
        GameMap.emeraldForest => const Color(0xFFA7F3D0),
        GameMap.midnightAurora => const Color(0xFF4338CA),
        GameMap.volcanicEmber => const Color(0xFF9A3412),
      };

  Color get cloudFill => switch (this) {
        GameMap.skyPastel => GameColors.cloudFill,
        GameMap.sunsetCanyon => const Color(0xFFFFEDD5),
        GameMap.emeraldForest => const Color(0xFFF0FDF4),
        GameMap.midnightAurora => const Color(0xFFC7D2FE),
        GameMap.volcanicEmber => const Color(0xFFFED7AA),
      };

  Color get grassBright => switch (this) {
        GameMap.skyPastel => GameColors.grassBright,
        GameMap.sunsetCanyon => const Color(0xFFF59E0B),
        GameMap.emeraldForest => const Color(0xFF10B981),
        GameMap.midnightAurora => const Color(0xFF2DD4BF),
        GameMap.volcanicEmber => const Color(0xFFEA580C),
      };

  Color get grassShadow => switch (this) {
        GameMap.skyPastel => GameColors.grassShadow,
        GameMap.sunsetCanyon => const Color(0xFFB45309),
        GameMap.emeraldForest => const Color(0xFF047857),
        GameMap.midnightAurora => const Color(0xFF0F766E),
        GameMap.volcanicEmber => const Color(0xFF9A3412),
      };

  Color get soilTop => switch (this) {
        GameMap.skyPastel => GameColors.soilTop,
        GameMap.sunsetCanyon => const Color(0xFF9A3412),
        GameMap.emeraldForest => const Color(0xFF5C4033),
        GameMap.midnightAurora => const Color(0xFF312E81),
        GameMap.volcanicEmber => const Color(0xFF3F1D2B),
      };

  Color get soilMid => switch (this) {
        GameMap.skyPastel => GameColors.soilMid,
        GameMap.sunsetCanyon => const Color(0xFFD97706),
        GameMap.emeraldForest => const Color(0xFF8B5E3C),
        GameMap.midnightAurora => const Color(0xFF4338CA),
        GameMap.volcanicEmber => const Color(0xFF572638),
      };

  Color get soilBottom => switch (this) {
        GameMap.skyPastel => GameColors.soilBottom,
        GameMap.sunsetCanyon => const Color(0xFF7C2D12),
        GameMap.emeraldForest => const Color(0xFF3E2723),
        GameMap.midnightAurora => const Color(0xFF1E1B4B),
        GameMap.volcanicEmber => const Color(0xFF260E17),
      };

  Color get soilPebble => switch (this) {
        GameMap.skyPastel => GameColors.soilPebble,
        GameMap.sunsetCanyon => const Color(0xFF431407),
        GameMap.emeraldForest => const Color(0xFF271812),
        GameMap.midnightAurora => const Color(0xFF6366F1),
        GameMap.volcanicEmber => const Color(0xFFFB923C),
      };

  List<Color> get primaryPillarGradient => switch (this) {
        GameMap.skyPastel => const [
            GameColors.pipeShadowLeft,
            GameColors.pipeMid,
            GameColors.pipeSpecular,
            GameColors.pipeMid,
            GameColors.pipeShadowRight,
          ],
        GameMap.sunsetCanyon => const [
            Color(0xFF9A3412),
            Color(0xFFEA580C),
            Color(0xFFFED7AA),
            Color(0xFFEA580C),
            Color(0xFF7C2D12),
          ],
        GameMap.emeraldForest => const [
            Color(0xFF065F46),
            Color(0xFF059669),
            Color(0xFF6EE7B7),
            Color(0xFF059669),
            Color(0xFF064E3B),
          ],
        GameMap.midnightAurora => const [
            Color(0xFF115E59),
            Color(0xFF14B8A6),
            Color(0xFF99F6E4),
            Color(0xFF14B8A6),
            Color(0xFF134E4A),
          ],
        GameMap.volcanicEmber => const [
            Color(0xFF3F1D2B),
            Color(0xFF7F1D1D),
            Color(0xFFFCA5A5),
            Color(0xFF7F1D1D),
            Color(0xFF270F1B),
          ],
      };

  Color get primaryPillarSideShadow => switch (this) {
        GameMap.skyPastel => GameColors.pipeDarkEdge,
        GameMap.sunsetCanyon => const Color(0xFF431407),
        GameMap.emeraldForest => const Color(0xFF022C22),
        GameMap.midnightAurora => const Color(0xFF042F2E),
        GameMap.volcanicEmber => const Color(0xFF180810),
      };

  Color get primaryPillarRim => switch (this) {
        GameMap.skyPastel => GameColors.pipeSpecular,
        GameMap.sunsetCanyon => const Color(0xFFFDE68A),
        GameMap.emeraldForest => const Color(0xFFA7F3D0),
        GameMap.midnightAurora => const Color(0xFF5EEAD4),
        GameMap.volcanicEmber => const Color(0xFFFDBA74),
      };

  Color get primaryPillarBorder => switch (this) {
        GameMap.skyPastel => GameColors.pipeBorder,
        GameMap.sunsetCanyon => const Color(0xFF2A0C04),
        GameMap.emeraldForest => const Color(0xFF052E16),
        GameMap.midnightAurora => const Color(0xFF082F49),
        GameMap.volcanicEmber => const Color(0xFF1F0910),
      };

  double get baseStarIntensity => switch (this) {
        GameMap.skyPastel => 0.22,
        GameMap.sunsetCanyon => 0.45,
        GameMap.emeraldForest => 0.14,
        GameMap.midnightAurora => 1.0,
        GameMap.volcanicEmber => 0.65,
      };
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
}
