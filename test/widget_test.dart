import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flappy_birds_game/game/game_config.dart';
import 'package:flappy_birds_game/game/game_state.dart';
import 'package:flappy_birds_game/main.dart';

void main() {
  test('Heart collection increases level and unlocks maps progressively', () {
    expect(HeartProgression.levelFromTotalHearts(0), 1);
    expect(HeartProgression.isMapUnlocked(GameMap.skyPastel, 1), isTrue);
    expect(HeartProgression.isMapUnlocked(GameMap.sunsetCanyon, 1), isFalse);

    expect(HeartProgression.levelFromTotalHearts(3), 2);
    expect(HeartProgression.isMapUnlocked(GameMap.sunsetCanyon, 2), isTrue);
    expect(HeartProgression.isMapUnlocked(GameMap.emeraldForest, 2), isFalse);

    expect(HeartProgression.levelFromTotalHearts(7), 3);
    expect(HeartProgression.isMapUnlocked(GameMap.emeraldForest, 3), isTrue);

    expect(HeartProgression.levelFromTotalHearts(12), 4);
    expect(HeartProgression.isMapUnlocked(GameMap.midnightAurora, 4), isTrue);

    expect(HeartProgression.levelFromTotalHearts(18), 5);
    expect(HeartProgression.isMapUnlocked(GameMap.volcanicEmber, 5), isTrue);
  });

  test('New obstacle kinds support breathing gaps and sky drone bounds', () {
    expect(ObstacleKind.values.length, 6);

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

  testWidgets(
      '2130 Group 3D Flappy Bird works offline without Daily Board, shows maps, and starts game',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FlappyBirdApp());
    await tester.pump();

    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('TAP FLYING BIRD'), findsWidgets);
    expect(find.text('Heart Run'), findsOneWidget);
    expect(find.text('Classic'), findsOneWidget);
    expect(find.text('Speed Up'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Sunny Sky'), findsOneWidget);
    expect(find.text('Sunset Canyon'), findsOneWidget);
    expect(find.text('Daily Board'), findsNothing);
    expect(find.text('Daily Challenge'), findsNothing);

    await tester.tapAt(const Offset(120, 200));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('TAP FLYING BIRD'), findsNothing);
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
  });
}

