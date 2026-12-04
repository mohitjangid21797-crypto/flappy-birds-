import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flappy_birds_game/game/daily_challenge.dart';
import 'package:flappy_birds_game/game/game_config.dart';
import 'package:flappy_birds_game/game/game_state.dart';
import 'package:flappy_birds_game/main.dart';

void main() {
  test('Heart collection uses Hill Climb progression, 25-pillar spawn scaling, and 100 map unlocks', () {
    // Hill Climb-style escalating rank progression
    expect(HeartProgression.levelFromTotalHearts(0), 1);
    expect(HeartProgression.levelFromTotalHearts(1), 2);
    expect(HeartProgression.levelFromTotalHearts(3), 3);
    expect(HeartProgression.levelFromTotalHearts(7), 4);
    expect(HeartProgression.levelFromTotalHearts(14), 5);
    expect(HeartProgression.levelFromTotalHearts(25), 6);
    expect(HeartProgression.levelFromTotalHearts(100), greaterThan(8));

    // Initially 25 pillars for 1 heart, then sharply harder at higher levels
    expect(HeartProgression.pillarsPerHeartForLevel(1), 25);
    expect(
      HeartProgression.pillarsPerHeartForLevel(2),
      greaterThan(HeartProgression.pillarsPerHeartForLevel(1)),
    );
    expect(
      HeartProgression.pillarsPerHeartForLevel(5),
      greaterThan(HeartProgression.pillarsPerHeartForLevel(3)),
    );
    expect(
      HeartProgression.heartBobAmplitudeForLevel(4),
      greaterThan(HeartProgression.heartBobAmplitudeForLevel(1)),
    );
    expect(
      HeartProgression.heartBobSpeedForLevel(4),
      greaterThan(HeartProgression.heartBobSpeedForLevel(1)),
    );
    expect(
      HeartProgression.heartCollectRadiusForLevel(4),
      lessThan(HeartProgression.heartCollectRadiusForLevel(1)),
    );

    // 100 maps across 10 biomes with escalating heart thresholds starting at 100 for stage 2
    expect(GameMap.values.length, 100);
    expect(GameMap.values.first.stageNumber, 1);
    expect(GameMap.values.first.requiredHearts, 0);
    expect(GameMap.values[1].stageNumber, 2);
    expect(GameMap.values[1].label, 'Breeze Meadow');
    expect(GameMap.values[1].requiredHearts, 100);
    expect(GameMap.values.last.stageNumber, 100);
    expect(GameMap.values.last.label, 'Omega Singularity');
    expect(GameMap.byId('skyPastel'), GameMap.skyPastel);
    expect(GameMap.byId('map_100'), GameMap.values.last);

    for (int i = 1; i < GameMap.values.length; i++) {
      expect(
        GameMap.values[i].requiredHearts,
        greaterThan(GameMap.values[i - 1].requiredHearts),
      );
    }

    expect(HeartProgression.isMapUnlocked(GameMap.skyPastel, 0), isTrue);
    expect(HeartProgression.isMapUnlocked(GameMap.values[1], 99), isFalse);
    expect(HeartProgression.isMapUnlocked(GameMap.values[1], 100), isTrue);
    expect(
      HeartProgression.mapUnlockedBetween(99, 100),
      GameMap.values[1],
    );
  });

  test('10 Bird types expose distinct capabilities, unlocks, and home-turf matches', () {
    expect(BirdSkin.values.length, 10);

    expect(BirdSkin.auroraOwl.heartMagnetScale, greaterThan(1.0));
    expect(BirdSkin.emberPhoenix.maxHearts, 4);
    expect(GamePhysics.effectiveMaxHearts(BirdSkin.emberPhoenix), 4);
    expect(BirdSkin.duneSwift.hitRadiusScale, lessThan(1.0));
    expect(BirdSkin.coralDiver.gravityScale, lessThan(1.0));
    expect(BirdSkin.neonCyber.heartChargeBonusEvery, greaterThan(0));

    expect(
      HeartProgression.isHomeTurfMatch(BirdSkin.skyCap, GameMap.skyPastel),
      isTrue,
    );
    expect(
      HeartProgression.isHomeTurfMatch(BirdSkin.solarAce, GameMap.sunsetCanyon),
      isTrue,
    );
    expect(
      HeartProgression.isHomeTurfMatch(BirdSkin.cosmicVoid, GameMap.values.last),
      isTrue,
    );
    expect(
      HeartProgression.isBirdUnlocked(BirdSkin.skyCap, 0),
      isTrue,
    );
    expect(
      HeartProgression.isBirdUnlocked(BirdSkin.auroraOwl, 149),
      isFalse,
    );
    expect(
      HeartProgression.birdUnlockedBetween(149, 150),
      BirdSkin.auroraOwl,
    );
  });

  test('Bird Shop wallet spends hearts without lowering level or map unlocks and applies modifiers', () {
    const int lifetimeHearts = 120;
    int spent = 0;
    final List<String> purchased = <String>[];

    expect(HeartProgression.availableHearts(lifetimeHearts, spent), 120);
    expect(HeartProgression.canAfford(lifetimeHearts, spent, 25), isTrue);

    // Purchase Royal Sovereign (25 ♥) and Aurora Owl early (85 ♥)
    spent += PremiumBirdSkin.royalSovereign.shopPrice;
    purchased.add(PremiumBirdSkin.royalSovereign.name);
    spent += BirdSkin.auroraOwl.shopPrice;
    purchased.add(BirdSkin.auroraOwl.name);

    expect(HeartProgression.availableHearts(lifetimeHearts, spent), 10);
    expect(
      HeartProgression.isPremiumSkinUnlocked(
        PremiumBirdSkin.royalSovereign,
        purchased,
      ),
      isTrue,
    );
    expect(
      HeartProgression.isBirdUnlocked(
        BirdSkin.auroraOwl,
        lifetimeHearts,
        purchasedIds: purchased,
      ),
      isTrue,
    );
    // Lifetime hearts stay intact so player level and Stage 2 map unlock remain unchanged
    expect(
      HeartProgression.levelFromTotalHearts(lifetimeHearts),
      greaterThan(8),
    );
    expect(
      HeartProgression.isMapUnlocked(GameMap.values[1], lifetimeHearts),
      isTrue,
    );

    final ActiveBirdProfile sovereignProfile = ActiveBirdProfile.resolve(
      BirdSkin.skyCap,
      PremiumBirdSkin.royalSovereign,
    );
    expect(sovereignProfile.label, 'Royal Sovereign');
    expect(sovereignProfile.startingHearts, 2);
    expect(sovereignProfile.invulnDuration, closeTo(1.80, 0.001));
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

  test('Hearts increase bird capabilities via Heart Mastery and per-bird upgrades', () {
    expect(HeartProgression.heartMasteryTier(0), 0);
    expect(HeartProgression.heartMasteryTier(10), 1);
    expect(HeartProgression.heartMasteryTier(30), 2);
    expect(HeartProgression.heartMasteryTier(75), 3);
    expect(HeartProgression.heartMasteryTier(150), 4);
    expect(HeartProgression.heartMasteryTier(300), 5);
    expect(HeartProgression.birdUpgradeCost(0), 10);
    expect(HeartProgression.birdUpgradeCost(4), 80);
    expect(HeartProgression.birdUpgradeCost(5), isNull);

    final ActiveBirdProfile base = ActiveBirdProfile.resolve(BirdSkin.skyCap);
    final ActiveBirdProfile boosted = ActiveBirdProfile.resolve(
      BirdSkin.skyCap,
      null,
      150, // mastery tier 4
      5, // max upgrade level 5
    );
    expect(boosted.heartMasteryTier, 4);
    expect(boosted.upgradeLevel, 5);
    expect(boosted.maxHearts, greaterThan(base.maxHearts));
    expect(boosted.startingHearts, greaterThan(base.startingHearts));
    expect(boosted.invulnDuration, greaterThan(base.invulnDuration));
    expect(boosted.heartMagnetScale, greaterThan(base.heartMagnetScale));
    expect(boosted.gravityScale, lessThan(base.gravityScale));
    expect(boosted.flapScale, greaterThan(base.flapScale));
    expect(boosted.speedScale, greaterThan(base.speedScale));
    expect(boosted.hitRadiusScale, lessThan(base.hitRadiusScale));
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
      'Tap Flying Bird opens Bird Garage & 100 Maps screens, supports Daily Challenge, and starts game',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FlappyBirdApp());
    await tester.pump();

    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('TAP FLYING BIRD'), findsWidgets);
    expect(find.text('Heart Run'), findsOneWidget);
    expect(find.text('Classic'), findsOneWidget);
    expect(find.text('Speed Up'), findsOneWidget);
    expect(find.text('Daily Challenge'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Birds · Sky Cap'), findsOneWidget);
    expect(find.text('Maps · Sunny Sky'), findsOneWidget);
    expect(find.text('Daily Board'), findsNothing);

    await tester.tap(find.text('Birds · Sky Cap'));
    await tester.pumpAndSettle();
    expect(find.text('BIRD GARAGE'), findsOneWidget);
    expect(find.text('BIRD SHOP'), findsOneWidget);
    expect(find.text('Royal Sovereign'), findsOneWidget);
    expect(find.text('25 ♥'), findsOneWidget);
    expect(find.text('Sky Cap'), findsOneWidget);
    expect(find.text('Solar Ace'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('BIRD GARAGE'), findsNothing);

    await tester.tap(find.text('Maps · Sunny Sky'));
    await tester.pumpAndSettle();
    expect(find.text('STAGE MAPS (100)'), findsOneWidget);
    expect(find.text('Breeze Meadow'), findsOneWidget);
    expect(find.text('100 ♥'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('STAGE MAPS (100)'), findsNothing);

    await tester.tap(find.text('Daily Challenge'));
    await tester.pump();
    expect(find.text('Daily Board'), findsOneWidget);

    expect(find.text('Bronze I'), findsOneWidget);
    expect(find.text('Ranks'), findsOneWidget);
    await tester.tap(find.text('Ranks'));
    await tester.pump();
    expect(find.text('COMPETITIVE RANK LADDER'), findsOneWidget);
    expect(find.text('Grandmaster'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pump();
    expect(find.text('COMPETITIVE RANK LADDER'), findsNothing);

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
}


