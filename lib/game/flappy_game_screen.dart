import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'birds_screen.dart';
import 'daily_challenge.dart';
import 'diamond_icon.dart';
import 'game_config.dart';
import 'game_state.dart';
import 'maps_screen.dart';
import 'pixel_sprites.dart';
import 'progress_storage.dart';
import 'sfx.dart';
import 'splash_screen.dart';

class FlappyGameScreen extends StatefulWidget {
  const FlappyGameScreen({
    super.key,
    this.bootPayload,
  });

  final SplashBootPayload? bootPayload;

  @override
  State<FlappyGameScreen> createState() => _FlappyGameScreenState();
}

class _FlappyGameScreenState extends State<FlappyGameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  final FocusNode _focusNode = FocusNode();
  late final SoundController _sfx =
      widget.bootPayload?.sfx ?? SoundController();
  late final ProgressStorageService _progressStorage =
      widget.bootPayload?.progressStorage ?? ProgressStorageService(_sfx);
  final math.Random _rng = math.Random();

  Duration? _lastTick;
  double _elapsedTime = 0.0;
  double _worldScroll = 0.0;

  GamePhase _phase = GamePhase.ready;

  GameMode? _selectedMode;
  GameMode get _mode => _selectedMode ?? GameMode.heartRun;
  set _mode(GameMode value) => _selectedMode = value;

  BirdSkin? _selectedSkin;
  BirdSkin get _birdSkin => _selectedSkin ?? BirdSkin.skyCap;
  set _birdSkin(BirdSkin value) => _selectedSkin = value;

  PremiumBirdSkin? _selectedPremiumSkin;
  int _diamonds = 0;
  int _totalDiamondsCollected = 0;
  int _totalPillars = 0;
  int _currentLevel = 1;
  int _highestLevel = 1;
  int _bestDistance = 0;
  int _distanceMeters = 0;
  double _runDistanceOffset = 0.0;
  int _pillarsClearedRun = 0;
  int _diamondsEarnedRun = 0;
  int _lastHeartsRemaining = 1;
  List<String> _purchasedBirds = <String>[BirdSkin.skyCap.name];
  List<String> _unlockedMaps = <String>[GameMap.skyPastel.id];
  List<String> _unlockedAchievements = <String>[];
  Map<String, int> _birdUpgrades = <String, int>{};

  String get _activeBirdKey => _selectedPremiumSkin?.name ?? _birdSkin.name;

  int get _currentBirdUpgradeLevel =>
      HeartProgression.birdUpgradeLevelFor(_activeBirdKey, _birdUpgrades);

  ActiveBirdProfile get _activeBirdProfile => ActiveBirdProfile.resolve(
        _birdSkin,
        _selectedPremiumSkin,
        _totalHeartsCollected,
        _currentBirdUpgradeLevel,
      );

  GameMap? _selectedMapVal;
  GameMap get _selectedMap => _selectedMapVal ?? GameMap.skyPastel;
  set _selectedMap(GameMap value) => _selectedMapVal = value;

  DifficultyLevel? _selectedDifficultyVal;
  DifficultyLevel get _difficulty =>
      _selectedDifficultyVal ?? DifficultyLevel.normal;
  set _difficulty(DifficultyLevel value) => _selectedDifficultyVal = value;

  Size _viewport = const Size(800, 600);
  double _birdY = 240.0;
  double _birdVelocity = 0.0;
  double _birdAngle = 0.0;

  double? _wingPhaseVal;
  double get _wingPhase => _wingPhaseVal ?? 0.0;
  set _wingPhase(double value) => _wingPhaseVal = value;

  double? _flapSquashVal;
  double get _flapSquash => _flapSquashVal ?? 0.0;
  set _flapSquash(double value) => _flapSquashVal = value;

  double? _hatBounceVal;
  double get _hatBounce => _hatBounceVal ?? 0.0;
  set _hatBounce(double value) => _hatBounceVal = value;

  double? _scorePopVal;
  double get _scorePop => _scorePopVal ?? 0.0;
  set _scorePop(double value) => _scorePopVal = value;

  int _score = 0;
  int _bestScore = 0;
  int _totalHeartsCollected = 0;
  int _goldenHearts = 0;
  int _goldenHeartsEarnedRun = 0;
  int _heartSpawnsCount = 0;

  int get _playerLevel => math.max(
        _currentLevel,
        HeartProgression.levelFromTotalPillars(_totalPillars),
      );

  RankBadge get _currentRankBadge => RankBadge.fromGoldenHearts(_goldenHearts);

  static const double _rankShowcaseDuration = 3.6;

  double _levelBannerTimer = 0.0;
  int _bannerLevel = 1;
  String? _bannerAchievementText;
  double _rankBannerTimer = 0.0;
  RankBadge? _bannerRank;
  RankBadge? _bannerPrevRank;
  RankBadge? _runUnlockedRank;
  double _maxHeartsBannerTimer = 0.0;
  int _bannerMilestoneScore = 0;
  List<AchievementDef> _runUnlockedAchievements = <AchievementDef>[];

  int? _heartsRemainingVal;
  int get _heartsRemaining => _heartsRemainingVal ?? 1;
  set _heartsRemaining(int value) => _heartsRemainingVal = value;

  int? _heartsCollectedVal;
  int get _heartsCollected => _heartsCollectedVal ?? 0;
  set _heartsCollected(int value) => _heartsCollectedVal = value;

  int _pillarsSinceLastHeart = 0;
  int _pillarsSinceLastDiamond = 0;
  int _diamondSpawnsCount = 0;

  int? _pipesSpawnedVal;
  int get _pipesSpawnedCount => _pipesSpawnedVal ?? 0;
  set _pipesSpawnedCount(int value) => _pipesSpawnedVal = value;

  bool _isNewBest = false;
  bool _isNewDailyBest = false;
  bool _showDailyBoard = false;
  bool _showRankLadder = false;
  bool _showLeaderboardModal = false;
  bool _showSettingsModal = false;
  int _leaderboardTab = 0;

  DailyChallengeStorage? _dailyStorageVal;
  DailyChallengeStorage get _dailyStorage =>
      _dailyStorageVal ??= DailyChallengeStorage.empty(
        DailyChallengeService.getDailyDateKey(),
      );
  set _dailyStorage(DailyChallengeStorage value) => _dailyStorageVal = value;

  SeededRng? _dailyRngVal;
  SeededRng get _dailyRng =>
      _dailyRngVal ??= SeededRng(DailyChallengeService.getCourseProfile().seed);
  set _dailyRng(SeededRng value) => _dailyRngVal = value;

  double? _invulnTimerVal;
  double get _invulnTimer => _invulnTimerVal ?? 0.0;
  set _invulnTimer(double value) => _invulnTimerVal = value;

  double _gameOverCooldown = 0.0;
  double _flashAlpha = 0.0;
  double _shakeTimer = 0.0;
  Offset _shakeOffset = Offset.zero;

  final List<PipePair> _pipes = [];
  List<HeartPickup>? _heartsList;
  List<HeartPickup> get _hearts => _heartsList ??= <HeartPickup>[];

  List<DiamondPickup>? _diamondPickupsList;
  List<DiamondPickup> get _diamondPickups =>
      _diamondPickupsList ??= <DiamondPickup>[];

  List<SkyCloud>? _cloudsList;
  List<SkyCloud> get _clouds => _cloudsList ??= _createDefaultClouds();

  final List<FlapParticle> _particles = [];
  List<FloatingFeedback>? _feedbacksList;
  List<FloatingFeedback> get _feedbacks =>
      _feedbacksList ??= <FloatingFeedback>[];

  double? _lastGapY;

  double? _trailEmitAccumVal;
  double get _trailEmitAccum => _trailEmitAccumVal ?? 0.0;
  set _trailEmitAccum(double value) => _trailEmitAccumVal = value;
  double _bokehAlpha = 0.0;

  PlayerProgressSnapshot _buildProgressSnapshot() {
    final int resolvedLv = _playerLevel;
    return PlayerProgressSnapshot(
      version: PlayerProgressSnapshot.saveVersion,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
      currentLevel: resolvedLv,
      highestLevel: math.max(_highestLevel, resolvedLv),
      bestScore: _bestScore,
      bestDistance: _bestDistance,
      totalPillars: _totalPillars,
      totalDiamondsCollected: _totalDiamondsCollected,
      diamonds: _diamonds,
      totalHearts: _totalHeartsCollected,
      goldenHearts: _goldenHearts,
      lastHeartsRemaining: _lastHeartsRemaining,
      unlockedMaps: _unlockedMaps,
      purchasedBirds: _purchasedBirds,
      birdUpgrades: _birdUpgrades,
      selectedMap: _selectedMap.id,
      selectedBird: _birdSkin.name,
      selectedPremiumBird: _selectedPremiumSkin?.name,
      unlockedAchievements: _unlockedAchievements,
      difficulty: _difficulty.name,
      mode: _mode.name,
      muted: _sfx.muted,
      sfxEnabled: _sfx.sfxEnabled,
      dailyStorage: _dailyStorage,
    );
  }

  void _persistProgress({bool immediate = true}) {
    final PlayerProgressSnapshot saved = _progressStorage.saveSnapshot(
      _buildProgressSnapshot(),
      immediate: immediate,
    );
    _currentLevel = saved.currentLevel;
    _highestLevel = saved.highestLevel;
    _bestScore = saved.bestScore;
    _bestDistance = saved.bestDistance;
    _totalPillars = saved.totalPillars;
    _totalDiamondsCollected = saved.totalDiamondsCollected;
    _totalHeartsCollected = saved.totalHearts;
    _goldenHearts = saved.goldenHearts;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final SplashBootPayload? boot = widget.bootPayload;
    final String todayKey =
        boot?.dailyDateKey ?? DailyChallengeService.getDailyDateKey();
    final PlayerProgressSnapshot snap =
        boot?.snapshot ?? _progressStorage.load(todayKey);

    _bestScore = snap.bestScore;
    _bestDistance = snap.bestDistance;
    _totalPillars = snap.totalPillars;
    _currentLevel = snap.currentLevel;
    _highestLevel = snap.highestLevel;
    _diamonds = snap.diamonds;
    _totalDiamondsCollected = snap.totalDiamondsCollected;
    _totalHeartsCollected = snap.totalHearts;
    _goldenHearts = snap.goldenHearts;
    _lastHeartsRemaining = snap.lastHeartsRemaining;
    _unlockedMaps = List<String>.from(snap.unlockedMaps);
    _purchasedBirds = List<String>.from(snap.purchasedBirds);
    _birdUpgrades = Map<String, int>.from(snap.birdUpgrades);
    _unlockedAchievements = List<String>.from(snap.unlockedAchievements);

    final GameMap? restoredMap = GameMap.byId(snap.selectedMap);
    if (restoredMap != null) {
      _selectedMap = restoredMap;
    }

    for (final BirdSkin b in BirdSkin.values) {
      if (b.name == snap.selectedBird) {
        _birdSkin = b;
        break;
      }
    }

    if (snap.selectedPremiumBird != null &&
        snap.selectedPremiumBird!.isNotEmpty) {
      for (final PremiumBirdSkin p in PremiumBirdSkin.values) {
        if (p.name == snap.selectedPremiumBird) {
          _selectedPremiumSkin = p;
          break;
        }
      }
    }

    for (final DifficultyLevel d in DifficultyLevel.values) {
      if (d.name == snap.difficulty) {
        _difficulty = d;
        break;
      }
    }

    for (final GameMode m in GameMode.values) {
      if (m.name == snap.mode) {
        _mode = m;
        break;
      }
    }

    _sfx.muted = snap.muted;
    _sfx.sfxEnabled = snap.sfxEnabled;
    _dailyStorage = snap.dailyStorage;
    _heartsRemaining =
        _mode.heartsEnabled ? _activeBirdProfile.startingHearts : 0;

    _sfx.setSkinPitch(_activeBirdProfile.pitchScale);
    _dailyRng = SeededRng(DailyChallengeService.getCourseProfile(todayKey).seed);
    _sfx.init();
    _cloudsList = _createDefaultClouds();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _sfx.setPaused(_phase == GamePhase.paused);
    } else {
      _sfx.setPaused(true);
      _persistProgress(immediate: true);
      _progressStorage.flush();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _persistProgress(immediate: true);
    _progressStorage.flush();
    _sfx.dispose();
    _ticker.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<SkyCloud> _createDefaultClouds() {
    return [
      SkyCloud(x: 160, y: 110, scale: 1.05, speedFactor: 0.14),
      SkyCloud(x: 470, y: 82, scale: 0.85, speedFactor: 0.10),
      SkyCloud(x: 780, y: 132, scale: 1.15, speedFactor: 0.16),
    ];
  }

  double get _groundTop =>
      math.max(220.0, _viewport.height - GamePhysics.groundHeight);

  double get _birdX => (_viewport.width * 0.26).clamp(84.0, 220.0);

  DailyCourseProfile get _dailyCourse =>
      DailyChallengeService.getCourseProfile(_dailyStorage.dateKey);

  bool get _isHomeMatch =>
      HeartProgression.isHomeTurfMatch(_birdSkin, _selectedMap);

  double get _effectiveGravity =>
      GamePhysics.gravity *
      _activeBirdProfile.gravityScale *
      (_mode == GameMode.dailyChallenge ? 1.0 : _selectedMap.gravityScale);

  double get _effectiveHitRadius =>
      GamePhysics.birdHitRadius * _activeBirdProfile.hitRadiusScale;

  int get _effectiveMaxHearts =>
      GamePhysics.effectiveMaxHeartsForProfile(_activeBirdProfile);

  double get _baseSpeed => _mode == GameMode.dailyChallenge
      ? _dailyCourse.pipeSpeed
      : _mode.pipeSpeedFor(_difficulty) *
          _activeBirdProfile.speedScale *
          _selectedMap.speedScale *
          _currentRankBadge.speedScale;

  double get _pipeSpacing => _mode == GameMode.dailyChallenge
      ? _dailyCourse.pipeSpacing
      : _mode.pipeSpacing;

  double get _currentSpeed {
    if (!_mode.accelerates) return _baseSpeed;
    return _baseSpeed + math.min(120.0, _score * 4.0);
  }

  double get _speedMultiplier => _currentSpeed / _baseSpeed;

  void _onTick(Duration elapsed) {
    final Duration? prev = _lastTick;
    _lastTick = elapsed;
    if (prev == null) return;

    final double rawDt = (elapsed - prev).inMicroseconds / 1000000.0;
    final double dt = rawDt.clamp(0.0, 0.033);

    setState(() {
      _update(dt);
    });
  }

  void _update(double dt) {
    if (_phase == GamePhase.paused) return;

    _elapsedTime += dt;
    final double targetBokeh = _phase == GamePhase.playing ? 1.0 : 0.0;
    _bokehAlpha += (targetBokeh - _bokehAlpha) * math.min(1.0, dt * 2.6);

    if (_invulnTimer > 0) {
      _invulnTimer = math.max(0.0, _invulnTimer - dt);
    }

    if (_flapSquash > 0) {
      _flapSquash = math.max(0.0, _flapSquash - dt * 5.2);
    }

    if (_hatBounce > 0) {
      _hatBounce = math.max(0.0, _hatBounce - dt * 4.0);
    }

    if (_scorePop > 0) {
      _scorePop = math.max(0.0, _scorePop - dt * 4.5);
    }

    if (_levelBannerTimer > 0) {
      _levelBannerTimer = math.max(0.0, _levelBannerTimer - dt);
    }

    if (_rankBannerTimer > 0) {
      _rankBannerTimer = math.max(0.0, _rankBannerTimer - dt);
    }

    if (_maxHeartsBannerTimer > 0) {
      _maxHeartsBannerTimer = math.max(0.0, _maxHeartsBannerTimer - dt);
    }

    if (_flashAlpha > 0) {
      _flashAlpha = math.max(0.0, _flashAlpha - dt * 5.0);
    }

    if (_shakeTimer > 0) {
      _shakeTimer = math.max(0.0, _shakeTimer - dt);
      final double mag = (_shakeTimer / 0.22) * 7.0;
      _shakeOffset = Offset(
        (_rng.nextDouble() * 2 - 1) * mag,
        (_rng.nextDouble() * 2 - 1) * mag,
      );
    } else {
      _shakeOffset = Offset.zero;
    }

    for (int i = _particles.length - 1; i >= 0; i--) {
      final FlapParticle p = _particles[i];
      p.life -= dt;
      if (p.life <= 0) {
        _particles.removeAt(i);
        continue;
      }
      if (p.drag > 0) {
        final double damp = math.exp(-p.drag * dt);
        p.vx *= damp;
        p.vy *= damp;
      }
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += p.gravity * dt;
      if (p.spin != 0) {
        p.rotation += p.spin * dt;
      }
    }
    if (_particles.length > 200) {
      _particles.removeRange(0, _particles.length - 200);
    }

    for (int i = _feedbacks.length - 1; i >= 0; i--) {
      final FloatingFeedback fb = _feedbacks[i];
      fb.life -= dt;
      if (fb.life <= 0) {
        _feedbacks.removeAt(i);
        continue;
      }
      fb.y -= 42.0 * dt;
    }

    if (_phase == GamePhase.ready) {
      final double idleSpeed = _baseSpeed * 0.52;
      _worldScroll += idleSpeed * dt;
      _updateClouds(idleSpeed, dt);
      _birdY = _groundTop * 0.40 + math.sin(_elapsedTime * 5.0) * 9.0;
      _birdAngle = math.cos(_elapsedTime * 5.0) * 0.06;
      _wingPhase += dt * 11.0;
      return;
    }

    if (_phase == GamePhase.playing) {
      final double speed = _currentSpeed;
      _worldScroll += speed * dt;
      _distanceMeters = HeartProgression.distanceMetersFromScroll(
        _worldScroll - _runDistanceOffset,
      );
      if (_distanceMeters > _bestDistance) {
        _bestDistance = _distanceMeters;
        _persistProgress(immediate: false);
      }
      _updateClouds(speed, dt);
      _wingPhase += dt * (_birdVelocity < 0 ? 22.0 : 12.0);

      final double prevY = _birdY;
      _birdVelocity = math.min(
        GamePhysics.maxFallSpeed,
        _birdVelocity + _effectiveGravity * dt,
      );
      _birdY += _birdVelocity * dt;

      final double minY = _effectiveHitRadius + 6.0;
      if (_birdY < minY) {
        _birdY = minY;
        if (_birdVelocity < 0) {
          _birdVelocity = 0;
        }
      }

      // Persistent fading slipstream trail whenever the bird changes altitude
      final double altitudeChange = (_birdY - prevY).abs();
      final double verticalSpeed = _birdVelocity.abs();
      if (altitudeChange > 0.2 || verticalSpeed > 32.0) {
        final double emitRate = 24.0 + math.min(36.0, verticalSpeed * 0.085);
        _trailEmitAccum += dt * emitRate;
        final bool climbing = _birdVelocity < 0;
        while (_trailEmitAccum >= 1.0) {
          _trailEmitAccum -= 1.0;
          final double life = climbing
              ? 0.56 + _rng.nextDouble() * 0.16
              : 0.46 + _rng.nextDouble() * 0.14;
          final double tailOffsetX = -17.0 + (_rng.nextDouble() * 4.0 - 2.0);
          final double tailOffsetY =
              (climbing ? 4.0 : -1.0) + (_rng.nextDouble() * 6.0 - 3.0);
          _particles.add(
            FlapParticle(
              x: _birdX + tailOffsetX,
              y: _birdY + tailOffsetY,
              vx: -speed * (0.88 + _rng.nextDouble() * 0.14),
              vy: -_birdVelocity * 0.06 + (_rng.nextDouble() * 24.0 - 12.0),
              size: (climbing ? 5.2 : 4.2) +
                  math.min(2.8, verticalSpeed * 0.004) +
                  _rng.nextDouble() * 1.6,
              life: life,
              maxLife: life,
              color: climbing
                  ? (_rng.nextDouble() < 0.55
                      ? Colors.white.withValues(alpha: 0.9)
                      : _activeBirdProfile.primaryLight)
                  : (_rng.nextDouble() < 0.65
                      ? _activeBirdProfile.primaryLight
                      : Colors.white.withValues(alpha: 0.82)),
              kind: ParticleKind.trail,
              gravity: climbing ? 22.0 : -10.0,
              drag: 0.9,
            ),
          );

          if (verticalSpeed > 260.0 && _rng.nextDouble() < 0.24) {
            final double fLife = 0.5 + _rng.nextDouble() * 0.18;
            _particles.add(
              FlapParticle(
                x: _birdX - 18.0,
                y: _birdY + (_rng.nextDouble() * 8.0 - 4.0),
                vx: -speed * (0.76 + _rng.nextDouble() * 0.18),
                vy: -_birdVelocity * 0.1 + (_rng.nextDouble() * 34.0 - 17.0),
                size: 3.6 + _rng.nextDouble() * 1.8,
                life: fLife,
                maxLife: fLife,
                color: _activeBirdProfile.primaryMid,
                kind: ParticleKind.feather,
                gravity: 40.0,
                drag: 1.0,
                rotation: _rng.nextDouble() * math.pi * 2,
                spin: (_rng.nextDouble() - 0.5) * 8.0,
              ),
            );
          }
        }
      }

      if (_birdVelocity < 90) {
        _birdAngle = (_birdAngle - dt * 6.5).clamp(-0.42, 1.32);
      } else {
        final double fallRatio =
            ((_birdVelocity - 90) / (GamePhysics.maxFallSpeed - 90))
                .clamp(0.0, 1.0);
        final double targetAngle = -0.14 + fallRatio * 1.44;
        _birdAngle += (targetAngle - _birdAngle) * math.min(1.0, dt * 8.0);
      }

      for (final PipePair pipe in _pipes) {
        pipe.x -= speed * dt;
        if (!pipe.passed && pipe.x + GamePhysics.pipeWidth / 2 < _birdX) {
          pipe.passed = true;
          _incrementScore(1, isPillarClear: true);
          _sfx.play(
            _score > 0 && _score % 10 == 0
                ? GameSfx.milestone
                : GameSfx.score,
          );
        }
      }
      _pipes.removeWhere((p) => p.x < -GamePhysics.pipeWidth - 40);

      for (final HeartPickup heart in _hearts) {
        heart.x -= speed * dt;
        if (!heart.collected) {
          final double hy = heart.baseY +
              math.sin(_elapsedTime * heart.bobSpeed + heart.phase) *
                  heart.bobAmplitude;
          final double dx = heart.x - _birdX;
          final double dy = hy - _birdY;
          final double magnetBonus = _isHomeMatch ? 1.15 : 1.0;
          final double r = heart.collectRadius *
              _activeBirdProfile.heartMagnetScale *
              magnetBonus;
          if (dx * dx + dy * dy <= r * r) {
            _collectHeart(heart, hy);
          }
        }
      }
      _hearts.removeWhere((h) => h.collected || h.x < -40);

      for (final DiamondPickup diamond in _diamondPickups) {
        diamond.x -= speed * dt;
        if (!diamond.collected) {
          final double dyPos = diamond.baseY +
              math.sin(_elapsedTime * diamond.bobSpeed + diamond.phase) *
                  diamond.bobAmplitude;
          final double dx = diamond.x - _birdX;
          final double dy = dyPos - _birdY;
          final double magnetBonus = _isHomeMatch ? 1.15 : 1.0;
          final double r = diamond.collectRadius *
              _activeBirdProfile.heartMagnetScale *
              magnetBonus;
          if (dx * dx + dy * dy <= r * r) {
            _collectDiamond(diamond, dyPos);
          }
        }
      }
      _diamondPickups.removeWhere((d) => d.collected || d.x < -40);

      if (_pipes.isEmpty) {
        _spawnPipe(math.max(_viewport.width + 60, _birdX + 340));
      } else {
        final double rightmostX = _pipes.last.x;
        if (rightmostX < _viewport.width - _pipeSpacing + 90) {
          _spawnPipe(rightmostX + _pipeSpacing);
        }
      }

      if (_birdY + _effectiveHitRadius >= _groundTop) {
        if (_mode.heartsEnabled && _heartsRemaining > 0 && _invulnTimer <= 0) {
          _consumeShield(fromGround: true);
        } else {
          _triggerCrash(hitGround: true);
        }
        return;
      }

      if (_invulnTimer <= 0) {
        final PipePair? hitPipe = _checkPipeCollision();
        if (hitPipe != null) {
          final int damage = hitPipe.kind.damageHearts;
          if (_mode.heartsEnabled && _heartsRemaining >= damage) {
            _consumeShield(
              fromGround: false,
              damage: damage,
              obstacleKind: hitPipe.kind,
            );
          } else {
            if (_mode.heartsEnabled) {
              _heartsRemaining = 0;
              _lastHeartsRemaining = 0;
              _sfx.saveLastHeartsRemaining(0);
              if (damage >= 2) {
                _feedbacks.add(
                  FloatingFeedback(
                    x: _birdX,
                    y: _birdY - 38,
                    text: '-$damage ♥',
                    color: GameColors.heartRed,
                    life: 1.25,
                    maxLife: 1.25,
                  ),
                );
              }
            }
            _triggerCrash(hitGround: false);
          }
        }
      }
      return;
    }

    if (_phase == GamePhase.dying) {
      _birdVelocity = math.min(
        GamePhysics.maxFallSpeed * 1.25,
        _birdVelocity + _effectiveGravity * 1.15 * dt,
      );
      _birdY += _birdVelocity * dt;
      _birdAngle = math.min(1.48, _birdAngle + dt * 5.2);

      _trailEmitAccum += dt * 26.0;
      while (_trailEmitAccum >= 1.0) {
        _trailEmitAccum -= 1.0;
        final double life = 0.42 + _rng.nextDouble() * 0.14;
        _particles.add(
          FlapParticle(
            x: _birdX + (_rng.nextDouble() * 10.0 - 5.0),
            y: _birdY - 6.0 + (_rng.nextDouble() * 6.0 - 3.0),
            vx: -55.0 + (_rng.nextDouble() * 50.0 - 25.0),
            vy: -65.0 - _rng.nextDouble() * 45.0,
            size: 4.5 + _rng.nextDouble() * 2.5,
            life: life,
            maxLife: life,
            color: _rng.nextBool()
                ? _activeBirdProfile.primaryLight
                : Colors.white,
            kind: ParticleKind.trail,
            gravity: 25.0,
            drag: 1.5,
          ),
        );
      }

      final double floorY = _groundTop - _effectiveHitRadius;
      if (_birdY >= floorY) {
        _birdY = floorY;
        _finalizeGameOver();
      }
      return;
    }

    if (_phase == GamePhase.gameOver && _gameOverCooldown > 0) {
      _gameOverCooldown = math.max(0.0, _gameOverCooldown - dt);
    }
  }

  void _finalizeGameOver() {
    _phase = GamePhase.gameOver;
    _gameOverCooldown = 0.35;
    _lastHeartsRemaining = math.max(0, _heartsRemaining);
    if (_mode == GameMode.dailyChallenge) {
      final String todayKey = DailyChallengeService.getDailyDateKey();
      final result = DailyChallengeService.recordRun(
        current: _dailyStorage,
        score: _score,
        heartsCollected: _heartsCollected,
        skin: _birdSkin,
        dateKey: todayKey,
      );
      _dailyStorage = result.storage;
      _isNewDailyBest = result.isNewDailyBest;
    }
    _checkAndAwardAchievements();
    _persistProgress(immediate: true);
    _progressStorage.flush();
    _sfx.stopBgm();
  }

  void _awardDiamonds(int amount) {
    if (amount <= 0) return;
    _diamonds += amount;
    _totalDiamondsCollected += amount;
    _diamondsEarnedRun += amount;
    _persistProgress(immediate: true);
  }

  void _checkAndAwardAchievements() {
    final int unlockedBirdsCount = BirdSkin.values
            .where((BirdSkin b) => HeartProgression.isBirdUnlocked(
                  b,
                  purchasedIds: _purchasedBirds,
                ))
            .length +
        PremiumBirdSkin.values
            .where((PremiumBirdSkin p) =>
                HeartProgression.isPremiumSkinUnlocked(p, _purchasedBirds))
            .length;
    final int unlockedMapsCount = GameMap.values
        .where((GameMap m) => HeartProgression.isMapUnlocked(m, _unlockedMaps))
        .length;
    final List<AchievementDef> newly =
        HeartProgression.evaluateNewAchievements(
      AchievementStats(
        totalPillars: _totalPillars,
        bestScore: _bestScore,
        goldenHearts: _goldenHearts,
        unlockedBirdsCount: unlockedBirdsCount,
        unlockedMapsCount: unlockedMapsCount,
      ),
      _unlockedAchievements,
    );
    if (newly.isEmpty) return;
    int rewardSum = 0;
    for (final AchievementDef ach in newly) {
      _unlockedAchievements.add(ach.id);
      rewardSum += ach.diamondReward;
      if (!_runUnlockedAchievements.any((AchievementDef x) => x.id == ach.id)) {
        _runUnlockedAchievements.add(ach);
      }
    }
    if (rewardSum > 0) {
      _awardDiamonds(rewardSum);
    } else {
      _persistProgress(immediate: true);
    }
    _bannerAchievementText = '${newly.first.title} (+$rewardSum Gems)';
    _levelBannerTimer = math.max(_levelBannerTimer, 3.0);
  }

  bool _awardGoldenHearts(int amount) {
    if (amount <= 0) return false;
    final int prevGolden = _goldenHearts;
    final RankBadge prevRank = RankBadge.fromGoldenHearts(prevGolden);
    _goldenHearts += amount;
    _goldenHeartsEarnedRun += amount;
    _persistProgress(immediate: true);
    final RankBadge? promoted =
        RankBadge.promotedBetween(prevGolden, _goldenHearts);
    if (promoted != null) {
      _bannerPrevRank = prevRank;
      _bannerRank = promoted;
      _runUnlockedRank = promoted;
      _rankBannerTimer = _rankShowcaseDuration;
      _flashAlpha = math.max(_flashAlpha, 0.48);
      _sfx.play(GameSfx.milestone);
      _feedbacks.add(
        FloatingFeedback(
          x: _birdX,
          y: _birdY - 58,
          text: 'RANK UP! ${promoted.label}',
          color: promoted.category.primaryColor,
          life: 1.65,
          maxLife: 1.65,
        ),
      );
      for (int i = 0; i < 24; i++) {
        final double a = (math.pi * 2 / 24) * i;
        final double spd = 110 + _rng.nextDouble() * 135;
        _particles.add(
          FlapParticle(
            x: _birdX,
            y: _birdY,
            vx: math.cos(a) * spd,
            vy: math.sin(a) * spd - 45,
            size: 6 + _rng.nextDouble() * 3.5,
            life: 0.78,
            maxLife: 0.78,
            color: i % 3 == 0
                ? promoted.category.primaryColor
                : (i % 3 == 1 ? const Color(0xFFFDE047) : Colors.white),
          ),
        );
      }
      return true;
    }
    return false;
  }

  void _incrementScore(int points, {bool isPillarClear = false}) {
    final int prevScore = _score;
    final int prevLevel = _playerLevel;
    _score += points;
    _scorePop = 1.0;
    bool shouldPersist = false;
    if (_score > _bestScore) {
      _bestScore = _score;
      _isNewBest = true;
      shouldPersist = true;
    }

    if (isPillarClear) {
      _totalPillars += 1;
      _pillarsClearedRun += 1;
      shouldPersist = true;

      final int derivedLevel =
          HeartProgression.levelFromTotalPillars(_totalPillars);
      if (derivedLevel > _currentLevel) {
        _currentLevel = derivedLevel;
      }
      if (_playerLevel > _highestLevel) {
        _highestLevel = _playerLevel;
      }

      final int newLevel = _playerLevel;
      if (newLevel > prevLevel) {
        _bannerLevel = newLevel;
        _bannerAchievementText = null;
        _levelBannerTimer = 3.2;
        _flashAlpha = math.max(_flashAlpha, 0.35);
        _sfx.play(GameSfx.milestone);
        _feedbacks.add(
          FloatingFeedback(
            x: _birdX,
            y: _birdY - 40,
            text: 'LEVEL UP! LV $newLevel',
            color: GameColors.accentGold,
            life: 1.5,
            maxLife: 1.5,
          ),
        );
        for (int i = 0; i < 16; i++) {
          final double a = (math.pi * 2 / 16) * i;
          final double spd = 90 + _rng.nextDouble() * 110;
          _particles.add(
            FlapParticle(
              x: _birdX,
              y: _birdY,
              vx: math.cos(a) * spd,
              vy: math.sin(a) * spd - 40,
              size: 5.5 + _rng.nextDouble() * 3.0,
              life: 0.65,
              maxLife: 0.65,
              color: i % 3 == 0
                  ? GameColors.accentGold
                  : (i % 3 == 1 ? GameColors.accentSky : Colors.white),
            ),
          );
        }
      }
    }

    const int goldenStep = GamePhysics.goldenHeartMilestoneScore;
    final int prevGoldenTier = prevScore ~/ goldenStep;
    final int newGoldenTier = _score ~/ goldenStep;
    bool promoted = false;
    if (newGoldenTier > prevGoldenTier && _score >= goldenStep) {
      final int gainedGolden = newGoldenTier - prevGoldenTier;
      promoted = _awardGoldenHearts(gainedGolden);
      _feedbacks.add(
        FloatingFeedback(
          x: _birdX,
          y: _birdY - (_mode.heartsEnabled ? 54 : 34),
          text: '+$gainedGolden GOLDEN ♥',
          color: const Color(0xFFB45309),
          life: 1.35,
          maxLife: 1.35,
        ),
      );
      if (!promoted) {
        _sfx.play(GameSfx.milestone);
      }
    }

    const int milestoneStep = GamePhysics.maxHeartsMilestoneScore;
    final int prevTier = prevScore ~/ milestoneStep;
    final int newTier = _score ~/ milestoneStep;
    if (_mode.heartsEnabled && newTier > prevTier && _score >= milestoneStep) {
      final int maxH = _effectiveMaxHearts;
      _heartsRemaining = maxH;
      _lastHeartsRemaining = maxH;
      shouldPersist = true;
      _bannerMilestoneScore = newTier * milestoneStep;
      _maxHeartsBannerTimer = 2.8;
      _flashAlpha = math.max(_flashAlpha, 0.35);
      _feedbacks.add(
        FloatingFeedback(
          x: _birdX,
          y: _birdY - 30,
          text: 'MAX ♥ RESTORED!',
          color: GameColors.heartRed,
          life: 1.4,
          maxLife: 1.4,
        ),
      );
      for (int i = 0; i < 14; i++) {
        final double a = (math.pi * 2 / 14) * i;
        final double spd = 85 + _rng.nextDouble() * 105;
        _particles.add(
          FlapParticle(
            x: _birdX,
            y: _birdY,
            vx: math.cos(a) * spd,
            vy: math.sin(a) * spd - 35,
            size: 5.5 + _rng.nextDouble() * 3,
            life: 0.6,
            maxLife: 0.6,
            color: i % 3 == 0
                ? GameColors.heartRed
                : (i % 3 == 1 ? GameColors.accentGold : Colors.white),
          ),
        );
      }
      if (!promoted && _score % milestoneStep != 0) {
        _sfx.play(GameSfx.heart);
      }
    }

    if (shouldPersist) {
      _persistProgress(immediate: true);
    }
    if (isPillarClear) {
      _checkAndAwardAchievements();
    }
  }

  void _collectHeart(HeartPickup heart, double hy) {
    heart.collected = true;
    _heartsCollected += 1;
    _totalHeartsCollected += 1;

    bool promotedRank = false;
    if (heart.isGolden) {
      promotedRank = _awardGoldenHearts(1);
      _awardDiamonds(1);
      _feedbacks.add(
        FloatingFeedback(
          x: heart.x,
          y: hy - 34,
          text: '+1 GOLDEN ♥ · +1 GEM',
          color: const Color(0xFFB45309),
          life: 1.25,
          maxLife: 1.25,
        ),
      );
    }

    if (_mode.heartsEnabled && _heartsRemaining < _effectiveMaxHearts) {
      _heartsRemaining += 1;
      _lastHeartsRemaining = _heartsRemaining;
      _feedbacks.add(
        FloatingFeedback(
          x: heart.x,
          y: hy - 14,
          text: '+1 LIFE ♥',
          color: GameColors.heartRed,
          life: 0.95,
          maxLife: 0.95,
        ),
      );
    } else {
      final int bonusPts = heart.isGolden ? 3 : 2;
      _incrementScore(bonusPts);
      _feedbacks.add(
        FloatingFeedback(
          x: heart.x,
          y: hy - 14,
          text: '+$bonusPts BONUS',
          color: GameColors.accentGold,
          life: 0.95,
          maxLife: 0.95,
        ),
      );
    }

    if (!promotedRank) {
      _sfx.play(GameSfx.heart);
    }
    _persistProgress(immediate: true);
    _checkAndAwardAchievements();

    for (int i = 0; i < 12; i++) {
      final double a = (math.pi * 2 / 12) * i;
      final double spd = 70 + _rng.nextDouble() * 85;
      _particles.add(
        FlapParticle(
          x: heart.x,
          y: hy,
          vx: math.cos(a) * spd,
          vy: math.sin(a) * spd - 30,
          size: 5 + _rng.nextDouble() * 3,
          life: 0.45,
          maxLife: 0.45,
          color: heart.isGolden
              ? (i.isEven ? const Color(0xFFFDE047) : Colors.white)
              : (i.isEven ? GameColors.heartBright : Colors.white),
        ),
      );
    }
  }

  void _collectDiamond(DiamondPickup diamond, double dy) {
    diamond.collected = true;
    _awardDiamonds(diamond.value);
    _sfx.play(diamond.value > 1 ? GameSfx.milestone : GameSfx.heart);
    _feedbacks.add(
      FloatingFeedback(
        x: diamond.x,
        y: dy - 16,
        text: diamond.value > 1
            ? '+${diamond.value} RARE GEMS!'
            : '+1 GEM',
        color: diamond.value > 1
            ? const Color(0xFF0284C7)
            : const Color(0xFF0EA5E9),
        life: 1.15,
        maxLife: 1.15,
      ),
    );
    for (int i = 0; i < 12; i++) {
      final double a = (math.pi * 2 / 12) * i;
      final double spd = 75 + _rng.nextDouble() * 90;
      _particles.add(
        FlapParticle(
          x: diamond.x,
          y: dy,
          vx: math.cos(a) * spd,
          vy: math.sin(a) * spd - 28,
          size: 4.5 + _rng.nextDouble() * 2.5,
          life: 0.48,
          maxLife: 0.48,
          color: i.isEven ? const Color(0xFF38BDF8) : Colors.white,
        ),
      );
    }
  }

  void _consumeShield({
    required bool fromGround,
    int damage = 1,
    ObstacleKind? obstacleKind,
  }) {
    _heartsRemaining = math.max(0, _heartsRemaining - damage);
    _lastHeartsRemaining = _heartsRemaining;
    _persistProgress(immediate: true);
    _invulnTimer = _activeBirdProfile.invulnDuration;
    _flashAlpha = damage >= 2 ? 0.62 : 0.45;
    _shakeTimer = damage >= 2 ? 0.22 : 0.16;
    _sfx.play(GameSfx.shield);
    if (damage >= 2) {
      _sfx.play(GameSfx.hit);
    }

    if (fromGround) {
      _birdY = _groundTop - _effectiveHitRadius - 12;
      _birdVelocity =
          GamePhysics.flapVelocity * _activeBirdProfile.flapScale * 0.95;
      _birdAngle = -0.35;
    }

    final String feedbackText = damage >= 2 ? '-$damage ♥' : 'SHIELD! -1 ♥';
    final Color feedbackColor =
        damage >= 2 ? GameColors.heartRed : GameColors.brandNavy;

    _feedbacks.add(
      FloatingFeedback(
        x: _birdX,
        y: damage >= 2 ? _birdY - 38 : _birdY - 26,
        text: feedbackText,
        color: feedbackColor,
        life: damage >= 2 ? 1.25 : 1.05,
        maxLife: damage >= 2 ? 1.25 : 1.05,
      ),
    );

    final int burstCount = damage >= 2 ? 18 : 12;
    for (int i = 0; i < burstCount; i++) {
      final double a = (math.pi * 2 / burstCount) * i;
      _particles.add(
        FlapParticle(
          x: _birdX,
          y: _birdY,
          vx: math.cos(a) * (damage >= 2 ? 148 : 120),
          vy: math.sin(a) * (damage >= 2 ? 148 : 120),
          size: damage >= 2 ? 5.8 : 5.0,
          life: 0.45,
          maxLife: 0.45,
          color: damage >= 2
              ? (i.isEven
                  ? (obstacleKind == ObstacleKind.teslaCoil
                      ? GameColors.teslaArc
                      : GameColors.droneCoreGlow)
                  : Colors.white)
              : (i.isEven
                  ? GameColors.heartBright
                  : _activeBirdProfile.primaryLight),
        ),
      );
    }
  }

  void _updateClouds(double speed, double dt) {
    final double w = math.max(420.0, _viewport.width);
    for (final SkyCloud cloud in _clouds) {
      cloud.x -= speed * cloud.speedFactor * dt;
      if (cloud.x < -140) {
        cloud.x = w + 140 + _rng.nextDouble() * 80;
        cloud.y = 68 + _rng.nextDouble() * 88;
      }
    }
  }

  void _spawnPipe(double x) {
    _pipesSpawnedCount += 1;
    final bool isDaily = _mode == GameMode.dailyChallenge;
    final RankBadge rank = _currentRankBadge;
    double nextRand() => isDaily ? _dailyRng.nextDouble() : _rng.nextDouble();

    final List<ObstacleKind> rotation = _selectedMap.obstacleMix;
    ObstacleKind kind;
    if (_pipesSpawnedCount == 1) {
      kind = rotation.first;
    } else {
      kind = isDaily
          ? rotation[(nextRand() * rotation.length)
              .floor()
              .clamp(0, rotation.length - 1)]
          : rotation[(_pipesSpawnedCount - 2) % rotation.length];
    }

    if (!isDaily &&
        _pipesSpawnedCount > 1 &&
        (kind == ObstacleKind.emeraldCylinder ||
            kind == ObstacleKind.beaconTower) &&
        rank.hazardChance > 0 &&
        nextRand() < rank.hazardChance) {
      final double roll = nextRand();
      if (roll < 0.36) {
        kind = ObstacleKind.teslaCoil;
      } else if (roll < 0.68) {
        kind = ObstacleKind.skyDrone;
      } else {
        kind = ObstacleKind.hoverPropellerGate;
      }
    }

    final double motionScale = isDaily ? 1.0 : rank.motionScale;
    final double hoverAmplitude = switch (kind) {
      ObstacleKind.hoverPropellerGate => 20.0,
      ObstacleKind.crystalSpire => 12.0,
      ObstacleKind.skyDrone => 34.0,
      _ => 0.0,
    };
    final double hoverSpeed = switch (kind) {
      ObstacleKind.crystalSpire => 1.9 * motionScale,
      ObstacleKind.skyDrone => 2.0 * motionScale,
      _ => 2.2 * motionScale,
    };
    final double gapPulseAmplitude =
        kind == ObstacleKind.teslaCoil ? 18.0 : 0.0;
    final double gapPulseSpeed =
        kind == ObstacleKind.teslaCoil ? 2.6 * motionScale : 0.0;

    final double baseGap = isDaily
        ? _dailyCourse.pipeGap
        : _mode.pipeGapFor(_difficulty) + _selectedMap.gapDelta + rank.gapDelta;
    final double gap = math.max(
      94.0,
      kind == ObstacleKind.teslaCoil ? baseGap + 18.0 : baseGap,
    );
    final double margin = kind == ObstacleKind.skyDrone
        ? math.min(120.0, _groundTop * 0.28)
        : 68.0 + gap / 2 + hoverAmplitude + gapPulseAmplitude / 2;
    final double minY = margin;
    final double maxY = math.max(minY + 10.0, _groundTop - margin);

    double gapY;
    if (_lastGapY == null) {
      gapY = minY + nextRand() * (maxY - minY);
    } else {
      const double maxDelta = 155.0;
      final double lo = math.max(minY, _lastGapY! - maxDelta);
      final double hi = math.min(maxY, _lastGapY! + maxDelta);
      gapY = lo + nextRand() * math.max(1.0, hi - lo);
    }
    _lastGapY = gapY;

    final double phase = nextRand() * math.pi * 2;
    _pipes.add(
      PipePair(
        x: x,
        baseGapCenterY: gapY,
        gapHeight: gap,
        kind: kind,
        hoverAmplitude: hoverAmplitude,
        hoverSpeed: hoverSpeed,
        phase: phase,
        gapPulseAmplitude: gapPulseAmplitude,
        gapPulseSpeed: gapPulseSpeed,
      ),
    );

    final int level = _playerLevel;
    bool spawnedHeartOnPillar = false;
    if (_mode.heartsEnabled) {
      int charge = 1;
      if (_activeBirdProfile.heartChargeBonusEvery > 0 &&
          _pipesSpawnedCount % _activeBirdProfile.heartChargeBonusEvery == 0) {
        charge += 1;
      }
      if (_isHomeMatch && _pipesSpawnedCount % 4 == 0) {
        charge += 1;
      }
      _pillarsSinceLastHeart += charge;
      final int pillarsNeeded = HeartProgression.pillarsPerHeartForLevel(level);
      if (_pillarsSinceLastHeart >= pillarsNeeded) {
        spawnedHeartOnPillar = true;
        _pillarsSinceLastHeart = 0;
        _heartSpawnsCount += 1;
        final bool isGolden =
            GamePhysics.isGoldenHeartSpawnIndex(_heartSpawnsCount);
        final double verticalOffset =
            HeartProgression.heartVerticalOffsetForLevel(
          level,
          _pipesSpawnedCount,
        );
        final double rawHeartY = kind == ObstacleKind.skyDrone
            ? (gapY > _groundTop * 0.5 ? gapY - 76.0 : gapY + 76.0)
            : gapY + verticalOffset;
        final double heartY = rawHeartY.clamp(58.0, _groundTop - 58.0);
        _hearts.add(
          HeartPickup(
            x: x + GamePhysics.pipeWidth / 2,
            baseY: heartY,
            phase: nextRand() * math.pi * 2,
            bobAmplitude: HeartProgression.heartBobAmplitudeForLevel(level),
            bobSpeed: HeartProgression.heartBobSpeedForLevel(level),
            collectRadius: HeartProgression.heartCollectRadiusForLevel(level),
            isGolden: isGolden,
          ),
        );
      }
    } else {
      _pillarsSinceLastHeart += 1;
      if (_pillarsSinceLastHeart >= GamePhysics.classicGoldenHeartPillars) {
        spawnedHeartOnPillar = true;
        _pillarsSinceLastHeart = 0;
        _heartSpawnsCount += 1;
        final double rawHeartY = kind == ObstacleKind.skyDrone
            ? (gapY > _groundTop * 0.5 ? gapY - 76.0 : gapY + 76.0)
            : gapY;
        final double heartY = rawHeartY.clamp(58.0, _groundTop - 58.0);
        _hearts.add(
          HeartPickup(
            x: x + GamePhysics.pipeWidth / 2,
            baseY: heartY,
            phase: nextRand() * math.pi * 2,
            bobAmplitude: HeartProgression.heartBobAmplitudeForLevel(level),
            bobSpeed: HeartProgression.heartBobSpeedForLevel(level),
            collectRadius: HeartProgression.heartCollectRadiusForLevel(level),
            isGolden: true,
          ),
        );
      }
    }

    // Free Fire-style rare Diamond pickups whose rarity & difficulty scale strictly with level
    if (!spawnedHeartOnPillar) {
      _pillarsSinceLastDiamond += 1;
      final int diamondInterval =
          HeartProgression.pillarsPerDiamondForLevel(level);
      if (_pillarsSinceLastDiamond >= diamondInterval) {
        _pillarsSinceLastDiamond = 0;
        final double dropChance =
            HeartProgression.diamondDropChanceForLevel(level);
        if (nextRand() < dropChance) {
          _diamondSpawnsCount += 1;
          final int gemValue =
              nextRand() < HeartProgression.diamondJackpotChanceForLevel(level)
                  ? 2
                  : 1;
          final double vertOffset =
              HeartProgression.diamondVerticalOffsetForLevel(
            level,
            _pipesSpawnedCount,
          );
          final double rawGemY = kind == ObstacleKind.skyDrone
              ? (gapY > _groundTop * 0.5 ? gapY - 80.0 : gapY + 80.0)
              : gapY + vertOffset;
          final double gemY = rawGemY.clamp(58.0, _groundTop - 58.0);
          _diamondPickups.add(
            DiamondPickup(
              x: x + GamePhysics.pipeWidth / 2,
              baseY: gemY,
              phase: nextRand() * math.pi * 2,
              bobAmplitude: HeartProgression.diamondBobAmplitudeForLevel(level),
              bobSpeed: HeartProgression.diamondBobSpeedForLevel(level),
              collectRadius:
                  HeartProgression.diamondCollectRadiusForLevel(level),
              value: gemValue,
            ),
          );
        }
      }
    }
  }

  PipePair? _checkPipeCollision() {
    final double bx = _birdX;
    final double by = _birdY;
    final double r = _effectiveHitRadius;

    for (final PipePair pipe in _pipes) {
      if (pipe.kind == ObstacleKind.skyDrone) {
        final double droneX = pipe.x + GamePhysics.pipeWidth / 2;
        final double droneY = pipe.currentGapCenterY(_elapsedTime);
        final double dx = bx - droneX;
        final double dy = by - droneY;
        final double combinedR = r + PipePair.skyDroneHitRadius;
        if (dx * dx + dy * dy < combinedR * combinedR) {
          return pipe;
        }
        continue;
      }

      if (pipe.x - GamePhysics.pipeCapOverhang > bx + r ||
          pipe.x + GamePhysics.pipeWidth + GamePhysics.pipeCapOverhang <
              bx - r) {
        continue;
      }

      final double topBottom = pipe.topPipeBottomAt(_elapsedTime);
      final double bottomTop = pipe.bottomPipeTopAt(_elapsedTime);

      if (pipe.kind == ObstacleKind.crystalSpire) {
        if (topBottom > 0) {
          final double tipH = math.min(34.0, (topBottom + 12.0) * 0.45);
          final Rect topShaft = Rect.fromLTWH(
            pipe.x,
            -220,
            GamePhysics.pipeWidth,
            (topBottom - tipH) + 220,
          );
          final Rect topTipCore = Rect.fromLTWH(
            pipe.x + 12,
            topBottom - tipH,
            GamePhysics.pipeWidth - 24,
            tipH,
          );
          if (_circleIntersectsRect(bx, by, r, topShaft) ||
              _circleIntersectsRect(bx, by, r, topTipCore)) {
            return pipe;
          }
        }
        if (bottomTop < _groundTop) {
          final double tipH = math.min(34.0, (_groundTop - bottomTop) * 0.45);
          final Rect bottomShaft = Rect.fromLTWH(
            pipe.x,
            bottomTop + tipH,
            GamePhysics.pipeWidth,
            _groundTop - (bottomTop + tipH),
          );
          final Rect bottomTipCore = Rect.fromLTWH(
            pipe.x + 12,
            bottomTop,
            GamePhysics.pipeWidth - 24,
            tipH,
          );
          if (_circleIntersectsRect(bx, by, r, bottomShaft) ||
              _circleIntersectsRect(bx, by, r, bottomTipCore)) {
            return pipe;
          }
        }
        continue;
      }

      if (topBottom > 0) {
        final Rect topShaft = Rect.fromLTWH(
          pipe.x,
          -220,
          GamePhysics.pipeWidth,
          topBottom + 220,
        );
        final Rect topCap = Rect.fromLTWH(
          pipe.x - GamePhysics.pipeCapOverhang,
          topBottom - GamePhysics.pipeCapHeight,
          GamePhysics.pipeWidth + GamePhysics.pipeCapOverhang * 2,
          GamePhysics.pipeCapHeight,
        );
        if (_circleIntersectsRect(bx, by, r, topShaft) ||
            _circleIntersectsRect(bx, by, r, topCap)) {
          return pipe;
        }
      }

      if (bottomTop < _groundTop) {
        final Rect bottomShaft = Rect.fromLTWH(
          pipe.x,
          bottomTop,
          GamePhysics.pipeWidth,
          _groundTop - bottomTop,
        );
        final Rect bottomCap = Rect.fromLTWH(
          pipe.x - GamePhysics.pipeCapOverhang,
          bottomTop,
          GamePhysics.pipeWidth + GamePhysics.pipeCapOverhang * 2,
          GamePhysics.pipeCapHeight,
        );
        if (_circleIntersectsRect(bx, by, r, bottomShaft) ||
            _circleIntersectsRect(bx, by, r, bottomCap)) {
          return pipe;
        }
      }
    }

    return null;
  }

  bool _circleIntersectsRect(double cx, double cy, double r, Rect rect) {
    final double closestX = cx.clamp(rect.left, rect.right);
    final double closestY = cy.clamp(rect.top, rect.bottom);
    final double dx = cx - closestX;
    final double dy = cy - closestY;
    return (dx * dx + dy * dy) < (r * r);
  }

  void _triggerCrash({required bool hitGround}) {
    _sfx.stopBgm();
    _sfx.play(GameSfx.hit);
    _flashAlpha = 0.72;
    _shakeTimer = 0.22;

    for (int i = 0; i < 14; i++) {
      final double angle = _rng.nextDouble() * math.pi * 2;
      final double spd = 75 + _rng.nextDouble() * 170;
      _particles.add(
        FlapParticle(
          x: _birdX,
          y: _birdY,
          vx: math.cos(angle) * spd,
          vy: math.sin(angle) * spd - 60,
          size: 4.5 + _rng.nextDouble() * 4,
          life: 0.45 + _rng.nextDouble() * 0.25,
          maxLife: 0.7,
          color: i.isEven
              ? _activeBirdProfile.primaryMid
              : _activeBirdProfile.hatCrown,
        ),
      );
    }

    final double floorY = _groundTop - _effectiveHitRadius;
    if (hitGround || _birdY >= floorY - 2) {
      _birdY = floorY;
      _finalizeGameOver();
    } else {
      _birdVelocity = -120.0;
      _phase = GamePhase.dying;
      _sfx.play(GameSfx.die);
    }
  }

  void _flap() {
    if (_showDailyBoard ||
        _showRankLadder ||
        _showLeaderboardModal ||
        _showSettingsModal) {
      return;
    }
    if (_phase == GamePhase.paused || _phase == GamePhase.dying) return;

    if (_phase == GamePhase.gameOver) {
      if (_gameOverCooldown <= 0) {
        _startNewRunImmediately();
      }
      return;
    }

    final bool startedPlaying = _phase == GamePhase.ready;

    setState(() {
      if (_phase == GamePhase.ready) {
        final String todayKey = DailyChallengeService.getDailyDateKey();
        if (_dailyStorage.dateKey != todayKey) {
          _dailyStorage = DailyChallengeStorage.empty(todayKey);
        }
        if (_mode == GameMode.dailyChallenge) {
          _dailyRng =
              SeededRng(DailyChallengeService.getCourseProfile(todayKey).seed);
        }
        _phase = GamePhase.playing;
        _score = 0;
        _distanceMeters = 0;
        _runDistanceOffset = _worldScroll;
        _heartsCollected = 0;
        _goldenHeartsEarnedRun = 0;
        _diamondsEarnedRun = 0;
        _pillarsClearedRun = 0;
        _heartSpawnsCount = 0;
        _heartsRemaining =
            _mode.heartsEnabled ? _activeBirdProfile.startingHearts : 0;
        _lastHeartsRemaining = _heartsRemaining;
        _persistProgress(immediate: true);
        _pillarsSinceLastHeart = 0;
        _pillarsSinceLastDiamond = 0;
        _diamondSpawnsCount = 0;
        _pipesSpawnedCount = 0;
        _invulnTimer = 0.0;
        _isNewBest = false;
        _isNewDailyBest = false;
        _runUnlockedAchievements = <AchievementDef>[];
        _bannerAchievementText = null;
        _runUnlockedRank = null;
        _bannerRank = null;
        _bannerPrevRank = null;
        _levelBannerTimer = 0.0;
        _rankBannerTimer = 0.0;
        _maxHeartsBannerTimer = 0.0;
        _bannerMilestoneScore = 0;
        _pipes.clear();
        _hearts.clear();
        _diamondPickups.clear();
        _feedbacks.clear();
        _lastGapY = null;
        _trailEmitAccum = 0.0;
        _spawnPipe(math.max(_viewport.width * 0.85, _birdX + 340));
      }

      _birdVelocity = GamePhysics.flapVelocity * _activeBirdProfile.flapScale;
      _birdAngle = -0.42;
      _flapSquash = 1.0;
      _hatBounce = 1.0;

      final double worldSpeed = _currentSpeed;
      for (int i = 0; i < 6; i++) {
        final double life = 0.52 + _rng.nextDouble() * 0.2;
        _particles.add(
          FlapParticle(
            x: _birdX - 16 - i * 2.5 + (_rng.nextDouble() * 6 - 3),
            y: _birdY + 5 + (_rng.nextDouble() * 8 - 4),
            vx: -worldSpeed * (0.82 + _rng.nextDouble() * 0.22),
            vy: 35 + _rng.nextDouble() * 65,
            size: 5.5 + _rng.nextDouble() * 3.5,
            life: life,
            maxLife: life,
            color: i.isEven
                ? Colors.white.withValues(alpha: 0.92)
                : _activeBirdProfile.primaryLight,
            kind: ParticleKind.trail,
            gravity: 55.0,
            drag: 1.15,
          ),
        );
      }

      for (int i = 0; i < 3; i++) {
        final double life = 0.58 + _rng.nextDouble() * 0.18;
        _particles.add(
          FlapParticle(
            x: _birdX - 18 + (_rng.nextDouble() * 6 - 3),
            y: _birdY + 3 + (_rng.nextDouble() * 8 - 4),
            vx: -worldSpeed * (0.68 + _rng.nextDouble() * 0.24),
            vy: 18 + _rng.nextDouble() * 70,
            size: 4.5 + _rng.nextDouble() * 2.2,
            life: life,
            maxLife: life,
            color: i == 0
                ? Colors.white
                : (i == 1
                    ? _activeBirdProfile.primaryLight
                    : _activeBirdProfile.primaryMid),
            kind: ParticleKind.feather,
            gravity: 88.0,
            drag: 1.0,
            rotation: _rng.nextDouble() * math.pi * 2,
            spin: (_rng.nextDouble() - 0.5) * 9.0,
          ),
        );
      }
    });
    if (startedPlaying) {
      _sfx.startBgm();
    }
    _sfx.play(GameSfx.flap);
  }

  void _startNewRunImmediately() {
    _sfx.stopBgm();
    _sfx.play(GameSfx.swoosh);
    final String todayKey = DailyChallengeService.getDailyDateKey();
    setState(() {
      if (_dailyStorage.dateKey != todayKey) {
        _dailyStorage = DailyChallengeStorage.empty(todayKey);
      }
      _showDailyBoard = false;
      _showRankLadder = false;
      _showLeaderboardModal = false;
      _showSettingsModal = false;
      _phase = GamePhase.ready;
      _score = 0;
      _distanceMeters = 0;
      _runDistanceOffset = _worldScroll;
      _heartsCollected = 0;
      _goldenHeartsEarnedRun = 0;
      _diamondsEarnedRun = 0;
      _pillarsClearedRun = 0;
      _heartSpawnsCount = 0;
      _heartsRemaining =
          _mode.heartsEnabled ? _activeBirdProfile.startingHearts : 0;
      _pillarsSinceLastHeart = 0;
      _pillarsSinceLastDiamond = 0;
      _diamondSpawnsCount = 0;
      _pipesSpawnedCount = 0;
      _invulnTimer = 0.0;
      _flapSquash = 0.0;
      _hatBounce = 0.0;
      _scorePop = 0.0;
      _isNewBest = false;
      _isNewDailyBest = false;
      _runUnlockedAchievements = <AchievementDef>[];
      _bannerAchievementText = null;
      _runUnlockedRank = null;
      _bannerRank = null;
      _bannerPrevRank = null;
      _levelBannerTimer = 0.0;
      _rankBannerTimer = 0.0;
      _maxHeartsBannerTimer = 0.0;
      _bannerMilestoneScore = 0;
      _pipes.clear();
      _hearts.clear();
      _diamondPickups.clear();
      _particles.clear();
      _feedbacks.clear();
      _lastGapY = null;
      _birdVelocity = 0.0;
      _birdAngle = 0.0;
      _birdY = _groundTop * 0.40;
      _trailEmitAccum = 0.0;
      _bokehAlpha = 0.0;
      _flashAlpha = 0.0;
      _shakeTimer = 0.0;
    });
    _persistProgress(immediate: true);
    _focusNode.requestFocus();
  }

  void _restartRunImmediately() {
    _startNewRunImmediately();
    _flap();
  }

  Future<void> _openMapsScreen() async {
    _sfx.play(GameSfx.swoosh);
    final MapsScreenResult? res =
        await Navigator.of(context).push<MapsScreenResult>(
      MaterialPageRoute<MapsScreenResult>(
        builder: (_) => MapsScreen(
          selectedMap: _selectedMap,
          selectedBird: _birdSkin,
          diamonds: _diamonds,
          totalPillars: _totalPillars,
          unlockedMaps: _unlockedMaps,
          sfx: _sfx,
        ),
      ),
    );
    if (!mounted) return;
    if (res != null) {
      setState(() {
        _diamonds = res.diamonds;
        _unlockedMaps = res.unlockedMaps;
        if (HeartProgression.isMapUnlocked(res.selectedMap, res.unlockedMaps)) {
          _selectedMap = res.selectedMap;
        }
        _checkAndAwardAchievements();
      });
      _persistProgress(immediate: true);
      _progressStorage.flush();
    }
    _focusNode.requestFocus();
  }

  Future<void> _openBirdsScreen() async {
    _sfx.play(GameSfx.swoosh);
    final BirdsScreenResult? res =
        await Navigator.of(context).push<BirdsScreenResult>(
      MaterialPageRoute<BirdsScreenResult>(
        builder: (_) => BirdsScreen(
          selectedBird: _birdSkin,
          selectedPremiumSkin: _selectedPremiumSkin,
          selectedMap: _selectedMap,
          diamonds: _diamonds,
          totalHearts: _totalHeartsCollected,
          purchasedBirds: _purchasedBirds,
          birdUpgrades: _birdUpgrades,
          sfx: _sfx,
        ),
      ),
    );
    if (!mounted) return;
    if (res != null) {
      final bool skinChanged = res.selectedBird != _birdSkin ||
          res.selectedPremiumSkin != _selectedPremiumSkin;
      final String nextKey =
          res.selectedPremiumSkin?.name ?? res.selectedBird.name;
      final ActiveBirdProfile nextProfile = ActiveBirdProfile.resolve(
        res.selectedBird,
        res.selectedPremiumSkin,
        _totalHeartsCollected,
        HeartProgression.birdUpgradeLevelFor(nextKey, res.birdUpgrades),
      );
      _sfx.setSkinPitch(nextProfile.pitchScale);
      if (skinChanged) {
        _sfx.play(GameSfx.flap);
      }
      setState(() {
        _diamonds = res.diamonds;
        _purchasedBirds = res.purchasedBirds;
        _birdUpgrades = res.birdUpgrades;
        _birdSkin = res.selectedBird;
        _selectedPremiumSkin = res.selectedPremiumSkin;
        _checkAndAwardAchievements();
      });
      _persistProgress(immediate: true);
      _progressStorage.flush();
    }
    _focusNode.requestFocus();
  }

  void _togglePause() {
    if (_phase == GamePhase.playing) {
      setState(() => _phase = GamePhase.paused);
      _sfx.setPaused(true);
      _persistProgress(immediate: true);
      _progressStorage.flush();
    } else if (_phase == GamePhase.paused) {
      setState(() {
        _phase = GamePhase.playing;
        _lastTick = null;
      });
      _sfx.setPaused(false);
    }
    _focusNode.requestFocus();
  }

  void _toggleMute() {
    setState(() {
      _sfx.muted = !_sfx.muted;
    });
    _persistProgress(immediate: true);
    if (!_sfx.muted) {
      _sfx.play(GameSfx.swoosh);
    }
    _focusNode.requestFocus();
  }

  void _toggleSfxEnabled() {
    setState(() {
      _sfx.sfxEnabled = !_sfx.sfxEnabled;
    });
    _persistProgress(immediate: true);
    if (_sfx.sfxEnabled && !_sfx.muted) {
      _sfx.play(GameSfx.swoosh);
    }
    _focusNode.requestFocus();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;

    if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.keyW) {
      if (_phase == GamePhase.gameOver && _gameOverCooldown <= 0) {
        _startNewRunImmediately();
      } else {
        _flap();
      }
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.keyP || key == LogicalKeyboardKey.escape) {
      if (_showSettingsModal) {
        setState(() => _showSettingsModal = false);
        return KeyEventResult.handled;
      }
      if (_showLeaderboardModal) {
        setState(() => _showLeaderboardModal = false);
        return KeyEventResult.handled;
      }
      if (_showRankLadder) {
        setState(() => _showRankLadder = false);
        return KeyEventResult.handled;
      }
      if (_showDailyBoard) {
        setState(() => _showDailyBoard = false);
        return KeyEventResult.handled;
      }
      if (_phase == GamePhase.playing || _phase == GamePhase.paused) {
        _togglePause();
        return KeyEventResult.handled;
      }
    }

    if (key == LogicalKeyboardKey.keyR || key == LogicalKeyboardKey.enter) {
      if (_phase == GamePhase.gameOver || _phase == GamePhase.paused) {
        _startNewRunImmediately();
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _selectedMap.skyBaseColors.first,
      body: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            _viewport = Size(constraints.maxWidth, constraints.maxHeight);
            return Stack(
              fit: StackFit.expand,
              children: [
                Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) {
                    _focusNode.requestFocus();
                    _flap();
                  },
                  child: CustomPaint(
                    size: _viewport,
                    painter: FlappyScenePainter(
                      elapsedTime: _elapsedTime,
                      worldScroll: _worldScroll,
                      birdX: _birdX,
                      birdY: _birdY,
                      birdAngle: _birdAngle,
                      wingPhase: _wingPhase,
                      flapSquash: _flapSquash,
                      hatBounce: _hatBounce,
                      birdSkin: _birdSkin,
                      premiumSkin: _selectedPremiumSkin,
                      invulnTimer: _invulnTimer,
                      pipes: _pipes,
                      hearts: _hearts,
                      diamonds: _diamondPickups,
                      clouds: _clouds,
                      particles: _particles,
                      feedbacks: _feedbacks,
                      flashAlpha: _flashAlpha,
                      shakeOffset: _shakeOffset,
                      gameMap: _selectedMap,
                      bokehAlpha: _bokehAlpha,
                      sessionDuration: _elapsedTime,
                    ),
                  ),
                ),

                if (_phase == GamePhase.playing ||
                    _phase == GamePhase.dying ||
                    _phase == GamePhase.paused) ...[
                  Positioned(
                    top: 12,
                    left: 12,
                    child: SafeArea(
                      child: IgnorePointer(
                        child: Builder(
                          builder: (BuildContext context) {
                            final bool compact = _viewport.width < 600;
                            return ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: (_viewport.width * 0.5 - 42)
                                    .clamp(120.0, 420.0),
                              ),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 10 : 14,
                                  vertical: compact ? 6 : 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.93),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: GameColors.panelBorder
                                        .withValues(alpha: 0.15),
                                    width: 1.2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x1E0F2744),
                                      blurRadius: 12,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _currentRankBadge
                                                .category
                                                .badgeBgColor,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: _currentRankBadge
                                                  .category
                                                  .primaryColor
                                                  .withValues(alpha: 0.7),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                width: compact ? 13 : 15,
                                                height: compact ? 13 : 15,
                                                child: CustomPaint(
                                                  painter: RankBadgePainter(
                                                    badge: _currentRankBadge,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                _currentRankBadge.shortLabel,
                                                style: TextStyle(
                                                  color: _currentRankBadge
                                                      .category
                                                      .darkColor,
                                                  fontSize: compact ? 9.5 : 10,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: GameColors.brandNavy,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'LV $_playerLevel',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: compact ? 10 : 11,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE0F2FE),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: const Color(0xFF38BDF8),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              DiamondIcon(
                                                size: compact ? 11 : 12,
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                '$_diamonds',
                                                style: TextStyle(
                                                  color:
                                                      const Color(0xFF0369A1),
                                                  fontSize: compact ? 10 : 11,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!compact) ...[
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              _mode == GameMode.dailyChallenge
                                                  ? '${_mode.label} · ${_dailyCourse.title} · ${_selectedMap.label}'
                                                  : '${_mode.label} · ${_difficulty.label} · #${_selectedMap.stageNumber} ${_selectedMap.label}',
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: GameColors.brandNavy,
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          if (_isHomeMatch) ...[
                                            const SizedBox(width: 6),
                                            const Text(
                                              '★ Match',
                                              style: TextStyle(
                                                color: Color(0xFF15803D),
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ],
                                        ],
                                        if (_mode.accelerates) ...[
                                          const SizedBox(width: 6),
                                          Text(
                                            '${_speedMultiplier.toStringAsFixed(1)}x',
                                            style: TextStyle(
                                              color: GameColors.accentSky,
                                              fontSize: compact ? 11 : 12,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                        if (_mode.heartsEnabled) ...[
                                          if (!compact) ...[
                                            const SizedBox(width: 10),
                                            Container(
                                              width: 1,
                                              height: 16,
                                              color: GameColors.brandNavy
                                                  .withValues(alpha: 0.18),
                                            ),
                                            const SizedBox(width: 8),
                                          ] else
                                            const SizedBox(width: 6),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: List.generate(
                                              _effectiveMaxHearts,
                                              (int index) {
                                                final bool filled =
                                                    index < _heartsRemaining;
                                                return Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 1),
                                                  child: Icon(
                                                    filled
                                                        ? Icons.favorite_rounded
                                                        : Icons
                                                            .favorite_border_rounded,
                                                    size: compact ? 14 : 17,
                                                    color: filled
                                                        ? GameColors.heartRed
                                                        : GameColors.brandNavy
                                                            .withValues(
                                                                alpha: 0.24),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '$_pillarsSinceLastHeart/${HeartProgression.pillarsPerHeartForLevel(_playerLevel)}p',
                                            style: TextStyle(
                                              color: GameColors.heartRed,
                                              fontSize: compact ? 10 : 11,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (compact) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        '#${_selectedMap.stageNumber} ${_selectedMap.label} · ${_mode == GameMode.dailyChallenge ? 'Daily' : _difficulty.label}${_isHomeMatch ? ' · ★' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFF475569),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],

                if ((_phase == GamePhase.playing ||
                        _phase == GamePhase.dying ||
                        _phase == GamePhase.paused) &&
                    (_levelBannerTimer > 0 || _maxHeartsBannerTimer > 0))
                  Positioned(
                    top: 72,
                    left: 12,
                    right: 12,
                    child: SafeArea(
                      child: IgnorePointer(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_levelBannerTimer > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: GameColors.brandNavy
                                      .withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: GameColors.accentGold,
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x400F2744),
                                      blurRadius: 12,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome_rounded,
                                      color: GameColors.accentGold,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        _bannerAchievementText != null
                                            ? 'ACHIEVEMENT! $_bannerAchievementText'
                                            : 'LEVEL UP! Reached Lv $_bannerLevel',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (_maxHeartsBannerTimer > 0) ...[
                              if (_levelBannerTimer > 0)
                                const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: GameColors.heartRed
                                      .withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x400F2744),
                                      blurRadius: 12,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.favorite_rounded,
                                      color: Colors.white,
                                      size: 15,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '$_bannerMilestoneScore PTS MILESTONE · $_effectiveMaxHearts MAX HEARTS RESTORED!',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                if ((_phase == GamePhase.playing ||
                        _phase == GamePhase.dying ||
                        _phase == GamePhase.paused ||
                        _phase == GamePhase.gameOver) &&
                    _rankBannerTimer > 0 &&
                    _bannerRank != null)
                  Positioned(
                    top: 86,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: IgnorePointer(
                        child: Center(
                          child: _RankUp3DShowcase(
                            badge: _bannerRank!,
                            prevBadge: _bannerPrevRank,
                            progress: (1.0 -
                                    (_rankBannerTimer / _rankShowcaseDuration))
                                .clamp(0.0, 1.0),
                          ),
                        ),
                      ),
                    ),
                  ),

                if (_phase == GamePhase.playing ||
                    _phase == GamePhase.dying ||
                    _phase == GamePhase.paused)
                  Positioned(
                    top: 12,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: IgnorePointer(
                        child: Center(
                          child: Transform.scale(
                            scale: 1.0 + _scorePop * 0.26,
                            child: _OutlinedText(
                              text: '$_score',
                              fontSize: _viewport.width < 600 ? 44 : 54,
                              strokeWidth: 6,
                              fillColor: GameColors.scoreRed,
                              strokeColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                Positioned(
                  top: 12,
                  right: 12,
                  child: SafeArea(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_phase == GamePhase.ready) ...[
                          _HudIconButton(
                            tooltip: 'Leaderboard & Achievements',
                            icon: Icons.emoji_events_rounded,
                            onPressed: () {
                              _sfx.play(GameSfx.swoosh);
                              setState(() {
                                _leaderboardTab = 0;
                                _showLeaderboardModal = true;
                              });
                            },
                          ),
                          const SizedBox(width: 6),
                          _HudIconButton(
                            tooltip: 'Settings',
                            icon: Icons.settings_rounded,
                            onPressed: () {
                              _sfx.play(GameSfx.swoosh);
                              setState(() {
                                _showSettingsModal = true;
                              });
                            },
                          ),
                          const SizedBox(width: 6),
                        ],
                        _HudIconButton(
                          tooltip: _sfx.muted ? 'Unmute Sound' : 'Mute Sound',
                          icon: _sfx.muted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          onPressed: _toggleMute,
                        ),
                        if (_phase == GamePhase.playing ||
                            _phase == GamePhase.paused) ...[
                          const SizedBox(width: 6),
                          _HudIconButton(
                            tooltip:
                                _phase == GamePhase.paused ? 'Resume' : 'Pause',
                            icon: _phase == GamePhase.paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                            onPressed: _togglePause,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                if (_phase == GamePhase.ready) _buildReadyOverlay(),
                if (_phase == GamePhase.paused) _buildPausedOverlay(),
                if (_phase == GamePhase.gameOver) _buildGameOverOverlay(),
                if (_showDailyBoard) _buildDailyBoardOverlay(),
                if (_showRankLadder) _buildRankLadderOverlay(),
                if (_showLeaderboardModal) _buildLeaderboardOverlay(),
                if (_showSettingsModal) _buildSettingsOverlay(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildReadyOverlay() {
    final bool compact = _viewport.width < 600;
    final List<RankedEconomyLeaderboardRow> leaderboardRows =
        EconomyLeaderboardService.buildLeaderboard(
      level: _playerLevel,
      heartsRemaining: _lastHeartsRemaining,
      diamonds: _diamonds,
      achievementsCount: _unlockedAchievements.length,
      bestScore: _bestScore,
      totalPillars: _totalPillars,
    );
    RankedEconomyLeaderboardRow? playerRow;
    for (final RankedEconomyLeaderboardRow r in leaderboardRows) {
      if (r.entry.isPlayer) {
        playerRow = r;
        break;
      }
    }

    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            top: 12,
            left: 12,
            child: IgnorePointer(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 44,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE).withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF38BDF8),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x140F2744),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const DiamondIcon(size: 13),
                        const SizedBox(width: 4),
                        Text(
                          '$_diamonds',
                          style: const TextStyle(
                            color: Color(0xFF0369A1),
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    height: 44,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: GameColors.panelBorder.withValues(alpha: 0.14),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x140F2744),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_rounded,
                          size: 13,
                          color: GameColors.heartRed,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$_totalHeartsCollected',
                          style: const TextStyle(
                            color: GameColors.brandNavy,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact && (_bestScore > 0 || _bestDistance > 0)) ...[
                    const SizedBox(width: 6),
                    Container(
                      height: 44,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: GameColors.panelBorder.withValues(alpha: 0.14),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x140F2744),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        _bestDistance > 0
                            ? 'Best $_bestScore · ${_bestDistance}m'
                            : 'Best $_bestScore',
                        style: const TextStyle(
                          color: GameColors.brandNavy,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          Positioned(
            top: compact ? 62 : math.max(20.0, _groundTop * 0.05),
            left: 12,
            right: 12,
            child: IgnorePointer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: compact ? 38 : 46,
                          height: compact ? 38 : 46,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(compact ? 11 : 13),
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x380E2544),
                                blurRadius: 10,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(compact ? 9 : 11),
                            child: Image.asset(
                              'assets/images/app_logo.png',
                              width: compact ? 34 : 42,
                              height: compact ? 34 : 42,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const ColoredBox(
                                color: GameColors.skyTop,
                                child: Icon(
                                  Icons.flutter_dash,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _OutlinedText(
                          text: 'TAP FLYING BIRD',
                          fontSize: compact ? 25 : 36,
                          strokeWidth: compact ? 6 : 7,
                          fillColor: GameColors.scoreRed,
                          strokeColor: Colors.white,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _LevelProgressBadge(
                    level: _playerLevel,
                    totalPillars: _totalPillars,
                    diamonds: _diamonds,
                    bestScore: _bestScore,
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: GamePhysics.groundHeight + 8,
            left: 12,
            right: 12,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: compact ? 420 : 520,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(compact ? 10 : 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: GameColors.panelBorder.withValues(alpha: 0.14),
                          width: 1.2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x260F2744),
                            blurRadius: 24,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _RankProgressButton(
                            badge: _currentRankBadge,
                            goldenHearts: _goldenHearts,
                            onPressed: () {
                              _sfx.play(GameSfx.swoosh);
                              setState(() {
                                _showRankLadder = true;
                              });
                            },
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: _BirdsScreenButton(
                                  selectedBird: _birdSkin,
                                  selectedPremiumSkin: _selectedPremiumSkin,
                                  selectedMap: _selectedMap,
                                  diamonds: _diamonds,
                                  totalHearts: _totalHeartsCollected,
                                  purchasedBirds: _purchasedBirds,
                                  birdUpgrades: _birdUpgrades,
                                  onPressed: _openBirdsScreen,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _MapsScreenButton(
                                  selectedMap: _selectedMap,
                                  unlockedMaps: _unlockedMaps,
                                  diamonds: _diamonds,
                                  onPressed: _openMapsScreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: _HomeQuickNavButton(
                                  icon: Icons.emoji_events_rounded,
                                  iconColor: GameColors.accentGold,
                                  label: 'Leaderboard',
                                  trailing: playerRow != null
                                      ? '#${playerRow.rank} · ${playerRow.medalName}'
                                      : '',
                                  onPressed: () {
                                    _sfx.play(GameSfx.swoosh);
                                    setState(() {
                                      _leaderboardTab = 0;
                                      _showLeaderboardModal = true;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _HomeQuickNavButton(
                                  icon: Icons.settings_rounded,
                                  iconColor: const Color(0xFF0284C7),
                                  label: 'Settings',
                                  trailing: _difficulty.label,
                                  onPressed: () {
                                    _sfx.play(GameSfx.swoosh);
                                    setState(() {
                                      _showSettingsModal = true;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _ModeSelector(
                            selected: _mode,
                            compact: compact,
                            onSelected: (GameMode mode) {
                              _sfx.play(GameSfx.swoosh);
                              setState(() {
                                _mode = mode;
                              });
                              _persistProgress(immediate: true);
                              _focusNode.requestFocus();
                            },
                          ),
                          const SizedBox(height: 6),
                          if (_mode == GameMode.dailyChallenge)
                            Material(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                onTap: () {
                                  _sfx.play(GameSfx.swoosh);
                                  setState(() {
                                    _showDailyBoard = true;
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: double.infinity,
                                  constraints:
                                      const BoxConstraints(minHeight: 40),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: GameColors.accentGold
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        'Daily Board',
                                        style: TextStyle(
                                          color: Color(0xFF92400E),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      if (_dailyStorage.bestScore > 0) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: GameColors.accentGold,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'Best ${_dailyStorage.bestScore}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            )
                          else
                            _DifficultySelector(
                              selected: _difficulty,
                              onSelected: (DifficultyLevel difficulty) {
                                _sfx.play(GameSfx.swoosh);
                                setState(() {
                                  _difficulty = difficulty;
                                });
                                _persistProgress(immediate: true);
                                _focusNode.requestFocus();
                              },
                            ),
                          const SizedBox(height: 8),
                          Material(
                            color: GameColors.accentSky,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: _flap,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 48,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0xFF0369A1),
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'PLAY',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.2,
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
                    const SizedBox(height: 6),
                    IgnorePointer(
                      child: Text(
                        _mode == GameMode.dailyChallenge
                            ? '${_dailyCourse.title} (${_dailyCourse.pipeSpeed.round()} px/s · ${_dailyCourse.pipeGap.round()}px gap) · Tap Play, Sky, or Space'
                            : '${_difficulty.label} · ${_currentRankBadge.label} · ${_isHomeMatch ? '★ Home Match · ' : ''}Tap Play, Sky, or Space',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: GameColors.brandNavy.withValues(alpha: 0.88),
                          fontSize: compact ? 10.5 : 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPausedOverlay() {
    return Container(
      color: GameColors.brandNavy.withValues(alpha: 0.45),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        child: _Modern3DCard(
          width: 330,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Game Paused',
                style: TextStyle(
                  color: GameColors.brandNavy,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '#${_selectedMap.stageNumber} ${_selectedMap.label} · ${_activeBirdProfile.label}',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: _TactileButton(
                  label: 'Resume',
                  color: GameColors.pipeMid,
                  shadowColor: GameColors.pipeShadowRight,
                  onPressed: _togglePause,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _TactileButton(
                      label: 'Restart',
                      color: GameColors.accentCoral,
                      shadowColor: GameColors.accentCoralDark,
                      onPressed: _restartRunImmediately,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Material(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: _startNewRunImmediately,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color:
                                  GameColors.panelBorder.withValues(alpha: 0.14),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFFCBD5E1),
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Text(
                            'Home',
                            style: TextStyle(
                              color: GameColors.brandNavy,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Material(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: () {
                    _sfx.play(GameSfx.swoosh);
                    setState(() {
                      _showSettingsModal = true;
                    });
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.6),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.settings_rounded,
                          size: 18,
                          color: Color(0xFF0369A1),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Settings & Audio',
                          style: TextStyle(
                            color: Color(0xFF0369A1),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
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
    );
  }

  Widget _buildGameOverOverlay() {
    final List<RankedEconomyLeaderboardRow> leaderboardRows =
        EconomyLeaderboardService.buildLeaderboard(
      level: _playerLevel,
      heartsRemaining: _lastHeartsRemaining,
      diamonds: _diamonds,
      achievementsCount: _unlockedAchievements.length,
      bestScore: _bestScore,
      totalPillars: _totalPillars,
    );
    RankedEconomyLeaderboardRow? playerRow;
    for (final RankedEconomyLeaderboardRow r in leaderboardRows) {
      if (r.entry.isPlayer) {
        playerRow = r;
        break;
      }
    }
    final MedalTier medal = playerRow?.medal ?? MedalTier.none;

    return Container(
      color: GameColors.brandNavy.withValues(alpha: 0.40),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _OutlinedText(
              text: 'GAME OVER',
              fontSize: 38,
              strokeWidth: 7,
              fillColor: GameColors.scoreRed,
              strokeColor: Colors.white,
            ),
            const SizedBox(height: 12),
            _Modern3DCard(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        _mode == GameMode.dailyChallenge
                            ? '${_mode.label} · ${_dailyCourse.title} · ${_activeBirdProfile.label}'
                            : '${_mode.label} · ${_difficulty.label} · ${_activeBirdProfile.label}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: GameColors.accentSky,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const DiamondIcon(size: 12),
                        const SizedBox(width: 3),
                        Text(
                          '$_diamonds',
                          style: const TextStyle(
                            color: Color(0xFF0369A1),
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        const Text(
                          'RANK MEDAL',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MedalBadge(tier: medal),
                        const SizedBox(height: 6),
                        Text(
                          medal.label,
                          style: const TextStyle(
                            color: GameColors.brandNavy,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Rank #${playerRow?.rank ?? '-'}',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'SCORE',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                          Text(
                            '$_score',
                            style: const TextStyle(
                              color: GameColors.brandNavy,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (_isNewBest)
                                Container(
                                  margin: const EdgeInsets.only(right: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: GameColors.accentCoral,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'NEW',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              const Text(
                                'BEST',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '$_bestScore',
                            style: const TextStyle(
                              color: GameColors.brandNavy,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '+$_diamondsEarnedRun',
                                style: const TextStyle(
                                  color: Color(0xFF0369A1),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const DiamondIcon(size: 12),
                              Text(
                                ' · ${_distanceMeters}m (${_bestDistance}m) · $_pillarsClearedRun p',
                                style: const TextStyle(
                                  color: Color(0xFF0369A1),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          if (_mode.heartsEnabled) ...[
                            const SizedBox(height: 2),
                            Text(
                              '$_heartsRemaining ♥ left · +$_heartsCollected lifeline ♥',
                              style: const TextStyle(
                                color: GameColors.heartRed,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_mode == GameMode.dailyChallenge) ...[
                  Builder(
                    builder: (BuildContext context) {
                      final List<DailyLeaderboardRow> rows =
                          DailyChallengeService.buildLeaderboard(_dailyStorage);
                      DailyLeaderboardRow? bestRow;
                      for (final DailyLeaderboardRow row in rows) {
                        if (row.isPlayerBest) {
                          bestRow = row;
                          break;
                        }
                      }
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: GameColors.accentGold.withValues(alpha: 0.65),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '${_dailyCourse.title} (${_dailyCourse.dateKey})',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF92400E),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      if (_isNewDailyBest) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: GameColors.accentGold,
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            'DAILY BEST',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Today's Best: ${_dailyStorage.bestScore} · Rank #${bestRow?.rank ?? '-'} · ${_dailyStorage.attempts} runs",
                                    style: const TextStyle(
                                      color: Color(0xFF78350F),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () {
                                _sfx.play(GameSfx.swoosh);
                                setState(() {
                                  _showDailyBoard = true;
                                });
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                backgroundColor: GameColors.brandNavy,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text(
                                'Daily Board',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
                _LevelProgressBadge(
                  level: _playerLevel,
                  totalPillars: _totalPillars,
                  diamonds: _diamonds,
                  fullWidth: true,
                ),
                const SizedBox(height: 8),
                _RankProgressButton(
                  badge: _currentRankBadge,
                  goldenHearts: _goldenHearts,
                  earnedRun: _goldenHeartsEarnedRun,
                  onPressed: () {
                    _sfx.play(GameSfx.swoosh);
                    setState(() {
                      _showRankLadder = true;
                    });
                  },
                ),
                if (_runUnlockedRank != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _runUnlockedRank!.category.badgeBgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _runUnlockedRank!.category.primaryColor,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 26,
                          height: 26,
                          child: CustomPaint(
                            painter: RankBadgePainter(badge: _runUnlockedRank!),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Rank Promoted: ${_runUnlockedRank!.label}! (${_runUnlockedRank!.difficultySummary})',
                            style: TextStyle(
                              color: _runUnlockedRank!.category.darkColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_runUnlockedAchievements.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final AchievementDef ach in _runUnlockedAchievements)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF38BDF8),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.workspace_premium_rounded,
                            color: Color(0xFF0369A1),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Achievement: ${ach.title} (+${ach.diamondReward}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF0C4A6E),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const DiamondIcon(size: 12),
                                const Text(
                                  ')',
                                  style: TextStyle(
                                    color: Color(0xFF0C4A6E),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _TactileButton(
                        label: 'Leaderboard',
                        color: GameColors.brandNavy,
                        shadowColor: const Color(0xFF0A1B36),
                        onPressed: () {
                          _sfx.play(GameSfx.swoosh);
                          setState(() {
                            _leaderboardTab = 0;
                            _showLeaderboardModal = true;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TactileButton(
                        label: 'Play Again',
                        color: GameColors.accentCoral,
                        shadowColor: GameColors.accentCoralDark,
                        onPressed: _startNewRunImmediately,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildDailyBoardOverlay() {
    final DailyCourseProfile course = _dailyCourse;
    final List<DailyLeaderboardRow> rows =
        DailyChallengeService.buildLeaderboard(_dailyStorage);
    DailyLeaderboardRow? bestRow;
    for (final DailyLeaderboardRow row in rows) {
      if (row.isPlayerBest) {
        bestRow = row;
        break;
      }
    }

    return Container(
      color: GameColors.brandNavy.withValues(alpha: 0.45),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: _Modern3DCard(
          width: 380,
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DAILY CHALLENGE · ${course.dateKey}',
                        style: const TextStyle(
                          color: GameColors.accentGold,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        course.title,
                        style: const TextStyle(
                          color: GameColors.brandNavy,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Seed #${course.seed.toRadixString(16).toUpperCase()} · Reset in ${DailyChallengeService.getCountdownToReset()}',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _showDailyBoard = false;
                    });
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: const Color(0xFFF1F5F9),
                    foregroundColor: GameColors.brandNavy,
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _DailyStatBox(
                    label: 'DAILY BEST',
                    value: '${_dailyStorage.bestScore}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DailyStatBox(
                    label: 'YOUR RANK',
                    value: bestRow != null ? '#${bestRow.rank}' : '—',
                    accent: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DailyStatBox(
                    label: 'ATTEMPTS',
                    value: '${_dailyStorage.attempts}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: rows.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (BuildContext context, int index) {
                  final DailyLeaderboardRow row = rows[index];
                  final Color bg = row.isPlayerBest
                      ? const Color(0xFFFEF3C7)
                      : (row.isPlayer
                          ? const Color(0xFFE0F2FE)
                          : const Color(0xFFF8FAFC));
                  final Color border = row.isPlayerBest
                      ? GameColors.accentGold
                      : (row.isPlayer
                          ? GameColors.accentSky.withValues(alpha: 0.5)
                          : GameColors.panelBorder.withValues(alpha: 0.1));
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: row.rank == 1
                                ? GameColors.accentGold
                                : (row.isPlayer
                                    ? GameColors.accentSky
                                    : const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            '${row.rank}',
                            style: TextStyle(
                              color: row.rank == 1 || row.isPlayer
                                  ? Colors.white
                                  : const Color(0xFF475569),
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: GameColors.brandNavy,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                row.subtitle,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${row.score}',
                          style: const TextStyle(
                            color: GameColors.brandNavy,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _TactileButton(
                    label: "Play Today's Seed",
                    color: GameColors.accentSky,
                    shadowColor: GameColors.accentSkyDark,
                    onPressed: () {
                      _mode = GameMode.dailyChallenge;
                      _startNewRunImmediately();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildRankLadderOverlay() {
    final RankBadge current = _currentRankBadge;
    final RankBadge? next = RankBadge.nextAfter(current);
    final double progress = RankBadge.progressInRank(_goldenHearts);

    return Container(
      color: GameColors.brandNavy.withValues(alpha: 0.48),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: _Modern3DCard(
          width: 410,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: CustomPaint(
                      painter: RankBadgePainter(badge: current),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'COMPETITIVE RANK LADDER',
                          style: TextStyle(
                            color: Color(0xFFB45309),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          current.label,
                          style: TextStyle(
                            color: current.category.darkColor,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          next != null
                              ? '$_goldenHearts / ${next.requiredGoldenHearts} Golden ♥ to ${next.label}'
                              : '$_goldenHearts Golden ♥ · Peak Grandmaster Tier!',
                          style: const TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _showRankLadder = false;
                      });
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: const Color(0xFFF1F5F9),
                      foregroundColor: GameColors.brandNavy,
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    current.category.primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
                  ),
                ),
                child: const Text(
                  'Rare Golden Hearts spawn on maps (1 in every 4 heart spawns, every 40 pillars in Classic) plus at 25-point score milestones. Higher ranks tighten pipe gaps and boost speed.',
                  style: TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int index = 0;
                          index < RankBadge.values.length;
                          index++) ...[
                        if (index > 0) const SizedBox(height: 6),
                        Builder(
                          builder: (BuildContext context) {
                            final RankBadge b = RankBadge.values[index];
                            final bool isCurrent = b.index == current.index;
                            final bool unlocked =
                                _goldenHearts >= b.requiredGoldenHearts;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? b.category.badgeBgColor
                                    : (unlocked
                                        ? const Color(0xFFF8FAFC)
                                        : const Color(0xFFF1F5F9)),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isCurrent
                                      ? b.category.primaryColor
                                      : GameColors.panelBorder
                                          .withValues(alpha: 0.12),
                                  width: isCurrent ? 1.8 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 30,
                                    height: 30,
                                    child: CustomPaint(
                                      painter: RankBadgePainter(
                                        badge: b,
                                        locked: !unlocked,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              b.label,
                                              style: TextStyle(
                                                color: unlocked
                                                    ? b.category.darkColor
                                                    : const Color(0xFF64748B),
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            if (isCurrent) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 5,
                                                  vertical: 1.5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      b.category.primaryColor,
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: const Text(
                                                  'CURRENT',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 8.5,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        Text(
                                          b.difficultySummary,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF64748B),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: unlocked
                                          ? const Color(0xFFFEF3C7)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: unlocked
                                            ? const Color(0xFFF59E0B)
                                            : const Color(0xFFCBD5E1),
                                      ),
                                    ),
                                    child: Text(
                                      '${b.requiredGoldenHearts} ♥',
                                      style: TextStyle(
                                        color: unlocked
                                            ? const Color(0xFF92400E)
                                            : const Color(0xFF64748B),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardOverlay() {
    final List<RankedEconomyLeaderboardRow> rows =
        EconomyLeaderboardService.buildLeaderboard(
      level: _playerLevel,
      heartsRemaining: _lastHeartsRemaining,
      diamonds: _diamonds,
      achievementsCount: _unlockedAchievements.length,
      bestScore: _bestScore,
      totalPillars: _totalPillars,
    );

    return Container(
      color: GameColors.brandNavy.withValues(alpha: 0.48),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        child: SingleChildScrollView(
          child: _Modern3DCard(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'PLAYER STANDINGS',
                            style: TextStyle(
                              color: GameColors.accentSky,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Leaderboard & Achievements',
                            style: TextStyle(
                              color: GameColors.brandNavy,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _showLeaderboardModal = false;
                        });
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: const Color(0xFFF1F5F9),
                        foregroundColor: GameColors.brandNavy,
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _leaderboardTab = 0),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _leaderboardTab == 0
                                  ? GameColors.brandNavy
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Leaderboard',
                              style: TextStyle(
                                color: _leaderboardTab == 0
                                    ? Colors.white
                                    : GameColors.brandNavy,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _leaderboardTab = 1),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _leaderboardTab == 1
                                  ? GameColors.brandNavy
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Achievements (${_unlockedAchievements.length}/${AchievementDef.all.length})',
                              style: TextStyle(
                                color: _leaderboardTab == 1
                                    ? Colors.white
                                    : GameColors.brandNavy,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (_leaderboardTab == 0) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Ranked by: 1. Highest Level → 2. Lowest Remaining ♥ → 3. Highest Diamonds → 4. Achievements & Best\nRank Medals: #1 Platinum · #2 Diamond · #3 Gold · #4 Silver · #5 Bronze · #6+ No Medal',
                      style: TextStyle(
                        color: Color(0xFF0369A1),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (BuildContext context, int index) {
                        final RankedEconomyLeaderboardRow row = rows[index];
                        final EconomyLeaderboardEntry e = row.entry;
                        final MedalTier medal = row.medal;
                        final Color rowBg = switch (medal) {
                          MedalTier.platinum => const Color(0xFFF1F5F9),
                          MedalTier.diamond => const Color(0xFFEFF6FF),
                          MedalTier.gold => const Color(0xFFFFFBEB),
                          MedalTier.silver => const Color(0xFFF8FAFC),
                          MedalTier.bronze => const Color(0xFFFFF7ED),
                          MedalTier.none => e.isPlayer
                              ? const Color(0xFFE0F2FE)
                              : const Color(0xFFF8FAFC),
                        };
                        final Color rowBorder = switch (medal) {
                          MedalTier.platinum => const Color(0xFF64748B),
                          MedalTier.diamond => const Color(0xFF38BDF8),
                          MedalTier.gold => const Color(0xFFF59E0B),
                          MedalTier.silver => const Color(0xFF94A3B8),
                          MedalTier.bronze => const Color(0xFFCD7F32),
                          MedalTier.none => e.isPlayer
                              ? const Color(0xFF0284C7)
                              : GameColors.panelBorder.withValues(alpha: 0.12),
                        };
                        final Color badgeBg = switch (medal) {
                          MedalTier.platinum => const Color(0xFF334155),
                          MedalTier.diamond => const Color(0xFF0284C7),
                          MedalTier.gold => const Color(0xFFD97706),
                          MedalTier.silver => const Color(0xFF64748B),
                          MedalTier.bronze => const Color(0xFFB45309),
                          MedalTier.none => e.isPlayer
                              ? const Color(0xFF0284C7)
                              : const Color(0xFFE2E8F0),
                        };
                        final Color medalTextColor = switch (medal) {
                          MedalTier.platinum => const Color(0xFF334155),
                          MedalTier.diamond => const Color(0xFF0369A1),
                          MedalTier.gold => const Color(0xFFB45309),
                          MedalTier.silver => const Color(0xFF475569),
                          MedalTier.bronze => const Color(0xFF9A3412),
                          MedalTier.none => const Color(0xFF64748B),
                        };
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: rowBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: rowBorder,
                              width: medal != MedalTier.none || e.isPlayer
                                  ? 1.5
                                  : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: badgeBg,
                                ),
                                child: Text(
                                  '#${row.rank}',
                                  style: TextStyle(
                                    color: medal != MedalTier.none || e.isPlayer
                                        ? Colors.white
                                        : const Color(0xFF475569),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              _MedalBadge(tier: medal, size: 32),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.isPlayer ? '${e.name} (You)' : e.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: GameColors.brandNavy,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      '${row.medalName} · Best ${e.bestScore} · ${e.totalPillars}p',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: medalTextColor,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'LV ${e.level} · ${e.heartsRemaining}♥',
                                    style: const TextStyle(
                                      color: GameColors.brandNavy,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${e.diamonds}',
                                        style: const TextStyle(
                                          color: Color(0xFF0369A1),
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      const DiamondIcon(size: 11),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ] else ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 310),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: AchievementDef.all.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (BuildContext context, int index) {
                      final AchievementDef ach = AchievementDef.all[index];
                      final bool earned =
                          _unlockedAchievements.contains(ach.id);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: earned
                              ? const Color(0xFFF0FDF4)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: earned
                                ? const Color(0xFF22C55E)
                                : GameColors.panelBorder.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              earned
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: earned
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFF94A3B8),
                              size: 20,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ach.title,
                                    style: const TextStyle(
                                      color: GameColors.brandNavy,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    ach.description,
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '+${ach.diamondReward}',
                                    style: const TextStyle(
                                      color: Color(0xFF0369A1),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  const DiamondIcon(size: 11),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildSettingsOverlay() {
    return Container(
      color: GameColors.brandNavy.withValues(alpha: 0.48),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        child: SingleChildScrollView(
          child: _Modern3DCard(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PREFERENCES',
                            style: TextStyle(
                              color: Color(0xFF0284C7),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Game Settings',
                            style: TextStyle(
                              color: GameColors.brandNavy,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () {
                          _sfx.play(GameSfx.swoosh);
                          setState(() => _showSettingsModal = false);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.close_rounded,
                            color: GameColors.brandNavy,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: GameColors.panelBorder.withValues(alpha: 0.12),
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
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Flaps, scores, purchases & milestones',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _sfx.sfxEnabled,
                        activeColor: const Color(0xFF0284C7),
                        onChanged: (_) => _toggleSfxEnabled(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: GameColors.panelBorder.withValues(alpha: 0.12),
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
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Background music & overall volume',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: !_sfx.muted,
                        activeColor: const Color(0xFF10B981),
                        onChanged: (_) => _toggleMute(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: GameColors.panelBorder.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Arcade Difficulty',
                        style: TextStyle(
                          color: GameColors.brandNavy,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _DifficultySelector(
                        selected: _difficulty,
                        onSelected: (DifficultyLevel difficulty) {
                          _sfx.play(GameSfx.swoosh);
                          setState(() => _difficulty = difficulty);
                          _persistProgress(immediate: true);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Material(
                  color: GameColors.brandNavy,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () {
                      _sfx.play(GameSfx.swoosh);
                      setState(() => _showSettingsModal = false);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlinedText extends StatelessWidget {
  const _OutlinedText({
    required this.text,
    required this.fontSize,
    required this.strokeWidth,
    required this.fillColor,
    required this.strokeColor,
  });

  final String text;
  final double fontSize;
  final double strokeWidth;
  final Color fillColor;
  final Color strokeColor;

  @override
  Widget build(BuildContext context) {
    final TextStyle base = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: 1.4,
      height: 1.05,
    );

    return Stack(
      children: [
        Transform.translate(
          offset: const Offset(0, 4),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: base.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = strokeWidth
                ..strokeJoin = StrokeJoin.round
                ..color = const Color(0xFF0E2544).withValues(alpha: 0.28),
            ),
          ),
        ),
        Text(
          text,
          textAlign: TextAlign.center,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = strokeColor,
          ),
        ),
        Text(
          text,
          textAlign: TextAlign.center,
          style: base.copyWith(color: fillColor),
        ),
      ],
    );
  }
}

class _HudIconButton extends StatefulWidget {
  const _HudIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  State<_HudIconButton> createState() => _HudIconButtonState();
}

class _HudIconButtonState extends State<_HudIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 0.88)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 0.88, end: 1.14)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 38,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.14, end: 1.0)
          .chain(CurveTween(curve: Curves.easeInOut)),
      weight: 32,
    ),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0.0);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Tooltip(
        message: widget.tooltip,
        child: Material(
          color: Colors.white.withValues(alpha: 0.94),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: GameColors.panelBorder.withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: InkWell(
            onTap: _handleTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1E0F2744),
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                widget.icon,
                color: GameColors.brandNavy,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BirdsScreenButton extends StatelessWidget {
  const _BirdsScreenButton({
    required this.selectedBird,
    required this.selectedMap,
    required this.diamonds,
    required this.totalHearts,
    required this.onPressed,
    this.selectedPremiumSkin,
    this.purchasedBirds = const <String>[],
    this.birdUpgrades = const <String, int>{},
  });

  final BirdSkin selectedBird;
  final PremiumBirdSkin? selectedPremiumSkin;
  final GameMap selectedMap;
  final int diamonds;
  final int totalHearts;
  final List<String> purchasedBirds;
  final Map<String, int> birdUpgrades;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final String activeKey = selectedPremiumSkin?.name ?? selectedBird.name;
    final int upgLv = HeartProgression.birdUpgradeLevelFor(activeKey, birdUpgrades);
    final ActiveBirdProfile profile = ActiveBirdProfile.resolve(
      selectedBird,
      selectedPremiumSkin,
      totalHearts,
      upgLv,
    );
    final int unlockedCount = BirdSkin.values
        .where((BirdSkin b) => HeartProgression.isBirdUnlocked(
              b,
              purchasedIds: purchasedBirds,
            ))
        .length;
    final bool isMatch =
        HeartProgression.isHomeTurfMatch(selectedBird, selectedMap);

    return Material(
      color: isMatch
          ? const Color(0xFFF0FDF4)
          : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isMatch
                  ? const Color(0xFF22C55E).withValues(alpha: 0.65)
                  : GameColors.panelBorder.withValues(alpha: 0.14),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                height: 24,
                child: CustomPaint(
                  painter: BirdPreviewPainter(
                    skin: selectedBird,
                    premiumSkin: selectedPremiumSkin,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Birds · ${profile.label}${upgLv > 0 ? ' +$upgLv' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GameColors.brandNavy,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            isMatch
                                ? '★ $unlockedCount/${BirdSkin.values.length} · ${profile.maxHearts}♥ · '
                                : '$unlockedCount/${BirdSkin.values.length} · ${profile.maxHearts}♥ · ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isMatch
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFF64748B),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const DiamondIcon(size: 10),
                        const SizedBox(width: 2),
                        Text(
                          '$diamonds',
                          style: TextStyle(
                            color: isMatch
                                ? const Color(0xFF15803D)
                                : const Color(0xFF64748B),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Color(0xFF64748B),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.selected,
    required this.compact,
    required this.onSelected,
  });

  final GameMode selected;
  final bool compact;
  final ValueChanged<GameMode> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget buildBtn(GameMode mode) {
      final bool active = mode == selected;
      final Color activeColor = mode == GameMode.dailyChallenge
          ? GameColors.accentGold
          : GameColors.accentSky;
      return Material(
        color: active ? activeColor : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => onSelected(mode),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              mode.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? Colors.white : GameColors.brandNavy,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      );
    }

    final List<GameMode> modes = GameMode.values;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.1),
        ),
      ),
      child: compact
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: buildBtn(modes[0])),
                    const SizedBox(width: 4),
                    Expanded(child: buildBtn(modes[1])),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(child: buildBtn(modes[2])),
                    const SizedBox(width: 4),
                    Expanded(child: buildBtn(modes[3])),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                for (int i = 0; i < modes.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(child: buildBtn(modes[i])),
                ],
              ],
            ),
    );
  }
}

class _DifficultySelector extends StatelessWidget {
  const _DifficultySelector({
    required this.selected,
    required this.onSelected,
  });

  final DifficultyLevel selected;
  final ValueChanged<DifficultyLevel> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          for (int i = 0; i < DifficultyLevel.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Builder(
                builder: (BuildContext context) {
                  final DifficultyLevel diff = DifficultyLevel.values[i];
                  final bool active = diff == selected;
                  return Material(
                    color: active ? diff.accentColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: () => onSelected(diff),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 36),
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
                            color: active ? Colors.white : GameColors.brandNavy,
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
    );
  }
}

class _Modern3DCard extends StatelessWidget {
  const _Modern3DCard({
    required this.width,
    required this.child,
  });

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: GameColors.panelSurface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: GameColors.panelBorder.withValues(alpha: 0.14),
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x300F2744),
              blurRadius: 28,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _TactileButton extends StatelessWidget {
  const _TactileButton({
    required this.label,
    required this.color,
    required this.shadowColor,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final Color shadowColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _MedalBadge extends StatelessWidget {
  const _MedalBadge({
    required this.tier,
    this.size = 58.0,
  });

  final MedalTier tier;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RankMedalPainter(tier: tier),
      ),
    );
  }
}

class _RankMedalPainter extends CustomPainter {
  const _RankMedalPainter({required this.tier});

  final MedalTier tier;

  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / 36.0;
    final double sy = size.height / 36.0;
    Offset p(double x, double y) => Offset(x * sx, y * sy);

    if (tier == MedalTier.none) {
      final Paint fill = Paint()..color = const Color(0xFFF1F5F9);
      final Paint rim = Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (1.6 * sx).clamp(1.0, 2.6);
      canvas.drawCircle(p(18, 19), 11.5 * sx, fill);
      canvas.drawCircle(p(18, 19), 11.5 * sx, rim);
      canvas.drawLine(
        p(13.5, 19),
        p(22.5, 19),
        Paint()
          ..color = const Color(0xFF94A3B8)
          ..strokeWidth = (2.2 * sx).clamp(1.2, 3.0)
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    final Color ribbonL;
    final Color ribbonR;
    final Color ribbonStripe;
    final Color rimHi;
    final Color rimMid;
    final Color rimLo;
    final Color faceHi;
    final Color faceMid;
    final Color faceLo;
    final Color strokeCol;

    switch (tier) {
      case MedalTier.platinum:
        ribbonL = const Color(0xFF0F172A);
        ribbonR = const Color(0xFF1E293B);
        ribbonStripe = const Color(0xFF38BDF8);
        rimHi = Colors.white;
        rimMid = const Color(0xFFCBD5E1);
        rimLo = const Color(0xFF64748B);
        faceHi = Colors.white;
        faceMid = const Color(0xFFE2E8F0);
        faceLo = const Color(0xFF94A3B8);
        strokeCol = const Color(0xFF334155);
      case MedalTier.diamond:
        ribbonL = const Color(0xFF1E3A8A);
        ribbonR = const Color(0xFF1D4ED8);
        ribbonStripe = const Color(0xFF7DD3FC);
        rimHi = const Color(0xFFE0F2FE);
        rimMid = const Color(0xFF38BDF8);
        rimLo = const Color(0xFF0369A1);
        faceHi = const Color(0xFFE0F2FE);
        faceMid = const Color(0xFF0EA5E9);
        faceLo = const Color(0xFF075985);
        strokeCol = const Color(0xFF0C4A6E);
      case MedalTier.gold:
        ribbonL = const Color(0xFFB91C1C);
        ribbonR = const Color(0xFF991B1B);
        ribbonStripe = const Color(0xFFFDE68A);
        rimHi = const Color(0xFFFEF3C7);
        rimMid = const Color(0xFFF59E0B);
        rimLo = const Color(0xFFB45309);
        faceHi = const Color(0xFFFEF9C3);
        faceMid = const Color(0xFFFBBF24);
        faceLo = const Color(0xFFD97706);
        strokeCol = const Color(0xFF78350F);
      case MedalTier.silver:
        ribbonL = const Color(0xFF334155);
        ribbonR = const Color(0xFF1E293B);
        ribbonStripe = const Color(0xFFE2E8F0);
        rimHi = Colors.white;
        rimMid = const Color(0xFFCBD5E1);
        rimLo = const Color(0xFF64748B);
        faceHi = const Color(0xFFF8FAFC);
        faceMid = const Color(0xFFCBD5E1);
        faceLo = const Color(0xFF94A3B8);
        strokeCol = const Color(0xFF475569);
      case MedalTier.bronze:
        ribbonL = const Color(0xFF7C2D12);
        ribbonR = const Color(0xFF9A3412);
        ribbonStripe = const Color(0xFFFED7AA);
        rimHi = const Color(0xFFFFEDD5);
        rimMid = const Color(0xFFEA9B56);
        rimLo = const Color(0xFF9A3412);
        faceHi = const Color(0xFFFED7AA);
        faceMid = const Color(0xFFCD7F32);
        faceLo = const Color(0xFF9A3412);
        strokeCol = const Color(0xFF7C2D12);
      case MedalTier.none:
        return;
    }

    // Ribbon
    final Path leftRibbon = Path()
      ..moveTo(10 * sx, 2 * sy)
      ..lineTo(16 * sx, 2 * sy)
      ..lineTo(18 * sx, 10 * sy)
      ..lineTo(13 * sx, 10 * sy)
      ..close();
    canvas.drawPath(leftRibbon, Paint()..color = ribbonL);

    final Path rightRibbon = Path()
      ..moveTo(20 * sx, 2 * sy)
      ..lineTo(26 * sx, 2 * sy)
      ..lineTo(23 * sx, 10 * sy)
      ..lineTo(18 * sx, 10 * sy)
      ..close();
    canvas.drawPath(rightRibbon, Paint()..color = ribbonR);

    final Paint stripePaint = Paint()
      ..color = ribbonStripe.withValues(alpha: 0.85);
    canvas.drawPath(
      Path()
        ..moveTo(12.5 * sx, 2 * sy)
        ..lineTo(14.3 * sx, 2 * sy)
        ..lineTo(16.3 * sx, 10 * sy)
        ..lineTo(14.8 * sx, 10 * sy)
        ..close(),
      stripePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(21.7 * sx, 2 * sy)
        ..lineTo(23.5 * sx, 2 * sy)
        ..lineTo(21.2 * sx, 10 * sy)
        ..lineTo(19.7 * sx, 10 * sy)
        ..close(),
      stripePaint,
    );

    // Outer metallic rim
    final Rect medalRect = Rect.fromCircle(center: p(18, 21), radius: 12 * sx);
    canvas.drawCircle(
      p(18, 22),
      12 * sx,
      Paint()..color = const Color(0x330F2744),
    );
    canvas.drawCircle(
      p(18, 21),
      12 * sx,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[rimHi, rimMid, rimLo],
        ).createShader(medalRect),
    );
    canvas.drawCircle(
      p(18, 21),
      12 * sx,
      Paint()
        ..color = strokeCol
        ..style = PaintingStyle.stroke
        ..strokeWidth = (1.4 * sx).clamp(0.9, 2.2),
    );

    // Inner medallion face
    final Rect faceRect = Rect.fromCircle(center: p(18, 21), radius: 9.2 * sx);
    canvas.drawCircle(
      p(18, 21),
      9.2 * sx,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[faceHi, faceMid, faceLo],
        ).createShader(faceRect),
    );

    // Tier emblem centerpiece
    if (tier == MedalTier.diamond) {
      final Path gem = Path()
        ..moveTo(14 * sx, 16 * sy)
        ..lineTo(22 * sx, 16 * sy)
        ..lineTo(25 * sx, 19.8 * sy)
        ..lineTo(18 * sx, 27.2 * sy)
        ..lineTo(11 * sx, 19.8 * sy)
        ..close();
      canvas.drawPath(gem, Paint()..color = const Color(0xFFE0F2FE));
      canvas.drawPath(
        Path()
          ..moveTo(14 * sx, 16 * sy)
          ..lineTo(22 * sx, 16 * sy)
          ..lineTo(20.2 * sx, 19.8 * sy)
          ..lineTo(15.8 * sx, 19.8 * sy)
          ..close(),
        Paint()..color = Colors.white,
      );
      canvas.drawPath(
        Path()
          ..moveTo(15.8 * sx, 19.8 * sy)
          ..lineTo(20.2 * sx, 19.8 * sy)
          ..lineTo(18 * sx, 27.2 * sy)
          ..close(),
        Paint()..color = const Color(0xFF0284C7),
      );
      canvas.drawPath(
        gem,
        Paint()
          ..color = const Color(0xFF0C4A6E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.0 * sx).clamp(0.7, 1.6),
      );
    } else if (tier == MedalTier.silver) {
      final Path shield = Path()
        ..moveTo(18 * sx, 15.1 * sy)
        ..lineTo(22.2 * sx, 17 * sy)
        ..lineTo(21.4 * sx, 22.3 * sy)
        ..lineTo(18 * sx, 25.7 * sy)
        ..lineTo(14.6 * sx, 22.3 * sy)
        ..lineTo(13.8 * sx, 17 * sy)
        ..close();
      canvas.drawPath(shield, Paint()..color = Colors.white);
      canvas.drawPath(
        shield,
        Paint()
          ..color = const Color(0xFF475569)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.1 * sx).clamp(0.7, 1.8),
      );
    } else {
      if (tier == MedalTier.platinum) {
        final Path crown = Path()
          ..moveTo(14 * sx, 14.3 * sy)
          ..lineTo(15.2 * sx, 12 * sy)
          ..lineTo(18 * sx, 13.7 * sy)
          ..lineTo(20.8 * sx, 12 * sy)
          ..lineTo(22 * sx, 14.3 * sy)
          ..close();
        canvas.drawPath(crown, Paint()..color = const Color(0xFF0284C7));
      }
      final Path star = Path()
        ..moveTo(18 * sx, 15.0 * sy)
        ..lineTo(19.6 * sx, 18.5 * sy)
        ..lineTo(23.5 * sx, 18.9 * sy)
        ..lineTo(20.6 * sx, 21.5 * sy)
        ..lineTo(21.4 * sx, 25.3 * sy)
        ..lineTo(18 * sx, 23.3 * sy)
        ..lineTo(14.6 * sx, 25.3 * sy)
        ..lineTo(15.4 * sx, 21.5 * sy)
        ..lineTo(12.5 * sx, 18.9 * sy)
        ..lineTo(16.4 * sx, 18.5 * sy)
        ..close();
      final Color starFill = switch (tier) {
        MedalTier.platinum => Colors.white,
        MedalTier.gold => const Color(0xFFFFFBEB),
        MedalTier.bronze => const Color(0xFFFFEDD5),
        _ => Colors.white,
      };
      final Color starBorder = switch (tier) {
        MedalTier.platinum => const Color(0xFF0284C7),
        MedalTier.gold => const Color(0xFF92400E),
        MedalTier.bronze => const Color(0xFF7C2D12),
        _ => strokeCol,
      };
      canvas.drawPath(star, Paint()..color = starFill);
      canvas.drawPath(
        star,
        Paint()
          ..color = starBorder
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.0 * sx).clamp(0.7, 1.6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RankMedalPainter oldDelegate) {
    return oldDelegate.tier != tier;
  }
}

class _HomeQuickNavButton extends StatelessWidget {
  const _HomeQuickNavButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.trailing,
    required this.onPressed,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String trailing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: GameColors.panelBorder.withValues(alpha: 0.14),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: GameColors.brandNavy,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (trailing.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  trailing,
                  style: const TextStyle(
                    color: Color(0xFF0284C7),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelProgressBadge extends StatelessWidget {
  const _LevelProgressBadge({
    required this.level,
    required this.totalPillars,
    required this.diamonds,
    this.bestScore = 0,
    this.fullWidth = false,
  });

  final int level;
  final int totalPillars;
  final int diamonds;
  final int bestScore;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final int intoLevel = HeartProgression.pillarsIntoCurrentLevel(totalPillars);
    final int span = HeartProgression.pillarsSpanForCurrentLevel(totalPillars);
    final double progress = HeartProgression.progressInCurrentLevel(totalPillars);
    final int remaining = HeartProgression.pillarsRemainingToNextLevel(totalPillars);
    final String rankTitle = HeartProgression.rankTitleForLevel(level);

    return Container(
      width: fullWidth ? double.infinity : null,
      constraints: fullWidth ? null : const BoxConstraints(maxWidth: 380),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.14),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x180F2744),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: GameColors.brandNavy,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'LV $level',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    bestScore > 0 ? '$rankTitle · Best $bestScore' : rankTitle,
                    style: const TextStyle(
                      color: GameColors.brandNavy,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const DiamondIcon(size: 11),
                      const SizedBox(width: 3),
                      Text(
                        '$diamonds',
                        style: const TextStyle(
                          color: Color(0xFF0369A1),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '$intoLevel/${span}p (${remaining}p left)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                GameColors.accentSky,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapsScreenButton extends StatelessWidget {
  const _MapsScreenButton({
    required this.selectedMap,
    required this.unlockedMaps,
    required this.diamonds,
    required this.onPressed,
  });

  final GameMap selectedMap;
  final List<String> unlockedMaps;
  final int diamonds;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final int unlockedCount = GameMap.values
        .where((GameMap m) => HeartProgression.isMapUnlocked(m, unlockedMaps))
        .length;

    return Material(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: GameColors.panelBorder.withValues(alpha: 0.14),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      selectedMap.swatchPrimary,
                      selectedMap.swatchSecondary,
                    ],
                  ),
                  border: Border.all(
                    color: GameColors.brandNavy.withValues(alpha: 0.2),
                    width: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Maps · ${selectedMap.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GameColors.brandNavy,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            '#${selectedMap.stageNumber} · $unlockedCount/${GameMap.values.length} · ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const DiamondIcon(size: 10),
                        const SizedBox(width: 2),
                        Text(
                          '$diamonds',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Color(0xFF64748B),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyStatBox extends StatelessWidget {
  const _DailyStatBox({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: accent ? GameColors.accentSky : GameColors.brandNavy,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _RankProgressButton extends StatelessWidget {
  const _RankProgressButton({
    required this.badge,
    required this.goldenHearts,
    required this.onPressed,
    this.earnedRun = 0,
  });

  final RankBadge badge;
  final int goldenHearts;
  final VoidCallback onPressed;
  final int earnedRun;

  @override
  Widget build(BuildContext context) {
    final RankBadge? next = RankBadge.nextAfter(badge);
    final double progress = RankBadge.progressInRank(goldenHearts);

    return Material(
      color: badge.category.badgeBgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: badge.category.primaryColor.withValues(alpha: 0.55),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: CustomPaint(
                      painter: RankBadgePainter(badge: badge),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              badge.label,
                              style: TextStyle(
                                color: badge.category.darkColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFFF59E0B),
                                ),
                              ),
                              child: Text(
                                earnedRun > 0
                                    ? '$goldenHearts Golden ♥ (+$earnedRun)'
                                    : '$goldenHearts Golden ♥',
                                style: const TextStyle(
                                  color: Color(0xFF92400E),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          next != null
                              ? '${next.requiredGoldenHearts - goldenHearts} Golden ♥ to ${next.label} · ${badge.difficultySummary}'
                              : 'Peak Tier · ${badge.difficultySummary}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Ranks',
                    style: TextStyle(
                      color: badge.category.darkColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: badge.category.darkColor,
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4.5,
                  backgroundColor: Colors.white,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    badge.category.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankUp3DShowcase extends StatelessWidget {
  const _RankUp3DShowcase({
    required this.badge,
    required this.progress,
    this.prevBadge,
  });

  final RankBadge badge;
  final RankBadge? prevBadge;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final double p = progress.clamp(0.0, 1.0);
    final double fadeIn = (p / 0.10).clamp(0.0, 1.0);
    final double fadeOut = p > 0.84 ? ((1.0 - p) / 0.16).clamp(0.0, 1.0) : 1.0;
    final double opacity = (fadeIn * fadeOut).clamp(0.0, 1.0);

    // Rapid 3D Y-axis double flip decelerating cleanly, then floating 3D idle tilt
    final double spinPhase = (p / 0.48).clamp(0.0, 1.0);
    final double easedSpin = 1.0 - math.pow(1.0 - spinPhase, 3).toDouble();
    final double idleYaw =
        spinPhase >= 1.0 ? math.sin((p - 0.48) * 14.0) * 0.20 : 0.0;
    final double spinY = easedSpin * (math.pi * 4.0) + idleYaw;
    final double tiltX = -0.14 +
        (1.0 - spinPhase) * math.sin(spinPhase * math.pi * 2.0) * 0.24 +
        (spinPhase >= 1.0 ? math.cos((p - 0.48) * 10.0) * 0.08 : 0.0);

    // Overshoot pop zoom like Free Fire rank promotion reveal
    final double popScale;
    if (p < 0.22) {
      final double t = p / 0.22;
      popScale = 0.28 + 1.02 * Curves.easeOutBack.transform(t);
    } else if (p < 0.36) {
      final double t = (p - 0.22) / 0.14;
      popScale = 1.30 - 0.26 * t;
    } else if (p > 0.86) {
      final double t = (p - 0.86) / 0.14;
      popScale = 1.04 - 0.18 * t;
    } else {
      popScale = 1.04 + 0.03 * math.sin((p - 0.36) * 12.0);
    }

    final bool showBackFace = math.cos(spinY) < 0;
    final double shineProgress =
        p >= 0.46 && p <= 0.78 ? (p - 0.46) / 0.32 : -1.0;

    final double bannerT = ((p - 0.14) / 0.22).clamp(0.0, 1.0);
    final double bannerSlide = (1.0 - Curves.easeOutCubic.transform(bannerT)) * 18.0;

    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: 290,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 190,
              height: 126,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RankUp3DBeamsPainter(
                        color: badge.category.primaryColor,
                        highlight: badge.category.highlightColor,
                        progress: p,
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: popScale,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0022)
                        ..rotateX(tiltX)
                        ..rotateY(spinY),
                      child: SizedBox(
                        width: 84,
                        height: 84,
                        child: CustomPaint(
                          painter: RankBadgePainter(
                            badge: badge,
                            backFace: showBackFace,
                            shineProgress: shineProgress,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: Offset(0, bannerSlide),
              child: Opacity(
                opacity: bannerT,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF0F172A).withValues(alpha: 0.95),
                        badge.category.darkColor.withValues(alpha: 0.96),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: badge.category.highlightColor,
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: badge.category.primaryColor.withValues(alpha: 0.45),
                        blurRadius: 18,
                        spreadRadius: 1,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '▲ RANK UP! ▲',
                            style: TextStyle(
                              color: badge.category.highlightColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.6,
                            ),
                          ),
                          if (prevBadge != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                '${prevBadge!.shortLabel} → ${badge.shortLabel}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        badge.label.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        badge.difficultySummary,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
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
    );
  }
}

class _RankUp3DBeamsPainter extends CustomPainter {
  const _RankUp3DBeamsPainter({
    required this.color,
    required this.highlight,
    required this.progress,
  });

  final Color color;
  final Color highlight;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);

    // 1. Soft radial core aura behind 3D spinning emblem
    final double pulse = 1.0 + 0.12 * math.sin(progress * math.pi * 6.0);
    canvas.drawCircle(
      center,
      50 * pulse,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            highlight.withValues(alpha: 0.62),
            color.withValues(alpha: 0.34),
            color.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: 56 * pulse)),
    );

    // 2. Rotating volumetric light rays
    const int rayCount = 12;
    final double baseRot = progress * math.pi * 1.4;
    for (int i = 0; i < rayCount; i++) {
      final double a = baseRot + (i * math.pi * 2 / rayCount);
      final double len = i.isEven ? 74.0 : 56.0;
      final Path ray = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(a - 0.07) * len,
          center.dy + math.sin(a - 0.07) * len,
        )
        ..lineTo(
          center.dx + math.cos(a + 0.07) * len,
          center.dy + math.sin(a + 0.07) * len,
        )
        ..close();
      canvas.drawPath(
        ray,
        Paint()
          ..color = (i.isEven ? highlight : color)
              .withValues(alpha: i.isEven ? 0.30 : 0.18),
      );
    }

    // 3. Expanding 3D shockwave rings at crest lock-in
    void drawShockwave(double start, double end, Color ringColor) {
      if (progress < start || progress > end) return;
      final double t = ((progress - start) / (end - start)).clamp(0.0, 1.0);
      final double r = 20.0 + t * 72.0;
      final double a = (1.0 - t) * 0.85;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = ringColor.withValues(alpha: a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2 * (1.0 - t * 0.6),
      );
    }

    drawShockwave(0.04, 0.44, highlight);
    drawShockwave(0.14, 0.54, Colors.white);

    // 4. Orbiting 3D elliptical star sparkles around emblem
    for (int s = 0; s < 8; s++) {
      final double ang = progress * math.pi * 3.0 + s * (math.pi / 4);
      final double ox = center.dx + math.cos(ang) * 62.0;
      final double oy = center.dy + math.sin(ang) * 24.0;
      final double sz = (s.isEven ? 4.4 : 3.2) *
          (0.65 + 0.35 * math.sin(progress * math.pi * 8 + s));
      final Path star = Path()
        ..moveTo(ox, oy - sz)
        ..lineTo(ox + sz * 0.35, oy - sz * 0.35)
        ..lineTo(ox + sz, oy)
        ..lineTo(ox + sz * 0.35, oy + sz * 0.35)
        ..lineTo(ox, oy + sz)
        ..lineTo(ox - sz * 0.35, oy + sz * 0.35)
        ..lineTo(ox - sz, oy)
        ..lineTo(ox - sz * 0.35, oy - sz * 0.35)
        ..close();
      canvas.drawPath(
        star,
        Paint()..color = (s.isEven ? Colors.white : highlight),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RankUp3DBeamsPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}


