import test from 'node:test';
import assert from 'node:assert/strict';

import {
  KeyValueStorageAdapter,
  LEGACY_KEYS,
  ProgressStorageService,
  UNIFIED_BACKUP_KEY,
  UNIFIED_SAVE_KEY,
} from './progressStorage.ts';
import {
  MAP_TIERS,
  MAP_TIER_ORDER,
  MAX_LIFELINE_HEARTS,
  RANK_BADGES,
  coinCollectRadiusForLevel,
  diamondBobAmplitudeForLevel,
  diamondBobSpeedForLevel,
  diamondCollectRadiusForLevel,
  diamondDropChanceForLevel,
  diamondJackpotChanceForLevel,
  diamondVerticalOffsetForLevel,
  distanceMetersFromScroll,
  getNextRankBadge,
  getObstacleHeartDamage,
  getRankBadgeFromGoldenCoins,
  getRankProgressPct,
  levelFromTotalPillars,
  pillarsPerDiamondForLevel,
  rankPromotedBetween,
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

test('Level 3, high score, and Golden Coins persist permanently across app close and reopen', () => {
  const { adapter, raw } = createMemoryStorage();
  const session1 = new ProgressStorageService(adapter);

  const init = session1.load('2026-12-04');
  assert.equal(init.currentLevel, 1);
  assert.equal(init.bestScore, 0);
  assert.equal(init.goldenCoins, 0);

  // Reach Level 3 (125 pillars) and achieve a new high score + Golden Coins
  const totalPillars = 125;
  const level = levelFromTotalPillars(totalPillars);
  assert.equal(level, 3);

  session1.update(() => ({
    totalPillars,
    currentLevel: level,
    highestLevel: level,
    bestScore: 52,
    bestDistance: 360,
    goldenCoins: 48,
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
  assert.equal(restored.goldenCoins, 48);
  assert.equal(restored.mode, 'dailyChallenge');
  assert.equal(restored.difficulty, 'hard');
});

test('Earn and spend diamonds + unlock map & bird + upgrade persist across restarts', () => {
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

test('Legacy saves migrate cleanly into Golden Coins and backup recovers corrupted primary save', () => {
  const { adapter, raw } = createMemoryStorage({
    [LEGACY_KEYS.bestScore]: '39',
    [LEGACY_KEYS.totalPillars]: '140',
    [LEGACY_KEYS.diamonds]: '77',
    [LEGACY_KEYS.goldenCoins]: '18',
    [LEGACY_KEYS.unlockedMaps]: JSON.stringify(['skyPastel', 'map_002']),
    [LEGACY_KEYS.purchasedBirds]: JSON.stringify(['skyCap', 'emeraldWing']),
    [LEGACY_KEYS.selectedMap]: 'map_002',
    [LEGACY_KEYS.selectedBird]: 'emeraldWing',
    [LEGACY_KEYS.mode]: 'heartRun',
  });

  const service = new ProgressStorageService(adapter);
  const migrated = service.load('2026-12-04');

  assert.equal(migrated.currentLevel, 3);
  assert.equal(migrated.bestScore, 39);
  assert.equal(migrated.diamonds, 77);
  assert.equal(migrated.goldenCoins, 18);
  assert.equal(migrated.mode, 'coinRun');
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
  assert.equal(afterReboot.goldenCoins, 18);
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

test('Free Fire rare diamond difficulty and Golden Coin pickup radius scale with level', () => {
  assert.equal(pillarsPerDiamondForLevel(1), 12);
  assert.ok(pillarsPerDiamondForLevel(2) > pillarsPerDiamondForLevel(1));
  assert.ok(pillarsPerDiamondForLevel(3) > pillarsPerDiamondForLevel(2));
  assert.ok(pillarsPerDiamondForLevel(5) > pillarsPerDiamondForLevel(4));

  assert.ok(diamondDropChanceForLevel(4) < diamondDropChanceForLevel(1));
  assert.ok(diamondBobAmplitudeForLevel(4) > diamondBobAmplitudeForLevel(1));
  assert.ok(diamondBobSpeedForLevel(4) > diamondBobSpeedForLevel(1));
  assert.ok(diamondCollectRadiusForLevel(4) < diamondCollectRadiusForLevel(1));
  assert.ok(coinCollectRadiusForLevel(4) < coinCollectRadiusForLevel(1));
  assert.ok(
    Math.abs(diamondVerticalOffsetForLevel(4, 0)) >
      Math.abs(diamondVerticalOffsetForLevel(1, 0))
  );
  assert.ok(diamondJackpotChanceForLevel(5) <= diamondJackpotChanceForLevel(1));
});

test('Sound Effects, BGM, Graphics Quality, and totalDistance persist across restarts and backup recovery', () => {
  const today = '2026-12-04';
  const { adapter, raw } = createMemoryStorage();
  const session1 = new ProgressStorageService(adapter);

  const init = session1.load(today);
  assert.equal(init.sfxEnabled, true);
  assert.equal(init.bgmEnabled, true);
  assert.equal(init.muted, false);
  assert.equal(init.graphicsQuality, 'high');
  assert.equal(init.totalDistance, 0);

  // Disable SFX and BGM independently from Master mute, set graphics quality & cumulative distance
  session1.update(() => ({
    sfxEnabled: false,
    bgmEnabled: false,
    graphicsQuality: 'low',
    totalDistance: 840,
  }));
  assert.equal(raw.get(LEGACY_KEYS.sfxEnabled), 'false');
  assert.equal(raw.get(LEGACY_KEYS.bgmEnabled), 'false');
  assert.equal(raw.get(LEGACY_KEYS.graphicsQuality), 'low');
  assert.equal(raw.get(LEGACY_KEYS.totalDistance), '840');

  // Reopen app and confirm preferences persist + invalid quality falls back cleanly
  const reopened = new ProgressStorageService(
    createMemoryStorage(Object.fromEntries(raw)).adapter
  ).load(today);
  assert.equal(reopened.sfxEnabled, false);
  assert.equal(reopened.bgmEnabled, false);
  assert.equal(reopened.muted, false);
  assert.equal(reopened.graphicsQuality, 'low');
  assert.equal(reopened.totalDistance, 840);

  raw.set(UNIFIED_SAVE_KEY, '{corrupted_json');
  const recovered = new ProgressStorageService(
    createMemoryStorage(Object.fromEntries(raw)).adapter
  ).load(today);
  assert.equal(recovered.sfxEnabled, false);
  assert.equal(recovered.bgmEnabled, false);
  assert.equal(recovered.graphicsQuality, 'low');
  assert.equal(recovered.totalDistance, 840);

  // Invalid graphicsQuality string falls back safely to 'high'
  const invalidPayload = JSON.stringify({
    ...recovered,
    graphicsQuality: 'ultra_bogus',
  });
  raw.set(UNIFIED_SAVE_KEY, invalidPayload);
  raw.set(UNIFIED_BACKUP_KEY, invalidPayload);
  const sanitized = new ProgressStorageService(
    createMemoryStorage(Object.fromEntries(raw)).adapter
  ).load(today);
  assert.equal(sanitized.graphicsQuality, 'high');

  // Insufficient diamonds / duplicate unlock return ok=false so unlock SFX cannot play
  const failMap = unlockMapWithDiamonds('map_002', 10, ['skyPastel']);
  assert.equal(failMap.ok, false);
  const dupBird = unlockBirdWithDiamonds('skyCap', 999, ['skyCap']);
  assert.equal(dupBird.ok, false);
});

test('Startup audio and BGM toggle respect sfxEnabled, bgmEnabled, and muted flags cleanly', async () => {
  const { soundEngine } = await import('./sfx.ts');
  const prevMuted = soundEngine.muted;
  const prevSfx = soundEngine.sfxEnabled;
  const prevBgm = soundEngine.bgmEnabled;
  try {
    soundEngine.muted = false;
    soundEngine.sfxEnabled = false;
    assert.equal(soundEngine.playStartupOnce(), false);
    soundEngine.sfxEnabled = true;
    soundEngine.muted = true;
    assert.equal(soundEngine.playStartupOnce(), false);
    soundEngine.bgmEnabled = false;
    assert.equal(soundEngine.bgmEnabled, false);
    soundEngine.bgmEnabled = true;
    assert.equal(soundEngine.bgmEnabled, true);
  } finally {
    soundEngine.muted = prevMuted;
    soundEngine.sfxEnabled = prevSfx;
    soundEngine.bgmEnabled = prevBgm;
  }
});

test('Rank system has strictly 7 ranks (Bronze..Grandmaster) without Roman subdivisions and promotes via Golden Coins', () => {
  assert.deepEqual(
    RANK_BADGES.map((b) => b.label),
    ['Bronze', 'Silver', 'Gold', 'Platinum', 'Diamond', 'Heroic', 'Grandmaster']
  );

  for (let i = 1; i < RANK_BADGES.length; i++) {
    const prev = RANK_BADGES[i - 1];
    const cur = RANK_BADGES[i];
    assert.ok(cur.requiredGoldenCoins > prev.requiredGoldenCoins);
    assert.ok(cur.speedScale > prev.speedScale);
    assert.ok(cur.gapDelta < prev.gapDelta);
    assert.ok(cur.motionScale > prev.motionScale);
    assert.ok(cur.hazardChance >= prev.hazardChance);
  }

  assert.equal(getRankBadgeFromGoldenCoins(0).label, 'Bronze');
  assert.equal(getRankBadgeFromGoldenCoins(15).label, 'Silver');
  assert.equal(getRankBadgeFromGoldenCoins(45).label, 'Gold');
  assert.equal(getRankBadgeFromGoldenCoins(100).label, 'Platinum');
  assert.equal(getRankBadgeFromGoldenCoins(185).label, 'Diamond');
  assert.equal(getRankBadgeFromGoldenCoins(300).label, 'Heroic');
  assert.equal(getRankBadgeFromGoldenCoins(450).label, 'Grandmaster');

  assert.equal(rankPromotedBetween(14, 15)?.label, 'Silver');
  assert.equal(rankPromotedBetween(44, 45)?.label, 'Gold');
  assert.equal(rankPromotedBetween(449, 450)?.label, 'Grandmaster');
  assert.equal(rankPromotedBetween(450, 500), null);
  assert.equal(getNextRankBadge(RANK_BADGES[6]), null);
  assert.equal(getRankProgressPct(450), 100);
});

test('Map categories use stage-range labels rather than tier titles like Bronze Map..Platinum Map', () => {
  for (const tier of MAP_TIER_ORDER) {
    const cfg = MAP_TIERS[tier];
    assert.match(cfg.label, /^Stages /);
    assert.doesNotMatch(cfg.label, /Bronze Map|Silver Map|Gold Map|Diamond Map|Platinum Map/i);
  }
});

test('3-Heart lifeline allows surviving hits until hearts reach 0 with 2-damage hazards', () => {
  assert.equal(MAX_LIFELINE_HEARTS, 3);
  assert.equal(getObstacleHeartDamage('emeraldCylinder'), 1);
  assert.equal(getObstacleHeartDamage('hoverPropellerGate'), 1);
  assert.equal(getObstacleHeartDamage('beaconTower'), 1);
  assert.equal(getObstacleHeartDamage('crystalSpire'), 1);
  assert.equal(getObstacleHeartDamage('teslaCoil'), 2);
  assert.equal(getObstacleHeartDamage('skyDrone'), 2);

  let hearts = MAX_LIFELINE_HEARTS;
  hearts = Math.max(0, hearts - getObstacleHeartDamage('emeraldCylinder'));
  assert.equal(hearts, 2);
  hearts = Math.max(0, hearts - getObstacleHeartDamage('teslaCoil'));
  assert.equal(hearts, 0);
});

test('totalLifelinesUsed and lifelinesToReachLevel persist across level-ups, restarts, and backup recovery', () => {
  const { adapter, raw } = createMemoryStorage();
  const s1 = new ProgressStorageService(adapter);

  const init = s1.load('2026-12-04');
  assert.equal(init.totalLifelinesUsed, 0);
  assert.equal(init.lifelinesToReachLevel, 0);

  // Lose 4 hearts across runs before reaching Level 2 (50 pillars)
  s1.update(() => ({ totalLifelinesUsed: 4 }));
  s1.update(() => ({
    totalPillars: 50,
    currentLevel: 2,
    highestLevel: 2,
    lifelinesToReachLevel: 4,
  }));

  // Lose 2 more hearts while progressing at Level 2 (should keep lifelinesToReachLevel=4 until Level 3)
  const lv2 = s1.update(() => ({ totalLifelinesUsed: 6 }));
  assert.equal(lv2.totalLifelinesUsed, 6);
  assert.equal(lv2.lifelinesToReachLevel, 4);

  // Reach Level 3 after 1 more lost heart
  s1.update(() => ({
    totalPillars: 125,
    currentLevel: 3,
    highestLevel: 3,
    totalLifelinesUsed: 7,
    lifelinesToReachLevel: 7,
  }));

  const s2 = new ProgressStorageService(
    createMemoryStorage(Object.fromEntries(raw)).adapter
  );
  const restored = s2.load('2026-12-04');
  assert.equal(restored.currentLevel, 3);
  assert.equal(restored.totalLifelinesUsed, 7);
  assert.equal(restored.lifelinesToReachLevel, 7);
  assert.equal(raw.get(LEGACY_KEYS.totalLifelinesUsed), '7');
  assert.equal(raw.get(LEGACY_KEYS.lifelinesToReachLevel), '7');

  raw.set(UNIFIED_SAVE_KEY, '{corrupt');
  const recovered = new ProgressStorageService(adapter).load('2026-12-04');
  assert.equal(recovered.totalLifelinesUsed, 7);
  assert.equal(recovered.lifelinesToReachLevel, 7);
});
