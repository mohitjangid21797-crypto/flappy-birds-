import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sfx_stub.dart' if (dart.library.js_interop) 'sfx_web.dart';

enum GameSfx {
  flap,
  score,
  milestone,
  mapUnlock,
  birdUnlock,
  heart,
  shield,
  hit,
  die,
  swoosh,
  startup,
}

class SoundController {
  static const MethodChannel _channel = MethodChannel('com.flyingbird.game/sfx');
  static const List<String> _assetNames = <String>[
    'flap',
    'score',
    'milestone',
    'mapUnlock',
    'birdUnlock',
    'heart',
    'shield',
    'hit',
    'die',
    'swoosh',
    'startup',
    'bgm',
  ];

  bool _muted = false;
  bool get muted => _muted;
  set muted(bool value) {
    if (_muted == value) return;
    _muted = value;
    if (kIsWeb) {
      setWebMuted(value);
      return;
    }
    _channel.invokeMethod<void>('setMuted', <String, Object>{
      'muted': value,
    }).catchError((_) {});
  }

  bool _sfxEnabled = true;
  bool get sfxEnabled => _sfxEnabled;
  set sfxEnabled(bool value) {
    if (_sfxEnabled == value) return;
    _sfxEnabled = value;
    if (kIsWeb) {
      setWebSfxEnabled(value);
      return;
    }
    _channel.invokeMethod<void>('setSfxEnabled', <String, Object>{
      'enabled': value,
    }).catchError((_) {});
  }

  double _skinPitch = 1.0;
  bool _initialized = false;
  bool _bgmActive = false;
  bool _paused = false;
  int _lastPurchaseSfxMs = 0;
  bool _startupPlayed = false;

  void setSkinPitch(double pitch) {
    _skinPitch = pitch.clamp(0.75, 1.35);
  }

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;
    try {
      final Map<String, Uint8List> payload = <String, Uint8List>{};
      for (final String name in _assetNames) {
        try {
          final ByteData data = await rootBundle.load('assets/audio/$name.wav');
          payload[name] = data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
        } catch (_) {}
      }
      if (payload.isNotEmpty) {
        await _channel.invokeMethod<void>('preload', payload);
        if (_bgmActive && !_muted && !_paused) {
          await _channel.invokeMethod<void>('startBgm');
        }
      }
    } catch (_) {
      // Ignore in widget tests or unsupported desktop hosts.
    }
  }

  void startBgm() {
    _bgmActive = true;
    _paused = false;
    if (kIsWeb) {
      setWebPaused(false);
      startWebBgm();
      return;
    }
    _channel.invokeMethod<void>('startBgm').catchError((_) {});
  }

  void stopBgm() {
    _bgmActive = false;
    _paused = false;
    if (kIsWeb) {
      stopWebBgm();
      return;
    }
    _channel.invokeMethod<void>('stopBgm').catchError((_) {});
  }

  void setPaused(bool paused) {
    if (_paused == paused) return;
    _paused = paused;
    if (kIsWeb) {
      setWebPaused(paused);
      return;
    }
    if (paused) {
      _channel.invokeMethod<void>('pauseBgm').catchError((_) {});
    } else if (_bgmActive && !_muted) {
      _channel.invokeMethod<void>('startBgm').catchError((_) {});
    }
  }

  void dispose() {
    _bgmActive = false;
    if (kIsWeb) {
      stopWebBgm();
      return;
    }
    _channel.invokeMethod<void>('stopBgm').catchError((_) {});
  }

  void playStartupOnce() {
    if (_startupPlayed || _muted || !_sfxEnabled) return;
    _startupPlayed = true;
    play(GameSfx.startup);
  }

  void play(GameSfx sfx) {
    if (_muted || !_sfxEnabled) return;

    if (sfx == GameSfx.mapUnlock || sfx == GameSfx.birdUnlock) {
      final int nowMs = DateTime.now().millisecondsSinceEpoch;
      if (nowMs - _lastPurchaseSfxMs < 220) {
        return;
      }
      _lastPurchaseSfxMs = nowMs;
    }

    if (kIsWeb) {
      playWebSfx(sfx.name, _skinPitch);
      return;
    }

    final double volume = _volumeFor(sfx);
    final double rate = _rateFor(sfx);
    _channel.invokeMethod<void>('play', <String, Object>{
      'name': sfx.name,
      'volume': volume,
      'rate': rate,
    }).catchError((_) {});

    switch (sfx) {
      case GameSfx.flap:
        HapticFeedback.lightImpact();
      case GameSfx.shield:
      case GameSfx.hit:
        HapticFeedback.heavyImpact();
      case GameSfx.die:
      case GameSfx.mapUnlock:
      case GameSfx.birdUnlock:
        HapticFeedback.mediumImpact();
      case GameSfx.swoosh:
        HapticFeedback.selectionClick();
      case GameSfx.score:
      case GameSfx.milestone:
      case GameSfx.heart:
      case GameSfx.startup:
        break;
    }
  }

  double _volumeFor(GameSfx sfx) {
    switch (sfx) {
      case GameSfx.flap:
        return 0.78;
      case GameSfx.score:
        return 0.88;
      case GameSfx.milestone:
        return 0.94;
      case GameSfx.mapUnlock:
        return 0.95;
      case GameSfx.birdUnlock:
        return 0.95;
      case GameSfx.heart:
        return 0.90;
      case GameSfx.shield:
        return 0.95;
      case GameSfx.hit:
        return 1.0;
      case GameSfx.die:
        return 0.90;
      case GameSfx.swoosh:
        return 0.70;
      case GameSfx.startup:
        return 0.58;
    }
  }

  double _rateFor(GameSfx sfx) {
    if (sfx == GameSfx.flap || sfx == GameSfx.swoosh) {
      return _skinPitch;
    }
    return 1.0;
  }

  String? loadUnifiedSaveJson() => readWebUnifiedSave();

  void saveUnifiedSaveJson(String json) => writeWebUnifiedSave(json);

  int loadBestScore() => readWebBestScore() ?? 0;

  void saveBestScore(int score) => writeWebBestScore(score);

  int loadBestDistance() => readWebBestDistance() ?? 0;

  void saveBestDistance(int distance) => writeWebBestDistance(distance);

  int loadCurrentLevel() => readWebCurrentLevel() ?? 1;

  void saveCurrentLevel(int level) => writeWebCurrentLevel(level);

  int loadHighestLevel() => readWebHighestLevel() ?? 1;

  void saveHighestLevel(int level) => writeWebHighestLevel(level);

  int loadTotalHearts() => readWebTotalHearts() ?? 0;

  void saveTotalHearts(int hearts) => writeWebTotalHearts(hearts);

  String? loadSelectedMap() => readWebSelectedMap();

  void saveSelectedMap(String mapId) => writeWebSelectedMap(mapId);

  String? loadDifficulty() => readWebDifficulty();

  void saveDifficulty(String difficulty) => writeWebDifficulty(difficulty);

  String? loadMode() => readWebMode();

  void saveMode(String mode) => writeWebMode(mode);

  bool? loadMuted() => readWebMuted();

  void saveMuted(bool mutedVal) {
    _muted = mutedVal;
    setWebMuted(mutedVal);
  }

  bool? loadSfxEnabled() => readWebSfxEnabled();

  void saveSfxEnabled(bool enabled) {
    _sfxEnabled = enabled;
    setWebSfxEnabled(enabled);
  }

  String? loadDailyStorageJson() => readWebDailyStorage();

  void saveDailyStorageJson(String json) => writeWebDailyStorage(json);

  String? loadSelectedBird() => readWebSelectedBird();

  void saveSelectedBird(String birdId) => writeWebSelectedBird(birdId);

  int loadSpentHearts() => readWebSpentHearts() ?? 0;

  void saveSpentHearts(int hearts) => writeWebSpentHearts(hearts);

  String? loadPurchasedBirdsJson() => readWebPurchasedBirds();

  void savePurchasedBirdsJson(String json) => writeWebPurchasedBirds(json);

  String? loadSelectedPremiumBird() => readWebSelectedPremiumBird();

  void saveSelectedPremiumBird(String? skinId) =>
      writeWebSelectedPremiumBird(skinId ?? '');

  String? loadBirdUpgradesJson() => readWebBirdUpgrades();

  void saveBirdUpgradesJson(String json) => writeWebBirdUpgrades(json);

  int loadGoldenHearts() => readWebGoldenHearts() ?? 0;

  void saveGoldenHearts(int hearts) => writeWebGoldenHearts(hearts);

  int loadDiamonds() => readWebDiamonds() ?? 0;

  void saveDiamonds(int diamonds) => writeWebDiamonds(diamonds);

  int loadTotalDiamondsCollected() => readWebTotalDiamondsCollected() ?? 0;

  void saveTotalDiamondsCollected(int diamonds) =>
      writeWebTotalDiamondsCollected(diamonds);

  int loadTotalPillars() => readWebTotalPillars() ?? 0;

  void saveTotalPillars(int pillars) => writeWebTotalPillars(pillars);

  String? loadUnlockedMapsJson() => readWebUnlockedMaps();

  void saveUnlockedMapsJson(String json) => writeWebUnlockedMaps(json);

  String? loadAchievementsJson() => readWebAchievements();

  void saveAchievementsJson(String json) => writeWebAchievements(json);

  int loadLastHeartsRemaining() => readWebLastHeartsRemaining() ?? 1;

  void saveLastHeartsRemaining(int hearts) => writeWebLastHeartsRemaining(hearts);
}
