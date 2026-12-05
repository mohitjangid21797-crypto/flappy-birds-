import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'coin_icon.dart';
import 'daily_challenge.dart';
import 'diamond_icon.dart';
import 'game_config.dart';
import 'game_state.dart';
import 'heart_icon.dart';
import 'home_dashboard_screen.dart';
import 'pixel_sprites.dart';
import 'progress_storage.dart';
import 'sfx.dart';
import 'splash_screen.dart';
import 'store_screen.dart';
import 'ui_3d.dart';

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
  GameMode get _mode => _selectedMode ?? GameMode.coinRun;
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
  int _totalDistance = 0;
  int _distanceMeters = 0;
  double _runDistanceOffset = 0.0;
  int _pillarsClearedRun = 0;
  int _diamondsEarnedRun = 0;
  int _totalLifelinesUsed = 0;
  int _lifelinesToReachLevel = 0;
  List<String> _purchasedBirds = <String>[BirdSkin.skyCap.name];
  List<String> _unlockedMaps = <String>[GameMap.skyPastel.id];
  List<String> _unlockedAchievements = <String>[];
  Map<String, int> _birdUpgrades = <String, int>{};

  String get _activeBirdKey => _selectedPremiumSkin?.name ?? _birdSkin.name;

  int get _currentBirdUpgradeLevel =>
      CoinProgression.birdUpgradeLevelFor(_activeBirdKey, _birdUpgrades);

  ActiveBirdProfile get _activeBirdProfile => ActiveBirdProfile.resolve(
        _birdSkin,
        _selectedPremiumSkin,
        _currentBirdUpgradeLevel,
      );

  GameMap? _selectedMapVal;
  GameMap get _selectedMap => _selectedMapVal ?? GameMap.skyPastel;
  set _selectedMap(GameMap value) => _selectedMapVal = value;

  DifficultyLevel? _selectedDifficultyVal;
  DifficultyLevel get _difficulty =>
      _selectedDifficultyVal ?? DifficultyLevel.normal;
  set _difficulty(DifficultyLevel value) => _selectedDifficultyVal = value;

  GraphicsQuality _graphicsQuality = GraphicsQuality.high;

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
  int _hearts = GamePhysics.maxLifelineHearts;
  double _invulnTimer = 0.0;
  int _goldenCoins = 0;
  int _goldenCoinsEarnedRun = 0;
  int _coinsCollectedRun = 0;

  int get _playerLevel => math.max(
        _currentLevel,
        CoinProgression.levelFromTotalPillars(_totalPillars),
      );

  RankBadge get _currentRankBadge => RankBadge.fromGoldenCoins(_goldenCoins);

  static const double _levelShowcaseDuration = 2.2;
  static const double _rankShowcaseDuration = 3.6;

  double _levelUpHoldTimer = 0.0;
  double _levelUpGraceTimer = 0.0;
  double _levelBannerTimer = 0.0;
  int _bannerLevel = 1;
  int? _bannerPrevLevel;
  String? _bannerAchievementText;
  double _rankBannerTimer = 0.0;
  RankBadge? _bannerRank;
  RankBadge? _bannerPrevRank;
  RankBadge? _runUnlockedRank;
  List<AchievementDef> _runUnlockedAchievements = <AchievementDef>[];

  int _pillarsSinceLastCoin = 0;
  int _pillarsSinceLastDiamond = 0;

  int? _pipesSpawnedVal;
  int get _pipesSpawnedCount => _pipesSpawnedVal ?? 0;
  set _pipesSpawnedCount(int value) => _pipesSpawnedVal = value;

  bool _isNewBest = false;
  bool _isNewDailyBest = false;
  bool _showHomeScreen = false;
  bool _showDailyBoard = false;
  bool _showRankLadder = false;
  bool _showLevelModal = false;
  bool _showCoinsModal = false;
  bool _showAchievementsModal = false;
  bool _showSettingsModal = false;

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

  double _gameOverCooldown = 0.0;
  double _flashAlpha = 0.0;
  double _shakeTimer = 0.0;
  Offset _shakeOffset = Offset.zero;

  final List<PipePair> _pipes = [];
  List<CoinPickup>? _coinsList;
  List<CoinPickup> get _coins => _coinsList ??= <CoinPickup>[];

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
      totalDistance: _totalDistance,
      totalPillars: _totalPillars,
      totalDiamondsCollected: _totalDiamondsCollected,
      diamonds: _diamonds,
      goldenCoins: _goldenCoins,
      totalLifelinesUsed: _totalLifelinesUsed,
      lifelinesToReachLevel: _lifelinesToReachLevel,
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
      bgmEnabled: _sfx.bgmEnabled,
      graphicsQuality: _graphicsQuality.name,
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
    _totalDistance = saved.totalDistance;
    _totalPillars = saved.totalPillars;
    _totalDiamondsCollected = saved.totalDiamondsCollected;
    _goldenCoins = saved.goldenCoins;
    _totalLifelinesUsed = saved.totalLifelinesUsed;
    _lifelinesToReachLevel = saved.lifelinesToReachLevel;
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
    _totalDistance = snap.totalDistance;
    _totalPillars = snap.totalPillars;
    _currentLevel = snap.currentLevel;
    _highestLevel = snap.highestLevel;
    _diamonds = snap.diamonds;
    _totalDiamondsCollected = snap.totalDiamondsCollected;
    _goldenCoins = snap.goldenCoins;
    _totalLifelinesUsed = snap.totalLifelinesUsed;
    _lifelinesToReachLevel = snap.lifelinesToReachLevel;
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

    final String normalizedMode = PlayerProgressSnapshot.normalizeModeName(snap.mode);
    for (final GameMode m in GameMode.values) {
      if (m.name == normalizedMode) {
        _mode = m;
        break;
      }
    }

    _sfx.muted = snap.muted;
    _sfx.sfxEnabled = snap.sfxEnabled;
    _sfx.bgmEnabled = snap.bgmEnabled;
    _graphicsQuality = GraphicsQuality.values.firstWhere(
      (GraphicsQuality q) => q.name == snap.graphicsQuality,
      orElse: () => GraphicsQuality.high,
    );
    _dailyStorage = snap.dailyStorage;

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
      CoinProgression.isHomeTurfMatch(_birdSkin, _selectedMap);

  double get _effectiveGravity =>
      GamePhysics.gravity *
      _activeBirdProfile.gravityScale *
      (_mode == GameMode.dailyChallenge ? 1.0 : _selectedMap.gravityScale);

  double get _effectiveHitRadius =>
      GamePhysics.birdHitRadius * _activeBirdProfile.hitRadiusScale;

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
      if (_levelUpHoldTimer > 0) {
        // Pause physics & obstacles smoothly during 3D Level-Up celebration
        _levelUpHoldTimer = math.max(0.0, _levelUpHoldTimer - dt);
        _wingPhase += dt * 12.0;
        if (_levelUpHoldTimer == 0.0) {
          _birdVelocity = math.min(0.0, _birdVelocity);
          _levelUpGraceTimer = 0.65;
        }
        return;
      }

      if (_invulnTimer > 0) {
        _invulnTimer = math.max(0.0, _invulnTimer - dt);
      }

      double effectiveGravity = _effectiveGravity;
      if (_levelUpGraceTimer > 0) {
        _levelUpGraceTimer = math.max(0.0, _levelUpGraceTimer - dt);
        final double ramp = 0.42 + 0.58 * (1.0 - _levelUpGraceTimer / 0.65);
        effectiveGravity *= ramp;
      }

      final double speed = _currentSpeed;
      _worldScroll += speed * dt;
      final int newRunDistance = CoinProgression.distanceMetersFromScroll(
        _worldScroll - _runDistanceOffset,
      );
      if (newRunDistance > _distanceMeters) {
        _totalDistance += newRunDistance - _distanceMeters;
        _distanceMeters = newRunDistance;
        if (_distanceMeters > _bestDistance) {
          _bestDistance = _distanceMeters;
        }
        _persistProgress(immediate: false);
      }
      _updateClouds(speed, dt);
      _wingPhase += dt * (_birdVelocity < 0 ? 22.0 : 12.0);

      final double prevY = _birdY;
      _birdVelocity = math.min(
        GamePhysics.maxFallSpeed,
        _birdVelocity + effectiveGravity * dt,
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

      for (final CoinPickup coin in _coins) {
        coin.x -= speed * dt;
        if (!coin.collected) {
          final double cy = coin.baseY +
              math.sin(_elapsedTime * coin.bobSpeed + coin.phase) *
                  coin.bobAmplitude;
          final double dx = coin.x - _birdX;
          final double dy = cy - _birdY;
          final double magnetBonus = _isHomeMatch ? 1.15 : 1.0;
          final double r = coin.collectRadius *
              _activeBirdProfile.coinMagnetScale *
              magnetBonus;
          if (dx * dx + dy * dy <= r * r) {
            _collectCoin(coin, cy);
          }
        }
      }
      _coins.removeWhere((c) => c.collected || c.x < -40);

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
              _activeBirdProfile.coinMagnetScale *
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
        if (_invulnTimer > 0) {
          _birdY = _groundTop - _effectiveHitRadius - 2.0;
          _birdVelocity = -280.0;
        } else {
          _applyObstacleDamage(damage: 1, hitGround: true);
        }
        return;
      }

      if (_invulnTimer <= 0) {
        final PipePair? hitPipe = _checkPipeCollision();
        if (hitPipe != null) {
          _applyObstacleDamage(
            damage: GamePhysics.obstacleHeartDamage(hitPipe.kind),
            hitPipe: hitPipe,
            hitGround: false,
          );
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
    if (_mode == GameMode.dailyChallenge) {
      final String todayKey = DailyChallengeService.getDailyDateKey();
      final result = DailyChallengeService.recordRun(
        current: _dailyStorage,
        score: _score,
        coinsCollected: _coinsCollectedRun,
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
            .where((BirdSkin b) => CoinProgression.isBirdUnlocked(
                  b,
                  purchasedIds: _purchasedBirds,
                ))
            .length +
        PremiumBirdSkin.values
            .where((PremiumBirdSkin p) =>
                CoinProgression.isPremiumSkinUnlocked(p, _purchasedBirds))
            .length;
    final int unlockedMapsCount = GameMap.values
        .where((GameMap m) => CoinProgression.isMapUnlocked(m, _unlockedMaps))
        .length;
    final List<AchievementDef> newly =
        CoinProgression.evaluateNewAchievements(
      AchievementStats(
        totalPillars: _totalPillars,
        bestScore: _bestScore,
        goldenCoins: _goldenCoins,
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

  bool _awardGoldenCoins(int amount) {
    if (amount <= 0) return false;
    final int prevCoins = _goldenCoins;
    final RankBadge prevRank = RankBadge.fromGoldenCoins(prevCoins);
    _goldenCoins += amount;
    _goldenCoinsEarnedRun += amount;
    _persistProgress(immediate: true);
    final RankBadge? promoted =
        RankBadge.promotedBetween(prevCoins, _goldenCoins);
    if (promoted != null) {
      _bannerPrevRank = prevRank;
      _bannerRank = promoted;
      _runUnlockedRank = promoted;
      _rankBannerTimer = _rankShowcaseDuration;
      _flashAlpha = math.max(_flashAlpha, 0.42);
      _sfx.play(GameSfx.rankUp);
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
          CoinProgression.levelFromTotalPillars(_totalPillars);
      if (derivedLevel > _currentLevel) {
        _currentLevel = derivedLevel;
      }
      if (_playerLevel > _highestLevel) {
        _highestLevel = _playerLevel;
      }

      final int newLevel = _playerLevel;
      if (newLevel > prevLevel) {
        _lifelinesToReachLevel = _totalLifelinesUsed;
        _bannerPrevLevel = prevLevel;
        _bannerLevel = newLevel;
        _bannerAchievementText = null;
        _levelUpHoldTimer = _levelShowcaseDuration;
        _levelBannerTimer = _levelShowcaseDuration;
        _flashAlpha = math.max(_flashAlpha, 0.38);
        _sfx.play(GameSfx.levelUp);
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
        for (int i = 0; i < 24; i++) {
          final double a = (math.pi * 2 / 24) * i;
          final double spd = 105 + _rng.nextDouble() * 125;
          _particles.add(
            FlapParticle(
              x: _birdX,
              y: _birdY,
              vx: math.cos(a) * spd,
              vy: math.sin(a) * spd - 45,
              size: 6.0 + _rng.nextDouble() * 3.5,
              life: 0.72,
              maxLife: 0.72,
              color: i % 3 == 0
                  ? GameColors.accentGold
                  : (i % 3 == 1 ? GameColors.accentSky : Colors.white),
            ),
          );
        }
      }
    }

    if (shouldPersist) {
      _persistProgress(immediate: true);
    }
    if (isPillarClear) {
      _checkAndAwardAchievements();
    }
  }

  void _collectCoin(CoinPickup coin, double cy) {
    coin.collected = true;
    _coinsCollectedRun += coin.value;
    final bool promotedRank = _awardGoldenCoins(coin.value);
    _incrementScore(1);
    _feedbacks.add(
      FloatingFeedback(
        x: coin.x,
        y: cy - 18,
        text: coin.value > 1 ? '+${coin.value} COINS' : '+1 COIN',
        color: GameColors.coinDeep,
        life: 1.05,
        maxLife: 1.05,
      ),
    );
    if (!promotedRank) {
      _sfx.play(GameSfx.coin);
    }
    _persistProgress(immediate: true);
    _checkAndAwardAchievements();

    for (int i = 0; i < 12; i++) {
      final double a = (math.pi * 2 / 12) * i;
      final double spd = 70 + _rng.nextDouble() * 85;
      _particles.add(
        FlapParticle(
          x: coin.x,
          y: cy,
          vx: math.cos(a) * spd,
          vy: math.sin(a) * spd - 30,
          size: 5 + _rng.nextDouble() * 3,
          life: 0.45,
          maxLife: 0.45,
          color: i.isEven ? GameColors.coinBright : GameColors.coinGold,
        ),
      );
    }
  }

  void _collectDiamond(DiamondPickup diamond, double dy) {
    diamond.collected = true;
    _awardDiamonds(diamond.value);
    _sfx.play(diamond.value > 1 ? GameSfx.milestone : GameSfx.coin);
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
    bool spawnedCoinOnPillar = false;
    if (_mode.coinsEnabled) {
      _pillarsSinceLastCoin += 1;
      if (_pillarsSinceLastCoin >= GamePhysics.goldenCoinSpawnInterval) {
        spawnedCoinOnPillar = true;
        _pillarsSinceLastCoin = 0;
        final double verticalOffset =
            CoinProgression.coinVerticalOffsetForLevel(
          level,
          _pipesSpawnedCount,
        );
        final double rawCoinY = kind == ObstacleKind.skyDrone
            ? (gapY > _groundTop * 0.5 ? gapY - 76.0 : gapY + 76.0)
            : gapY + verticalOffset;
        final double coinY = rawCoinY.clamp(58.0, _groundTop - 58.0);
        _coins.add(
          CoinPickup(
            x: x + GamePhysics.pipeWidth / 2,
            baseY: coinY,
            phase: nextRand() * math.pi * 2,
            bobAmplitude: CoinProgression.coinBobAmplitudeForLevel(level),
            bobSpeed: CoinProgression.coinBobSpeedForLevel(level),
            collectRadius: CoinProgression.coinCollectRadiusForLevel(level),
          ),
        );
      }
    } else {
      _pillarsSinceLastCoin += 1;
      if (_pillarsSinceLastCoin >= GamePhysics.classicGoldenCoinPillars) {
        spawnedCoinOnPillar = true;
        _pillarsSinceLastCoin = 0;
        final double rawCoinY = kind == ObstacleKind.skyDrone
            ? (gapY > _groundTop * 0.5 ? gapY - 76.0 : gapY + 76.0)
            : gapY;
        final double coinY = rawCoinY.clamp(58.0, _groundTop - 58.0);
        _coins.add(
          CoinPickup(
            x: x + GamePhysics.pipeWidth / 2,
            baseY: coinY,
            phase: nextRand() * math.pi * 2,
            bobAmplitude: CoinProgression.coinBobAmplitudeForLevel(level),
            bobSpeed: CoinProgression.coinBobSpeedForLevel(level),
            collectRadius: CoinProgression.coinCollectRadiusForLevel(level),
          ),
        );
      }
    }

    // Free Fire-style rare Diamond pickups whose rarity & difficulty scale strictly with level
    if (!spawnedCoinOnPillar) {
      _pillarsSinceLastDiamond += 1;
      final int diamondInterval =
          CoinProgression.pillarsPerDiamondForLevel(level);
      if (_pillarsSinceLastDiamond >= diamondInterval) {
        _pillarsSinceLastDiamond = 0;
        final double dropChance =
            CoinProgression.diamondDropChanceForLevel(level);
        if (nextRand() < dropChance) {
          final int gemValue =
              nextRand() < CoinProgression.diamondJackpotChanceForLevel(level)
                  ? 2
                  : 1;
          final double vertOffset =
              CoinProgression.diamondVerticalOffsetForLevel(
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
              bobAmplitude: CoinProgression.diamondBobAmplitudeForLevel(level),
              bobSpeed: CoinProgression.diamondBobSpeedForLevel(level),
              collectRadius:
                  CoinProgression.diamondCollectRadiusForLevel(level),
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

  void _applyObstacleDamage({
    required int damage,
    PipePair? hitPipe,
    required bool hitGround,
  }) {
    final int prevHearts = _hearts;
    final int nextHearts = math.max(0, prevHearts - damage);
    final int heartsLost = math.max(0, prevHearts - nextHearts);
    _hearts = nextHearts;
    if (heartsLost > 0) {
      _totalLifelinesUsed += heartsLost;
      _persistProgress(immediate: true);
    }
    if (_hearts <= 0) {
      _triggerCrash(hitGround: hitGround);
      return;
    }

    _invulnTimer = 1.4;
    _sfx.play(GameSfx.hit);
    _flashAlpha = 0.45;
    _shakeTimer = 0.16;

    for (int i = 0; i < 12; i++) {
      final double angle =
          (math.pi * 2 * i) / 12 + _rng.nextDouble() * 0.25;
      final double spd = 80 + _rng.nextDouble() * 140;
      _particles.add(
        FlapParticle(
          x: _birdX,
          y: _birdY,
          vx: math.cos(angle) * spd,
          vy: math.sin(angle) * spd - 45,
          size: 4.5 + _rng.nextDouble() * 3,
          life: 0.42 + _rng.nextDouble() * 0.2,
          maxLife: 0.62,
          color: i.isEven ? const Color(0xFFF43F5E) : Colors.white,
        ),
      );
    }

    _feedbacks.add(
      FloatingFeedback(
        x: _birdX,
        y: _birdY - 36,
        text: damage > 1 ? '-$damage HEARTS!' : '-1 HEART',
        color: GameColors.scoreRed,
        life: 1.25,
        maxLife: 1.25,
      ),
    );

    if (hitGround) {
      _birdY = _groundTop - _effectiveHitRadius - 4.0;
      _birdVelocity = -360.0;
    } else if (hitPipe != null) {
      if (hitPipe.kind == ObstacleKind.skyDrone) {
        final double droneY = hitPipe.currentGapCenterY(_elapsedTime);
        _birdVelocity = _birdY < droneY ? -260.0 : 120.0;
      } else {
        final double topBottom = hitPipe.topPipeBottomAt(_elapsedTime);
        final double bottomTop = hitPipe.bottomPipeTopAt(_elapsedTime);
        final double gapCenterY = hitPipe.currentGapCenterY(_elapsedTime);
        final double safeMin = topBottom + _effectiveHitRadius + 6.0;
        final double safeMax = bottomTop - _effectiveHitRadius - 6.0;
        if (safeMin <= safeMax) {
          _birdY = _birdY.clamp(safeMin, safeMax);
        } else {
          _birdY = gapCenterY;
        }
        _birdY = _birdY.clamp(
          _effectiveHitRadius + 8.0,
          _groundTop - _effectiveHitRadius - 8.0,
        );
        _birdVelocity = -180.0;
      }
    }
  }

  void _flap() {
    if (_showHomeScreen ||
        _showDailyBoard ||
        _showRankLadder ||
        _showLevelModal ||
        _showCoinsModal ||
        _showAchievementsModal ||
        _showSettingsModal) {
      return;
    }
    if (_phase == GamePhase.paused || _phase == GamePhase.dying) return;
    if (_phase == GamePhase.playing && _levelUpHoldTimer > 0) return;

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
        _hearts = GamePhysics.maxLifelineHearts;
        _invulnTimer = 0.0;
        _distanceMeters = 0;
        _runDistanceOffset = _worldScroll;
        _coinsCollectedRun = 0;
        _goldenCoinsEarnedRun = 0;
        _diamondsEarnedRun = 0;
        _pillarsClearedRun = 0;
        _persistProgress(immediate: true);
        _pillarsSinceLastCoin = 0;
        _pillarsSinceLastDiamond = 0;
        _pipesSpawnedCount = 0;
        _levelUpHoldTimer = 0.0;
        _levelUpGraceTimer = 0.0;
        _isNewBest = false;
        _isNewDailyBest = false;
        _runUnlockedAchievements = <AchievementDef>[];
        _bannerAchievementText = null;
        _bannerPrevLevel = null;
        _runUnlockedRank = null;
        _bannerRank = null;
        _bannerPrevRank = null;
        _levelBannerTimer = 0.0;
        _rankBannerTimer = 0.0;
        _pipes.clear();
        _coins.clear();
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
      _showHomeScreen = false;
      _showDailyBoard = false;
      _showRankLadder = false;
      _showLevelModal = false;
      _showCoinsModal = false;
      _showAchievementsModal = false;
      _showSettingsModal = false;
      _phase = GamePhase.ready;
      _score = 0;
      _hearts = GamePhysics.maxLifelineHearts;
      _invulnTimer = 0.0;
      _distanceMeters = 0;
      _runDistanceOffset = _worldScroll;
      _coinsCollectedRun = 0;
      _goldenCoinsEarnedRun = 0;
      _diamondsEarnedRun = 0;
      _pillarsClearedRun = 0;
      _pillarsSinceLastCoin = 0;
      _pillarsSinceLastDiamond = 0;
      _pipesSpawnedCount = 0;
      _levelUpHoldTimer = 0.0;
      _levelUpGraceTimer = 0.0;
      _flapSquash = 0.0;
      _hatBounce = 0.0;
      _scorePop = 0.0;
      _isNewBest = false;
      _isNewDailyBest = false;
      _runUnlockedAchievements = <AchievementDef>[];
      _bannerAchievementText = null;
      _bannerPrevLevel = null;
      _runUnlockedRank = null;
      _bannerRank = null;
      _bannerPrevRank = null;
      _levelBannerTimer = 0.0;
      _rankBannerTimer = 0.0;
      _pipes.clear();
      _coins.clear();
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

  Future<void> _openStoreScreen({StoreTab initialTab = StoreTab.maps}) async {
    _sfx.play(GameSfx.swoosh);
    final StoreScreenResult? res =
        await Navigator.of(context).push<StoreScreenResult>(
      PageRouteBuilder<StoreScreenResult>(
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 190),
        pageBuilder: (_, _, _) => StoreScreen(
          initialTab: initialTab,
          selectedMap: _selectedMap,
          selectedBird: _birdSkin,
          selectedPremiumSkin: _selectedPremiumSkin,
          diamonds: _diamonds,
          totalPillars: _totalPillars,
          unlockedMaps: _unlockedMaps,
          purchasedBirds: _purchasedBirds,
          birdUpgrades: _birdUpgrades,
          sfx: _sfx,
          graphicsQuality: _graphicsQuality,
        ),
        transitionsBuilder: (_, Animation<double> anim, _, Widget child) {
          final Animation<double> curved = CurvedAnimation(
            parent: anim,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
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
        CoinProgression.birdUpgradeLevelFor(nextKey, res.birdUpgrades),
      );
      _sfx.setSkinPitch(nextProfile.pitchScale);
      if (skinChanged) {
        _sfx.play(GameSfx.flap);
      }
      setState(() {
        _diamonds = res.diamonds;
        _unlockedMaps = res.unlockedMaps;
        _purchasedBirds = res.purchasedBirds;
        _birdUpgrades = res.birdUpgrades;
        if (CoinProgression.isMapUnlocked(res.selectedMap, res.unlockedMaps)) {
          _selectedMap = res.selectedMap;
        }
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

  void _toggleBgmEnabled() {
    setState(() {
      _sfx.bgmEnabled = !_sfx.bgmEnabled;
    });
    _persistProgress(immediate: true);
    if (!_sfx.muted) {
      _sfx.play(GameSfx.swoosh);
    }
    _focusNode.requestFocus();
  }

  void _selectGraphicsQuality(GraphicsQuality quality) {
    _sfx.play(GameSfx.swoosh);
    setState(() {
      _graphicsQuality = quality;
    });
    _persistProgress(immediate: true);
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
      if (_showAchievementsModal) {
        setState(() => _showAchievementsModal = false);
        return KeyEventResult.handled;
      }
      if (_showLevelModal) {
        setState(() => _showLevelModal = false);
        return KeyEventResult.handled;
      }
      if (_showCoinsModal) {
        setState(() => _showCoinsModal = false);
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
                      pipes: _pipes,
                      coins: _coins,
                      diamonds: _diamondPickups,
                      clouds: _clouds,
                      particles: _particles,
                      feedbacks: _feedbacks,
                      flashAlpha: _flashAlpha,
                      shakeOffset: _shakeOffset,
                      gameMap: _selectedMap,
                      bokehAlpha: _bokehAlpha,
                      sessionDuration: _elapsedTime,
                      graphicsQuality: _graphicsQuality,
                      invulnTimer: _invulnTimer,
                    ),
                  ),
                ),

                if (_phase == GamePhase.playing ||
                    _phase == GamePhase.dying ||
                    _phase == GamePhase.paused)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: LayoutBuilder(
                        builder:
                            (BuildContext context, BoxConstraints constraints) {
                          final double w = constraints.maxWidth;
                          final bool veryNarrow = w < 380;
                          final bool compact = w < 720;
                          final double hPad = veryNarrow ? 8.0 : 12.0;
                          final double vPad = veryNarrow ? 8.0 : 12.0;

                          return Padding(
                            padding: EdgeInsets.fromLTRB(hPad, vPad, hPad, 0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Top-Left: Level Indicator (+ 7-Rank Badge)
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.topLeft,
                                        child: IgnorePointer(
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: veryNarrow ? 7 : 10,
                                              vertical: veryNarrow ? 5 : 6,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: <Color>[
                                                  Color(0xFAFFFFFF),
                                                  Color(0xF0F1F5F9),
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(13),
                                              border: Border.all(
                                                color: GameColors.panelBorder
                                                    .withValues(alpha: 0.18),
                                                width: 1.3,
                                              ),
                                              boxShadow: const [
                                                BoxShadow(
                                                  color: Color(0x220F2744),
                                                  offset: Offset(0, 3),
                                                ),
                                                BoxShadow(
                                                  color: Color(0x1E0F2744),
                                                  blurRadius: 12,
                                                  offset: Offset(0, 5),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 7,
                                                    vertical: 2.5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: GameColors.brandNavy,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    'LV $_playerLevel',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize:
                                                          veryNarrow ? 10 : 11,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                                  ),
                                                ),
                                                if (!veryNarrow) ...[
                                                  const SizedBox(width: 5),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 5,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: _currentRankBadge
                                                          .category
                                                          .badgeBgColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                      border: Border.all(
                                                        color: _currentRankBadge
                                                            .category
                                                            .primaryColor
                                                            .withValues(
                                                                alpha: 0.7),
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        SizedBox(
                                                          width: 13,
                                                          height: 13,
                                                          child: CustomPaint(
                                                            painter:
                                                                RankBadgePainter(
                                                              badge:
                                                                  _currentRankBadge,
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 3),
                                                        Text(
                                                          _currentRankBadge
                                                              .label,
                                                          style: TextStyle(
                                                            color:
                                                                _currentRankBadge
                                                                    .category
                                                                    .darkColor,
                                                            fontSize: 9.5,
                                                            fontWeight:
                                                                FontWeight.w900,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                                if (!compact) ...[
                                                  const SizedBox(width: 8),
                                                  Flexible(
                                                    child: Text(
                                                      _mode ==
                                                              GameMode
                                                                  .dailyChallenge
                                                          ? '${_mode.label} · ${_dailyCourse.title} · ${_selectedMap.label}'
                                                          : '${_mode.label} · ${_difficulty.label} · #${_selectedMap.stageNumber} ${_selectedMap.label}',
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        color: GameColors
                                                            .brandNavy,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                  if (_mode.accelerates) ...[
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      '${_speedMultiplier.toStringAsFixed(1)}x',
                                                      style: const TextStyle(
                                                        color: GameColors
                                                            .accentSky,
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Top-Center: Current Score
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: veryNarrow ? 6 : 12,
                                      ),
                                      child: IgnorePointer(
                                        child: Transform.scale(
                                          scale: 1.0 + _scorePop * 0.24,
                                          child: TweenAnimationBuilder<double>(
                                            duration:
                                                MediaQuery.disableAnimationsOf(
                                                        context)
                                                    ? Duration.zero
                                                    : const Duration(
                                                        milliseconds: 220),
                                            curve: Curves.easeOutCubic,
                                            tween: Tween<double>(
                                              end: _score.toDouble(),
                                            ),
                                            builder: (BuildContext context,
                                                double value, Widget? child) {
                                              return _OutlinedText(
                                                text: '${value.round()}',
                                                fontSize: veryNarrow
                                                    ? 38
                                                    : (compact ? 44 : 52),
                                                strokeWidth: veryNarrow ? 5 : 6,
                                                fillColor: GameColors.scoreRed,
                                                strokeColor: Colors.white,
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Top-Right: Golden Coins Counter (+ desktop controls)
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.topRight,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            IgnorePointer(
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal:
                                                      veryNarrow ? 7 : 9,
                                                  vertical: veryNarrow ? 5 : 6,
                                                ),
                                                decoration: BoxDecoration(
                                                  gradient: const LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: <Color>[
                                                      Color(0xFAFFFBEB),
                                                      Color(0xF5FDE68A),
                                                    ],
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(13),
                                                  border: Border.all(
                                                    color: const Color(
                                                            0xFFF59E0B)
                                                        .withValues(alpha: 0.55),
                                                    width: 1.4,
                                                  ),
                                                  boxShadow: const [
                                                    BoxShadow(
                                                      color: Color(0x40D97706),
                                                      offset: Offset(0, 3),
                                                    ),
                                                    BoxShadow(
                                                      color: Color(0x220F2744),
                                                      blurRadius: 10,
                                                      offset: Offset(0, 5),
                                                    ),
                                                  ],
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    CoinIcon(
                                                      size:
                                                          veryNarrow ? 14 : 16,
                                                    ),
                                                    const SizedBox(width: 5),
                                                    TweenAnimationBuilder<
                                                        double>(
                                                      duration: MediaQuery
                                                              .disableAnimationsOf(
                                                                  context)
                                                          ? Duration.zero
                                                          : const Duration(
                                                              milliseconds:
                                                                  240),
                                                      curve:
                                                          Curves.easeOutCubic,
                                                      tween: Tween<double>(
                                                        end: _goldenCoins
                                                            .toDouble(),
                                                      ),
                                                      builder: (
                                                        BuildContext context,
                                                        double value,
                                                        Widget? child,
                                                      ) {
                                                        return Text(
                                                          '${value.round()}',
                                                          style: TextStyle(
                                                            color: const Color(
                                                                0xFF92400E),
                                                            fontSize: veryNarrow
                                                                ? 11.5
                                                                : 12.5,
                                                            fontWeight:
                                                                FontWeight.w900,
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                    if (_goldenCoinsEarnedRun >
                                                        0) ...[
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        '+$_goldenCoinsEarnedRun',
                                                        style: const TextStyle(
                                                          color: Color(
                                                              0xFFD97706),
                                                          fontSize: 10.5,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ),
                                            if (!compact) ...[
                                              const SizedBox(width: 8),
                                              _HudIconButton(
                                                tooltip: _sfx.muted
                                                    ? 'Unmute Sound'
                                                    : 'Mute Sound',
                                                icon: _sfx.muted
                                                    ? Icons.volume_off_rounded
                                                    : Icons.volume_up_rounded,
                                                onPressed: _toggleMute,
                                              ),
                                              if (_phase == GamePhase.playing ||
                                                  _phase ==
                                                      GamePhase.paused) ...[
                                                const SizedBox(width: 6),
                                                _HudIconButton(
                                                  tooltip:
                                                      _phase == GamePhase.paused
                                                          ? 'Resume'
                                                          : 'Pause',
                                                  icon:
                                                      _phase == GamePhase.paused
                                                          ? Icons
                                                              .play_arrow_rounded
                                                          : Icons.pause_rounded,
                                                  onPressed: _togglePause,
                                                ),
                                              ],
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                // Row 2 (Below HUD): 3-Heart Lifelines + Diamond balance + stage info (left) & compact controls (right)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: IgnorePointer(
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 7,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: _hearts <= 1
                                                        ? const <Color>[
                                                            Color(0xFAFFF1F2),
                                                            Color(0xF5FFE4E6),
                                                          ]
                                                        : const <Color>[
                                                            Color(0xFAFFFFFF),
                                                            Color(0xF2F8FAFC),
                                                          ],
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(11),
                                                  border: Border.all(
                                                    color: _hearts <= 1
                                                        ? const Color(
                                                                0xFFE11D48)
                                                            .withValues(
                                                                alpha: 0.65)
                                                        : GameColors.panelBorder
                                                            .withValues(
                                                                alpha: 0.16),
                                                    width: 1.2,
                                                  ),
                                                  boxShadow: <BoxShadow>[
                                                    BoxShadow(
                                                      color: _hearts <= 1
                                                          ? const Color(
                                                              0x30E11D48)
                                                          : const Color(
                                                              0x1A0F2744),
                                                      offset:
                                                          const Offset(0, 2),
                                                    ),
                                                  ],
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    for (int i = 0;
                                                        i <
                                                            GamePhysics
                                                                .maxLifelineHearts;
                                                        i++) ...[
                                                      if (i > 0)
                                                        const SizedBox(
                                                            width: 3),
                                                      HeartIcon(
                                                        size: 13,
                                                        filled: i < _hearts,
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    gradient:
                                                        const LinearGradient(
                                                      begin:
                                                          Alignment.topCenter,
                                                      end: Alignment
                                                          .bottomCenter,
                                                      colors: <Color>[
                                                        Color(0xFAFFFFFF),
                                                        Color(0xF2EFF6FF),
                                                      ],
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            11),
                                                    border: Border.all(
                                                      color: const Color(
                                                              0xFF38BDF8)
                                                          .withValues(
                                                              alpha: 0.35),
                                                      width: 1.2,
                                                    ),
                                                    boxShadow: const <BoxShadow>[
                                                      BoxShadow(
                                                        color:
                                                            Color(0x180F2744),
                                                        offset: Offset(0, 2),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      const DiamondIcon(
                                                          size: 12),
                                                      const SizedBox(width: 4),
                                                      TweenAnimationBuilder<
                                                          double>(
                                                        duration: MediaQuery
                                                                .disableAnimationsOf(
                                                                    context)
                                                            ? Duration.zero
                                                            : const Duration(
                                                                milliseconds:
                                                                    240),
                                                        curve: Curves
                                                            .easeOutCubic,
                                                        tween: Tween<double>(
                                                          end: _diamonds
                                                              .toDouble(),
                                                        ),
                                                        builder: (
                                                          BuildContext context,
                                                          double value,
                                                          Widget? child,
                                                        ) {
                                                          return Text(
                                                            '${value.round()}',
                                                            style:
                                                                const TextStyle(
                                                              color: Color(
                                                                  0xFF0369A1),
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900,
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                      if (veryNarrow) ...[
                                                        const SizedBox(
                                                            width: 6),
                                                        Text(
                                                          _currentRankBadge
                                                              .shortLabel,
                                                          style: TextStyle(
                                                            color:
                                                                _currentRankBadge
                                                                    .category
                                                                    .darkColor,
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w900,
                                                          ),
                                                        ),
                                                      ],
                                                      if (compact) ...[
                                                        const SizedBox(
                                                            width: 6),
                                                        Flexible(
                                                          child: Text(
                                                            '#${_selectedMap.stageNumber} ${_selectedMap.label}${_mode.accelerates ? ' · ${_speedMultiplier.toStringAsFixed(1)}x' : ''}',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                              color: Color(
                                                                  0xFF475569),
                                                              fontSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                          ),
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
                                    ),
                                    if (compact) ...[
                                      const SizedBox(width: 8),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _HudIconButton(
                                            tooltip: _sfx.muted
                                                ? 'Unmute Sound'
                                                : 'Mute Sound',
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
                                                  _phase == GamePhase.paused
                                                      ? 'Resume'
                                                      : 'Pause',
                                              icon: _phase == GamePhase.paused
                                                  ? Icons.play_arrow_rounded
                                                  : Icons.pause_rounded,
                                              onPressed: _togglePause,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                if ((_phase == GamePhase.playing ||
                        _phase == GamePhase.dying ||
                        _phase == GamePhase.paused) &&
                    _levelBannerTimer > 0 &&
                    _bannerAchievementText != null)
                  Positioned(
                    top: _viewport.width < 720 ? 104 : 92,
                    left: 12,
                    right: 12,
                    child: SafeArea(
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  GameColors.brandNavy.withValues(alpha: 0.94),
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
                                    'ACHIEVEMENT! $_bannerAchievementText',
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
                        ),
                      ),
                    ),
                  ),

                if (_phase == GamePhase.playing && _levelUpHoldTimer > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.36),
                        alignment: Alignment.center,
                        child: _LevelUp3DShowcase(
                          level: _bannerLevel,
                          prevLevel: _bannerPrevLevel,
                          progress: (1.0 -
                                  (_levelUpHoldTimer / _levelShowcaseDuration))
                              .clamp(0.0, 1.0),
                        ),
                      ),
                    ),
                  ),

                if ((_phase == GamePhase.playing ||
                        _phase == GamePhase.dying ||
                        _phase == GamePhase.paused ||
                        _phase == GamePhase.gameOver) &&
                    _rankBannerTimer > 0 &&
                    _bannerRank != null &&
                    !(_phase == GamePhase.playing && _levelUpHoldTimer > 0))
                  Positioned(
                    top: _viewport.width < 720 ? 112 : 96,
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

                if (_phase == GamePhase.gameOver)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: SafeArea(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _HudIconButton(
                            tooltip: _sfx.muted ? 'Unmute Sound' : 'Mute Sound',
                            icon: _sfx.muted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            onPressed: _toggleMute,
                          ),
                        ],
                      ),
                    ),
                  ),

                if (_phase == GamePhase.ready) _buildReadyOverlay(),
                if (_phase == GamePhase.paused) _buildPausedOverlay(),
                if (_phase == GamePhase.gameOver) _buildGameOverOverlay(),
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: !_showHomeScreen,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: _showHomeScreen
                          ? KeyedSubtree(
                              key: const ValueKey<String>('home-dashboard'),
                              child: _buildHomeDashboardOverlay(),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
                if (_showDailyBoard) _buildDailyBoardOverlay(),
                if (_showRankLadder) _buildRankLadderOverlay(),
                if (_showLevelModal) _buildLevelProgressOverlay(),
                if (_showCoinsModal) _buildCoinsRewardsOverlay(),
                if (_showAchievementsModal) _buildAchievementsOverlay(),
                if (_showSettingsModal) _buildSettingsOverlay(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHomeDashboardOverlay() {
    return HomeDashboardView(
      playerLevel: _playerLevel,
      highestLevel: _highestLevel,
      bestScore: _bestScore,
      bestDistance: _bestDistance,
      totalDistance: _totalDistance,
      totalPillars: _totalPillars,
      totalLifelinesUsed: _totalLifelinesUsed,
      lifelinesToReachLevel: _lifelinesToReachLevel,
      diamonds: _diamonds,
      goldenCoins: _goldenCoins,
      unlockedMaps: _unlockedMaps,
      purchasedBirds: _purchasedBirds,
      unlockedAchievements: _unlockedAchievements,
      birdUpgrades: _birdUpgrades,
      selectedMap: _selectedMap,
      selectedBird: _birdSkin,
      selectedPremiumSkin: _selectedPremiumSkin,
      sfxEnabled: _sfx.sfxEnabled,
      bgmEnabled: _sfx.bgmEnabled,
      muted: _sfx.muted,
      difficulty: _difficulty,
      graphicsQuality: _graphicsQuality,
      onBack: () {
        _sfx.play(GameSfx.swoosh);
        setState(() => _showHomeScreen = false);
        _focusNode.requestFocus();
      },
      onOpenAchievements: () {
        _sfx.play(GameSfx.swoosh);
        setState(() => _showAchievementsModal = true);
      },
      onOpenRankLadder: () {
        _sfx.play(GameSfx.swoosh);
        setState(() => _showRankLadder = true);
      },
      onToggleSfx: _toggleSfxEnabled,
      onToggleBgm: _toggleBgmEnabled,
      onToggleMuted: _toggleMute,
      onSelectDifficulty: (DifficultyLevel difficulty) {
        _sfx.play(GameSfx.swoosh);
        setState(() => _difficulty = difficulty);
        _persistProgress(immediate: true);
      },
      onSelectGraphicsQuality: _selectGraphicsQuality,
    );
  }

  Widget _buildReadyOverlay() {
    final bool compact = _viewport.width < 600;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final double playPulse =
        reduceMotion ? 0.5 : (0.5 + 0.5 * math.sin(_elapsedTime * 3.2));
    final double playSheenX =
        reduceMotion ? -2.0 : ((_elapsedTime * 0.65) % 2.4) - 0.7;
    final int unlockedMapsCount = GameMap.values
        .where((GameMap m) => CoinProgression.isMapUnlocked(m, _unlockedMaps))
        .length;

    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final bool shortViewport = box.maxHeight < 620;
          final bool tight = compact || shortViewport;
          final double bottomOffset = compact
              ? 12.0
              : math.min(GamePhysics.groundHeight + 10.0, box.maxHeight * 0.14);
          final double levelProgress =
              CoinProgression.progressInCurrentLevel(_totalPillars);

          final Widget topHudBar = Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Left: Metallic 3D Rank Badge + Dimensional Level
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PressDepth3D(
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey<String>(_currentRankBadge.id),
                              tween: Tween<double>(begin: 0.94, end: 1.0),
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutBack,
                              builder: (BuildContext context, double scale,
                                  Widget? child) {
                                return Transform.scale(
                                    scale: scale, child: child);
                              },
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(13),
                                child: InkWell(
                                  onTap: () {
                                    _sfx.play(GameSfx.swoosh);
                                    setState(() => _showRankLadder = true);
                                  },
                                  borderRadius: BorderRadius.circular(13),
                                  child: Container(
                                    constraints: BoxConstraints(
                                      minHeight: compact ? 38 : 42,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: compact ? 8 : 11,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.white,
                                          _currentRankBadge
                                              .category.badgeBgColor,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                      border: Border.all(
                                        color: _currentRankBadge
                                            .category.primaryColor,
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _currentRankBadge
                                              .category.darkColor
                                              .withValues(alpha: 0.25),
                                          offset: const Offset(0, 3),
                                        ),
                                        const BoxShadow(
                                          color: Color(0x220F2744),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AnimatedRankBadge3D(
                                          badge: _currentRankBadge,
                                          size: compact ? 22 : 26,
                                          enableGlow: false,
                                        ),
                                        const SizedBox(width: 6),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'RANK',
                                              style: TextStyle(
                                                color: Color(0xFF64748B),
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 0.8,
                                                height: 1.0,
                                              ),
                                            ),
                                            const SizedBox(height: 1),
                                            Text(
                                              _currentRankBadge.label,
                                              style: TextStyle(
                                                color: _currentRankBadge
                                                    .category.darkColor,
                                                fontSize: compact ? 11.5 : 13,
                                                fontWeight: FontWeight.w900,
                                                height: 1.05,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: compact ? 6 : 8),
                          PressDepth3D(
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey<int>(_playerLevel),
                              tween: Tween<double>(begin: 0.94, end: 1.0),
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutBack,
                              builder: (BuildContext context, double scale,
                                  Widget? child) {
                                return Transform.scale(
                                    scale: scale, child: child);
                              },
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(13),
                                child: InkWell(
                                  onTap: () {
                                    _sfx.play(GameSfx.swoosh);
                                    setState(() => _showLevelModal = true);
                                  },
                                  borderRadius: BorderRadius.circular(13),
                                  child: Container(
                                    constraints: BoxConstraints(
                                      minHeight: compact ? 38 : 42,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: compact ? 8 : 11,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFF1E3A8A),
                                          Color(0xFF0F172A),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                      border: Border.all(
                                        color: const Color(0xFF38BDF8)
                                            .withValues(alpha: 0.65),
                                        width: 1.3,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0xFF0A1124),
                                          offset: Offset(0, 3),
                                        ),
                                        BoxShadow(
                                          color: Color(0x2E0F2744),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: compact ? 22 : 25,
                                          height: compact ? 22 : 25,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0xFFFEF08A),
                                                Color(0xFFF59E0B),
                                                Color(0xFFB45309),
                                              ],
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(7),
                                            border: Border.all(
                                              color: const Color(0xFF78350F),
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            '$_playerLevel',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w900,
                                              shadows: [
                                                Shadow(
                                                  color: Color(0xB3451A03),
                                                  offset: Offset(0, 1),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        SizedBox(
                                          width: compact ? 44 : 60,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    'LV $_playerLevel',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize:
                                                          compact ? 10.5 : 11.5,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      height: 1.0,
                                                    ),
                                                  ),
                                                  if (!compact)
                                                    Text(
                                                      '${(levelProgress * 100).round()}%',
                                                      style: const TextStyle(
                                                        color:
                                                            Color(0xFFBAE6FD),
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        height: 1.0,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                child: LinearProgressIndicator(
                                                  value: math.max(
                                                    0.08,
                                                    levelProgress,
                                                  ),
                                                  minHeight: 4.5,
                                                  backgroundColor: Colors.white
                                                      .withValues(alpha: 0.16),
                                                  valueColor:
                                                      const AlwaysStoppedAnimation<
                                                          Color>(
                                                    Color(0xFF38BDF8),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Top Right: Gold Coins + Diamonds (+ Store shortcut) + Mute
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Gold Coins Pill
                          PressDepth3D(
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(13),
                              child: InkWell(
                                onTap: () {
                                  _sfx.play(GameSfx.swoosh);
                                  setState(() => _showCoinsModal = true);
                                },
                                borderRadius: BorderRadius.circular(13),
                                child: Container(
                                  constraints: BoxConstraints(
                                    minHeight: compact ? 38 : 42,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: compact ? 8 : 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFFFFFBEB),
                                        Color(0xFFFEF3C7),
                                        Color(0xFFFDE68A),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                      color: const Color(0xFFF59E0B),
                                      width: 1.5,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0xFFD97706),
                                        offset: Offset(0, 3),
                                      ),
                                      BoxShadow(
                                        color: Color(0x28B45309),
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CoinIcon(size: compact ? 16 : 18),
                                      const SizedBox(width: 5),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (!compact)
                                            const Text(
                                              'COINS',
                                              style: TextStyle(
                                                color: Color(0xFFB45309),
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 0.7,
                                                height: 1.0,
                                              ),
                                            ),
                                          TweenAnimationBuilder<double>(
                                            tween: Tween<double>(
                                              begin: _goldenCoins.toDouble(),
                                              end: _goldenCoins.toDouble(),
                                            ),
                                            duration: const Duration(
                                                milliseconds: 260),
                                            curve: Curves.easeOutCubic,
                                            builder: (BuildContext context,
                                                double val, Widget? _) {
                                              return Text(
                                                '${val.round()}',
                                                style: TextStyle(
                                                  color:
                                                      const Color(0xFF78350F),
                                                  fontSize: compact ? 12 : 13,
                                                  fontWeight: FontWeight.w900,
                                                  height: 1.1,
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: compact ? 6 : 8),
                          // Diamonds Pill (Opens Store)
                          PressDepth3D(
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(13),
                              child: InkWell(
                                onTap: () => _openStoreScreen(
                                    initialTab: StoreTab.maps),
                                borderRadius: BorderRadius.circular(13),
                                child: Container(
                                  constraints: BoxConstraints(
                                    minHeight: compact ? 38 : 42,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: compact ? 8 : 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFFF0F9FF),
                                        Color(0xFFE0F2FE),
                                        Color(0xFFBAE6FD),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                      color: const Color(0xFF0284C7),
                                      width: 1.5,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0xFF0369A1),
                                        offset: Offset(0, 3),
                                      ),
                                      BoxShadow(
                                        color: Color(0x2E0284C7),
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      DiamondIcon(size: compact ? 16 : 18),
                                      const SizedBox(width: 5),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (!compact)
                                            const Text(
                                              'DIAMONDS',
                                              style: TextStyle(
                                                color: Color(0xFF0369A1),
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 0.7,
                                                height: 1.0,
                                              ),
                                            ),
                                          TweenAnimationBuilder<double>(
                                            tween: Tween<double>(
                                              begin: _diamonds.toDouble(),
                                              end: _diamonds.toDouble(),
                                            ),
                                            duration: const Duration(
                                                milliseconds: 260),
                                            curve: Curves.easeOutCubic,
                                            builder: (BuildContext context,
                                                double val, Widget? _) {
                                              return Text(
                                                '${val.round()}',
                                                style: TextStyle(
                                                  color:
                                                      const Color(0xFF0C4A6E),
                                                  fontSize: compact ? 12 : 13,
                                                  fontWeight: FontWeight.w900,
                                                  height: 1.1,
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 5),
                                      Container(
                                        width: 16,
                                        height: 16,
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: <Color>[
                                              Color(0xFF38BDF8),
                                              Color(0xFF0284C7),
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: const Text(
                                          '+',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            height: 1.0,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: compact ? 6 : 8),
                          _HudIconButton(
                            tooltip: _sfx.muted ? 'Unmute Sound' : 'Mute Sound',
                            icon: _sfx.muted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            onPressed: _toggleMute,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );

          final double logoFloatY =
              reduceMotion ? 0.0 : math.sin(_elapsedTime * 2.2) * 3.0;
          final Widget logoBlock = IgnorePointer(
            child: Transform.translate(
              offset: Offset(0, logoFloatY),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: compact ? 44 : 56,
                      height: compact ? 44 : 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(compact ? 12 : 15),
                        border: Border.all(
                          color: Colors.white,
                          width: 2.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF38BDF8).withValues(
                              alpha: 0.25 + playPulse * 0.2,
                            ),
                            blurRadius: 16,
                            spreadRadius: 1,
                          ),
                          const BoxShadow(
                            color: Color(0x420E2544),
                            blurRadius: 12,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(compact ? 10 : 13),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: compact ? 40 : 52,
                          height: compact ? 40 : 52,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const ColoredBox(
                            color: GameColors.skyTop,
                            child: Icon(
                              Icons.flutter_dash,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _OutlinedText(
                      text: 'TAP FLYING BIRD',
                      fontSize: compact ? 26 : 40,
                      strokeWidth: compact ? 5.5 : 7,
                      fillColor: GameColors.scoreRed,
                      strokeColor: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          );

          final Widget actionDock = Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: compact ? 420 : 500,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DimensionalCard3D(
                    padding: EdgeInsets.all(tight ? 10 : 14),
                    borderRadius: 23,
                    topColor: Colors.white.withValues(alpha: 0.97),
                    bottomColor: const Color(0xF5F6FAFF),
                    elevationOffset: 5,
                    glowColor: const Color(0x2E0F2744),
                    graphicsQuality: _graphicsQuality,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Game Mode Selection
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
                        if (_mode == GameMode.dailyChallenge) ...[
                          SizedBox(height: tight ? 6 : 8),
                          PressDepth3D(
                            child: Material(
                              color: Colors.transparent,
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
                                      const BoxConstraints(minHeight: 38),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: <Color>[
                                        Color(0xFFFFFBEB),
                                        Color(0xFFFEF3C7),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: GameColors.accentGold
                                          .withValues(alpha: 0.7),
                                    ),
                                    boxShadow: const <BoxShadow>[
                                      BoxShadow(
                                        color: Color(0x30D97706),
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        'Daily Runs',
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
                            ),
                          ),
                        ],
                        SizedBox(height: tight ? 8 : 10),

                        // 3. Full-width Prominent Animated 3D PLAY Button
                        PressDepth3D(
                          pressedScale: 0.975,
                          pressedOffsetY: 3.0,
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              onTap: _flap,
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: double.infinity,
                                height: tight ? 52 : 56,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFF60D5FA),
                                      Color(0xFF38BDF8),
                                      Color(0xFF0284C7),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.35),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    const BoxShadow(
                                      color: Color(0xFF0369A1),
                                      offset: Offset(0, 5),
                                    ),
                                    BoxShadow(
                                      color: const Color(0xFF38BDF8).withValues(
                                        alpha: 0.25 + playPulse * 0.24,
                                      ),
                                      blurRadius: 16 + playPulse * 8,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      if (!reduceMotion)
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment(
                                                      playSheenX - 0.55, -0.8),
                                                  end: Alignment(
                                                      playSheenX + 0.55, 0.8),
                                                  colors: [
                                                    Colors.white
                                                        .withValues(alpha: 0.0),
                                                    Colors.white
                                                        .withValues(alpha: 0.26),
                                                    Colors.white
                                                        .withValues(alpha: 0.0),
                                                  ],
                                                  stops: const [0.0, 0.5, 1.0],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.play_arrow_rounded,
                                            color: Colors.white,
                                            size: 28,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'PLAY',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: tight ? 8 : 10),

                        // 4. Two Equal Navigation Buttons: Store & Home
                        Row(
                          children: [
                            Expanded(
                              child: PressDepth3D(
                                child: Material(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                  child: InkWell(
                                    onTap: () => _openStoreScreen(
                                      initialTab: StoreTab.maps,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      constraints: BoxConstraints(
                                        minHeight: tight ? 44 : 48,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: <Color>[
                                            Colors.white,
                                            Color(0xFFF1F5F9),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFF38BDF8)
                                              .withValues(alpha: 0.35),
                                          width: 1.3,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0xFFCBD5E1),
                                            offset: Offset(0, 3),
                                          ),
                                          BoxShadow(
                                            color: Color(0x160F2744),
                                            blurRadius: 8,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.storefront_rounded,
                                              size: 19,
                                              color: Color(0xFF0284C7),
                                            ),
                                            const SizedBox(width: 6),
                                            const Text(
                                              'Store',
                                              style: TextStyle(
                                                color: GameColors.brandNavy,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '($unlockedMapsCount/${GameMap.values.length})',
                                              style: const TextStyle(
                                                color: Color(0xFF64748B),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: PressDepth3D(
                                child: Material(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                  child: InkWell(
                                    onTap: () {
                                      _sfx.play(GameSfx.swoosh);
                                      setState(() {
                                        _showHomeScreen = true;
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      constraints: BoxConstraints(
                                        minHeight: tight ? 44 : 48,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: <Color>[
                                            Colors.white,
                                            Color(0xFFF1F5F9),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFF38BDF8)
                                              .withValues(alpha: 0.35),
                                          width: 1.3,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0xFFCBD5E1),
                                            offset: Offset(0, 3),
                                          ),
                                          BoxShadow(
                                            color: Color(0x160F2744),
                                            blurRadius: 8,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.home_rounded,
                                            size: 20,
                                            color: Color(0xFF0284C7),
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            'Home',
                                            style: TextStyle(
                                              color: GameColors.brandNavy,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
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
                  ),
                  const SizedBox(height: 6),
                  IgnorePointer(
                    child: Text(
                      _mode == GameMode.dailyChallenge
                          ? '${_dailyCourse.title} (${_dailyCourse.pipeSpeed.round()} px/s · ${_dailyCourse.pipeGap.round()}px gap) · Tap Play, Sky, or Space'
                          : '#${_selectedMap.stageNumber} ${_selectedMap.label} · ${_activeBirdProfile.label} · Tap Play, Sky, or Space',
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
          );

          if (box.maxHeight < 480) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                10,
                compact ? 8 : 12,
                10,
                bottomOffset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  topHudBar,
                  SizedBox(height: tight ? 10 : 14),
                  logoBlock,
                  const SizedBox(height: 10),
                  actionDock,
                ],
              ),
            );
          }

          return Stack(
            children: [
              Positioned(
                top: compact ? 8 : 12,
                left: compact ? 10 : 16,
                right: compact ? 10 : 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    topHudBar,
                    SizedBox(height: tight ? 10 : 16),
                    logoBlock,
                  ],
                ),
              ),
              Positioned(
                bottom: bottomOffset,
                left: 12,
                right: 12,
                child: actionDock,
              ),
            ],
          );
        },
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
                    child: PressDepth3D(
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: _startNewRunImmediately,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  Colors.white,
                                  Color(0xFFF1F5F9),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: GameColors.panelBorder
                                    .withValues(alpha: 0.16),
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
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PressDepth3D(
                child: Material(
                  color: Colors.transparent,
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
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Color(0xFFF0F9FF),
                            Color(0xFFE0F2FE),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              const Color(0xFF38BDF8).withValues(alpha: 0.65),
                        ),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x300284C7),
                            offset: Offset(0, 3),
                          ),
                        ],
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    final RankBadge rankBadge = _currentRankBadge;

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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              const Color(0xFFE11D48).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int i = 0;
                              i < GamePhysics.maxLifelineHearts;
                              i++) ...[
                            if (i > 0) const SizedBox(width: 2),
                            HeartIcon(size: 10, filled: i < _hearts),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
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
                          'CURRENT RANK',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 72,
                          height: 72,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: <Color>[
                                Colors.white,
                                rankBadge.category.badgeBgColor,
                              ],
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: rankBadge.category.primaryColor,
                              width: 2.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: rankBadge.category.primaryColor
                                    .withValues(alpha: 0.30),
                                offset: const Offset(0, 3),
                              ),
                              BoxShadow(
                                color: rankBadge.category.primaryColor
                                    .withValues(alpha: 0.26),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: AnimatedRankBadge3D(
                            badge: rankBadge,
                            size: 56,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          rankBadge.label,
                          style: TextStyle(
                            color: rankBadge.category.darkColor,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CoinIcon(size: 11),
                            const SizedBox(width: 3),
                            Text(
                              '$_goldenCoins Coins',
                              style: const TextStyle(
                                color: Color(0xFF92400E),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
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
                          Wrap(
                            alignment: WrapAlignment.end,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 2,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '+$_diamondsEarnedRun',
                                    style: const TextStyle(
                                      color: Color(0xFF0369A1),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const DiamondIcon(size: 12),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '+$_goldenCoinsEarnedRun',
                                    style: const TextStyle(
                                      color: Color(0xFF92400E),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const CoinIcon(size: 12),
                                ],
                              ),
                              Text(
                                '${_distanceMeters}m (${_bestDistance}m) · $_pillarsClearedRun p',
                                style: const TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_mode == GameMode.dailyChallenge) ...[
                  Container(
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
                                        borderRadius: BorderRadius.circular(4),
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
                                "Today's Best: ${_dailyStorage.bestScore} · ${_dailyStorage.attempts} runs",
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
                            'Daily Runs',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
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
                  goldenCoins: _goldenCoins,
                  earnedRun: _goldenCoinsEarnedRun,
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
                        AnimatedRankBadge3D(
                          badge: _runUnlockedRank!,
                          size: 28,
                          enableGlow: false,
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
                        label: 'Store',
                        color: GameColors.brandNavy,
                        shadowColor: const Color(0xFF0A1B36),
                        onPressed: () =>
                            _openStoreScreen(initialTab: StoreTab.maps),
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
    final List<DailyRunEntry> runs =
        List<DailyRunEntry>.from(_dailyStorage.runs)
          ..sort((DailyRunEntry a, DailyRunEntry b) {
            final int byScore = b.score.compareTo(a.score);
            return byScore != 0
                ? byScore
                : b.timestampMs.compareTo(a.timestampMs);
          });
    int bestCoins = 0;
    for (final DailyRunEntry run in runs) {
      if (run.coinsCollected > bestCoins) {
        bestCoins = run.coinsCollected;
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
                    label: 'ATTEMPTS',
                    value: '${_dailyStorage.attempts}',
                    accent: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DailyStatBox(
                    label: 'BEST COINS',
                    value: '$bestCoins',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: runs.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: GameColors.panelBorder.withValues(alpha: 0.12),
                        ),
                      ),
                      child: const Text(
                        "No daily runs logged today yet. Fly today's seeded course to set a personal record!",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: runs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (BuildContext context, int index) {
                        final DailyRunEntry run = runs[index];
                        final bool isBest =
                            _dailyStorage.bestScore > 0 &&
                                run.score == _dailyStorage.bestScore &&
                                index == 0;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isBest
                                ? const Color(0xFFFEF3C7)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isBest
                                  ? GameColors.accentGold
                                  : GameColors.panelBorder
                                      .withValues(alpha: 0.12),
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
                                        Text(
                                          run.skin.label,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: GameColors.brandNavy,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (isBest) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: GameColors.accentGold,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              'BEST',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 9,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const CoinIcon(size: 11),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${run.coinsCollected} coins collected',
                                          style: const TextStyle(
                                            color: Color(0xFF64748B),
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${run.score}',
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
    final double progress = RankBadge.progressInRank(_goldenCoins);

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
                  AnimatedRankBadge3D(
                    badge: current,
                    size: 46,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '7-TIER RANK LADDER',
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
                              ? '$_goldenCoins / ${next.requiredGoldenCoins} Golden Coins to ${next.label}'
                              : '$_goldenCoins Golden Coins · Peak Grandmaster Tier!',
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
                  'Collect spinning 3D Golden Coins along flight paths and score milestones to promote across the 7 competitive ranks: Bronze → Silver → Gold → Platinum → Diamond → Heroic → Grandmaster.',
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
                                _goldenCoins >= b.requiredGoldenCoins;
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
                                  AnimatedRankBadge3D(
                                    badge: b,
                                    size: 32,
                                    locked: !unlocked,
                                    enableGlow: isCurrent,
                                    phaseOffset: index * 0.14,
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
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const CoinIcon(size: 11),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${b.requiredGoldenCoins}',
                                          style: TextStyle(
                                            color: unlocked
                                                ? const Color(0xFF92400E)
                                                : const Color(0xFF64748B),
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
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

  Widget _buildLevelProgressOverlay() {
    final int lv = _playerLevel;
    final String rankTitle = CoinProgression.rankTitleForLevel(lv);
    final int into = CoinProgression.pillarsIntoCurrentLevel(_totalPillars);
    final int span = CoinProgression.pillarsSpanForCurrentLevel(_totalPillars);
    final int remaining =
        CoinProgression.pillarsRemainingToNextLevel(_totalPillars);
    final double progress =
        CoinProgression.progressInCurrentLevel(_totalPillars);
    final int pct = (progress * 100).round().clamp(0, 100);
    final int shownLifelines =
        lv > 1 ? _lifelinesToReachLevel : _totalLifelinesUsed;

    return GestureDetector(
      onTap: () => setState(() => _showLevelModal = false),
      child: Container(
        color: GameColors.brandNavy.withValues(alpha: 0.48),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          child: GestureDetector(
            onTap: () {},
            child: SingleChildScrollView(
              child: _Modern3DCard(
                width: 390,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFF1E3A8A),
                                Color(0xFF0F172A),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFF59E0B),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'LV',
                                style: TextStyle(
                                  color: Color(0xFFFDE047),
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                ),
                              ),
                              Text(
                                '$lv',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'LEVEL PROGRESSION',
                                style: TextStyle(
                                  color: Color(0xFF0284C7),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                rankTitle,
                                style: const TextStyle(
                                  color: GameColors.brandNavy,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '$remaining more pillars to reach LV ${lv + 1}',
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
                            setState(() => _showLevelModal = false);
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
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F9FF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              const Color(0xFF38BDF8).withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'LV $lv → LV ${lv + 1}',
                                style: const TextStyle(
                                  color: Color(0xFF0369A1),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '$into / $span Pillars ($pct%)',
                                style: const TextStyle(
                                  color: Color(0xFF0369A1),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: Colors.white,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF0284C7),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Clearing sky pillars advances your Player Level, boosts cruise speed, and increases rare Diamond drop intensity.',
                            style: TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: GameColors.panelBorder
                                    .withValues(alpha: 0.12),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'TOTAL PILLARS',
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$_totalPillars',
                                  style: const TextStyle(
                                    color: GameColors.brandNavy,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1F2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFF43F5E)
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'LIFELINES TO LV $lv',
                                  style: const TextStyle(
                                    color: Color(0xFFBE123C),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const HeartIcon(size: 13, filled: true),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$shownLifelines',
                                      style: const TextStyle(
                                        color: Color(0xFF9F1239),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PressDepth3D(
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(13),
                        child: InkWell(
                          onTap: () {
                            _sfx.play(GameSfx.swoosh);
                            setState(() {
                              _showLevelModal = false;
                              _showAchievementsModal = true;
                            });
                          },
                          borderRadius: BorderRadius.circular(13),
                          child: Container(
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  Color(0xFFF0F9FF),
                                  Color(0xFFE0F2FE),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: const Color(0xFF38BDF8),
                                width: 1.2,
                              ),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x300284C7),
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Text(
                              'View Career Achievements →',
                              style: TextStyle(
                                color: Color(0xFF0369A1),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                              ),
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
        ),
      ),
    );
  }

  Widget _buildCoinsRewardsOverlay() {
    final RankBadge current = _currentRankBadge;
    final RankBadge? next = RankBadge.nextAfter(current);
    final double progress = RankBadge.progressInRank(_goldenCoins);
    final int pct = (progress * 100).round().clamp(0, 100);

    return GestureDetector(
      onTap: () => setState(() => _showCoinsModal = false),
      child: Container(
        color: GameColors.brandNavy.withValues(alpha: 0.48),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          child: GestureDetector(
            onTap: () {},
            child: SingleChildScrollView(
              child: _Modern3DCard(
                width: 390,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFFFEF3C7),
                                Color(0xFFFDE68A),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFF59E0B),
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const CoinIcon(size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'GOLDEN COINS & RANK POWER',
                                style: TextStyle(
                                  color: Color(0xFFD97706),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                '$_goldenCoins Golden Coins',
                                style: const TextStyle(
                                  color: GameColors.brandNavy,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                next != null
                                    ? '${next.requiredGoldenCoins - _goldenCoins} more for ${next.label}'
                                    : 'Maximum Grandmaster tier unlocked!',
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
                            setState(() => _showCoinsModal = false);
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
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: current.category.badgeBgColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: current.category.primaryColor
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              AnimatedRankBadge3D(
                                badge: current,
                                size: 30,
                                enableGlow: false,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Current Rank: ${current.label}',
                                      style: TextStyle(
                                        color: current.category.darkColor,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      current.difficultySummary,
                                      style: const TextStyle(
                                        color: Color(0xFF475569),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '$pct%',
                                style: const TextStyle(
                                  color: Color(0xFF92400E),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor: Colors.white,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                current.category.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              const Color(0xFFF59E0B).withValues(alpha: 0.45),
                        ),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CoinIcon(size: 15),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Golden Coins spawn every 2 pillars in Coin Run, Speed Up & Daily Challenge, and every 8 pillars in Classic. Collect them to advance automatically across all 7 ranks.',
                              style: TextStyle(
                                color: Color(0xFF78350F),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _TactileButton(
                      label: 'Inspect 7-Tier Rank Progression →',
                      color: const Color(0xFFF59E0B),
                      shadowColor: const Color(0xFFB45309),
                      onPressed: () {
                        _sfx.play(GameSfx.swoosh);
                        setState(() {
                          _showCoinsModal = false;
                          _showRankLadder = true;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementsOverlay() {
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
                        children: [
                          const Text(
                            'MILESTONES & REWARDS',
                            style: TextStyle(
                              color: GameColors.accentSky,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Achievements (${_unlockedAchievements.length}/${AchievementDef.all.length})',
                            style: const TextStyle(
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
                          _showAchievementsModal = false;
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
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: AchievementDef.all.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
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
                    PressDepth3D(
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () {
                            _sfx.play(GameSfx.swoosh);
                            setState(() => _showSettingsModal = false);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  Colors.white,
                                  Color(0xFFF1F5F9),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: GameColors.panelBorder
                                    .withValues(alpha: 0.14),
                              ),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x180F2744),
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: GameColors.brandNavy,
                              size: 20,
                            ),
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
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Colors.white, Color(0xFFF8FAFC)],
                    ),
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
                      TactileSwitch3D(
                        value: _sfx.sfxEnabled,
                        semanticLabel: 'Sound Effects',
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
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Colors.white, Color(0xFFF8FAFC)],
                    ),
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
                              'Background Music',
                              style: TextStyle(
                                color: GameColors.brandNavy,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Dynamic skyline soundtrack during flight',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TactileSwitch3D(
                        value: _sfx.bgmEnabled,
                        semanticLabel: 'Background Music',
                        onChanged: (_) => _toggleBgmEnabled(),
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
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Colors.white, Color(0xFFF8FAFC)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: GameColors.panelBorder.withValues(alpha: 0.12),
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
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              _sfx.muted
                                  ? 'Global volume output (Muted)'
                                  : 'Global volume output (Active)',
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TactileSwitch3D(
                        value: !_sfx.muted,
                        activeColor: const Color(0xFF059669),
                        activeGlowColor: const Color(0xFF34D399),
                        semanticLabel: 'Master Audio',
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
                      Row(
                        children: [
                          const Text(
                            'Graphics Quality',
                            style: TextStyle(
                              color: GameColors.brandNavy,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _graphicsQuality.hint,
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _GraphicsQualitySelector(
                        selected: _graphicsQuality,
                        onSelected: _selectGraphicsQuality,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _TactileButton(
                  label: 'Done',
                  color: GameColors.brandNavy,
                  shadowColor: const Color(0xFF09172B),
                  onPressed: () {
                    _sfx.play(GameSfx.swoosh);
                    setState(() => _showSettingsModal = false);
                  },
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
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            onTap: _handleTap,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0xFAFFFFFF),
                    Color(0xF0EFF6FF),
                  ],
                ),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: GameColors.panelBorder.withValues(alpha: 0.22),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x280F2744),
                    offset: Offset(0, 3),
                  ),
                  BoxShadow(
                    color: Color(0x180F2744),
                    blurRadius: 10,
                    offset: Offset(0, 5),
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
      final Color activeTopColor = mode == GameMode.dailyChallenge
          ? const Color(0xFFFBBF24)
          : const Color(0xFF38BDF8);
      final Color lipColor = mode == GameMode.dailyChallenge
          ? const Color(0xFFB45309)
          : const Color(0xFF0369A1);
      return PressDepth3D(
        pressedScale: 0.96,
        pressedOffsetY: 1.5,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            onTap: () => onSelected(mode),
            borderRadius: BorderRadius.circular(9),
            child: Container(
              constraints: const BoxConstraints(minHeight: 36),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                gradient: active
                    ? LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[activeTopColor, activeColor],
                      )
                    : null,
                borderRadius: BorderRadius.circular(9),
                boxShadow: active
                    ? <BoxShadow>[
                        BoxShadow(
                          color: lipColor,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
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
        ),
      );
    }

    final List<GameMode> modes = GameMode.values;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EFF6),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.12),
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
        color: const Color(0xFFE9EFF6),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.12),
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
                  return PressDepth3D(
                    pressedScale: 0.96,
                    pressedOffsetY: 1.5,
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      child: InkWell(
                        onTap: () => onSelected(diff),
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 36),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: active
                                ? LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: <Color>[
                                      diff.accentColor.withValues(alpha: 0.85),
                                      diff.accentColor,
                                    ],
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(9),
                            boxShadow: active
                                ? <BoxShadow>[
                                    BoxShadow(
                                      color: diff.accentColor
                                          .withValues(alpha: 0.36),
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            diff.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color:
                                  active ? Colors.white : GameColors.brandNavy,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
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

class _GraphicsQualitySelector extends StatelessWidget {
  const _GraphicsQualitySelector({
    required this.selected,
    required this.onSelected,
  });

  final GraphicsQuality selected;
  final ValueChanged<GraphicsQuality> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EFF6),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: GameColors.panelBorder.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          for (int i = 0; i < GraphicsQuality.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Builder(
                builder: (BuildContext context) {
                  final GraphicsQuality quality = GraphicsQuality.values[i];
                  final bool active = quality == selected;
                  return PressDepth3D(
                    pressedScale: 0.96,
                    pressedOffsetY: 1.5,
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      child: InkWell(
                        onTap: () => onSelected(quality),
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 36),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: active
                                ? const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: <Color>[
                                      Color(0xFF38BDF8),
                                      Color(0xFF0284C7),
                                    ],
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(9),
                            boxShadow: active
                                ? const <BoxShadow>[
                                    BoxShadow(
                                      color: Color(0xFF0369A1),
                                      offset: Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            quality.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color:
                                  active ? Colors.white : GameColors.brandNavy,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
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
    return StaggeredEntrance3D(
      durationMs: 200,
      offsetY: 12,
      child: DimensionalCard3D(
        maxWidth: width,
        padding: const EdgeInsets.all(18),
        borderRadius: 22,
        topColor: Colors.white,
        bottomColor: const Color(0xFFF6FAFF),
        elevationOffset: 5,
        glowColor: const Color(0x300F2744),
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
    final Color topColor = Color.lerp(color, Colors.white, 0.20) ?? color;
    return PressDepth3D(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[topColor, color],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.28),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: color.withValues(alpha: 0.22),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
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
      ),
    );
  }
}

class _LevelProgressBadge extends StatelessWidget {
  const _LevelProgressBadge({
    required this.level,
    required this.totalPillars,
    required this.diamonds,
    this.fullWidth = false,
  });

  final int level;
  final int totalPillars;
  final int diamonds;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final int intoLevel = CoinProgression.pillarsIntoCurrentLevel(totalPillars);
    final int span = CoinProgression.pillarsSpanForCurrentLevel(totalPillars);
    final double progress = CoinProgression.progressInCurrentLevel(totalPillars);
    final int remaining = CoinProgression.pillarsRemainingToNextLevel(totalPillars);
    final String rankTitle = CoinProgression.rankTitleForLevel(level);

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
                    rankTitle,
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
    required this.goldenCoins,
    required this.onPressed,
    this.earnedRun = 0,
  });

  final RankBadge badge;
  final int goldenCoins;
  final VoidCallback onPressed;
  final int earnedRun;

  @override
  Widget build(BuildContext context) {
    final RankBadge? next = RankBadge.nextAfter(badge);
    final double progress = RankBadge.progressInRank(goldenCoins);

    return PressDepth3D(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Colors.white,
                  badge.category.badgeBgColor,
                ],
              ),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: badge.category.primaryColor.withValues(alpha: 0.55),
                width: 1.2,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: badge.category.primaryColor.withValues(alpha: 0.2),
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    AnimatedRankBadge3D(
                      badge: badge,
                      size: 28,
                      enableGlow: false,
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
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CoinIcon(size: 10),
                                  const SizedBox(width: 3),
                                  Text(
                                    earnedRun > 0
                                        ? '$goldenCoins (+$earnedRun)'
                                        : '$goldenCoins Coins',
                                    style: const TextStyle(
                                      color: Color(0xFF92400E),
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          next != null
                              ? '${next.requiredGoldenCoins - goldenCoins} Coins to ${next.label} · ${badge.difficultySummary}'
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

class _LevelUp3DShowcase extends StatelessWidget {
  const _LevelUp3DShowcase({
    required this.level,
    required this.progress,
    this.prevLevel,
  });

  final int level;
  final int? prevLevel;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final double p = progress.clamp(0.0, 1.0);
    final double fadeIn = (p / 0.10).clamp(0.0, 1.0);
    final double fadeOut = p > 0.84 ? ((1.0 - p) / 0.16).clamp(0.0, 1.0) : 1.0;
    final double opacity = (fadeIn * fadeOut).clamp(0.0, 1.0);

    final double spinPhase = (p / 0.50).clamp(0.0, 1.0);
    final double easedSpin = 1.0 - math.pow(1.0 - spinPhase, 3).toDouble();
    final double idleYaw =
        spinPhase >= 1.0 ? math.sin((p - 0.50) * 14.0) * 0.22 : 0.0;
    final double spinY = easedSpin * (math.pi * 4.0) + idleYaw;
    final double tiltX = -0.14 +
        (1.0 - spinPhase) * math.sin(spinPhase * math.pi * 2.0) * 0.22 +
        (spinPhase >= 1.0 ? math.cos((p - 0.50) * 10.0) * 0.08 : 0.0);

    final double popScale;
    if (p < 0.22) {
      final double t = p / 0.22;
      popScale = 0.28 + 1.04 * Curves.easeOutBack.transform(t);
    } else if (p < 0.36) {
      final double t = (p - 0.22) / 0.14;
      popScale = 1.32 - 0.28 * t;
    } else if (p > 0.86) {
      final double t = (p - 0.86) / 0.14;
      popScale = 1.04 - 0.16 * t;
    } else {
      popScale = 1.04 + 0.03 * math.sin((p - 0.36) * 12.0);
    }

    final double shineProgress =
        p >= 0.44 && p <= 0.78 ? (p - 0.44) / 0.34 : -1.0;
    final double bannerT = ((p - 0.12) / 0.22).clamp(0.0, 1.0);
    final double bannerSlide =
        (1.0 - Curves.easeOutCubic.transform(bannerT)) * 18.0;

    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: 310,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 220,
              height: 146,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _LevelUp3DBeamsPainter(progress: p),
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
                        width: 102,
                        height: 102,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _LevelBadgeShieldPainter(
                                  backFace: math.cos(spinY) < 0,
                                  shineProgress: shineProgress,
                                ),
                              ),
                            ),
                            if (math.cos(spinY) >= 0)
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'LEVEL',
                                    style: TextStyle(
                                      color: Color(0xFFFEF08A),
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  Text(
                                    '$level',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                      shadows: [
                                        Shadow(
                                          color: Color(0x880F172A),
                                          offset: Offset(0, 2),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            else
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFDE047),
                                size: 38,
                              ),
                          ],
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
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xEE0F172A),
                        Color(0xEE1E3A8A),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFFACC15),
                      width: 2.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFACC15).withValues(alpha: 0.42),
                        blurRadius: 20,
                        spreadRadius: 1,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            '▲ LEVEL UP! ▲',
                            style: TextStyle(
                              color: Color(0xFFFDE047),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.6,
                            ),
                          ),
                          if (prevLevel != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                'Lv $prevLevel → Lv $level',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'LEVEL $level UNLOCKED',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        CoinProgression.rankTitleForLevel(level),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.86),
                          fontSize: 11,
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

class _LevelUp3DBeamsPainter extends CustomPainter {
  const _LevelUp3DBeamsPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    const Color primary = Color(0xFFF59E0B);
    const Color highlight = Color(0xFFFEF08A);

    final double pulse = 1.0 + 0.12 * math.sin(progress * math.pi * 6.0);
    canvas.drawCircle(
      center,
      58 * pulse,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            highlight.withValues(alpha: 0.65),
            primary.withValues(alpha: 0.34),
            primary.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: 64 * pulse)),
    );

    const int rayCount = 14;
    final double baseRot = progress * math.pi * 1.5;
    for (int i = 0; i < rayCount; i++) {
      final double a = baseRot + (i * math.pi * 2 / rayCount);
      final double len = i.isEven ? 88.0 : 64.0;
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
          ..color = (i.isEven ? highlight : const Color(0xFF38BDF8))
              .withValues(alpha: i.isEven ? 0.32 : 0.20),
      );
    }

    void drawShockwave(double start, double end, Color ringColor) {
      if (progress < start || progress > end) return;
      final double t = ((progress - start) / (end - start)).clamp(0.0, 1.0);
      final double r = 24.0 + t * 84.0;
      final double a = (1.0 - t) * 0.88;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = ringColor.withValues(alpha: a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4 * (1.0 - t * 0.6),
      );
    }

    drawShockwave(0.04, 0.45, highlight);
    drawShockwave(0.14, 0.56, Colors.white);

    for (int s = 0; s < 10; s++) {
      final double ang = progress * math.pi * 3.2 + s * (math.pi / 5);
      final double ox = center.dx + math.cos(ang) * 70.0;
      final double oy = center.dy + math.sin(ang) * 28.0;
      final double sz = (s.isEven ? 4.8 : 3.4) *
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
  bool shouldRepaint(covariant _LevelUp3DBeamsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _LevelBadgeShieldPainter extends CustomPainter {
  const _LevelBadgeShieldPainter({
    this.backFace = false,
    this.shineProgress = -1.0,
  });

  final bool backFace;
  final double shineProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset c = Offset(w * 0.5, h * 0.5);

    final Path shield = Path()
      ..moveTo(c.dx, h * 0.06)
      ..lineTo(w * 0.88, h * 0.24)
      ..lineTo(w * 0.82, h * 0.68)
      ..lineTo(c.dx, h * 0.94)
      ..lineTo(w * 0.18, h * 0.68)
      ..lineTo(w * 0.12, h * 0.24)
      ..close();

    // Extruded shadow rim
    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(
      shield,
      Paint()..color = const Color(0xFF92400E).withValues(alpha: 0.72),
    );
    canvas.restore();

    // Outer gold frame
    canvas.drawPath(
      shield,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFFEF08A),
            Color(0xFFF59E0B),
            Color(0xFFB45309),
          ],
        ).createShader(Offset.zero & size),
    );

    // Inner crest fill
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(0.84, 0.84);
    canvas.translate(-c.dx, -c.dy);
    canvas.drawPath(
      shield,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: backFace
              ? const <Color>[Color(0xFF0F172A), Color(0xFF1E3A8A)]
              : const <Color>[Color(0xFF0284C7), Color(0xFF1E3A8A)],
        ).createShader(Offset.zero & size),
    );
    canvas.restore();

    // Diagonal specular shine sweep
    if (shineProgress >= 0.0 && shineProgress <= 1.0) {
      canvas.save();
      canvas.clipPath(shield);
      final double sx = -w * 0.4 + shineProgress * (w * 1.8);
      final Paint shine = Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.62),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(sx - 18, 0, 36, h));
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), shine);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LevelBadgeShieldPainter oldDelegate) =>
      oldDelegate.backFace != backFace ||
      oldDelegate.shineProgress != shineProgress;
}
