import 'dart:convert';

import 'game_config.dart';

class SeededRng {
  SeededRng(int seed) : _state = seed & 0xFFFFFFFF;

  int _state;

  double nextDouble() {
    // 32-bit LCG safe across both Dart VM and Dart2JS/DDC
    _state = (_state * 1664525 + 1013904223) & 0xFFFFFFFF;
    return _state / 4294967296.0;
  }

  int nextInt(int max) => (nextDouble() * max).floor().clamp(0, max - 1);
}

class DailyRunEntry {
  const DailyRunEntry({
    required this.id,
    required this.score,
    required this.coinsCollected,
    required this.skin,
    required this.timestampMs,
  });

  final String id;
  final int score;
  final int coinsCollected;
  final BirdSkin skin;
  final int timestampMs;

  Map<String, dynamic> toJson() => {
        'id': id,
        'score': score,
        'coinsCollected': coinsCollected,
        'skin': skin.name,
        'timestampMs': timestampMs,
      };

  factory DailyRunEntry.fromJson(Map<String, dynamic> json) {
    final String skinName = (json['skin'] as String?) ?? 'skyCap';
    final BirdSkin skin = BirdSkin.values.firstWhere(
      (s) => s.name == skinName,
      orElse: () => BirdSkin.skyCap,
    );
    return DailyRunEntry(
      id: (json['id'] as String?) ?? '',
      score: (json['score'] as num?)?.toInt() ?? 0,
      coinsCollected: ((json['coinsCollected'] ?? json['heartsCollected']) as num?)?.toInt() ?? 0,
      skin: skin,
      timestampMs: (json['timestampMs'] as num?)?.toInt() ?? 0,
    );
  }
}

class DailyChallengeStorage {
  const DailyChallengeStorage({
    required this.dateKey,
    required this.bestScore,
    required this.attempts,
    required this.runs,
  });

  final String dateKey;
  final int bestScore;
  final int attempts;
  final List<DailyRunEntry> runs;

  factory DailyChallengeStorage.empty(String dateKey) => DailyChallengeStorage(
        dateKey: dateKey,
        bestScore: 0,
        attempts: 0,
        runs: const [],
      );

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'bestScore': bestScore,
        'attempts': attempts,
        'runs': runs.map((r) => r.toJson()).toList(),
      };

  static DailyChallengeStorage fromRawJson(String? raw, String dateKey) {
    if (raw == null || raw.isEmpty) {
      return DailyChallengeStorage.empty(dateKey);
    }
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      if (decoded['dateKey'] != dateKey) {
        return DailyChallengeStorage.empty(dateKey);
      }
      final List<dynamic> rawRuns = (decoded['runs'] as List<dynamic>?) ?? [];
      return DailyChallengeStorage(
        dateKey: dateKey,
        bestScore: (decoded['bestScore'] as num?)?.toInt() ?? 0,
        attempts: (decoded['attempts'] as num?)?.toInt() ?? 0,
        runs: rawRuns
            .whereType<Map<String, dynamic>>()
            .map(DailyRunEntry.fromJson)
            .toList(),
      );
    } catch (_) {
      return DailyChallengeStorage.empty(dateKey);
    }
  }
}

class DailyCourseProfile {
  const DailyCourseProfile({
    required this.dateKey,
    required this.seed,
    required this.title,
    required this.pipeSpeed,
    required this.pipeGap,
    required this.pipeSpacing,
  });

  final String dateKey;
  final int seed;
  final String title;
  final double pipeSpeed;
  final double pipeGap;
  final double pipeSpacing;
}

class DailyChallengeService {
  static const List<String> _courseTitles = [
    'Emerald Gauntlet',
    'Propeller Canyon',
    'Beacon Blitz',
    'Pastel Horizon',
    'Skyline Drift',
    'Cloud Runner',
    'Golden Gate Run',
  ];

  static String getDailyDateKey([DateTime? now]) {
    final DateTime d = now ?? DateTime.now();
    final String m = d.month.toString().padLeft(2, '0');
    final String day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  static String getCountdownToReset([DateTime? now]) {
    final DateTime d = now ?? DateTime.now();
    final DateTime nextMidnight = DateTime(d.year, d.month, d.day + 1);
    final int sec = nextMidnight.difference(d).inSeconds.clamp(0, 86400);
    final String h = (sec ~/ 3600).toString().padLeft(2, '0');
    final String m = ((sec % 3600) ~/ 60).toString().padLeft(2, '0');
    final String s = (sec % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  static int hashDateKey(String dateKey) {
    int hash = 2166136261;
    for (int i = 0; i < dateKey.length; i++) {
      hash ^= dateKey.codeUnitAt(i);
      hash = (hash * 16777619) & 0xFFFFFFFF;
    }
    return hash;
  }

  static DailyCourseProfile getCourseProfile([String? dateKey]) {
    final String key = dateKey ?? getDailyDateKey();
    final int seed = hashDateKey(key);
    final SeededRng rng = SeededRng(seed);
    final String title = _courseTitles[rng.nextInt(_courseTitles.length)];
    final double speed = 214.0 + rng.nextInt(22);
    final double gap = 142.0 + rng.nextInt(14);
    final double spacing = 248.0 + rng.nextInt(18);
    return DailyCourseProfile(
      dateKey: key,
      seed: seed,
      title: title,
      pipeSpeed: speed,
      pipeGap: gap,
      pipeSpacing: spacing,
    );
  }

  static ({DailyChallengeStorage storage, bool isNewDailyBest}) recordRun({
    required DailyChallengeStorage current,
    required int score,
    required int coinsCollected,
    required BirdSkin skin,
    String? dateKey,
  }) {
    final String key = dateKey ?? getDailyDateKey();
    final DailyChallengeStorage base = current.dateKey == key
        ? current
        : DailyChallengeStorage.empty(key);
    final int nowMs = DateTime.now().millisecondsSinceEpoch;
    final DailyRunEntry newRun = DailyRunEntry(
      id: '${nowMs}_${base.attempts + 1}',
      score: score,
      coinsCollected: coinsCollected,
      skin: skin,
      timestampMs: nowMs,
    );
    final List<DailyRunEntry> updatedRuns = [newRun, ...base.runs]
      ..sort((a, b) {
        final int byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        return b.timestampMs.compareTo(a.timestampMs);
      });
    final bool isNewDailyBest = score > base.bestScore;
    final DailyChallengeStorage updated = DailyChallengeStorage(
      dateKey: key,
      bestScore: score > base.bestScore ? score : base.bestScore,
      attempts: base.attempts + 1,
      runs: updatedRuns.take(10).toList(),
    );
    return (storage: updated, isNewDailyBest: isNewDailyBest);
  }
}
