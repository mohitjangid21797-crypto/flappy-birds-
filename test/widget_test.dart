import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flappy_birds_game/game/daily_challenge.dart';
import 'package:flappy_birds_game/game/diamond_icon.dart';
import 'package:flappy_birds_game/game/game_config.dart';
import 'package:flappy_birds_game/game/game_state.dart';
import 'package:flappy_birds_game/game/progress_storage.dart';
import 'package:flappy_birds_game/game/sfx.dart';
import 'package:flappy_birds_game/game/sfx_stub.dart';
import 'package:flappy_birds_game/main.dart';

void main() {
  test('Pillar-based progression advances at 50, 75, 100, 125, 150 pillars and maps span 5 tiers', () {
    // Pillar-based level thresholds: Lv1=50, Lv2=75 (cum 125), Lv3=100 (cum 225), Lv4=125 (cum 350), Lv5=150 (cum 500)
    expect(HeartProgression.pillarsRequiredForLevel(1), 50);
    expect(HeartProgression.pillarsRequiredForLevel(2), 75);
    expect(HeartProgression.pillarsRequiredForLevel(3), 100);
    expect(HeartProgression.pillarsRequiredForLevel(4), 125);
    expect(HeartProgression.pillarsRequiredForLevel(5), 150);

    expect(HeartProgression.levelFromTotalPillars(0), 1);
    expect(HeartProgression.levelFromTotalPillars(49), 1);
    expect(HeartProgression.levelFromTotalPillars(50), 2);
    expect(HeartProgression.levelFromTotalPillars(124), 2);
    expect(HeartProgression.levelFromTotalPillars(125), 3);
    expect(HeartProgression.levelFromTotalPillars(225), 4);
    expect(HeartProgression.levelFromTotalPillars(350), 5);
    expect(HeartProgression.levelFromTotalPillars(500), 6);

    // Lifeline heart spawn scaling remains intact
    expect(HeartProgression.pillarsPerHeartForLevel(1), 25);
    expect(
      HeartProgression.pillarsPerHeartForLevel(2),
      greaterThan(HeartProgression.pillarsPerHeartForLevel(1)),
    );
    expect(
      HeartProgression.heartCollectRadiusForLevel(4),
      lessThan(HeartProgression.heartCollectRadiusForLevel(1)),
    );

    // 100 maps across 5 tiers (Bronze, Silver, Gold, Diamond, Platinum) with rising Diamond costs
    expect(GameMap.values.length, 100);
    expect(GameMap.values[0].mapTier, MapTier.bronze);
    expect(GameMap.values[0].diamondPrice, 0);
    expect(GameMap.values[19].mapTier, MapTier.bronze);
    expect(GameMap.values[20].mapTier, MapTier.silver);
    expect(GameMap.values[40].mapTier, MapTier.gold);
    expect(GameMap.values[60].mapTier, MapTier.diamond);
    expect(GameMap.values[80].mapTier, MapTier.platinum);
    expect(GameMap.values.last.stageNumber, 100);
    expect(GameMap.values.last.label, 'Omega Singularity');

    for (int i = 1; i < GameMap.values.length; i++) {
      expect(
        GameMap.values[i].diamondPrice,
        greaterThan(GameMap.values[i - 1].diamondPrice),
      );
    }

    // Starter map is unlocked; higher maps unlock strictly with Diamonds without double deduction
    expect(HeartProgression.isMapUnlocked(GameMap.skyPastel, const <String>[]), isTrue);
    expect(HeartProgression.isMapUnlocked(GameMap.values[1], const <String>[]), isFalse);

    final insufficient = HeartProgression.unlockMapWithDiamonds(
      GameMap.values[1],
      GameMap.values[1].diamondPrice - 1,
      <String>[GameMap.skyPastel.id],
    );
    expect(insufficient.ok, isFalse);
    expect(insufficient.reason, 'insufficient_diamonds');
    expect(insufficient.diamonds, GameMap.values[1].diamondPrice - 1);

    final bought = HeartProgression.unlockMapWithDiamonds(
      GameMap.values[1],
      100,
      <String>[GameMap.skyPastel.id],
    );
    expect(bought.ok, isTrue);
    expect(bought.diamonds, 100 - GameMap.values[1].diamondPrice);
    expect(HeartProgression.isMapUnlocked(GameMap.values[1], bought.unlockedIds), isTrue);

    // Duplicate unlock prevented cleanly
    final duplicate = HeartProgression.unlockMapWithDiamonds(
      GameMap.values[1],
      bought.diamonds,
      bought.unlockedIds,
    );
    expect(duplicate.ok, isFalse);
    expect(duplicate.reason, 'already_unlocked');
    expect(duplicate.diamonds, bought.diamonds);
  });

  test('10 Bird types and 4 Rarity tiers unlock independently with Diamonds', () {
    expect(BirdSkin.values.length, 10);
    expect(BirdSkin.skyCap.rarity, BirdRarity.common);
    expect(BirdSkin.auroraOwl.rarity, BirdRarity.rare);
    expect(BirdSkin.duneSwift.rarity, BirdRarity.epic);
    expect(BirdSkin.cosmicVoid.rarity, BirdRarity.legendary);

    expect(BirdSkin.auroraOwl.heartMagnetScale, greaterThan(1.0));
    expect(BirdSkin.emberPhoenix.maxHearts, 4);
    expect(GamePhysics.effectiveMaxHearts(BirdSkin.emberPhoenix), 4);
    expect(BirdSkin.duneSwift.hitRadiusScale, lessThan(1.0));
    expect(BirdSkin.coralDiver.gravityScale, lessThan(1.0));
    expect(BirdSkin.neonCyber.heartChargeBonusEvery, greaterThan(0));

    expect(
      HeartProgression.isBirdUnlocked(BirdSkin.skyCap, purchasedIds: const <String>[]),
      isTrue,
    );
    expect(
      HeartProgression.isBirdUnlocked(BirdSkin.auroraOwl, purchasedIds: const <String>[]),
      isFalse,
    );

    final lowFunds = HeartProgression.unlockBirdWithDiamonds(
      BirdSkin.auroraOwl.name,
      BirdSkin.auroraOwl.diamondPrice,
      BirdSkin.auroraOwl.diamondPrice - 5,
      <String>[BirdSkin.skyCap.name],
    );
    expect(lowFunds.ok, isFalse);
    expect(lowFunds.reason, 'insufficient_diamonds');

    final unlocked = HeartProgression.unlockBirdWithDiamonds(
      BirdSkin.auroraOwl.name,
      BirdSkin.auroraOwl.diamondPrice,
      300,
      <String>[BirdSkin.skyCap.name],
    );
    expect(unlocked.ok, isTrue);
    expect(unlocked.diamonds, 300 - BirdSkin.auroraOwl.diamondPrice);
    expect(
      HeartProgression.isBirdUnlocked(
        BirdSkin.auroraOwl,
        purchasedIds: unlocked.unlockedIds,
      ),
      isTrue,
    );
  });

  test('Bird Shop and Upgrades use Diamonds only and apply capability modifiers', () {
    int diamonds = 1000;
    List<String> purchased = <String>[BirdSkin.skyCap.name];
    Map<String, int> upgrades = <String, int>{};

    final royal = HeartProgression.unlockBirdWithDiamonds(
      PremiumBirdSkin.royalSovereign.name,
      PremiumBirdSkin.royalSovereign.diamondPrice,
      diamonds,
      purchased,
    );
    expect(royal.ok, isTrue);
    diamonds = royal.diamonds;
    purchased = royal.unlockedIds;

    expect(
      HeartProgression.isPremiumSkinUnlocked(
        PremiumBirdSkin.royalSovereign,
        purchased,
      ),
      isTrue,
    );

    expect(HeartProgression.birdUpgradeCost(0), 25);
    expect(HeartProgression.birdUpgradeCost(4), 210);
    expect(HeartProgression.birdUpgradeCost(5), 0);

    final upg = HeartProgression.upgradeBirdWithDiamonds(
      PremiumBirdSkin.royalSovereign.name,
      diamonds,
      upgrades,
    );
    expect(upg.ok, isTrue);
    expect(upg.newLevel, 1);
    expect(upg.diamonds, diamonds - 25);
    upgrades = upg.upgrades;

    final ActiveBirdProfile sovereignProfile = ActiveBirdProfile.resolve(
      BirdSkin.skyCap,
      PremiumBirdSkin.royalSovereign,
      0,
      upgrades[PremiumBirdSkin.royalSovereign.name] ?? 0,
    );
    expect(sovereignProfile.label, 'Royal Sovereign');
    expect(sovereignProfile.startingHearts, 2);
    expect(sovereignProfile.invulnDuration, greaterThan(1.80));
    expect(sovereignProfile.heartMagnetScale, greaterThan(1.0));
  });

  test('New obstacle kinds support breathing gaps, sky drone bounds, and 2-heart hazard damage', () {
    expect(ObstacleKind.values.length, 6);
    expect(ObstacleKind.teslaCoil.damageHearts, 2);
    expect(ObstacleKind.skyDrone.damageHearts, 2);
    expect(ObstacleKind.emeraldCylinder.damageHearts, 1);
    expect(ObstacleKind.hoverPropellerGate.damageHearts, 1);
    expect(ObstacleKind.beaconTower.damageHearts, 1);
    expect(ObstacleKind.crystalSpire.damageHearts, 1);

    final PipePair tesla = PipePair(
      x: 300,
      baseGapCenterY: 260,
      gapHeight: 170,
      kind: ObstacleKind.teslaCoil,
      hoverAmplitude: 0,
      hoverSpeed: 0,
      phase: 0,
      gapPulseAmplitude: 18,
      gapPulseSpeed: 2.6,
    );
    expect(tesla.currentGapHeight(0), closeTo(170, 0.001));
    expect(
      tesla.bottomPipeTopAt(1.0) - tesla.topPipeBottomAt(1.0),
      closeTo(tesla.currentGapHeight(1.0), 0.001),
    );
  });

  test('Lifeline Hearts grant passive mastery and Achievements/Leaderboard enforce strict rules', () {
    expect(HeartProgression.heartMasteryTier(0), 0);
    expect(HeartProgression.heartMasteryTier(10), 1);
    expect(HeartProgression.heartMasteryTier(30), 2);
    expect(HeartProgression.heartMasteryTier(75), 3);
    expect(HeartProgression.heartMasteryTier(150), 4);
    expect(HeartProgression.heartMasteryTier(300), 5);

    final ActiveBirdProfile base = ActiveBirdProfile.resolve(BirdSkin.skyCap);
    final ActiveBirdProfile boosted = ActiveBirdProfile.resolve(
      BirdSkin.skyCap,
      null,
      150,
      5,
    );
    expect(boosted.heartMasteryTier, 4);
    expect(boosted.upgradeLevel, 5);
    expect(boosted.maxHearts, greaterThan(base.maxHearts));

    final newly = HeartProgression.evaluateNewAchievements(
      const AchievementStats(
        totalPillars: 55,
        bestScore: 26,
        goldenHearts: 5,
        unlockedBirdsCount: 3,
        unlockedMapsCount: 5,
      ),
      const <String>[],
    );
    expect(newly.any((a) => a.id == 'first_flight'), isTrue);
    expect(newly.any((a) => a.id == 'level_two_pilot'), isTrue);
    expect(newly.any((a) => a.id == 'sharpshooter_25'), isTrue);
    expect(newly.any((a) => a.id == 'golden_seeker'), isTrue);

    // Leaderboard tie-breaking: Highest level -> Lowest remaining hearts -> Highest diamonds -> Achievements
    final rows = EconomyLeaderboardService.buildLeaderboard(
      level: 4,
      heartsRemaining: 0,
      diamonds: 610,
      achievementsCount: 6,
      bestScore: 42,
      totalPillars: 300,
    );
    final playerIdx = rows.indexWhere((r) => r.entry.isPlayer);
    final galeIdx = rows.indexWhere((r) => r.entry.id == 'rival_gale_striker');
    expect(playerIdx, lessThan(galeIdx)); // Same Lv 4, fewer remaining hearts (0 < 1)
  });

  test('Difficulty levels adjust pipe speed and gap size', () {
    const GameMode mode = GameMode.heartRun;
    expect(
      mode.pipeSpeedFor(DifficultyLevel.easy),
      lessThan(mode.pipeSpeedFor(DifficultyLevel.normal)),
    );
    expect(
      mode.pipeSpeedFor(DifficultyLevel.hard),
      greaterThan(mode.pipeSpeedFor(DifficultyLevel.normal)),
    );
    expect(
      mode.pipeGapFor(DifficultyLevel.easy),
      greaterThan(mode.pipeGapFor(DifficultyLevel.normal)),
    );
    expect(
      mode.pipeGapFor(DifficultyLevel.hard),
      lessThan(mode.pipeGapFor(DifficultyLevel.normal)),
    );
  });

  test('Daily Challenge assigns fixed 24h seed and ranks player runs', () {
    final DailyCourseProfile p1 =
        DailyChallengeService.getCourseProfile('2026-12-01');
    final DailyCourseProfile p2 =
        DailyChallengeService.getCourseProfile('2026-12-01');
    final DailyCourseProfile otherDay =
        DailyChallengeService.getCourseProfile('2026-12-02');

    expect(p1.seed, p2.seed);
    expect(p1.pipeSpeed, p2.pipeSpeed);
    expect(p1.pipeGap, p2.pipeGap);
    expect(p1.seed, isNot(otherDay.seed));

    final SeededRng rngA = SeededRng(p1.seed);
    final SeededRng rngB = SeededRng(p1.seed);
    expect(rngA.nextDouble(), closeTo(rngB.nextDouble(), 1e-12));
    expect(rngA.nextDouble(), closeTo(rngB.nextDouble(), 1e-12));

    final result = DailyChallengeService.recordRun(
      current: DailyChallengeStorage.empty('2026-12-01'),
      score: 25,
      heartsCollected: 2,
      skin: BirdSkin.skyCap,
      dateKey: '2026-12-01',
    );
    expect(result.isNewDailyBest, isTrue);
    expect(result.storage.bestScore, 25);
    final rows = DailyChallengeService.buildLeaderboard(result.storage);
    expect(rows.any((r) => r.isPlayerBest && r.score == 25), isTrue);

    expect(GamePhysics.maxHeartsMilestoneScore, 10);
    expect(GameMode.dailyChallenge.heartsEnabled, isTrue);
  });

  testWidgets(
      'Tap Flying Bird shows 3D Splash Screen, transitions to clean Main Screen, opens Maps & Player Home dashboard, and starts game',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FlappyBirdApp());
    await tester.pump();

    // 1. Verify 3D Animated Splash Screen displays logo title and loading bar on launch
    expect(find.text('TAP FLYING BIRD'), findsOneWidget);
    expect(find.textContaining('%'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('PLAY'), findsNothing);

    // 2. Advance clock smoothly through background initialization & transition to Main Screen
    for (int i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('TAP FLYING BIRD'), findsWidgets);
    expect(find.text('Heart Run'), findsOneWidget);
    expect(find.text('Classic'), findsOneWidget);
    expect(find.text('Speed Up'), findsOneWidget);
    expect(find.text('Daily Challenge'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('Maps'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);

    // Crowded cards & secondary shortcuts are moved out of the Main Screen into Home
    expect(find.text('Easy'), findsNothing);
    expect(find.text('Normal'), findsNothing);
    expect(find.text('Hard'), findsNothing);
    expect(find.text('Birds · Sky Cap'), findsNothing);
    expect(find.text('Leaderboard'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Daily Board'), findsNothing);

    // 3. Open Maps screen from below Play
    await tester.tap(find.text('Maps'));
    await tester.pumpAndSettle();
    expect(find.text('STAGE MAPS (100)'), findsOneWidget);
    expect(find.text('Breeze Meadow'), findsOneWidget);
    expect(find.byType(DiamondIcon), findsWidgets);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('STAGE MAPS (100)'), findsNothing);

    // 4. Open Home dashboard containing Profile, Resources, Birds, Leaderboard, and Settings
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('PLAYER HOME'), findsOneWidget);
    expect(find.text('PLAYER PROFILE'), findsOneWidget);
    expect(find.text('GAME RESOURCES'), findsOneWidget);
    expect(find.text('BIRD COLLECTION'), findsOneWidget);
    expect(find.text('LEADERBOARD & RANK MEDALS'), findsOneWidget);
    expect(find.text('SETTINGS'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('LV 1'), findsOneWidget);
    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Master Audio & Music'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);

    // Open Rank Ladder from Profile inside Home
    final Finder rankTrigger = find.textContaining('Bronze I');
    expect(rankTrigger, findsOneWidget);
    await tester.ensureVisible(rankTrigger);
    await tester.tap(rankTrigger);
    await tester.pump();
    expect(find.text('COMPETITIVE RANK LADDER'), findsOneWidget);
    expect(find.text('Grandmaster'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pump();
    expect(find.text('COMPETITIVE RANK LADDER'), findsNothing);

    // Open Leaderboard & Achievements from Home
    final Finder leaderboardBtn =
        find.text('Open Leaderboard & Achievements →');
    await tester.ensureVisible(leaderboardBtn);
    await tester.tap(leaderboardBtn);
    await tester.pump();
    expect(find.text('Leaderboard & Milestones'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pump();
    expect(find.text('Leaderboard & Milestones'), findsNothing);

    // Open Bird Collection & Shop from Home
    final Finder birdsBtn = find.text('Open Bird Collection →');
    await tester.ensureVisible(birdsBtn);
    await tester.tap(birdsBtn);
    await tester.pumpAndSettle();
    expect(find.text('BIRD UNLOCKING & GARAGE'), findsOneWidget);
    expect(find.text('ELITE BIRD SHOP'), findsOneWidget);
    expect(find.text('Royal Sovereign'), findsOneWidget);
    expect(find.byType(DiamondIcon), findsWidgets);
    expect(find.text('Sky Cap'), findsOneWidget);
    expect(find.text('Solar Ace'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('BIRD UNLOCKING & GARAGE'), findsNothing);
    expect(find.text('PLAYER HOME'), findsOneWidget);

    // Change difficulty inside Home Settings and return to Main Screen
    final Finder easyBtn = find.text('Easy');
    await tester.ensureVisible(easyBtn);
    await tester.tap(easyBtn);
    await tester.pump();

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('PLAYER HOME'), findsNothing);

    // 5. Select Daily Challenge mode & start gameplay
    await tester.tap(find.text('Daily Challenge'));
    await tester.pump();
    expect(find.text('Daily Board'), findsOneWidget);

    await tester.tapAt(const Offset(120, 200));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('TAP FLYING BIRD'), findsNothing);
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
  });

  test('22 Free Fire ranks progress via Golden Hearts with monotonically harder difficulty', () {
    expect(RankBadge.values.length, 22);
    expect(RankBadge.values.first.label, 'Bronze I');
    expect(RankBadge.values[2].label, 'Bronze III');
    expect(RankBadge.values[3].label, 'Silver I');
    expect(RankBadge.values[5].label, 'Silver III');
    expect(RankBadge.values[6].label, 'Gold I');
    expect(RankBadge.values[9].label, 'Gold IV');
    expect(RankBadge.values[10].label, 'Platinum I');
    expect(RankBadge.values[14].label, 'Platinum V');
    expect(RankBadge.values[15].label, 'Diamond I');
    expect(RankBadge.values[19].label, 'Diamond V');
    expect(RankBadge.values[20].label, 'Heroic');
    expect(RankBadge.values[21].label, 'Grandmaster');

    for (int i = 1; i < RankBadge.values.length; i++) {
      final RankBadge prev = RankBadge.values[i - 1];
      final RankBadge cur = RankBadge.values[i];
      expect(cur.requiredGoldenHearts, greaterThan(prev.requiredGoldenHearts));
      expect(cur.speedScale, greaterThan(prev.speedScale));
      expect(cur.gapDelta, lessThan(prev.gapDelta));
      expect(cur.motionScale, greaterThan(prev.motionScale));
      expect(cur.hazardChance, greaterThanOrEqualTo(prev.hazardChance));
    }

    expect(RankBadge.fromGoldenHearts(0).label, 'Bronze I');
    expect(RankBadge.fromGoldenHearts(2).label, 'Bronze II');
    expect(RankBadge.fromGoldenHearts(9).label, 'Silver I');
    expect(RankBadge.fromGoldenHearts(58).label, 'Gold IV');
    expect(RankBadge.fromGoldenHearts(148).label, 'Platinum V');
    expect(RankBadge.fromGoldenHearts(315).label, 'Diamond V');
    expect(RankBadge.fromGoldenHearts(365).label, 'Heroic');
    expect(RankBadge.fromGoldenHearts(425).label, 'Grandmaster');
    expect(RankBadge.promotedBetween(1, 2)?.label, 'Bronze II');
    expect(RankBadge.promotedBetween(424, 425)?.label, 'Grandmaster');
    expect(RankBadge.nextAfter(RankBadge.values.last), isNull);

    expect(GamePhysics.goldenHeartSpawnInterval, 4);
    expect(GamePhysics.classicGoldenHeartPillars, 40);
    expect(GamePhysics.goldenHeartMilestoneScore, 25);
    expect(GamePhysics.isGoldenHeartSpawnIndex(0), isFalse);
    expect(GamePhysics.isGoldenHeartSpawnIndex(1), isFalse);
    expect(GamePhysics.isGoldenHeartSpawnIndex(2), isFalse);
    expect(GamePhysics.isGoldenHeartSpawnIndex(3), isFalse);
    expect(GamePhysics.isGoldenHeartSpawnIndex(4), isTrue);
    expect(GamePhysics.isGoldenHeartSpawnIndex(8), isTrue);
  });

  test('Free Fire rare Diamond logic scales scarcity and difficulty with level', () {
    expect(HeartProgression.pillarsPerDiamondForLevel(1), 12);
    expect(
      HeartProgression.pillarsPerDiamondForLevel(2),
      greaterThan(HeartProgression.pillarsPerDiamondForLevel(1)),
    );
    expect(
      HeartProgression.pillarsPerDiamondForLevel(4),
      greaterThan(HeartProgression.pillarsPerDiamondForLevel(3)),
    );
    expect(
      HeartProgression.diamondDropChanceForLevel(3),
      lessThan(HeartProgression.diamondDropChanceForLevel(1)),
    );
    expect(
      HeartProgression.diamondBobAmplitudeForLevel(4),
      greaterThan(HeartProgression.diamondBobAmplitudeForLevel(1)),
    );
    expect(
      HeartProgression.diamondBobSpeedForLevel(4),
      greaterThan(HeartProgression.diamondBobSpeedForLevel(1)),
    );
    expect(
      HeartProgression.diamondCollectRadiusForLevel(4),
      lessThan(HeartProgression.diamondCollectRadiusForLevel(1)),
    );
    expect(
      HeartProgression.diamondJackpotChanceForLevel(5),
      lessThanOrEqualTo(HeartProgression.diamondJackpotChanceForLevel(1)),
    );
  });

  test('ProgressStorageService permanently restores Level 3, high score, diamonds, maps, and birds across restarts', () {
    final Directory tmpDir =
        Directory.systemTemp.createTempSync('flappy_persist_test_');
    try {
      setNativeStorageDirForTesting(tmpDir.path);
      final SoundController sfx1 = SoundController();
      final ProgressStorageService store1 = ProgressStorageService(sfx1);

      final PlayerProgressSnapshot initial = store1.load('2026-12-04');
      expect(initial.currentLevel, 1);
      expect(initial.bestScore, 0);

      // Reach Level 3 (125 pillars), earn diamonds, unlock & equip map + bird
      final PlayerProgressSnapshot afterRun = initial.copyWith(
        totalPillars: 125,
        currentLevel: 3,
        highestLevel: 3,
        bestScore: 44,
        bestDistance: 310,
        diamonds: 90,
        totalDiamondsCollected: 120,
        totalHearts: 18,
        goldenHearts: 6,
        unlockedMaps: <String>[GameMap.skyPastel.id, GameMap.values[1].id],
        purchasedBirds: <String>[BirdSkin.skyCap.name, BirdSkin.auroraOwl.name],
        selectedMap: GameMap.values[1].id,
        selectedBird: BirdSkin.auroraOwl.name,
        birdUpgrades: <String, int>{BirdSkin.auroraOwl.name: 2},
        unlockedAchievements: <String>['first_flight', 'level_two_pilot'],
        sfxEnabled: false,
      );
      store1.saveSnapshot(afterRun, immediate: true);

      // Simulate spending 25 diamonds & complete cold restart (clear in-memory cache)
      store1.saveSnapshot(
        afterRun.copyWith(diamonds: 65),
        immediate: true,
      );
      setNativeStorageDirForTesting(tmpDir.path);

      final SoundController sfx2 = SoundController();
      final ProgressStorageService store2 = ProgressStorageService(sfx2);
      final PlayerProgressSnapshot restored = store2.load('2026-12-04');

      expect(restored.currentLevel, 3);
      expect(restored.highestLevel, 3);
      expect(restored.bestScore, 44);
      expect(restored.bestDistance, 310);
      expect(restored.totalPillars, 125);
      expect(restored.diamonds, 65);
      expect(restored.totalDiamondsCollected, 120);
      expect(restored.totalHearts, 18);
      expect(restored.goldenHearts, 6);
      expect(restored.selectedMap, GameMap.values[1].id);
      expect(restored.selectedBird, BirdSkin.auroraOwl.name);
      expect(restored.unlockedMaps, contains(GameMap.values[1].id));
      expect(restored.purchasedBirds, contains(BirdSkin.auroraOwl.name));
      expect(restored.birdUpgrades[BirdSkin.auroraOwl.name], 2);
      expect(restored.unlockedAchievements, contains('level_two_pilot'));
      expect(restored.sfxEnabled, isFalse);

      // Verify distinct map, bird purchase & startup SFX enum values and toggle safety
      expect(GameSfx.values.contains(GameSfx.mapUnlock), isTrue);
      expect(GameSfx.values.contains(GameSfx.birdUnlock), isTrue);
      expect(GameSfx.values.contains(GameSfx.startup), isTrue);
      expect(sfx2.sfxEnabled, isTrue);
      sfx2.playStartupOnce();
      sfx2.playStartupOnce();
      sfx2.sfxEnabled = false;
      expect(sfx2.sfxEnabled, isFalse);

      // Verify backup file heals corrupted primary save on restart
      final File primary =
          File('${tmpDir.path}${Platform.pathSeparator}flappy_progress_kv.json');
      primary.writeAsStringSync('{corrupted_json!!!');
      setNativeStorageDirForTesting(tmpDir.path);
      final ProgressStorageService store3 =
          ProgressStorageService(SoundController());
      final PlayerProgressSnapshot recovered = store3.load('2026-12-04');
      expect(recovered.currentLevel, 3);
      expect(recovered.bestScore, 44);
      expect(recovered.diamonds, 65);
      expect(recovered.sfxEnabled, isFalse);
    } finally {
      setNativeStorageDirForTesting(null);
      if (tmpDir.existsSync()) {
        tmpDir.deleteSync(recursive: true);
      }
    }
  });

  test('Rank-based medal assignment maps 1st..6th+ dynamically without duplicates or Diamond confusion', () {
    expect(MedalTierConfig.fromLeaderboardRank(1), MedalTier.platinum);
    expect(MedalTierConfig.fromLeaderboardRank(2), MedalTier.diamond);
    expect(MedalTierConfig.fromLeaderboardRank(3), MedalTier.gold);
    expect(MedalTierConfig.fromLeaderboardRank(4), MedalTier.silver);
    expect(MedalTierConfig.fromLeaderboardRank(5), MedalTier.bronze);
    expect(MedalTierConfig.fromLeaderboardRank(6), MedalTier.none);
    expect(MedalTierConfig.fromLeaderboardRank(9), MedalTier.none);

    expect(MedalTier.platinum.label, 'Platinum');
    expect(MedalTier.diamond.label, 'Diamond');
    expect(MedalTier.gold.label, 'Gold');
    expect(MedalTier.silver.label, 'Silver');
    expect(MedalTier.bronze.label, 'Bronze');
    expect(MedalTier.none.label, 'No Medal');

    // High Diamond balance at Level 1 still places 6th+ -> No Medal
    final richLowRows = EconomyLeaderboardService.buildLeaderboard(
      level: 1,
      heartsRemaining: 0,
      diamonds: 50000,
      achievementsCount: 0,
      bestScore: 5,
      totalPillars: 10,
    );
    final richLowPlayer = richLowRows.firstWhere((r) => r.entry.isPlayer);
    expect(richLowPlayer.rank, greaterThanOrEqualTo(6));
    expect(richLowPlayer.medal, MedalTier.none);
    expect(richLowPlayer.medalName, 'No Medal');

    // Top 5 medals are strictly unique and ordered Platinum..Bronze
    expect(richLowRows[0].medal, MedalTier.platinum);
    expect(richLowRows[1].medal, MedalTier.diamond);
    expect(richLowRows[2].medal, MedalTier.gold);
    expect(richLowRows[3].medal, MedalTier.silver);
    expect(richLowRows[4].medal, MedalTier.bronze);
    expect(richLowRows[5].medal, MedalTier.none);

    // 3rd place -> Gold
    final thirdRows = EconomyLeaderboardService.buildLeaderboard(
      level: 4,
      heartsRemaining: 0,
      diamonds: 700,
      achievementsCount: 5,
      bestScore: 40,
      totalPillars: 300,
    );
    final atThird = thirdRows.firstWhere((r) => r.entry.isPlayer);
    expect(atThird.rank, 3);
    expect(atThird.medal, MedalTier.gold);

    // Climb from 3rd to 1st -> Platinum, and former 1st drops to 2nd -> Diamond
    final firstRows = EconomyLeaderboardService.buildLeaderboard(
      level: 8,
      heartsRemaining: 0,
      diamonds: 700,
      achievementsCount: 5,
      bestScore: 70,
      totalPillars: 850,
    );
    final atFirst = firstRows.firstWhere((r) => r.entry.isPlayer);
    expect(atFirst.rank, 1);
    expect(atFirst.medal, MedalTier.platinum);
    expect(firstRows[1].entry.id, 'rival_sky_monarch');
    expect(firstRows[1].medal, MedalTier.diamond);
  });
}


