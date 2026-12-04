import test from 'node:test';
import assert from 'node:assert/strict';

import {
  KeyValueStorageAdapter,
  LEGACY_KEYS,
  ProgressStorageService,
  UNIFIED_BACKUP_KEY,
  UNIFIED_SAVE_KEY,
} from './progressStorage.ts';
import { buildEconomyLeaderboard } from './daily.ts';
import {
  diamondBobAmplitudeForLevel,
  diamondBobSpeedForLevel,
  diamondCollectRadiusForLevel,
  diamondDropChanceForLevel,
  diamondJackpotChanceForLevel,
  diamondVerticalOffsetForLevel,
  distanceMetersFromScroll,
  getMedalDisplayName,
  getMedalForLeaderboardRank,
  levelFromTotalPillars,
  pillarsPerDiamondForLevel,
  unlockBirdWithDiamonds,
  unlockMapWithDiamonds,
  upgradeBirdWithDiamonds,
} from './types.ts';

function createMemoryStorage(initial: Record<string, string> = {}): {
  adapter: KeyValueStorageAdapter;
  raw: Map<string, string>;
} {
  const raw = new Map<string, string>(Object.entries(initial));
  const adapter: KeyValueStorageAdapter = {
    getItem: (key: string) => raw.get(key) ?? null,
    setItem: (key: string, value: string) => {
      raw.set(key, value);
    },
    removeItem: (key: string) => {
      raw.delete(key);
    },
  };
  return { adapter, raw };
}

test('Scenario 1-3: Level 3 and high score persist permanently across app close and reopen', () => {
  const { adapter, raw } = createMemoryStorage();
  const session1 = new ProgressStorageService(adapter);

  const init = session1.load('2026-12-04');
  assert.equal(init.currentLevel, 1);
  assert.equal(init.bestScore, 0);

  // Reach Level 3 (125 pillars) and achieve a new high score + best distance
  const totalPillars = 125;
  const level = levelFromTotalPillars(totalPillars);
  assert.equal(level, 3);

  session1.update(() => ({
    totalPillars,
    currentLevel: level,
    highestLevel: level,
    bestScore: 52,
    bestDistance: 360,
    totalHearts: 22,
    goldenHearts: 7,
    mode: 'dailyChallenge',
    difficulty: 'hard',
  }));

  // Simulate full application restart with a fresh ProgressStorageService reading the same disk store
  const session2 = new ProgressStorageService(createMemoryStorage(Object.fromEntries(raw)).adapter);
  const restored = session2.load('2026-12-04');

  assert.equal(restored.currentLevel, 3);
  assert.equal(restored.highestLevel, 3);
  assert.equal(restored.bestScore, 52);
  assert.equal(restored.bestDistance, 360);
  assert.equal(restored.totalPillars, 125);
  assert.equal(restored.totalHearts, 22);
  assert.equal(restored.goldenHearts, 7);
  assert.equal(restored.mode, 'dailyChallenge');
  assert.equal(restored.difficulty, 'hard');
});

test('Scenario 6-7: Earn and spend diamonds + unlock map & bird + upgrade persist across restarts', () => {
  const backing = new Map<string, string>();
  const sharedAdapter: KeyValueStorageAdapter = {
    getItem: (k) => backing.get(k) ?? null,
    setItem: (k, v) => backing.set(k, v),
    removeItem: (k) => backing.delete(k),
  };

  const session1 = new ProgressStorageService(sharedAdapter);
  session1.load('2026-12-04');

  // Earn 220 rare diamonds
  session1.update((prev) => ({
    diamonds: prev.diamonds + 220,
    totalDiamondsCollected: prev.totalDiamondsCollected + 220,
  }));

  // Unlock second map (map_002, cost 25 diamonds) and auroraOwl bird (cost 140 diamonds)
  let snap = session1.getCached();
  const mapRes = unlockMapWithDiamonds('map_002', snap.diamonds, snap.unlockedMaps);
  assert.equal(mapRes.ok, true);
  const birdRes = unlockBirdWithDiamonds('auroraOwl', mapRes.diamonds, snap.purchasedBirds);
  assert.equal(birdRes.ok, true);
  const upgRes = upgradeBirdWithDiamonds('auroraOwl', birdRes.diamonds, snap.birdUpgrades);
  assert.equal(upgRes.ok, true);

  snap = session1.update(() => ({
    diamonds: upgRes.diamonds,
    unlockedMaps: mapRes.unlockedIds,
    purchasedBirds: birdRes.unlockedIds,
    birdUpgrades: upgRes.upgrades,
    selectedMap: 'map_002',
    selectedBird: 'auroraOwl',
    unlockedAchievements: ['first_flight'],
  }));

  const expectedBalance = 220 - 25 - 140 - 25;
  assert.equal(snap.diamonds, expectedBalance);

  // Reopen app in brand new service instance
  const session2 = new ProgressStorageService(sharedAdapter);
  const restored = session2.load('2026-12-04');

  assert.equal(restored.diamonds, expectedBalance);
  assert.equal(restored.totalDiamondsCollected, 220);
  assert.ok(restored.unlockedMaps.includes('map_002'));
  assert.ok(restored.purchasedBirds.includes('auroraOwl'));
  assert.equal(restored.birdUpgrades.auroraOwl, 1);
  assert.equal(restored.selectedMap, 'map_002');
  assert.equal(restored.selectedBird, 'auroraOwl');
  assert.ok(restored.unlockedAchievements.includes('first_flight'));
});

test('Scenario 4 & 8: Legacy saves migrate cleanly and backup recovers corrupted primary save', () => {
  // Pre-existing player with only legacy localStorage keys
  const { adapter, raw } = createMemoryStorage({
    [LEGACY_KEYS.bestScore]: '39',
    [LEGACY_KEYS.totalPillars]: '140',
    [LEGACY_KEYS.diamonds]: '77',
    [LEGACY_KEYS.totalHearts]: '19',
    [LEGACY_KEYS.goldenHearts]: '4',
    [LEGACY_KEYS.unlockedMaps]: JSON.stringify(['skyPastel', 'map_002']),
    [LEGACY_KEYS.purchasedBirds]: JSON.stringify(['skyCap', 'emeraldWing']),
    [LEGACY_KEYS.selectedMap]: 'map_002',
    [LEGACY_KEYS.selectedBird]: 'emeraldWing',
  });

  const service = new ProgressStorageService(adapter);
  const migrated = service.load('2026-12-04');

  assert.equal(migrated.currentLevel, 3);
  assert.equal(migrated.bestScore, 39);
  assert.equal(migrated.diamonds, 77);
  assert.equal(migrated.selectedMap, 'map_002');
  assert.equal(migrated.selectedBird, 'emeraldWing');
  assert.ok(raw.get(UNIFIED_SAVE_KEY));
  assert.ok(raw.get(UNIFIED_BACKUP_KEY));

  // Simulate power loss / disk corruption on primary key during device reboot
  raw.set(UNIFIED_SAVE_KEY, '{corrupted_payload');
  const afterReboot = new ProgressStorageService(adapter).load('2026-12-04');
  assert.equal(afterReboot.currentLevel, 3);
  assert.equal(afterReboot.bestScore, 39);
  assert.equal(afterReboot.diamonds, 77);
  assert.ok(afterReboot.unlockedMaps.includes('map_002'));
});

test('Debounced bestDistance writes are preserved when flushed on background/pause', () => {
  const { adapter, raw } = createMemoryStorage();
  const service = new ProgressStorageService(adapter, 5000);
  service.load('2026-12-04');

  const dist = distanceMetersFromScroll(7200);
  assert.equal(dist, 200);

  // Debounced update does not immediately drop into disk, then flush() writes it
  service.update(() => ({ bestDistance: dist }), { immediate: false });
  assert.equal(service.flush(), true);

  const reopened = new ProgressStorageService(
    createMemoryStorage(Object.fromEntries(raw)).adapter
  ).load('2026-12-04');
  assert.equal(reopened.bestDistance, 200);
});

test('Free Fire rare diamond difficulty scales strictly harder as level increases', () => {
  assert.equal(pillarsPerDiamondForLevel(1), 12);
  assert.ok(pillarsPerDiamondForLevel(2) > pillarsPerDiamondForLevel(1));
  assert.ok(pillarsPerDiamondForLevel(3) > pillarsPerDiamondForLevel(2));
  assert.ok(pillarsPerDiamondForLevel(5) > pillarsPerDiamondForLevel(4));

  assert.ok(diamondDropChanceForLevel(4) < diamondDropChanceForLevel(1));
  assert.ok(diamondBobAmplitudeForLevel(4) > diamondBobAmplitudeForLevel(1));
  assert.ok(diamondBobSpeedForLevel(4) > diamondBobSpeedForLevel(1));
  assert.ok(diamondCollectRadiusForLevel(4) < diamondCollectRadiusForLevel(1));
  assert.ok(
    Math.abs(diamondVerticalOffsetForLevel(4, 0)) >
      Math.abs(diamondVerticalOffsetForLevel(1, 0))
  );
  assert.ok(diamondJackpotChanceForLevel(5) <= diamondJackpotChanceForLevel(1));
});

test('Sound Effects toggle (sfxEnabled) defaults true and persists independently from muted', () => {
  const today = '2026-12-04';
  const { adapter, raw } = createMemoryStorage();
  const session1 = new ProgressStorageService(adapter);

  const init = session1.load(today);
  assert.equal(init.sfxEnabled, true);
  assert.equal(init.muted, false);

  // Disable SFX while leaving master audio/music active
  session1.update(() => ({ sfxEnabled: false }));
  assert.equal(raw.get(LEGACY_KEYS.sfxEnabled), 'false');

  // Reopen app and confirm preference persists + backup heals corruption
  const reopened = new ProgressStorageService(
    createMemoryStorage(Object.fromEntries(raw)).adapter
  ).load(today);
  assert.equal(reopened.sfxEnabled, false);
  assert.equal(reopened.muted, false);

  raw.set(UNIFIED_SAVE_KEY, '{corrupted_json');
  const recovered = new ProgressStorageService(
    createMemoryStorage(Object.fromEntries(raw)).adapter
  ).load(today);
  assert.equal(recovered.sfxEnabled, false);

  // Insufficient diamonds / duplicate unlock return ok=false so unlock SFX cannot play
  const failMap = unlockMapWithDiamonds('map_002', 10, ['skyPastel']);
  assert.equal(failMap.ok, false);
  const dupBird = unlockBirdWithDiamonds('skyCap', 999, ['skyCap']);
  assert.equal(dupBird.ok, false);
});

test('Startup audio respects sfxEnabled and muted flags cleanly', async () => {
  const { soundEngine } = await import('./sfx.ts');
  const prevMuted = soundEngine.muted;
  const prevSfx = soundEngine.sfxEnabled;
  try {
    soundEngine.muted = false;
    soundEngine.sfxEnabled = false;
    assert.equal(soundEngine.playStartupOnce(), false);
    soundEngine.sfxEnabled = true;
    soundEngine.muted = true;
    assert.equal(soundEngine.playStartupOnce(), false);
  } finally {
    soundEngine.muted = prevMuted;
    soundEngine.sfxEnabled = prevSfx;
  }
});

test('Rank-based medal assignment maps #1..#6+ strictly, updates dynamically, and prevents duplicates', () => {
  assert.equal(getMedalForLeaderboardRank(1), 'PLATINUM');
  assert.equal(getMedalForLeaderboardRank(2), 'DIAMOND');
  assert.equal(getMedalForLeaderboardRank(3), 'GOLD');
  assert.equal(getMedalForLeaderboardRank(4), 'SILVER');
  assert.equal(getMedalForLeaderboardRank(5), 'BRONZE');
  assert.equal(getMedalForLeaderboardRank(6), 'NONE');
  assert.equal(getMedalForLeaderboardRank(10), 'NONE');
  assert.equal(getMedalDisplayName('PLATINUM'), 'Platinum');
  assert.equal(getMedalDisplayName('DIAMOND'), 'Diamond');
  assert.equal(getMedalDisplayName('GOLD'), 'Gold');
  assert.equal(getMedalDisplayName('SILVER'), 'Silver');
  assert.equal(getMedalDisplayName('BRONZE'), 'Bronze');
  assert.equal(getMedalDisplayName('NONE'), 'No Medal');

  // Even with huge diamonds (50,000), a Level 1 player in 6th+ gets No Medal
  const lowLevelRichRows = buildEconomyLeaderboard({
    level: 1,
    heartsRemaining: 0,
    diamonds: 50000,
    achievementsCount: 0,
    bestScore: 5,
    totalPillars: 10,
  });
  const richLowPlayer = lowLevelRichRows.find((r) => r.isPlayer);
  assert.ok(richLowPlayer);
  assert.ok(richLowPlayer.rank >= 6);
  assert.equal(richLowPlayer.medal, 'NONE');
  assert.equal(richLowPlayer.medalName, 'No Medal');

  // Verify ranks 1..5 have unique medals and 6+ have NONE
  assert.deepEqual(
    lowLevelRichRows.slice(0, 6).map((r) => [r.rank, r.medal]),
    [
      [1, 'PLATINUM'],
      [2, 'DIAMOND'],
      [3, 'GOLD'],
      [4, 'SILVER'],
      [5, 'BRONZE'],
      [6, 'NONE'],
    ]
  );

  // Move player to 3rd place -> Gold
  const thirdPlaceRows = buildEconomyLeaderboard({
    level: 4,
    heartsRemaining: 0,
    diamonds: 700,
    achievementsCount: 5,
    bestScore: 40,
    totalPillars: 300,
  });
  const atThird = thirdPlaceRows.find((r) => r.isPlayer);
  assert.equal(atThird?.rank, 3);
  assert.equal(atThird?.medal, 'GOLD');
  assert.equal(atThird?.medalName, 'Gold');

  // Advance player from 3rd to 1st place -> medal automatically becomes Platinum
  const firstPlaceRows = buildEconomyLeaderboard({
    level: 8,
    heartsRemaining: 0,
    diamonds: 700,
    achievementsCount: 5,
    bestScore: 70,
    totalPillars: 850,
  });
  const atFirst = firstPlaceRows.find((r) => r.isPlayer);
  assert.equal(atFirst?.rank, 1);
  assert.equal(atFirst?.medal, 'PLATINUM');
  assert.equal(atFirst?.medalName, 'Platinum');
  // Previous #1 rival demotes to 2nd place -> Diamond
  assert.equal(firstPlaceRows[1]?.id, 'rival_sky_monarch');
  assert.equal(firstPlaceRows[1]?.medal, 'DIAMOND');
  assert.equal(firstPlaceRows[1]?.medalName, 'Diamond');
});
