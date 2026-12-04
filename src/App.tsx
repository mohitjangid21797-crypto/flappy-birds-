import { useCallback, useEffect, useRef, useState } from 'react';
import { BirdsScreen } from './components/BirdsScreen';
import { MapsScreen } from './components/MapsScreen';
import {
  OfflineIndicator,
  PWAInstallButton,
} from './components/PWAInstallButton';
import {
  RankBadgeIcon,
  RankLadderModal,
  RankProgressCardButton,
  RankUp3DShowcase,
} from './components/RankBadgeModal';
import {
  buildDailyLeaderboard,
  buildEconomyLeaderboard,
  createSeededRng,
  DailyChallengeStorage,
  getCountdownToReset,
  getDailyCourseProfile,
  getDailyDateKey,
  loadDailyStorage,
  recordDailyRun,
} from './game/daily';
import {
  loadAchievements,
  loadBestScore,
  loadBirdUpgrades,
  loadDiamonds,
  loadDifficulty,
  loadGoldenHearts,
  loadLastHeartsRemaining,
  loadPurchasedBirds,
  loadSelectedBird,
  loadSelectedMap,
  loadSelectedPremiumBird,
  loadTotalHearts,
  loadTotalPillars,
  loadUnlockedMaps,
  saveAchievements,
  saveBestScore,
  saveBirdUpgrades,
  saveDiamonds,
  saveDifficulty,
  saveGoldenHearts,
  saveLastHeartsRemaining,
  savePurchasedBirds,
  saveSelectedBird,
  saveSelectedMap,
  saveSelectedPremiumBird,
  saveTotalHearts,
  saveTotalPillars,
  saveUnlockedMaps,
  soundEngine,
} from './game/sfx';
import { drawCool3DBird, renderFlappyScene } from './game/renderer3d';
import {
  ACHIEVEMENTS,
  AchievementDef,
  applyDifficultyToGameModes,
  BIRD_SKIN_ORDER,
  BIRD_SKINS,
  BirdSkin,
  DIFFICULTIES,
  DIFFICULTY_ORDER,
  DifficultyLevel,
  evaluateNewAchievements,
  FlapParticle,
  FloatingFeedback,
  GAME_MAP_ORDER,
  GAME_MODES,
  GameMap,
  GameMode,
  GamePhase,
  getBirdUpgradeLevel,
  getMapConfig,
  getMedalFromScore,
  getModeConfig,
  getObstacleDamageHearts,
  getPipeBoundsAt,
  getRankBadgeFromGoldenHearts,
  getRankDifficultySummary,
  heartBobAmplitudeForLevel,
  heartBobSpeedForLevel,
  heartCollectRadiusForLevel,
  HeartPickup,
  heartVerticalOffsetForLevel,
  isBirdUnlocked,
  isGoldenHeartSpawnIndex,
  isHomeTurfMatch,
  isMapUnlocked,
  isPremiumSkinUnlocked,
  levelFromTotalPillars,
  MAX_BIRD_UPGRADE_LEVEL,
  nextAffordableOrLockedMap,
  ObstacleKind,
  PHYSICS,
  pillarsIntoCurrentLevel,
  pillarsPerHeartForLevel,
  pillarsRemainingToNextLevel,
  pillarsSpanForCurrentLevel,
  PipePair,
  PREMIUM_BIRD_SKIN_ORDER,
  PREMIUM_BIRD_SKINS,
  PremiumBirdSkin,
  RANK_CATEGORIES,
  RankBadge,
  rankPromotedBetween,
  rankTitleForLevel,
  resolveActiveBirdCapabilities,
  SkyCloud,
  unlockBirdWithDiamonds,
  unlockMapWithDiamonds,
  upgradeBirdWithDiamonds,
} from './game/types';

function BirdThumbnail({
  skin,
  premiumSkin,
}: {
  skin: BirdSkin;
  premiumSkin?: PremiumBirdSkin | null;
}) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const dpr = window.devicePixelRatio || 1;
    const w = 34;
    const h = 28;
    canvas.width = w * dpr;
    canvas.height = h * dpr;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, w, h);
    drawCool3DBird(ctx, {
      x: w * 0.47,
      y: h * 0.56,
      angle: -0.08,
      wingPhase: 0.6,
      flapSquash: 0,
      hatBounce: 0,
      elapsedTime: 1,
      skin: premiumSkin ? PREMIUM_BIRD_SKINS[premiumSkin] : BIRD_SKINS[skin],
      scale: 0.64,
    });
  }, [skin, premiumSkin]);

  return (
    <canvas
      ref={canvasRef}
      style={{ width: 34, height: 28 }}
      aria-hidden="true"
    />
  );
}

function getInitialUnlockedMaps(): string[] {
  const base = loadUnlockedMaps();
  const saved = loadSelectedMap();
  if (saved && GAME_MAP_ORDER.includes(saved) && !base.includes(saved)) {
    const merged = [...base, saved];
    saveUnlockedMaps(merged);
    return merged;
  }
  return base;
}

function getInitialSelectedMap(unlockedMaps: readonly string[]): GameMap {
  const saved = loadSelectedMap();
  if (saved && GAME_MAP_ORDER.includes(saved)) {
    if (isMapUnlocked(saved, unlockedMaps)) return saved;
  }
  return 'skyPastel';
}

function getInitialPurchasedBirds(): string[] {
  const base = loadPurchasedBirds();
  const merged = new Set<string>(['skyCap', ...base]);
  const saved = loadSelectedBird();
  if (saved && saved in BIRD_SKINS && !merged.has(saved)) {
    merged.add(saved);
  }
  const list = Array.from(merged);
  if (list.length !== base.length) {
    savePurchasedBirds(list);
  }
  return list;
}

function getInitialSelectedBird(purchasedBirds: readonly string[]): BirdSkin {
  const saved = loadSelectedBird();
  if (saved && saved in BIRD_SKINS) {
    const bird = saved as BirdSkin;
    if (isBirdUnlocked(bird, purchasedBirds)) return bird;
  }
  return 'skyCap';
}

function getInitialSelectedPremiumSkin(
  purchasedBirds: readonly string[]
): PremiumBirdSkin | null {
  const saved = loadSelectedPremiumBird();
  if (saved && saved in PREMIUM_BIRD_SKINS) {
    const skin = saved as PremiumBirdSkin;
    if (isPremiumSkinUnlocked(skin, purchasedBirds)) return skin;
  }
  return null;
}

function getInitialDifficulty(): DifficultyLevel {
  const saved = loadDifficulty();
  if (saved === 'easy' || saved === 'normal' || saved === 'hard') {
    applyDifficultyToGameModes(saved);
    return saved;
  }
  applyDifficultyToGameModes('normal');
  return 'normal';
}

interface UiSnapshot {
  phase: GamePhase;
  mode: GameMode;
  difficulty: DifficultyLevel;
  skin: BirdSkin;
  premiumSkin: PremiumBirdSkin | null;
  gameMap: GameMap;
  score: number;
  bestScore: number;
  heartsRemaining: number;
  lastHeartsRemaining: number;
  heartsCollected: number;
  pillarsSinceLastHeart: number;
  totalHearts: number;
  goldenHearts: number;
  goldenHeartsEarnedRun: number;
  diamonds: number;
  diamondsEarnedRun: number;
  totalPillars: number;
  pillarsClearedRun: number;
  unlockedMaps: string[];
  purchasedBirds: string[];
  birdUpgrades: Record<string, number>;
  unlockedAchievements: string[];
  runUnlockedAchievements: AchievementDef[];
  playerLevel: number;
  levelBannerTimer: number;
  bannerLevel: number;
  bannerAchievementText: string | null;
  rankBannerTimer: number;
  bannerRank: RankBadge | null;
  bannerPrevRank: RankBadge | null;
  rankShowcaseKey: number;
  maxHeartsBannerTimer: number;
  bannerMilestoneScore: number;
  runUnlockedRank: RankBadge | null;
  isNewBest: boolean;
  isNewDailyBest: boolean;
  dailyStorage: DailyChallengeStorage;
  muted: boolean;
  speedMultiplier: number;
  scorePop: number;
}

export function App() {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const containerRef = useRef<HTMLDivElement | null>(null);

  const [mutePopping, setMutePopping] = useState(false);
  const [showDailyBoard, setShowDailyBoard] = useState(false);
  const [showMapsScreen, setShowMapsScreen] = useState(false);
  const [showBirdsScreen, setShowBirdsScreen] = useState(false);
  const [showRankLadder, setShowRankLadder] = useState(false);
  const [showLeaderboardModal, setShowLeaderboardModal] = useState(false);
  const [leaderboardTab, setLeaderboardTab] = useState<'ranking' | 'achievements'>('ranking');
  const [dailyCountdown, setDailyCountdown] = useState(() =>
    getCountdownToReset()
  );
  const mutePopTimerRef = useRef<number | null>(null);

  const initialTotalHearts = useRef<number>(loadTotalHearts());
  const initialGoldenHearts = useRef<number>(loadGoldenHearts());
  const initialDiamonds = useRef<number>(loadDiamonds());
  const initialTotalPillars = useRef<number>(loadTotalPillars());
  const initialLastHeartsRemaining = useRef<number>(loadLastHeartsRemaining());
  const initialUnlockedMaps = useRef<string[]>(getInitialUnlockedMaps());
  const initialPurchasedBirds = useRef<string[]>(getInitialPurchasedBirds());
  const initialBirdUpgrades = useRef<Record<string, number>>(loadBirdUpgrades());
  const initialUnlockedAchievements = useRef<string[]>(loadAchievements());
  const initialMap = useRef<GameMap>(
    getInitialSelectedMap(initialUnlockedMaps.current)
  );
  const initialBird = useRef<BirdSkin>(
    getInitialSelectedBird(initialPurchasedBirds.current)
  );
  const initialPremiumSkin = useRef<PremiumBirdSkin | null>(
    getInitialSelectedPremiumSkin(initialPurchasedBirds.current)
  );
  const initialDifficulty = useRef<DifficultyLevel>(getInitialDifficulty());
  const initialDailyDateKey = useRef<string>(getDailyDateKey());
  const initialDailyStorage = useRef<DailyChallengeStorage>(
    loadDailyStorage(initialDailyDateKey.current)
  );

  useEffect(() => {
    const active = resolveActiveBirdCapabilities(
      initialBird.current,
      initialPremiumSkin.current,
      initialTotalHearts.current,
      getBirdUpgradeLevel(
        initialPremiumSkin.current ?? initialBird.current,
        initialBirdUpgrades.current
      )
    );
    soundEngine.setSkin(initialBird.current, active.pitchScale);
  }, []);

  const [ui, setUi] = useState<UiSnapshot>(() => ({
    phase: 'ready',
    mode: 'heartRun',
    difficulty: initialDifficulty.current,
    skin: initialBird.current,
    premiumSkin: initialPremiumSkin.current,
    gameMap: initialMap.current,
    score: 0,
    bestScore: loadBestScore(),
    heartsRemaining: resolveActiveBirdCapabilities(
      initialBird.current,
      initialPremiumSkin.current,
      initialTotalHearts.current,
      getBirdUpgradeLevel(
        initialPremiumSkin.current ?? initialBird.current,
        initialBirdUpgrades.current
      )
    ).startingHearts,
    lastHeartsRemaining: initialLastHeartsRemaining.current,
    heartsCollected: 0,
    pillarsSinceLastHeart: 0,
    totalHearts: initialTotalHearts.current,
    goldenHearts: initialGoldenHearts.current,
    goldenHeartsEarnedRun: 0,
    diamonds: initialDiamonds.current,
    diamondsEarnedRun: 0,
    totalPillars: initialTotalPillars.current,
    pillarsClearedRun: 0,
    unlockedMaps: initialUnlockedMaps.current,
    purchasedBirds: initialPurchasedBirds.current,
    birdUpgrades: initialBirdUpgrades.current,
    unlockedAchievements: initialUnlockedAchievements.current,
    runUnlockedAchievements: [],
    playerLevel: levelFromTotalPillars(initialTotalPillars.current),
    levelBannerTimer: 0,
    bannerLevel: 1,
    bannerAchievementText: null,
    rankBannerTimer: 0,
    bannerRank: null,
    bannerPrevRank: null,
    rankShowcaseKey: 0,
    maxHeartsBannerTimer: 0,
    bannerMilestoneScore: 0,
    runUnlockedRank: null,
    isNewBest: false,
    isNewDailyBest: false,
    dailyStorage: initialDailyStorage.current,
    muted: false,
    speedMultiplier: 1,
    scorePop: 0,
  }));

  const stateRef = useRef({
    width: 800,
    height: 600,
    elapsedTime: 0,
    worldScroll: 0,
    phase: 'ready' as GamePhase,
    mode: 'heartRun' as GameMode,
    difficulty: initialDifficulty.current,
    skin: initialBird.current,
    premiumSkin: initialPremiumSkin.current,
    gameMap: initialMap.current,
    birdY: 240,
    birdVelocity: 0,
    birdAngle: 0,
    wingPhase: 0,
    flapSquash: 0,
    hatBounce: 0,
    scorePop: 0,
    score: 0,
    bestScore: loadBestScore(),
    heartsRemaining: 1,
    lastHeartsRemaining: initialLastHeartsRemaining.current,
    heartsCollected: 0,
    pillarsSinceLastHeart: 0,
    heartSpawnsCount: 0,
    totalHearts: initialTotalHearts.current,
    goldenHearts: initialGoldenHearts.current,
    goldenHeartsEarnedRun: 0,
    diamonds: initialDiamonds.current,
    diamondsEarnedRun: 0,
    totalPillars: initialTotalPillars.current,
    pillarsClearedRun: 0,
    unlockedMaps: initialUnlockedMaps.current,
    purchasedBirds: initialPurchasedBirds.current,
    birdUpgrades: initialBirdUpgrades.current,
    unlockedAchievements: initialUnlockedAchievements.current,
    runUnlockedAchievements: [] as AchievementDef[],
    levelBannerTimer: 0,
    bannerLevel: 1,
    bannerAchievementText: null as string | null,
    rankBannerTimer: 0,
    bannerRank: null as RankBadge | null,
    bannerPrevRank: null as RankBadge | null,
    rankShowcaseKey: 0,
    maxHeartsBannerTimer: 0,
    bannerMilestoneScore: 0,
    runUnlockedRank: null as RankBadge | null,
    pipesSpawnedCount: 0,
    isNewBest: false,
    isNewDailyBest: false,
    dailyDateKey: initialDailyDateKey.current,
    dailyStorage: initialDailyStorage.current,
    dailyRng: createSeededRng(
      getDailyCourseProfile(initialDailyDateKey.current).seed
    ),
    invulnTimer: 0,
    gameOverCooldown: 0,
    flashAlpha: 0,
    shakeTimer: 0,
    shakeX: 0,
    shakeY: 0,
    pipes: [] as PipePair[],
    hearts: [] as HeartPickup[],
    clouds: [
      { x: 160, y: 110, scale: 1.05, speedFactor: 0.14 },
      { x: 470, y: 82, scale: 0.85, speedFactor: 0.1 },
      { x: 780, y: 132, scale: 1.15, speedFactor: 0.16 },
    ] as SkyCloud[],
    particles: [] as FlapParticle[],
    feedbacks: [] as FloatingFeedback[],
    lastGapY: null as number | null,
    prevBirdY: 240,
    trailEmitAccum: 0,
    bokehAlpha: 0,
  });

  const getActiveBirdCfg = useCallback(() => {
    const s = stateRef.current;
    return resolveActiveBirdCapabilities(
      s.skin,
      s.premiumSkin,
      s.totalHearts,
      getBirdUpgradeLevel(s.premiumSkin ?? s.skin, s.birdUpgrades)
    );
  }, []);

  const syncUi = useCallback(() => {
    const s = stateRef.current;
    const cfg = GAME_MODES[s.mode];
    const birdCfg = resolveActiveBirdCapabilities(
      s.skin,
      s.premiumSkin,
      s.totalHearts,
      getBirdUpgradeLevel(s.premiumSkin ?? s.skin, s.birdUpgrades)
    );
    const mapCfg = getMapConfig(s.gameMap);
    const rank = getRankBadgeFromGoldenHearts(s.goldenHearts);
    const baseSpeed =
      s.mode === 'dailyChallenge'
        ? getDailyCourseProfile(s.dailyDateKey).pipeSpeed
        : cfg.pipeSpeed * birdCfg.speedScale * mapCfg.speedScale * rank.speedScale;
    const currentSpeed = cfg.accelerates
      ? baseSpeed + Math.min(120, s.score * 4)
      : baseSpeed;
    setUi({
      phase: s.phase,
      mode: s.mode,
      difficulty: s.difficulty,
      skin: s.skin,
      premiumSkin: s.premiumSkin,
      gameMap: s.gameMap,
      score: s.score,
      bestScore: s.bestScore,
      heartsRemaining: s.heartsRemaining,
      lastHeartsRemaining: s.lastHeartsRemaining,
      heartsCollected: s.heartsCollected,
      pillarsSinceLastHeart: s.pillarsSinceLastHeart,
      totalHearts: s.totalHearts,
      goldenHearts: s.goldenHearts,
      goldenHeartsEarnedRun: s.goldenHeartsEarnedRun,
      diamonds: s.diamonds,
      diamondsEarnedRun: s.diamondsEarnedRun,
      totalPillars: s.totalPillars,
      pillarsClearedRun: s.pillarsClearedRun,
      unlockedMaps: s.unlockedMaps,
      purchasedBirds: s.purchasedBirds,
      birdUpgrades: s.birdUpgrades,
      unlockedAchievements: s.unlockedAchievements,
      runUnlockedAchievements: s.runUnlockedAchievements,
      playerLevel: levelFromTotalPillars(s.totalPillars),
      levelBannerTimer: s.levelBannerTimer,
      bannerLevel: s.bannerLevel,
      bannerAchievementText: s.bannerAchievementText,
      rankBannerTimer: s.rankBannerTimer,
      bannerRank: s.bannerRank,
      bannerPrevRank: s.bannerPrevRank,
      rankShowcaseKey: s.rankShowcaseKey,
      maxHeartsBannerTimer: s.maxHeartsBannerTimer,
      bannerMilestoneScore: s.bannerMilestoneScore,
      runUnlockedRank: s.runUnlockedRank,
      isNewBest: s.isNewBest,
      isNewDailyBest: s.isNewDailyBest,
      dailyStorage: s.dailyStorage,
      muted: soundEngine.muted,
      speedMultiplier: currentSpeed / baseSpeed,
      scorePop: s.scorePop,
    });
  }, []);

  useEffect(() => {
    if (!showDailyBoard && ui.mode !== 'dailyChallenge') return;
    const id = window.setInterval(() => {
      const todayKey = getDailyDateKey();
      if (stateRef.current.dailyDateKey !== todayKey) {
        stateRef.current.dailyDateKey = todayKey;
        stateRef.current.dailyStorage = loadDailyStorage(todayKey);
        syncUi();
      }
      setDailyCountdown(getCountdownToReset());
    }, 1000);
    return () => window.clearInterval(id);
  }, [showDailyBoard, syncUi, ui.mode]);

  const getGroundTop = (h: number) => Math.max(220, h - PHYSICS.groundHeight);
  const getBirdX = (w: number) => Math.max(84, Math.min(220, w * 0.26));

  const spawnPipe = useCallback((x: number) => {
    const s = stateRef.current;
    const cfg = GAME_MODES[s.mode];
    const isDaily = s.mode === 'dailyChallenge';
    const dailyProfile = isDaily
      ? getDailyCourseProfile(s.dailyDateKey)
      : null;
    const rand = isDaily ? s.dailyRng : Math.random;
    const groundTop = getGroundTop(s.height);

    const birdCfg = getActiveBirdCfg();
    const mapCfg = getMapConfig(s.gameMap);
    const rank = getRankBadgeFromGoldenHearts(s.goldenHearts);
    s.pipesSpawnedCount += 1;
    let kind: ObstacleKind = mapCfg.obstacleMix[0] ?? 'emeraldCylinder';
    if (s.pipesSpawnedCount > 1) {
      const rotation = mapCfg.obstacleMix;
      kind = isDaily
        ? rotation[Math.floor(rand() * rotation.length)]
        : rotation[(s.pipesSpawnedCount - 2) % rotation.length];
    }

    if (
      !isDaily &&
      s.pipesSpawnedCount > 1 &&
      (kind === 'emeraldCylinder' || kind === 'beaconTower') &&
      rank.hazardChance > 0 &&
      rand() < rank.hazardChance
    ) {
      const roll = rand();
      if (roll < 0.36) {
        kind = 'teslaCoil';
      } else if (roll < 0.68) {
        kind = 'skyDrone';
      } else {
        kind = 'hoverPropellerGate';
      }
    }

    const motionScale = isDaily ? 1 : rank.motionScale;
    const hoverAmplitude =
      kind === 'hoverPropellerGate'
        ? 20
        : kind === 'crystalSpire'
          ? 12
          : kind === 'skyDrone'
            ? 34
            : 0;
    const homeMatch = isHomeTurfMatch(s.skin, s.gameMap);
    const hoverSpeed =
      (kind === 'crystalSpire' ? 1.9 : kind === 'skyDrone' ? 2.0 : 2.2) *
      motionScale;
    const gapPulseAmplitude = kind === 'teslaCoil' ? 18 : 0;
    const gapPulseSpeed = kind === 'teslaCoil' ? 2.6 * motionScale : 0;
    const baseGap = dailyProfile
      ? dailyProfile.pipeGap
      : cfg.pipeGap + mapCfg.gapDelta + rank.gapDelta;
    const gap = Math.max(94, kind === 'teslaCoil' ? baseGap + 18 : baseGap);
    const margin =
      kind === 'skyDrone'
        ? Math.min(120, groundTop * 0.28)
        : 68 + gap / 2 + hoverAmplitude + gapPulseAmplitude / 2;
    const minY = margin;
    const maxY = Math.max(minY + 10, groundTop - margin);

    let gapY: number;
    if (s.lastGapY === null) {
      gapY = minY + rand() * (maxY - minY);
    } else {
      const maxDelta = 155;
      const lo = Math.max(minY, s.lastGapY - maxDelta);
      const hi = Math.min(maxY, s.lastGapY + maxDelta);
      gapY = lo + rand() * Math.max(1, hi - lo);
    }
    s.lastGapY = gapY;

    const phase = rand() * Math.PI * 2;
    s.pipes.push({
      x,
      baseGapCenterY: gapY,
      gapHeight: gap,
      kind,
      hoverAmplitude,
      hoverSpeed,
      phase,
      gapPulseAmplitude,
      gapPulseSpeed,
      passed: false,
    });

    let charge = 1;
    if (
      birdCfg.heartChargeBonusEvery > 0 &&
      s.pipesSpawnedCount % birdCfg.heartChargeBonusEvery === 0
    ) {
      charge += 1;
    }
    if (homeMatch && s.pipesSpawnedCount % 4 === 0) {
      charge += 1;
    }
    s.pillarsSinceLastHeart += charge;
    const playerLevel = levelFromTotalPillars(s.totalPillars);
    const pillarsNeeded = pillarsPerHeartForLevel(playerLevel);
    const spawnCenterY = Math.max(
      58,
      Math.min(
        groundTop - 58,
        kind === 'skyDrone'
          ? gapY > groundTop * 0.5
            ? gapY - 76
            : gapY + 76
          : gapY +
            heartVerticalOffsetForLevel(playerLevel, s.pipesSpawnedCount)
      )
    );

    if (cfg.heartsEnabled && s.pillarsSinceLastHeart >= pillarsNeeded) {
      s.pillarsSinceLastHeart = 0;
      s.heartSpawnsCount += 1;
      // Golden Hearts are rarer than red hearts: 1 Golden Heart per 4 spawns
      const isGolden = isGoldenHeartSpawnIndex(s.heartSpawnsCount);
      s.hearts.push({
        x: x + PHYSICS.pipeWidth / 2,
        baseY: spawnCenterY,
        phase: rand() * Math.PI * 2,
        collected: false,
        bobAmplitude: heartBobAmplitudeForLevel(playerLevel),
        bobSpeed: heartBobSpeedForLevel(playerLevel),
        collectRadius: heartCollectRadiusForLevel(playerLevel),
        isGolden,
      });
    } else if (
      !cfg.heartsEnabled &&
      s.pillarsSinceLastHeart >= PHYSICS.classicGoldenHeartPillars
    ) {
      // Classic mode also spawns rare collectible Golden Hearts on maps
      s.pillarsSinceLastHeart = 0;
      s.heartSpawnsCount += 1;
      s.hearts.push({
        x: x + PHYSICS.pipeWidth / 2,
        baseY: spawnCenterY,
        phase: rand() * Math.PI * 2,
        collected: false,
        bobAmplitude: heartBobAmplitudeForLevel(playerLevel),
        bobSpeed: heartBobSpeedForLevel(playerLevel),
        collectRadius: heartCollectRadiusForLevel(playerLevel),
        isGolden: true,
      });
    }
  }, [getActiveBirdCfg]);

  const startNewRunImmediately = useCallback(() => {
    const s = stateRef.current;
    const cfg = GAME_MODES[s.mode];
    const birdCfg = getActiveBirdCfg();
    const groundTop = getGroundTop(s.height);
    const todayKey = getDailyDateKey();
    if (s.dailyDateKey !== todayKey) {
      s.dailyDateKey = todayKey;
      s.dailyStorage = loadDailyStorage(todayKey);
    }
    soundEngine.stopBgm();
    soundEngine.play('swoosh');

    s.phase = 'ready';
    s.score = 0;
    s.heartsCollected = 0;
    s.goldenHeartsEarnedRun = 0;
    s.diamondsEarnedRun = 0;
    s.pillarsClearedRun = 0;
    s.runUnlockedAchievements = [];
    s.heartSpawnsCount = 0;
    s.heartsRemaining = cfg.heartsEnabled ? birdCfg.startingHearts : 0;
    s.pillarsSinceLastHeart = 0;
    s.pipesSpawnedCount = 0;
    s.invulnTimer = 0;
    s.flapSquash = 0;
    s.hatBounce = 0;
    s.scorePop = 0;
    s.isNewBest = false;
    s.isNewDailyBest = false;
    s.runUnlockedRank = null;
    s.bannerAchievementText = null;
    s.bannerRank = null;
    s.bannerPrevRank = null;
    s.levelBannerTimer = 0;
    s.rankBannerTimer = 0;
    s.maxHeartsBannerTimer = 0;
    s.bannerMilestoneScore = 0;
    s.pipes = [];
    s.hearts = [];
    s.particles = [];
    s.feedbacks = [];
    s.lastGapY = null;
    s.birdVelocity = 0;
    s.birdAngle = 0;
    s.birdY = groundTop * 0.4;
    s.prevBirdY = s.birdY;
    s.trailEmitAccum = 0;
    s.bokehAlpha = 0;
    s.flashAlpha = 0;
    s.shakeTimer = 0;
    setShowDailyBoard(false);
    setShowMapsScreen(false);
    setShowBirdsScreen(false);
    setShowRankLadder(false);
    setShowLeaderboardModal(false);
    syncUi();
  }, [getActiveBirdCfg, syncUi]);

  const flap = useCallback(() => {
    const s = stateRef.current;
    if (
      showDailyBoard ||
      showMapsScreen ||
      showBirdsScreen ||
      showRankLadder ||
      showLeaderboardModal
    ) {
      return;
    }
    if (s.phase === 'paused' || s.phase === 'dying') return;

    if (s.phase === 'gameOver') {
      if (s.gameOverCooldown <= 0) {
        startNewRunImmediately();
      }
      return;
    }

    const birdX = getBirdX(s.width);
    const cfg = GAME_MODES[s.mode];
    const birdCfg = getActiveBirdCfg();
    const mapCfg = getMapConfig(s.gameMap);
    const rank = getRankBadgeFromGoldenHearts(s.goldenHearts);

    if (s.phase === 'ready') {
      const todayKey = getDailyDateKey();
      if (s.dailyDateKey !== todayKey) {
        s.dailyDateKey = todayKey;
        s.dailyStorage = loadDailyStorage(todayKey);
      }
      if (s.mode === 'dailyChallenge') {
        s.dailyRng = createSeededRng(getDailyCourseProfile(todayKey).seed);
      }
      s.phase = 'playing';
      s.score = 0;
      s.heartsCollected = 0;
      s.goldenHeartsEarnedRun = 0;
      s.diamondsEarnedRun = 0;
      s.pillarsClearedRun = 0;
      s.runUnlockedAchievements = [];
      s.heartSpawnsCount = 0;
      s.heartsRemaining = cfg.heartsEnabled ? birdCfg.startingHearts : 0;
      s.pillarsSinceLastHeart = 0;
      s.pipesSpawnedCount = 0;
      s.invulnTimer = 0;
      s.isNewBest = false;
      s.isNewDailyBest = false;
      s.runUnlockedRank = null;
      s.bannerAchievementText = null;
      s.bannerRank = null;
      s.bannerPrevRank = null;
      s.levelBannerTimer = 0;
      s.rankBannerTimer = 0;
      s.maxHeartsBannerTimer = 0;
      s.bannerMilestoneScore = 0;
      s.pipes = [];
      s.hearts = [];
      s.feedbacks = [];
      s.lastGapY = null;
      s.prevBirdY = s.birdY;
      s.trailEmitAccum = 0;
      spawnPipe(Math.max(s.width * 0.85, birdX + 340));
      soundEngine.startBgm(true);
    }

    s.birdVelocity = PHYSICS.flapVelocity * birdCfg.flapScale;
    s.birdAngle = -0.42;
    s.flapSquash = 1.0;
    s.hatBounce = 1.0;

    const skin = birdCfg;
    const baseSpeed =
      s.mode === 'dailyChallenge'
        ? getDailyCourseProfile(s.dailyDateKey).pipeSpeed
        : cfg.pipeSpeed * birdCfg.speedScale * mapCfg.speedScale * rank.speedScale;
    const worldSpeed = cfg.accelerates
      ? baseSpeed + Math.min(120, s.score * 4)
      : baseSpeed;

    // Wing-beat slipstream trail burst that lingers along the bird's flight curve
    for (let i = 0; i < 6; i++) {
      const life = 0.52 + Math.random() * 0.2;
      s.particles.push({
        x: birdX - 16 - i * 2.5 + (Math.random() * 6 - 3),
        y: s.birdY + 5 + (Math.random() * 8 - 4),
        vx: -worldSpeed * (0.82 + Math.random() * 0.22),
        vy: 35 + Math.random() * 65,
        size: 5.5 + Math.random() * 3.5,
        life,
        maxLife: life,
        color: i % 2 === 0 ? 'rgba(255, 255, 255, 0.92)' : skin.primaryLight,
        kind: 'trail',
        gravity: 55,
        drag: 1.15,
      });
    }

    // Tumbling feather wisps kicked off by the flap
    for (let i = 0; i < 3; i++) {
      const life = 0.58 + Math.random() * 0.18;
      s.particles.push({
        x: birdX - 18 + (Math.random() * 6 - 3),
        y: s.birdY + 3 + (Math.random() * 8 - 4),
        vx: -worldSpeed * (0.68 + Math.random() * 0.24),
        vy: 18 + Math.random() * 70,
        size: 4.5 + Math.random() * 2.2,
        life,
        maxLife: life,
        color: i === 0 ? '#FFFFFF' : i === 1 ? skin.primaryLight : skin.primaryMid,
        kind: 'feather',
        gravity: 88,
        drag: 1.0,
        rotation: Math.random() * Math.PI * 2,
        spin: (Math.random() - 0.5) * 9,
      });
    }

    soundEngine.play('flap');
    syncUi();
  }, [
    getActiveBirdCfg,
    showBirdsScreen,
    showDailyBoard,
    showLeaderboardModal,
    showMapsScreen,
    showRankLadder,
    spawnPipe,
    startNewRunImmediately,
    syncUi,
  ]);

  const togglePause = useCallback(() => {
    const s = stateRef.current;
    if (s.phase === 'playing') {
      s.phase = 'paused';
      soundEngine.setPaused(true);
      syncUi();
    } else if (s.phase === 'paused') {
      s.phase = 'playing';
      soundEngine.setPaused(false);
      syncUi();
    }
  }, [syncUi]);

  useEffect(() => {
    return () => {
      if (mutePopTimerRef.current !== null) {
        window.clearTimeout(mutePopTimerRef.current);
      }
    };
  }, []);

  const toggleMute = useCallback(() => {
    soundEngine.muted = !soundEngine.muted;
    if (!soundEngine.muted) {
      soundEngine.play('swoosh');
    }
    if (mutePopTimerRef.current !== null) {
      window.clearTimeout(mutePopTimerRef.current);
    }
    setMutePopping(true);
    mutePopTimerRef.current = window.setTimeout(() => {
      setMutePopping(false);
      mutePopTimerRef.current = null;
    }, 170);
    syncUi();
  }, [syncUi]);

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.repeat) return;
      const s = stateRef.current;
      if (e.code === 'Space' || e.code === 'ArrowUp' || e.code === 'KeyW') {
        e.preventDefault();
        if (s.phase === 'gameOver' && s.gameOverCooldown <= 0) {
          startNewRunImmediately();
        } else {
          flap();
        }
      } else if (e.code === 'KeyP' || e.code === 'Escape') {
        if (e.code === 'Escape' && showRankLadder) {
          e.preventDefault();
          setShowRankLadder(false);
        } else if (s.phase === 'playing' || s.phase === 'paused') {
          e.preventDefault();
          togglePause();
        }
      } else if (e.code === 'KeyR' || e.code === 'Enter') {
        if (s.phase === 'gameOver' || s.phase === 'paused') {
          e.preventDefault();
          startNewRunImmediately();
        }
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [flap, showRankLadder, startNewRunImmediately, togglePause]);

  useEffect(() => {
    const resize = () => {
      const container = containerRef.current;
      const canvas = canvasRef.current;
      if (!container || !canvas) return;
      const rect = container.getBoundingClientRect();
      const dpr = window.devicePixelRatio || 1;
      canvas.width = Math.max(1, Math.floor(rect.width * dpr));
      canvas.height = Math.max(1, Math.floor(rect.height * dpr));
      stateRef.current.width = rect.width;
      stateRef.current.height = rect.height;
    };
    resize();
    window.addEventListener('resize', resize);
    return () => window.removeEventListener('resize', resize);
  }, []);

  useEffect(() => {
    let rafId = 0;
    let lastTime = performance.now();

    const circleIntersectsRect = (
      cx: number,
      cy: number,
      r: number,
      rx: number,
      ry: number,
      rw: number,
      rh: number
    ) => {
      const closestX = Math.max(rx, Math.min(cx, rx + rw));
      const closestY = Math.max(ry, Math.min(cy, ry + rh));
      const dx = cx - closestX;
      const dy = cy - closestY;
      return dx * dx + dy * dy < r * r;
    };

    const checkAndAwardAchievements = (includeRunRewards = true): number => {
      const s = stateRef.current;
      const unlockedBirdsCount =
        BIRD_SKIN_ORDER.filter((b) => isBirdUnlocked(b, s.purchasedBirds)).length +
        PREMIUM_BIRD_SKIN_ORDER.filter((p) =>
          isPremiumSkinUnlocked(p, s.purchasedBirds)
        ).length;
      const unlockedMapsCount = GAME_MAP_ORDER.filter((m) =>
        isMapUnlocked(m, s.unlockedMaps)
      ).length;
      const { newlyUnlocked, bonusDiamonds } = evaluateNewAchievements(
        {
          totalPillars: s.totalPillars,
          bestScore: s.bestScore,
          goldenHearts: s.goldenHearts,
          unlockedBirdsCount,
          unlockedMapsCount,
        },
        s.unlockedAchievements
      );
      if (newlyUnlocked.length > 0) {
        s.unlockedAchievements = [
          ...s.unlockedAchievements,
          ...newlyUnlocked.map((a) => a.id),
        ];
        saveAchievements(s.unlockedAchievements);
        if (includeRunRewards) {
          s.runUnlockedAchievements = [
            ...s.runUnlockedAchievements,
            ...newlyUnlocked,
          ];
        }
        if (bonusDiamonds > 0) {
          s.diamonds += bonusDiamonds;
          if (includeRunRewards) {
            s.diamondsEarnedRun += bonusDiamonds;
          }
          saveDiamonds(s.diamonds);
        }
        s.bannerAchievementText = `${newlyUnlocked[0].title} (+${bonusDiamonds} ◆)`;
        if (s.levelBannerTimer <= 0) {
          s.bannerLevel = levelFromTotalPillars(s.totalPillars);
          s.levelBannerTimer = 3.0;
        }
        const birdX = getBirdX(s.width);
        if (s.phase === 'playing') {
          s.feedbacks.push({
            x: birdX,
            y: s.birdY - 56,
            text: `★ ${newlyUnlocked[0].title} +${bonusDiamonds} ◆`,
            color: '#0284C7',
            life: 1.5,
            maxLife: 1.5,
          });
        }
        soundEngine.play('milestone');
      }
      return bonusDiamonds;
    };

    const finalizeGameOver = () => {
      const s = stateRef.current;
      s.phase = 'gameOver';
      s.gameOverCooldown = 0.35;
      s.lastHeartsRemaining = Math.max(0, s.heartsRemaining);
      saveLastHeartsRemaining(s.lastHeartsRemaining);
      checkAndAwardAchievements(true);
      if (s.mode === 'dailyChallenge') {
        const todayKey = getDailyDateKey();
        const { storage, isNewDailyBest } = recordDailyRun(
          {
            score: s.score,
            heartsCollected: s.heartsCollected,
            skin: s.skin,
          },
          todayKey
        );
        s.dailyDateKey = todayKey;
        s.dailyStorage = storage;
        s.isNewDailyBest = isNewDailyBest;
      }
      soundEngine.stopBgm();
      syncUi();
    };

    const awardDiamonds = (amount: number) => {
      if (amount <= 0) return;
      const s = stateRef.current;
      s.diamonds += amount;
      s.diamondsEarnedRun += amount;
      saveDiamonds(s.diamonds);
    };

    const awardGoldenHearts = (amount: number): boolean => {
      if (amount <= 0) return false;
      const s = stateRef.current;
      const prevGolden = s.goldenHearts;
      const prevRank = getRankBadgeFromGoldenHearts(prevGolden);
      s.goldenHearts += amount;
      s.goldenHeartsEarnedRun += amount;
      saveGoldenHearts(s.goldenHearts);
      const promoted = rankPromotedBetween(prevGolden, s.goldenHearts);
      if (promoted) {
        const birdX = getBirdX(s.width);
        const cat = RANK_CATEGORIES[promoted.category];
        s.bannerPrevRank = prevRank;
        s.bannerRank = promoted;
        s.runUnlockedRank = promoted;
        s.rankShowcaseKey += 1;
        s.rankBannerTimer = 3.6;
        s.flashAlpha = Math.max(s.flashAlpha, 0.42);
        soundEngine.play('milestone');
        s.feedbacks.push({
          x: birdX,
          y: s.birdY - 58,
          text: `RANK UP! ${promoted.label}`,
          color: cat.primaryColor,
          life: 1.65,
          maxLife: 1.65,
        });
        for (let i = 0; i < 24; i++) {
          const a = ((Math.PI * 2) / 24) * i;
          const spd = 105 + Math.random() * 125;
          s.particles.push({
            x: birdX,
            y: s.birdY,
            vx: Math.cos(a) * spd,
            vy: Math.sin(a) * spd - 45,
            size: 6 + Math.random() * 3.5,
            life: 0.78,
            maxLife: 0.78,
            color:
              i % 3 === 0
                ? cat.primaryColor
                : i % 3 === 1
                  ? '#FDE047'
                  : '#FFFFFF',
          });
        }
        return true;
      }
      return false;
    };

    const incrementScore = (points: number, isPillarClear = false) => {
      const s = stateRef.current;
      const cfg = GAME_MODES[s.mode];
      const prevScore = s.score;
      s.score += points;
      s.scorePop = 1;
      if (s.score > s.bestScore) {
        s.bestScore = s.score;
        s.isNewBest = true;
        saveBestScore(s.bestScore);
      }

      if (isPillarClear) {
        const prevLevel = levelFromTotalPillars(s.totalPillars);
        s.totalPillars += 1;
        s.pillarsClearedRun += 1;
        saveTotalPillars(s.totalPillars);
        const newLevel = levelFromTotalPillars(s.totalPillars);

        // Award Diamonds strictly for gameplay milestones/pillars (never Hearts!)
        const pillarDiamonds = 2 + (s.score > 0 && s.score % 10 === 0 ? 10 : 0);
        awardDiamonds(pillarDiamonds);
        if (s.score > 0 && s.score % 10 === 0) {
          const birdX = getBirdX(s.width);
          s.feedbacks.push({
            x: birdX,
            y: s.birdY - 48,
            text: `+${pillarDiamonds} ◆`,
            color: '#0284C7',
            life: 1.2,
            maxLife: 1.2,
          });
        }

        if (newLevel > prevLevel) {
          const birdX = getBirdX(s.width);
          s.bannerLevel = newLevel;
          s.bannerAchievementText = null;
          s.levelBannerTimer = 3.2;
          s.flashAlpha = Math.max(s.flashAlpha, 0.35);
          soundEngine.play('milestone');
          s.feedbacks.push({
            x: birdX,
            y: s.birdY - 38,
            text: `LEVEL UP! LV ${newLevel}`,
            color: '#F59E0B',
            life: 1.5,
            maxLife: 1.5,
          });
          for (let i = 0; i < 18; i++) {
            const a = ((Math.PI * 2) / 18) * i;
            const spd = 95 + Math.random() * 115;
            s.particles.push({
              x: birdX,
              y: s.birdY,
              vx: Math.cos(a) * spd,
              vy: Math.sin(a) * spd - 45,
              size: 6 + Math.random() * 3.5,
              life: 0.65,
              maxLife: 0.65,
              color:
                i % 3 === 0
                  ? '#F59E0B'
                  : i % 3 === 1
                    ? '#38BDF8'
                    : '#FFFFFF',
            });
          }
        }
      }

      let promotedFromMilestone = false;
      const goldenStep = PHYSICS.goldenHeartMilestoneScore;
      const prevGoldenTier = Math.floor(prevScore / goldenStep);
      const newGoldenTier = Math.floor(s.score / goldenStep);
      if (newGoldenTier > prevGoldenTier && s.score >= goldenStep) {
        const birdX = getBirdX(s.width);
        const gainedGolden = newGoldenTier - prevGoldenTier;
        promotedFromMilestone = awardGoldenHearts(gainedGolden);
        s.feedbacks.push({
          x: birdX,
          y: s.birdY - (cfg.heartsEnabled ? 54 : 34),
          text: `+${gainedGolden} GOLDEN ♥`,
          color: '#B45309',
          life: 1.35,
          maxLife: 1.35,
        });
        if (!promotedFromMilestone && s.score % PHYSICS.maxHeartsMilestoneScore !== 0) {
          soundEngine.play('milestone');
        }
      }

      const milestoneStep = PHYSICS.maxHeartsMilestoneScore;
      const prevTier = Math.floor(prevScore / milestoneStep);
      const newTier = Math.floor(s.score / milestoneStep);
      if (cfg.heartsEnabled && newTier > prevTier && s.score >= milestoneStep) {
        const birdX = getBirdX(s.width);
        const activeBird = getActiveBirdCfg();
        const maxH = Math.max(PHYSICS.maxHearts, activeBird.maxHearts);
        s.heartsRemaining = maxH;
        s.lastHeartsRemaining = maxH;
        saveLastHeartsRemaining(maxH);
        s.bannerMilestoneScore = newTier * milestoneStep;
        s.maxHeartsBannerTimer = 2.8;
        s.flashAlpha = Math.max(s.flashAlpha, 0.35);
        s.feedbacks.push({
          x: birdX,
          y: s.birdY - 30,
          text: `MAX HEARTS! ${'♥'.repeat(maxH)}`,
          color: '#E5253A',
          life: 1.4,
          maxLife: 1.4,
        });
        for (let i = 0; i < 14; i++) {
          const a = ((Math.PI * 2) / 14) * i;
          const spd = 85 + Math.random() * 105;
          s.particles.push({
            x: birdX,
            y: s.birdY,
            vx: Math.cos(a) * spd,
            vy: Math.sin(a) * spd - 35,
            size: 5.5 + Math.random() * 3,
            life: 0.6,
            maxLife: 0.6,
            color:
              i % 3 === 0 ? '#E5253A' : i % 3 === 1 ? '#F59E0B' : '#FFFFFF',
          });
        }
        if (!promotedFromMilestone && s.score % milestoneStep !== 0) {
          soundEngine.play('heart');
        }
      }

      checkAndAwardAchievements(true);
    };

    const consumeShield = (
      fromGround: boolean,
      damage = 1,
      obstacleKind?: ObstacleKind
    ) => {
      const s = stateRef.current;
      const birdCfg = getActiveBirdCfg();
      const groundTop = getGroundTop(s.height);
      const birdX = getBirdX(s.width);
      const hitR = PHYSICS.birdHitRadius * birdCfg.hitRadiusScale;

      s.heartsRemaining = Math.max(0, s.heartsRemaining - damage);
      s.lastHeartsRemaining = s.heartsRemaining;
      saveLastHeartsRemaining(s.heartsRemaining);
      s.invulnTimer = birdCfg.invulnDuration;
      s.flashAlpha = damage >= 2 ? 0.62 : 0.45;
      s.shakeTimer = damage >= 2 ? 0.22 : 0.16;
      soundEngine.play('shield');
      if (damage >= 2) {
        soundEngine.play('hit');
      }

      if (fromGround) {
        s.birdY = groundTop - hitR - 12;
        s.birdVelocity = PHYSICS.flapVelocity * birdCfg.flapScale * 0.95;
        s.birdAngle = -0.35;
      }

      const feedbackText = damage >= 2 ? `-${damage} ♥` : 'SHIELD! -1 ♥';
      const feedbackColor = damage >= 2 ? '#E5253A' : '#15325B';

      s.feedbacks.push({
        x: birdX,
        y: damage >= 2 ? s.birdY - 38 : s.birdY - 26,
        text: feedbackText,
        color: feedbackColor,
        life: damage >= 2 ? 1.25 : 1.05,
        maxLife: damage >= 2 ? 1.25 : 1.05,
      });

      const skin = birdCfg;
      const burstCount = damage >= 2 ? 18 : 12;
      for (let i = 0; i < burstCount; i++) {
        const a = ((Math.PI * 2) / burstCount) * i;
        const speed = damage >= 2 ? 148 : 120;
        s.particles.push({
          x: birdX,
          y: s.birdY,
          vx: Math.cos(a) * speed,
          vy: Math.sin(a) * speed,
          size: damage >= 2 ? 5.8 : 5,
          life: 0.45,
          maxLife: 0.45,
          color:
            damage >= 2
              ? i % 2 === 0
                ? obstacleKind === 'teslaCoil'
                  ? '#38BDF8'
                  : '#FB7185'
                : '#FFFFFF'
              : i % 2 === 0
                ? '#FF8096'
                : skin.primaryLight,
        });
      }
      syncUi();
    };

    const triggerCrash = (hitGround: boolean) => {
      const s = stateRef.current;
      const groundTop = getGroundTop(s.height);
      const birdX = getBirdX(s.width);
      const skin = getActiveBirdCfg();
      const hitR = PHYSICS.birdHitRadius * skin.hitRadiusScale;

      soundEngine.stopBgm();
      soundEngine.play('hit');
      s.flashAlpha = 0.72;
      s.shakeTimer = 0.22;

      for (let i = 0; i < 14; i++) {
        const angle = Math.random() * Math.PI * 2;
        const spd = 75 + Math.random() * 170;
        s.particles.push({
          x: birdX,
          y: s.birdY,
          vx: Math.cos(angle) * spd,
          vy: Math.sin(angle) * spd - 60,
          size: 4.5 + Math.random() * 4,
          life: 0.45 + Math.random() * 0.25,
          maxLife: 0.7,
          color: i % 2 === 0 ? skin.primaryMid : skin.hatCrown,
        });
      }

      const floorY = groundTop - hitR;
      if (hitGround || s.birdY >= floorY - 2) {
        s.birdY = floorY;
        finalizeGameOver();
      } else {
        s.birdVelocity = -120;
        s.phase = 'dying';
        soundEngine.play('die');
        syncUi();
      }
    };

    const frame = (now: number) => {
      const dt = Math.min(0.033, Math.max(0, (now - lastTime) / 1000));
      lastTime = now;

      const s = stateRef.current;
      const cfg = GAME_MODES[s.mode];
      const birdCfg = getActiveBirdCfg();
      const mapCfg = getMapConfig(s.gameMap);
      const homeMatch = isHomeTurfMatch(s.skin, s.gameMap);
      const effectiveGravity =
        PHYSICS.gravity *
        birdCfg.gravityScale *
        (s.mode === 'dailyChallenge' ? 1 : mapCfg.gravityScale);
      const hitR = PHYSICS.birdHitRadius * birdCfg.hitRadiusScale;
      const effectiveMaxHearts = Math.max(PHYSICS.maxHearts, birdCfg.maxHearts);
      const groundTop = getGroundTop(s.height);
      const birdX = getBirdX(s.width);
      const dailyProfile =
        s.mode === 'dailyChallenge'
          ? getDailyCourseProfile(s.dailyDateKey)
          : null;
      const rank = getRankBadgeFromGoldenHearts(s.goldenHearts);
      const baseSpeed = dailyProfile
        ? dailyProfile.pipeSpeed
        : cfg.pipeSpeed * birdCfg.speedScale * mapCfg.speedScale * rank.speedScale;
      const spacing = dailyProfile ? dailyProfile.pipeSpacing : cfg.pipeSpacing;

      if (s.phase !== 'paused') {
        s.elapsedTime += dt;
        const targetBokeh = s.phase === 'playing' ? 1 : 0;
        s.bokehAlpha +=
          (targetBokeh - s.bokehAlpha) * Math.min(1, dt * 2.6);
        if (s.invulnTimer > 0) s.invulnTimer = Math.max(0, s.invulnTimer - dt);
        if (s.flapSquash > 0) s.flapSquash = Math.max(0, s.flapSquash - dt * 5.2);
        if (s.hatBounce > 0) s.hatBounce = Math.max(0, s.hatBounce - dt * 4);
        if (s.scorePop > 0) {
          s.scorePop = Math.max(0, s.scorePop - dt * 4.5);
          syncUi();
        }
        if (s.levelBannerTimer > 0) {
          s.levelBannerTimer = Math.max(0, s.levelBannerTimer - dt);
          if (s.levelBannerTimer === 0) syncUi();
        }
        if (s.rankBannerTimer > 0) {
          s.rankBannerTimer = Math.max(0, s.rankBannerTimer - dt);
          if (s.rankBannerTimer === 0) syncUi();
        }
        if (s.maxHeartsBannerTimer > 0) {
          s.maxHeartsBannerTimer = Math.max(0, s.maxHeartsBannerTimer - dt);
          if (s.maxHeartsBannerTimer === 0) syncUi();
        }
        if (s.flashAlpha > 0) s.flashAlpha = Math.max(0, s.flashAlpha - dt * 5);
        if (s.shakeTimer > 0) {
          s.shakeTimer = Math.max(0, s.shakeTimer - dt);
          const mag = (s.shakeTimer / 0.22) * 7;
          s.shakeX = (Math.random() * 2 - 1) * mag;
          s.shakeY = (Math.random() * 2 - 1) * mag;
        } else {
          s.shakeX = 0;
          s.shakeY = 0;
        }

        for (let i = s.particles.length - 1; i >= 0; i--) {
          const p = s.particles[i];
          p.life -= dt;
          if (p.life <= 0) {
            s.particles.splice(i, 1);
            continue;
          }
          if (p.drag) {
            const damp = Math.exp(-p.drag * dt);
            p.vx *= damp;
            p.vy *= damp;
          }
          p.x += p.vx * dt;
          p.y += p.vy * dt;
          p.vy += (p.gravity ?? 320) * dt;
          if (p.spin) {
            p.rotation = (p.rotation ?? 0) + p.spin * dt;
          }
        }
        if (s.particles.length > 200) {
          s.particles.splice(0, s.particles.length - 200);
        }

        for (let i = s.feedbacks.length - 1; i >= 0; i--) {
          const fb = s.feedbacks[i];
          fb.life -= dt;
          if (fb.life <= 0) {
            s.feedbacks.splice(i, 1);
            continue;
          }
          fb.y -= 42 * dt;
        }

        if (s.phase === 'ready') {
          const idleSpeed = baseSpeed * 0.52;
          s.worldScroll += idleSpeed * dt;
          for (const c of s.clouds) {
            c.x -= idleSpeed * c.speedFactor * dt;
            if (c.x < -140) {
              c.x = Math.max(420, s.width) + 140 + Math.random() * 80;
              c.y = 68 + Math.random() * 88;
            }
          }
          s.birdY = groundTop * 0.4 + Math.sin(s.elapsedTime * 5) * 9;
          s.birdAngle = Math.cos(s.elapsedTime * 5) * 0.06;
          s.wingPhase += dt * 11;
          s.prevBirdY = s.birdY;
        } else if (s.phase === 'playing') {
          const speed = cfg.accelerates
            ? baseSpeed + Math.min(120, s.score * 4)
            : baseSpeed;
          s.worldScroll += speed * dt;
          for (const c of s.clouds) {
            c.x -= speed * c.speedFactor * dt;
            if (c.x < -140) {
              c.x = Math.max(420, s.width) + 140 + Math.random() * 80;
              c.y = 68 + Math.random() * 88;
            }
          }
          s.wingPhase += dt * (s.birdVelocity < 0 ? 22 : 12);

          const prevY = s.birdY;
          s.birdVelocity = Math.min(
            PHYSICS.maxFallSpeed,
            s.birdVelocity + effectiveGravity * dt
          );
          s.birdY += s.birdVelocity * dt;

          const minY = hitR + 6;
          if (s.birdY < minY) {
            s.birdY = minY;
            if (s.birdVelocity < 0) s.birdVelocity = 0;
          }

          // Persistent fading slipstream trail whenever the bird changes altitude
          const altitudeChange = Math.abs(s.birdY - prevY);
          const verticalSpeed = Math.abs(s.birdVelocity);
          if (altitudeChange > 0.2 || verticalSpeed > 32) {
            const emitRate = 24 + Math.min(36, verticalSpeed * 0.085);
            s.trailEmitAccum += dt * emitRate;
            const skin = birdCfg;
            const climbing = s.birdVelocity < 0;
            while (s.trailEmitAccum >= 1) {
              s.trailEmitAccum -= 1;
              const life = climbing
                ? 0.56 + Math.random() * 0.16
                : 0.46 + Math.random() * 0.14;
              const tailOffsetX = -17 + (Math.random() * 4 - 2);
              const tailOffsetY = (climbing ? 4 : -1) + (Math.random() * 6 - 3);
              s.particles.push({
                x: birdX + tailOffsetX,
                y: s.birdY + tailOffsetY,
                vx: -speed * (0.88 + Math.random() * 0.14),
                vy: -s.birdVelocity * 0.06 + (Math.random() * 24 - 12),
                size:
                  (climbing ? 5.2 : 4.2) +
                  Math.min(2.8, verticalSpeed * 0.004) +
                  Math.random() * 1.6,
                life,
                maxLife: life,
                color: climbing
                  ? Math.random() < 0.55
                    ? 'rgba(255, 255, 255, 0.9)'
                    : skin.primaryLight
                  : Math.random() < 0.65
                    ? skin.primaryLight
                    : 'rgba(255, 255, 255, 0.82)',
                kind: 'trail',
                gravity: climbing ? 22 : -10,
                drag: 0.9,
              });

              if (verticalSpeed > 260 && Math.random() < 0.24) {
                const fLife = 0.5 + Math.random() * 0.18;
                s.particles.push({
                  x: birdX - 18,
                  y: s.birdY + (Math.random() * 8 - 4),
                  vx: -speed * (0.76 + Math.random() * 0.18),
                  vy: -s.birdVelocity * 0.1 + (Math.random() * 34 - 17),
                  size: 3.6 + Math.random() * 1.8,
                  life: fLife,
                  maxLife: fLife,
                  color: skin.primaryMid,
                  kind: 'feather',
                  gravity: 40,
                  drag: 1.0,
                  rotation: Math.random() * Math.PI * 2,
                  spin: (Math.random() - 0.5) * 8,
                });
              }
            }
          }
          s.prevBirdY = s.birdY;

          if (s.birdVelocity < 90) {
            s.birdAngle = Math.max(-0.42, s.birdAngle - dt * 6.5);
          } else {
            const ratio = Math.min(
              1,
              Math.max(0, (s.birdVelocity - 90) / (PHYSICS.maxFallSpeed - 90))
            );
            const targetAngle = -0.14 + ratio * 1.44;
            s.birdAngle +=
              (targetAngle - s.birdAngle) * Math.min(1, dt * 8);
          }

          let scoreChanged = false;
          for (const pipe of s.pipes) {
            pipe.x -= speed * dt;
            if (!pipe.passed && pipe.x + PHYSICS.pipeWidth / 2 < birdX) {
              pipe.passed = true;
              incrementScore(1, true);
              soundEngine.play(
                s.score > 0 && s.score % 10 === 0 ? 'milestone' : 'score'
              );
              scoreChanged = true;
            }
          }
          s.pipes = s.pipes.filter((p) => p.x >= -PHYSICS.pipeWidth - 40);

          for (const h of s.hearts) {
            h.x -= speed * dt;
            if (!h.collected) {
              const bobSpeed = h.bobSpeed ?? 4.2;
              const bobAmp = h.bobAmplitude ?? 6;
              const baseCollectRadius = h.collectRadius ?? 33;
              const collectRadius =
                baseCollectRadius *
                birdCfg.heartMagnetScale *
                (homeMatch ? 1.15 : 1.0);
              const hy =
                h.baseY + Math.sin(s.elapsedTime * bobSpeed + h.phase) * bobAmp;
              const dx = h.x - birdX;
              const dy = hy - s.birdY;
              if (dx * dx + dy * dy <= collectRadius * collectRadius) {
                h.collected = true;
                // Hearts are strictly lifelines & passive Lifeline Mastery (never unlock maps/birds)
                s.heartsCollected += 1;
                s.totalHearts += 1;
                saveTotalHearts(s.totalHearts);

                let promotedRank = false;
                if (h.isGolden) {
                  promotedRank = awardGoldenHearts(1);
                  awardDiamonds(5);
                  s.feedbacks.push({
                    x: h.x,
                    y: hy - 34,
                    text: '+1 GOLDEN ♥ · +5 ◆',
                    color: '#B45309',
                    life: 1.25,
                    maxLife: 1.25,
                  });
                }

                if (
                  cfg.heartsEnabled &&
                  s.heartsRemaining < effectiveMaxHearts
                ) {
                  s.heartsRemaining += 1;
                  s.lastHeartsRemaining = s.heartsRemaining;
                  saveLastHeartsRemaining(s.heartsRemaining);
                  s.feedbacks.push({
                    x: h.x,
                    y: hy - 14,
                    text: '+1 LIFE ♥',
                    color: '#E5253A',
                    life: 0.95,
                    maxLife: 0.95,
                  });
                } else {
                  const bonusPts = h.isGolden ? 3 : 2;
                  incrementScore(bonusPts, false);
                  s.feedbacks.push({
                    x: h.x,
                    y: hy - 14,
                    text: `+${bonusPts} BONUS`,
                    color: '#F59E0B',
                    life: 0.95,
                    maxLife: 0.95,
                  });
                }

                checkAndAwardAchievements(true);
                if (!promotedRank) {
                  soundEngine.play('heart');
                }

                for (let i = 0; i < 12; i++) {
                  const a = ((Math.PI * 2) / 12) * i;
                  const spd = 70 + Math.random() * 85;
                  s.particles.push({
                    x: h.x,
                    y: hy,
                    vx: Math.cos(a) * spd,
                    vy: Math.sin(a) * spd - 30,
                    size: 5 + Math.random() * 3,
                    life: 0.45,
                    maxLife: 0.45,
                    color: h.isGolden
                      ? i % 2 === 0
                        ? '#FDE047'
                        : '#FFFFFF'
                      : i % 2 === 0
                        ? '#FF8096'
                        : '#FFFFFF',
                  });
                }
                scoreChanged = true;
              }
            }
          }
          s.hearts = s.hearts.filter((h) => !h.collected && h.x >= -40);

          if (s.pipes.length === 0) {
            spawnPipe(Math.max(s.width + 60, birdX + 340));
          } else {
            const rightmostX = s.pipes[s.pipes.length - 1].x;
            if (rightmostX < s.width - spacing + 90) {
              spawnPipe(rightmostX + spacing);
            }
          }

          if (scoreChanged) {
            syncUi();
          }

          if (s.birdY + hitR >= groundTop) {
            if (cfg.heartsEnabled && s.heartsRemaining > 0 && s.invulnTimer <= 0) {
              consumeShield(true);
            } else {
              triggerCrash(true);
            }
          } else if (s.invulnTimer <= 0) {
            let hitPipe: PipePair | null = null;
            const r = hitR;
            for (const pipe of s.pipes) {
              if (pipe.kind === 'skyDrone') {
                const { gapCenterY } = getPipeBoundsAt(pipe, s.elapsedTime);
                const droneX = pipe.x + PHYSICS.pipeWidth / 2;
                const dx = birdX - droneX;
                const dy = s.birdY - gapCenterY;
                const combinedR = r + PHYSICS.skyDroneHitRadius;
                if (dx * dx + dy * dy < combinedR * combinedR) {
                  hitPipe = pipe;
                  break;
                }
                continue;
              }

              if (
                pipe.x - PHYSICS.pipeCapOverhang > birdX + r ||
                pipe.x + PHYSICS.pipeWidth + PHYSICS.pipeCapOverhang <
                  birdX - r
              ) {
                continue;
              }
              const { topBottom, bottomTop } = getPipeBoundsAt(
                pipe,
                s.elapsedTime
              );
              if (pipe.kind === 'crystalSpire') {
                if (topBottom > 0) {
                  const tipH = Math.min(34, (topBottom + 12) * 0.45);
                  if (
                    circleIntersectsRect(
                      birdX,
                      s.birdY,
                      r,
                      pipe.x,
                      -220,
                      PHYSICS.pipeWidth,
                      topBottom - tipH + 220
                    ) ||
                    circleIntersectsRect(
                      birdX,
                      s.birdY,
                      r,
                      pipe.x + 12,
                      topBottom - tipH,
                      PHYSICS.pipeWidth - 24,
                      tipH
                    )
                  ) {
                    hitPipe = pipe;
                    break;
                  }
                }
                if (bottomTop < groundTop) {
                  const tipH = Math.min(34, (groundTop - bottomTop) * 0.45);
                  if (
                    circleIntersectsRect(
                      birdX,
                      s.birdY,
                      r,
                      pipe.x,
                      bottomTop + tipH,
                      PHYSICS.pipeWidth,
                      groundTop - (bottomTop + tipH)
                    ) ||
                    circleIntersectsRect(
                      birdX,
                      s.birdY,
                      r,
                      pipe.x + 12,
                      bottomTop,
                      PHYSICS.pipeWidth - 24,
                      tipH
                    )
                  ) {
                    hitPipe = pipe;
                    break;
                  }
                }
                continue;
              }

              if (topBottom > 0) {
                if (
                  circleIntersectsRect(
                    birdX,
                    s.birdY,
                    r,
                    pipe.x,
                    -220,
                    PHYSICS.pipeWidth,
                    topBottom + 220
                  ) ||
                  circleIntersectsRect(
                    birdX,
                    s.birdY,
                    r,
                    pipe.x - PHYSICS.pipeCapOverhang,
                    topBottom - PHYSICS.pipeCapHeight,
                    PHYSICS.pipeWidth + PHYSICS.pipeCapOverhang * 2,
                    PHYSICS.pipeCapHeight
                  )
                ) {
                  hitPipe = pipe;
                  break;
                }
              }
              if (bottomTop < groundTop) {
                if (
                  circleIntersectsRect(
                    birdX,
                    s.birdY,
                    r,
                    pipe.x,
                    bottomTop,
                    PHYSICS.pipeWidth,
                    groundTop - bottomTop
                  ) ||
                  circleIntersectsRect(
                    birdX,
                    s.birdY,
                    r,
                    pipe.x - PHYSICS.pipeCapOverhang,
                    bottomTop,
                    PHYSICS.pipeWidth + PHYSICS.pipeCapOverhang * 2,
                    PHYSICS.pipeCapHeight
                  )
                ) {
                  hitPipe = pipe;
                  break;
                }
              }
            }

            if (hitPipe) {
              const damage = getObstacleDamageHearts(hitPipe.kind);
              if (cfg.heartsEnabled && s.heartsRemaining >= damage) {
                consumeShield(false, damage, hitPipe.kind);
              } else {
                if (cfg.heartsEnabled) {
                  s.heartsRemaining = 0;
                  if (damage >= 2) {
                    s.feedbacks.push({
                      x: birdX,
                      y: s.birdY - 38,
                      text: `-${damage} ♥`,
                      color: '#E5253A',
                      life: 1.25,
                      maxLife: 1.25,
                    });
                  }
                }
                triggerCrash(false);
              }
            }
          }
        } else if (s.phase === 'dying') {
          s.birdVelocity = Math.min(
            PHYSICS.maxFallSpeed * 1.25,
            s.birdVelocity + effectiveGravity * 1.15 * dt
          );
          s.birdY += s.birdVelocity * dt;
          s.birdAngle = Math.min(1.48, s.birdAngle + dt * 5.2);

          s.trailEmitAccum += dt * 26;
          const skin = birdCfg;
          while (s.trailEmitAccum >= 1) {
            s.trailEmitAccum -= 1;
            const life = 0.42 + Math.random() * 0.14;
            s.particles.push({
              x: birdX + (Math.random() * 10 - 5),
              y: s.birdY - 6 + (Math.random() * 6 - 3),
              vx: -55 + (Math.random() * 50 - 25),
              vy: -65 - Math.random() * 45,
              size: 4.5 + Math.random() * 2.5,
              life,
              maxLife: life,
              color: Math.random() < 0.5 ? skin.primaryLight : '#FFFFFF',
              kind: 'trail',
              gravity: 25,
              drag: 1.5,
            });
          }

          const floorY = groundTop - hitR;
          if (s.birdY >= floorY) {
            s.birdY = floorY;
            finalizeGameOver();
          }
        } else if (s.phase === 'gameOver' && s.gameOverCooldown > 0) {
          s.gameOverCooldown = Math.max(0, s.gameOverCooldown - dt);
        }
      }

      const canvas = canvasRef.current;
      if (canvas) {
        const ctx = canvas.getContext('2d');
        if (ctx) {
          const dpr = window.devicePixelRatio || 1;
          ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
          renderFlappyScene(ctx, {
            width: s.width,
            height: s.height,
            elapsedTime: s.elapsedTime,
            worldScroll: s.worldScroll,
            birdX,
            birdY: s.birdY,
            birdAngle: s.birdAngle,
            wingPhase: s.wingPhase,
            flapSquash: s.flapSquash,
            hatBounce: s.hatBounce,
            birdSkin: s.skin,
            premiumSkin: s.premiumSkin,
            gameMap: s.gameMap,
            invulnTimer: s.invulnTimer,
            pipes: s.pipes,
            hearts: s.hearts,
            clouds: s.clouds,
            particles: s.particles,
            feedbacks: s.feedbacks,
            flashAlpha: s.flashAlpha,
            shakeX: s.shakeX,
            shakeY: s.shakeY,
            bokehAlpha: s.bokehAlpha,
            sessionDuration: s.elapsedTime,
          });
        }
      }

      rafId = requestAnimationFrame(frame);
    };

    rafId = requestAnimationFrame(frame);
    return () => cancelAnimationFrame(rafId);
  }, [getActiveBirdCfg, spawnPipe, syncUi]);

  const baseModeCfg = getModeConfig(ui.mode, ui.difficulty);
  const dailyCourse = getDailyCourseProfile(ui.dailyStorage.dateKey);
  const currentRankBadge = getRankBadgeFromGoldenHearts(ui.goldenHearts);
  const currentRankCategory = RANK_CATEGORIES[currentRankBadge.category];
  const activeModeCfg =
    ui.mode === 'dailyChallenge'
      ? {
          ...baseModeCfg,
          pipeSpeed: dailyCourse.pipeSpeed,
          pipeGap: dailyCourse.pipeGap,
          pipeSpacing: dailyCourse.pipeSpacing,
        }
      : {
          ...baseModeCfg,
          pipeSpeed: baseModeCfg.pipeSpeed * currentRankBadge.speedScale,
          pipeGap: Math.max(94, baseModeCfg.pipeGap + currentRankBadge.gapDelta),
        };
  const dailyLeaderboard = buildDailyLeaderboard(ui.dailyStorage);
  const playerBestDailyRow = dailyLeaderboard.find((r) => r.isPlayerBest);
  const economyLeaderboard = buildEconomyLeaderboard({
    level: ui.playerLevel,
    heartsRemaining:
      ui.phase === 'gameOver' ? ui.heartsRemaining : ui.lastHeartsRemaining,
    diamonds: ui.diamonds,
    achievementsCount: ui.unlockedAchievements.length,
    bestScore: ui.bestScore,
    totalPillars: ui.totalPillars,
  });
  const playerEconomyRow = economyLeaderboard.find((r) => r.isPlayer);
  const activeDifficultyCfg = DIFFICULTIES[ui.difficulty];
  const activeMapCfg = getMapConfig(ui.gameMap);
  const activeBirdCfg = resolveActiveBirdCapabilities(
    ui.skin,
    ui.premiumSkin,
    ui.totalHearts,
    getBirdUpgradeLevel(ui.premiumSkin ?? ui.skin, ui.birdUpgrades)
  );
  const isHomeMatch = isHomeTurfMatch(ui.skin, ui.gameMap);
  const effectiveMaxHearts = Math.max(
    PHYSICS.maxHearts,
    activeBirdCfg.maxHearts
  );
  const medal = getMedalFromScore(ui.score);
  const pillarsIntoLvl = pillarsIntoCurrentLevel(ui.totalPillars);
  const pillarsSpanLvl = pillarsSpanForCurrentLevel(ui.totalPillars);
  const pillarsRemainingLvl = pillarsRemainingToNextLevel(ui.totalPillars);
  const levelProgressPct = Math.min(
    100,
    Math.round((pillarsIntoLvl / pillarsSpanLvl) * 100)
  );
  const upcomingMap = nextAffordableOrLockedMap(ui.unlockedMaps);
  const pillarsPerHeart = pillarsPerHeartForLevel(ui.playerLevel);
  const rankTitle = rankTitleForLevel(ui.playerLevel);
  const unlockedMapsCount = GAME_MAP_ORDER.filter((m) =>
    isMapUnlocked(m, ui.unlockedMaps)
  ).length;
  const unlockedBirdsCount = BIRD_SKIN_ORDER.filter((b) =>
    isBirdUnlocked(b, ui.purchasedBirds)
  ).length;

  return (
    <div
      ref={containerRef}
      style={{ backgroundColor: activeMapCfg.skyColors[0] }}
      className="relative w-screen h-[100dvh] overflow-hidden select-none"
    >
      <canvas
        ref={canvasRef}
        onPointerDown={flap}
        className="block w-full h-full cursor-pointer touch-none"
      />

      <OfflineIndicator />

      {/* Live Playing HUD (Top-Left, Top-Center Score, Top-Right Controls) */}
      {(ui.phase === 'playing' ||
        ui.phase === 'dying' ||
        ui.phase === 'paused') && (
        <>
          <div className="pointer-events-none absolute top-3 left-3 sm:top-4 sm:left-4 z-10 max-w-[calc(50%-42px)] sm:max-w-[calc(50%-56px)]">
            <div className="inline-flex flex-col sm:flex-row sm:items-center gap-0.5 sm:gap-2 px-2.5 py-1.5 sm:px-3.5 sm:py-2 rounded-2xl bg-white/92 backdrop-blur-sm border border-[#1E3A5F]/15 shadow-[0_4px_14px_rgba(15,39,68,0.12)]">
              <div className="flex items-center gap-1.5 min-w-0">
                <span
                  style={{
                    backgroundColor: currentRankCategory.badgeBgColor,
                    borderColor: `${currentRankCategory.primaryColor}B3`,
                    color: currentRankCategory.darkColor,
                  }}
                  className="inline-flex items-center gap-1 px-1.5 py-0.5 rounded-md border text-[9.5px] sm:text-[10px] font-black shrink-0 whitespace-nowrap"
                >
                  <RankBadgeIcon badge={currentRankBadge} size={14} />
                  <span>{currentRankBadge.shortLabel}</span>
                </span>
                <span className="px-1.5 py-0.5 rounded-md bg-[#15325B] text-white text-[10px] sm:text-[11px] font-black shrink-0 tabular-nums">
                  LV {ui.playerLevel}
                </span>
                <span className="px-1.5 py-0.5 rounded-md bg-[#E0F2FE] border border-[#38BDF8]/60 text-[#0284C7] text-[10px] sm:text-[11px] font-black shrink-0 tabular-nums">
                  ◆ {ui.diamonds.toLocaleString()}
                </span>
                <span className="hidden sm:inline text-[12.5px] font-extrabold text-[#15325B] truncate">
                  {ui.mode === 'dailyChallenge'
                    ? `${activeModeCfg.label} · ${dailyCourse.title} · #${activeMapCfg.stageNumber} ${activeMapCfg.label}`
                    : `${activeModeCfg.label} · ${activeDifficultyCfg.label} · #${activeMapCfg.stageNumber} ${activeMapCfg.label}`}
                </span>
                {isHomeMatch && (
                  <span className="hidden sm:inline text-[10.5px] font-black text-[#15803D] shrink-0">
                    ★ Match
                  </span>
                )}
                {activeModeCfg.accelerates && (
                  <span className="text-[11px] sm:text-xs font-black text-[#0EA5E9] tabular-nums shrink-0">
                    {ui.speedMultiplier.toFixed(1)}x
                  </span>
                )}
                {activeModeCfg.heartsEnabled && (
                  <div className="flex items-center gap-1 sm:gap-1.5 shrink-0">
                    <span className="hidden sm:inline-block w-px h-4 bg-[#15325B]/20" />
                    <div className="flex items-center gap-0.5" aria-label="Lives">
                      {Array.from({ length: effectiveMaxHearts }).map(
                        (_, idx) => {
                          const filled = idx < ui.heartsRemaining;
                          return (
                            <svg
                              key={idx}
                              viewBox="0 0 24 24"
                              className={`w-3.5 h-3.5 sm:w-[17px] sm:h-[17px] ${
                                filled
                                  ? 'text-[#E5253A]'
                                  : 'text-[#15325B]/20'
                              }`}
                              fill={filled ? 'currentColor' : 'none'}
                              stroke="currentColor"
                              strokeWidth="2.2"
                            >
                              <path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z" />
                            </svg>
                          );
                        }
                      )}
                    </div>
                    <span className="text-[10px] sm:text-[11px] font-black text-[#E5253A] tabular-nums">
                      {ui.pillarsSinceLastHeart}/{pillarsPerHeart}p
                    </span>
                  </div>
                )}
              </div>

              {/* Compact stage subline visible on mobile only */}
              <div className="sm:hidden text-[10px] font-bold text-[#475569] truncate leading-tight">
                #{activeMapCfg.stageNumber} {activeMapCfg.label} ·{' '}
                {ui.mode === 'dailyChallenge'
                  ? 'Daily'
                  : activeDifficultyCfg.label}
                {isHomeMatch ? ' · ★' : ''}
              </div>
            </div>
          </div>

          {/* Center Score */}
          <div className="pointer-events-none absolute top-2.5 sm:top-4 inset-x-0 flex justify-center z-10">
            <span
              style={{
                transform: `scale(${1 + ui.scorePop * 0.25})`,
              }}
              className="font-display arcade-stroke text-[44px] sm:text-[54px] font-black leading-none tracking-wider text-[#E53E3E] tabular-nums"
            >
              {ui.score}
            </span>
          </div>
        </>
      )}

      {/* Live Level-Up / Max Hearts Toast Banner */}
      {(ui.phase === 'playing' ||
        ui.phase === 'dying' ||
        ui.phase === 'paused') &&
        (ui.levelBannerTimer > 0 || ui.maxHeartsBannerTimer > 0) && (
          <div className="pointer-events-none absolute top-[72px] sm:top-[84px] inset-x-3 flex flex-col items-center gap-1.5 z-10">
            {ui.levelBannerTimer > 0 && (
              <div className="px-3.5 py-1.5 sm:px-4 sm:py-2 rounded-2xl bg-[#15325B]/95 border-2 border-[#38BDF8] shadow-[0_6px_16px_rgba(15,39,68,0.28)] flex items-center gap-2 text-white text-[11.5px] sm:text-[13px] font-black tracking-wide max-w-full">
                <span className="text-[#38BDF8] shrink-0">★</span>
                <span className="truncate">
                  {ui.bannerAchievementText
                    ? `ACHIEVEMENT: ${ui.bannerAchievementText}`
                    : `LEVEL UP! Reached Lv ${ui.bannerLevel} (${ui.totalPillars} Pillars)`}
                </span>
              </div>
            )}
            {ui.maxHeartsBannerTimer > 0 && (
              <div className="px-3.5 py-1.5 sm:px-4 rounded-2xl bg-[#E5253A]/95 border-2 border-white shadow-[0_6px_16px_rgba(15,39,68,0.24)] flex items-center gap-2 text-white text-[11.5px] sm:text-[13px] font-black tracking-wide max-w-full">
                <span className="shrink-0">
                  {'♥'.repeat(effectiveMaxHearts)}
                </span>
                <span className="truncate">
                  {ui.bannerMilestoneScore} PTS MILESTONE · {effectiveMaxHearts}{' '}
                  LIFELINES RESTORED!
                </span>
              </div>
            )}
          </div>
        )}

      {/* Free Fire-style 3D Rank-Up Showcase */}
      {(ui.phase === 'playing' ||
        ui.phase === 'dying' ||
        ui.phase === 'paused' ||
        ui.phase === 'gameOver') &&
        ui.rankBannerTimer > 0 &&
        ui.bannerRank && (
          <div className="pointer-events-none absolute top-[82px] sm:top-[92px] inset-x-3 flex justify-center z-40">
            <RankUp3DShowcase
              key={ui.rankShowcaseKey}
              badge={ui.bannerRank}
              prevBadge={ui.bannerPrevRank}
            />
          </div>
        )}

      {/* Top-Right Tactile HUD Controls */}
      <div className="absolute top-3 right-3 sm:top-4 sm:right-4 z-20 flex items-center gap-1.5 sm:gap-2">
        {ui.phase === 'ready' && <PWAInstallButton />}

        {ui.phase === 'ready' && (
          <button
            type="button"
            onClick={() => {
              soundEngine.play('swoosh');
              setLeaderboardTab('ranking');
              setShowLeaderboardModal(true);
            }}
            title="Leaderboard & Achievements"
            aria-label="Leaderboard and Achievements"
            className="h-11 px-3 rounded-xl bg-white/95 border border-[#1E3A5F]/15 shadow-[0_3px_10px_rgba(15,39,68,0.12)] flex items-center gap-1.5 text-[#15325B] text-xs font-extrabold hover:bg-white active:scale-95 cursor-pointer shrink-0 whitespace-nowrap"
          >
            <span>🏆</span>
            <span className="hidden sm:inline">
              Rank #{playerEconomyRow?.rank ?? '-'}
            </span>
          </button>
        )}

        <button
          type="button"
          onClick={toggleMute}
          title={ui.muted ? 'Unmute Sound' : 'Mute Sound'}
          aria-label={ui.muted ? 'Unmute Sound' : 'Mute Sound'}
          className={`w-11 h-11 rounded-xl bg-white/95 border border-[#1E3A5F]/15 shadow-[0_3px_10px_rgba(15,39,68,0.12)] flex items-center justify-center text-[#15325B] hover:bg-white transition-transform duration-150 ease-out active:scale-90 cursor-pointer shrink-0 ${
            mutePopping ? 'scale-[1.12]' : 'scale-100'
          }`}
        >
          {ui.muted ? (
            <svg viewBox="0 0 24 24" className="w-5 h-5 sm:w-6 sm:h-6" fill="currentColor">
              <path d="M16.5 12c0-1.77-1.02-3.29-2.5-4.03v2.21l2.45 2.45c.03-.2.05-.41.05-.63zm2.5 0c0 .94-.2 1.82-.54 2.64l1.51 1.51C20.63 14.91 21 13.5 21 12c0-4.28-2.99-7.86-7-8.77v2.06c2.89.86 5 3.54 5 6.71zM4.27 3L3 4.27 7.73 9H3v6h4l5 5v-6.73l4.25 4.25c-.67.52-1.42.93-2.25 1.18v2.06c1.38-.31 2.63-.95 3.69-1.81L19.73 21 21 19.73l-9-9L4.27 3zM12 4L9.91 6.09 12 8.18V4z" />
            </svg>
          ) : (
            <svg viewBox="0 0 24 24" className="w-5 h-5 sm:w-6 sm:h-6" fill="currentColor">
              <path d="M3 9v6h4l5 5V4L7 9H3zm13.5 3c0-1.77-1.02-3.29-2.5-4.03v8.05c1.48-.73 2.5-2.25 2.5-4.02zM14 3.23v2.06c2.89.86 5 3.54 5 6.71s-2.11 5.85-5 6.71v2.06c4.01-.91 7-4.49 7-8.77s-2.99-7.86-7-8.77z" />
            </svg>
          )}
        </button>

        {(ui.phase === 'playing' || ui.phase === 'paused') && (
          <button
            type="button"
            onClick={togglePause}
            title={ui.phase === 'paused' ? 'Resume' : 'Pause'}
            aria-label={ui.phase === 'paused' ? 'Resume' : 'Pause'}
            className="w-11 h-11 rounded-xl bg-white/95 border border-[#1E3A5F]/15 shadow-[0_3px_10px_rgba(15,39,68,0.12)] flex items-center justify-center text-[#15325B] hover:bg-white active:scale-90 cursor-pointer shrink-0"
          >
            {ui.phase === 'paused' ? (
              <svg viewBox="0 0 24 24" className="w-6 h-6" fill="currentColor">
                <path d="M8 5v14l11-7z" />
              </svg>
            ) : (
              <svg viewBox="0 0 24 24" className="w-6 h-6" fill="currentColor">
                <path d="M6 19h4V5H6v14zm8-14v14h4V5h-4z" />
              </svg>
            )}
          </button>
        )}
      </div>

      {/* Ready / Title Overlay */}
      {ui.phase === 'ready' && (
        <>
          {/* Top-Left Diamond Wallet + Best Score */}
          <div className="pointer-events-none absolute top-3 left-3 sm:top-4 sm:left-4 z-10 h-11 flex items-center gap-1.5">
            <div className="px-2.5 py-1 rounded-xl bg-[#E0F2FE]/95 border border-[#38BDF8]/70 text-[11.5px] font-black text-[#0284C7] tabular-nums shadow-[0_2px_8px_rgba(15,39,68,0.08)]">
              ◆ {ui.diamonds.toLocaleString()}
            </div>
            {ui.bestScore > 0 && (
              <div className="px-2.5 py-1 rounded-xl bg-white/88 border border-[#1E3A5F]/15 text-[11.5px] font-extrabold text-[#15325B] tabular-nums shadow-[0_2px_8px_rgba(15,39,68,0.08)]">
                Best · {ui.bestScore}
              </div>
            )}
          </div>

          {/* Header Block pushed cleanly below top action bar so it never collides */}
          <div className="pointer-events-none absolute top-[58px] sm:top-[52px] inset-x-3 flex flex-col items-center text-center z-10">
            <div className="flex items-center justify-center gap-2 sm:gap-2.5">
              <img
                src="/app-logo.png"
                alt="Tap Flying Bird logo"
                referrerPolicy="no-referrer"
                className="w-9 h-9 sm:w-12 sm:h-12 rounded-xl sm:rounded-2xl border-2 border-white shadow-[0_3px_10px_rgba(14,37,68,0.22)] object-cover shrink-0"
              />
              <h1 className="font-display arcade-stroke text-[25px] sm:text-[38px] font-black leading-none tracking-wide text-[#E53E3E] whitespace-nowrap">
                TAP FLYING BIRD
              </h1>
            </div>

            <div className="mt-2 px-3 py-1.5 rounded-2xl bg-white/92 backdrop-blur-sm border border-[#1E3A5F]/15 shadow-[0_4px_12px_rgba(15,39,68,0.1)] w-full max-w-[390px]">
              <div className="flex items-center justify-between gap-2 text-[11px] font-extrabold text-[#15325B]">
                <span className="flex items-center gap-1.5 min-w-0 truncate">
                  <span className="px-1.5 py-0.5 rounded bg-[#15325B] text-white text-[10px] font-black shrink-0 tabular-nums">
                    LV {ui.playerLevel}
                  </span>
                  <span className="truncate">{rankTitle}</span>
                  <span className="text-[#E5253A] tabular-nums shrink-0" title="Lifeline Hearts Earned">
                    ♥ {ui.totalHearts}
                  </span>
                </span>
                <span className="text-[#475569] tabular-nums truncate text-right">
                  {pillarsIntoLvl}/{pillarsSpanLvl}p · {pillarsRemainingLvl}p to Lv{' '}
                  {ui.playerLevel + 1}
                </span>
              </div>
              <div className="mt-1.5 h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                <div
                  className="h-full rounded-full bg-[#0284C7] transition-all duration-300"
                  style={{ width: `${levelProgressPct}%` }}
                />
              </div>
              {upcomingMap && (
                <div className="mt-1 flex items-center justify-between text-[10px] font-bold text-[#64748B]">
                  <span className="truncate">
                    Next Map: {upcomingMap.label} ({upcomingMap.diamondPrice.toLocaleString()} ◆)
                  </span>
                  <span className="text-[#0284C7] font-black shrink-0 tabular-nums">
                    ◆ {ui.diamonds.toLocaleString()}
                  </span>
                </div>
              )}
            </div>
          </div>

          {/* Unified Compact Bottom Dock leaving middle sky completely open for the animated bird */}
          <div className="absolute bottom-[86px] sm:bottom-[92px] inset-x-3 sm:inset-x-4 flex flex-col items-center gap-1.5 z-10">
            <div className="w-full max-w-[420px] sm:max-w-[520px] rounded-2xl bg-white/94 backdrop-blur-sm border border-[#1E3A5F]/15 shadow-[0_8px_24px_rgba(15,39,68,0.15)] p-2.5 sm:p-3 flex flex-col gap-2">
              <RankProgressCardButton
                badge={currentRankBadge}
                goldenHearts={ui.goldenHearts}
                onClick={() => {
                  soundEngine.play('swoosh');
                  setShowRankLadder(true);
                }}
              />
              {/* Row 1: Birds & Maps 2-column symmetric selector */}
              <div className="grid grid-cols-2 gap-2">
                <button
                  type="button"
                  onClick={() => {
                    soundEngine.play('swoosh');
                    setShowBirdsScreen(true);
                  }}
                  className={`flex items-center justify-between gap-1.5 px-2.5 py-1.5 min-h-[44px] rounded-xl bg-[#F8FAFC] border text-left hover:bg-[#F1F5F9] active:scale-[0.98] transition-transform cursor-pointer min-w-0 ${
                    isHomeMatch
                      ? 'border-[#22C55E]/70 bg-[#F0FDF4]/70'
                      : 'border-[#1E3A5F]/15'
                  }`}
                >
                  <div className="flex items-center gap-1.5 min-w-0">
                    <div className="shrink-0 -ml-1">
                      <BirdThumbnail
                        skin={ui.skin}
                        premiumSkin={ui.premiumSkin}
                      />
                    </div>
                    <div className="min-w-0">
                      <div className="text-[11.5px] sm:text-xs font-extrabold text-[#15325B] truncate leading-tight">
                        {activeBirdCfg.label}
                      </div>
                      <div className="text-[10px] font-bold text-[#64748B] tabular-nums leading-tight">
                        {isHomeMatch ? '★ ' : ''}Birds {unlockedBirdsCount}/
                        {BIRD_SKIN_ORDER.length} · ◆ Shop
                      </div>
                    </div>
                  </div>
                  <span className="text-[#64748B] text-xs shrink-0">▸</span>
                </button>

                <button
                  type="button"
                  onClick={() => {
                    soundEngine.play('swoosh');
                    setShowMapsScreen(true);
                  }}
                  className="flex items-center justify-between gap-1.5 px-2.5 py-1.5 min-h-[44px] rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/15 text-left hover:bg-[#F1F5F9] active:scale-[0.98] transition-transform cursor-pointer min-w-0"
                >
                  <div className="flex items-center gap-2 min-w-0">
                    <span
                      className="w-5 h-5 rounded-full border border-[#15325B]/20 shrink-0"
                      style={{
                        background: `linear-gradient(135deg, ${activeMapCfg.swatchPrimary}, ${activeMapCfg.swatchSecondary})`,
                      }}
                    />
                    <div className="min-w-0">
                      <div className="text-[11.5px] sm:text-xs font-extrabold text-[#15325B] truncate leading-tight">
                        #{activeMapCfg.stageNumber} {activeMapCfg.label}
                      </div>
                      <div className="text-[10px] font-bold text-[#64748B] tabular-nums leading-tight">
                        Maps {unlockedMapsCount}/{GAME_MAP_ORDER.length} · ◆ Tier
                      </div>
                    </div>
                  </div>
                  <span className="text-[#64748B] text-xs shrink-0">▸</span>
                </button>
              </div>

              {/* Subtle 1-line unboxed Bird/Map synergy status */}
              <div
                className={`pointer-events-none text-[10.5px] sm:text-[11px] font-extrabold text-center truncate px-1 ${
                  isHomeMatch ? 'text-[#15803D]' : 'text-[#475569]'
                }`}
              >
                {isHomeMatch
                  ? `★ Home Turf Match · ${activeBirdCfg.label} in ${activeMapCfg.biomeName} (+15% Magnet)`
                  : `${activeBirdCfg.role} · Best for ${activeMapCfg.label}: ${BIRD_SKINS[activeMapCfg.recommendedBird].label}`}
              </div>

              {/* Row 2: Mode Selector (2x2 clean grid on mobile, 4-col single row on sm+) */}
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-1 p-1 rounded-xl bg-[#F1F5F9] border border-[#1E3A5F]/10">
                {(Object.keys(GAME_MODES) as GameMode[]).map((modeKey) => {
                  const active = ui.mode === modeKey;
                  return (
                    <button
                      key={modeKey}
                      type="button"
                      onClick={() => {
                        soundEngine.play('swoosh');
                        stateRef.current.mode = modeKey;
                        syncUi();
                      }}
                      className={`px-2 py-2 min-h-[38px] rounded-lg text-[11.5px] sm:text-xs font-extrabold whitespace-nowrap transition-colors cursor-pointer ${
                        active
                          ? modeKey === 'dailyChallenge'
                            ? 'bg-[#F59E0B] text-white shadow-sm'
                            : 'bg-[#0EA5E9] text-white shadow-sm'
                          : 'text-[#15325B] hover:bg-white/70'
                      }`}
                    >
                      {GAME_MODES[modeKey].label}
                    </button>
                  );
                })}
              </div>

              {/* Row 3: Difficulty Segmented Bar OR Daily Board Trigger */}
              {ui.mode === 'dailyChallenge' ? (
                <button
                  type="button"
                  onClick={() => {
                    soundEngine.play('swoosh');
                    setDailyCountdown(getCountdownToReset());
                    setShowDailyBoard(true);
                  }}
                  className="w-full px-3.5 py-2 min-h-[40px] rounded-xl bg-[#15325B] text-white text-xs font-extrabold hover:bg-[#1E3A5F] active:scale-[0.99] transition-transform cursor-pointer flex items-center justify-center gap-2"
                >
                  <span>Daily Board</span>
                  {ui.dailyStorage.bestScore > 0 && (
                    <span className="px-1.5 py-0.5 rounded bg-[#F59E0B] text-[10px] font-black text-white tabular-nums">
                      Best {ui.dailyStorage.bestScore}
                    </span>
                  )}
                </button>
              ) : (
                <div
                  aria-label="Difficulty"
                  className="grid grid-cols-3 gap-1 p-1 rounded-xl bg-[#F1F5F9] border border-[#1E3A5F]/10"
                >
                  {DIFFICULTY_ORDER.map((diffKey) => {
                    const diffCfg = DIFFICULTIES[diffKey];
                    const active = ui.difficulty === diffKey;
                    return (
                      <button
                        key={diffKey}
                        type="button"
                        onClick={() => {
                          soundEngine.play('swoosh');
                          saveDifficulty(diffKey);
                          applyDifficultyToGameModes(diffKey);
                          stateRef.current.difficulty = diffKey;
                          syncUi();
                        }}
                        style={
                          active
                            ? { backgroundColor: diffCfg.accentColor }
                            : undefined
                        }
                        className={`px-2 py-1.5 min-h-[36px] rounded-lg text-[11.5px] sm:text-xs font-extrabold whitespace-nowrap transition-colors cursor-pointer ${
                          active
                            ? 'text-white shadow-sm'
                            : 'text-[#15325B] hover:bg-white/70'
                        }`}
                      >
                        {diffCfg.label}
                      </button>
                    );
                  })}
                </div>
              )}
            </div>

            <p className="pointer-events-none text-[10.5px] sm:text-[11.5px] font-bold text-[#15325B]/90 text-center max-w-[420px] sm:max-w-[520px] truncate px-2">
              {ui.mode === 'dailyChallenge'
                ? `${dailyCourse.title} (${Math.round(dailyCourse.pipeSpeed)} px/s · ${Math.round(dailyCourse.pipeGap)}px gap) · ⚡/● 2♥ dmg · Reset ${dailyCountdown}`
                : `${currentRankBadge.label} · ${activeDifficultyCfg.label} · ${Math.round(activeModeCfg.pipeSpeed)} px/s · ${Math.round(activeModeCfg.pipeGap)}px gap · ♥ Lifeline Only · ◆ Unlock`}
            </p>

            <div className="pointer-events-none px-6 py-2.5 rounded-xl bg-[#15325B] text-white text-xs sm:text-[13px] font-extrabold tracking-widest shadow-[0_4px_0_#0A1B36]">
              <span className="sm:hidden">TAP ANYWHERE TO FLY</span>
              <span className="hidden sm:inline">TAP OR PRESS SPACE TO FLY</span>
            </div>
          </div>
        </>
      )}

      {/* Paused Modal */}
      {ui.phase === 'paused' && (
        <div className="absolute inset-0 z-30 bg-[#15325B]/40 backdrop-blur-[2px] flex items-center justify-center p-4">
          <div className="w-full max-w-[320px] p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)] text-center">
            <h2 className="text-2xl font-black text-[#15325B]">
              Game Paused
            </h2>
            <p className="mt-1 text-xs font-bold text-[#64748B]">
              #{activeMapCfg.stageNumber} {activeMapCfg.label} ·{' '}
              {activeBirdCfg.label}
            </p>
            <div className="mt-5 flex gap-3">
              <button
                type="button"
                onClick={togglePause}
                className="flex-1 min-h-[44px] h-12 rounded-[14px] bg-[#7FB836] text-white font-black text-base shadow-[0_4px_0_#365915] active:translate-y-0.5 cursor-pointer whitespace-nowrap"
              >
                Resume
              </button>
              <button
                type="button"
                onClick={startNewRunImmediately}
                className="flex-1 min-h-[44px] h-12 rounded-[14px] bg-[#E53E3E] text-white font-black text-base shadow-[0_4px_0_#B91C1C] active:translate-y-0.5 cursor-pointer whitespace-nowrap"
              >
                Restart
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Game Over Modal */}
      {ui.phase === 'gameOver' && (
        <div className="absolute inset-0 z-30 bg-[#15325B]/40 backdrop-blur-[2px] flex flex-col items-center justify-center p-4 overflow-y-auto">
          <h2 className="font-display arcade-stroke text-[34px] sm:text-[42px] font-black tracking-wider text-[#E53E3E] mb-3 shrink-0">
            GAME OVER
          </h2>

          <div className="w-full max-w-[360px] max-h-[80dvh] overflow-y-auto p-4 sm:p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)]">
            <div className="flex items-center justify-between gap-2 text-[11.5px] font-extrabold">
              <span className="text-[#0EA5E9] truncate">
                {ui.mode === 'dailyChallenge'
                  ? `${activeModeCfg.label} · ${dailyCourse.title} · ${activeBirdCfg.label}`
                  : `${activeModeCfg.label} · ${activeDifficultyCfg.label} · ${activeBirdCfg.label}`}
              </span>
              <span className="text-[#0284C7] font-black shrink-0 tabular-nums">
                ◆ {ui.diamonds.toLocaleString()}
              </span>
            </div>

            <div className="mt-4 flex items-center justify-between">
              <div className="flex flex-col items-center">
                <span className="text-[10.5px] font-extrabold tracking-widest text-[#64748B]">
                  MEDAL
                </span>
                <div
                  className={`mt-1.5 w-[58px] h-[58px] rounded-full border-2 flex items-center justify-center shadow-[0_4px_10px_rgba(15,39,68,0.14)] ${
                    medal === 'PLATINUM'
                      ? 'bg-gradient-to-br from-white to-[#38BDF8] border-[#15325B]/25 text-white'
                      : medal === 'GOLD'
                        ? 'bg-gradient-to-br from-[#FDE68A] to-[#F59E0B] border-[#15325B]/25 text-white'
                        : medal === 'SILVER'
                          ? 'bg-gradient-to-br from-[#F1F5F9] to-[#B8C2CE] border-[#15325B]/25 text-white'
                          : medal === 'BRONZE'
                            ? 'bg-gradient-to-br from-[#E7A96D] to-[#CD7F32] border-[#15325B]/25 text-white'
                            : 'bg-[#E2E8F0] border-[#CBD5E1] text-[#94A3B8]'
                  }`}
                >
                  <svg viewBox="0 0 24 24" className="w-7 h-7" fill="currentColor">
                    <path d="M12 17.27L18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z" />
                  </svg>
                </div>
                <span className="mt-1.5 text-[11px] font-extrabold text-[#15325B]">
                  {medal}
                </span>
              </div>

              <div className="flex flex-col items-end">
                <span className="text-[10.5px] font-extrabold tracking-widest text-[#64748B]">
                  SCORE
                </span>
                <span className="text-[32px] font-black leading-tight text-[#15325B] tabular-nums">
                  {ui.score}
                </span>

                <div className="mt-1.5 flex items-center gap-1.5">
                  {ui.isNewBest && (
                    <span className="px-1.5 py-0.5 rounded bg-[#E53E3E] text-white text-[10px] font-black">
                      NEW
                    </span>
                  )}
                  <span className="text-[10.5px] font-extrabold tracking-widest text-[#64748B]">
                    BEST
                  </span>
                </div>
                <span className="text-[26px] font-black leading-tight text-[#15325B] tabular-nums">
                  {ui.bestScore}
                </span>

                <div className="mt-1 flex items-center gap-2 text-[11px] font-extrabold tabular-nums">
                  <span className="text-[#0284C7]">
                    +{ui.diamondsEarnedRun} ◆
                  </span>
                  <span className="text-[#475569]">
                    +{ui.pillarsClearedRun}p
                  </span>
                  {activeModeCfg.heartsEnabled && (
                    <span className="text-[#E5253A]">
                      {ui.heartsRemaining} ♥ left
                    </span>
                  )}
                </div>
              </div>
            </div>

            {ui.mode === 'dailyChallenge' && (
              <div className="mt-3 px-3 py-2 rounded-xl bg-[#FFFBEB] border border-[#F59E0B]/60 flex items-center justify-between gap-2">
                <div className="text-left min-w-0">
                  <div className="flex items-center gap-1.5">
                    <span className="text-[11px] font-black text-[#92400E] truncate">
                      {dailyCourse.title} ({dailyCourse.dateKey})
                    </span>
                    {ui.isNewDailyBest && (
                      <span className="px-1.5 py-0.5 rounded bg-[#F59E0B] text-white text-[9.5px] font-black shrink-0">
                        DAILY BEST
                      </span>
                    )}
                  </div>
                  <p className="text-[11px] font-bold text-[#78350F] tabular-nums">
                    Today&apos;s Best: {ui.dailyStorage.bestScore} · Rank #
                    {playerBestDailyRow?.rank ?? '-'} · {ui.dailyStorage.attempts}{' '}
                    runs
                  </p>
                </div>
                <button
                  type="button"
                  onClick={() => {
                    soundEngine.play('swoosh');
                    setDailyCountdown(getCountdownToReset());
                    setShowDailyBoard(true);
                  }}
                  className="px-2.5 py-2 min-h-[36px] rounded-lg bg-[#15325B] text-white text-[11px] font-extrabold cursor-pointer shrink-0 whitespace-nowrap"
                >
                  Daily Board
                </button>
              </div>
            )}

            {/* Pillar-Based Level Progress Bar */}
            <div className="mt-3.5 px-3 py-2 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/15">
              <div className="flex items-center justify-between gap-2 text-[11px] font-extrabold text-[#15325B]">
                <span className="flex items-center gap-1.5 min-w-0 truncate">
                  <span className="px-1.5 py-0.5 rounded bg-[#15325B] text-white text-[10px] font-black shrink-0 tabular-nums">
                    LV {ui.playerLevel}
                  </span>
                  <span className="truncate">{rankTitle}</span>
                </span>
                <span className="text-[#475569] tabular-nums truncate text-right">
                  {pillarsIntoLvl}/{pillarsSpanLvl}p · {pillarsRemainingLvl}p to Lv{' '}
                  {ui.playerLevel + 1}
                </span>
              </div>
              <div className="mt-1.5 h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                <div
                  className="h-full rounded-full bg-[#0284C7] transition-all duration-300"
                  style={{ width: `${levelProgressPct}%` }}
                />
              </div>
            </div>

            <div className="mt-2">
              <RankProgressCardButton
                badge={currentRankBadge}
                goldenHearts={ui.goldenHearts}
                earnedRun={ui.goldenHeartsEarnedRun}
                onClick={() => {
                  soundEngine.play('swoosh');
                  setShowRankLadder(true);
                }}
              />
            </div>

            {ui.runUnlockedRank && (
              <div
                style={{
                  backgroundColor:
                    RANK_CATEGORIES[ui.runUnlockedRank.category].badgeBgColor,
                  borderColor:
                    RANK_CATEGORIES[ui.runUnlockedRank.category].primaryColor,
                }}
                className="mt-2 px-3 py-2 rounded-xl border-[1.5px] flex items-center gap-2"
              >
                <RankBadgeIcon badge={ui.runUnlockedRank} size={26} />
                <span
                  style={{
                    color:
                      RANK_CATEGORIES[ui.runUnlockedRank.category].darkColor,
                  }}
                  className="text-xs font-extrabold min-w-0 truncate"
                >
                  Rank Promoted: {ui.runUnlockedRank.label}! (
                  {getRankDifficultySummary(ui.runUnlockedRank)})
                </span>
              </div>
            )}

            {ui.runUnlockedAchievements.length > 0 && (
              <div className="mt-2 px-3 py-2 rounded-xl bg-[#E0F2FE] border border-[#38BDF8] space-y-1">
                {ui.runUnlockedAchievements.map((ach) => (
                  <div
                    key={ach.id}
                    className="flex items-center justify-between gap-2 text-xs font-extrabold text-[#0C4A6E]"
                  >
                    <span className="truncate">★ {ach.title}</span>
                    <span className="text-[#0284C7] shrink-0 tabular-nums">
                      +{ach.diamondReward} ◆
                    </span>
                  </div>
                ))}
              </div>
            )}

            <div className="mt-4 flex gap-2">
              <button
                type="button"
                onClick={() => {
                  soundEngine.play('swoosh');
                  setLeaderboardTab('ranking');
                  setShowLeaderboardModal(true);
                }}
                className="px-3.5 min-h-[48px] h-12 rounded-[14px] bg-[#F1F5F9] border border-[#1E3A5F]/15 text-[#15325B] font-black text-xs shadow-[0_4px_0_#CBD5E1] active:translate-y-0.5 cursor-pointer whitespace-nowrap"
              >
                🏆 #{playerEconomyRow?.rank ?? '-'}
              </button>
              <button
                type="button"
                onClick={startNewRunImmediately}
                className="flex-1 min-h-[48px] h-12 rounded-[14px] bg-[#E53E3E] text-white font-black text-base tracking-wide shadow-[0_4px_0_#B91C1C] active:translate-y-0.5 cursor-pointer whitespace-nowrap"
              >
                Play Again
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Daily Challenge Score Comparison Modal */}
      {showDailyBoard && (
        <div className="absolute inset-0 z-40 bg-[#15325B]/45 backdrop-blur-[2px] flex items-center justify-center p-4">
          <div className="w-full max-w-[380px] max-h-[88dvh] overflow-y-auto p-4 sm:p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)]">
            <div className="flex items-start justify-between gap-3">
              <div className="min-w-0">
                <p className="text-[11px] font-extrabold tracking-widest text-[#F59E0B] uppercase">
                  Daily Challenge · {dailyCourse.dateKey}
                </p>
                <h2 className="text-xl font-black text-[#15325B] truncate">
                  {dailyCourse.title}
                </h2>
                <p className="text-[11px] font-bold text-[#64748B] tabular-nums">
                  Seed #{dailyCourse.seed.toString(16).toUpperCase()} · Reset in{' '}
                  {dailyCountdown}
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowDailyBoard(false)}
                className="px-3 py-2 min-h-[38px] rounded-xl bg-[#F1F5F9] text-[#15325B] text-xs font-extrabold hover:bg-[#E2E8F0] cursor-pointer shrink-0 whitespace-nowrap"
              >
                Close
              </button>
            </div>

            <div className="mt-3 grid grid-cols-3 gap-2 text-center">
              <div className="p-2 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/12">
                <div className="text-[10px] font-extrabold text-[#64748B]">
                  DAILY BEST
                </div>
                <div className="text-lg font-black text-[#15325B] tabular-nums">
                  {ui.dailyStorage.bestScore}
                </div>
              </div>
              <div className="p-2 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/12">
                <div className="text-[10px] font-extrabold text-[#64748B]">
                  YOUR RANK
                </div>
                <div className="text-lg font-black text-[#0EA5E9] tabular-nums">
                  {playerBestDailyRow ? `#${playerBestDailyRow.rank}` : '—'}
                </div>
              </div>
              <div className="p-2 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/12">
                <div className="text-[10px] font-extrabold text-[#64748B]">
                  ATTEMPTS
                </div>
                <div className="text-lg font-black text-[#15325B] tabular-nums">
                  {ui.dailyStorage.attempts}
                </div>
              </div>
            </div>

            <div className="mt-3 space-y-1.5">
              {dailyLeaderboard.map((row) => (
                <div
                  key={row.id}
                  className={`flex items-center justify-between px-3 py-2 rounded-xl border ${
                    row.isPlayerBest
                      ? 'bg-[#FEF3C7] border-[#F59E0B]'
                      : row.isPlayer
                        ? 'bg-[#E0F2FE] border-[#0EA5E9]/50'
                        : 'bg-[#F8FAFC] border-[#1E3A5F]/10'
                  }`}
                >
                  <div className="flex items-center gap-2.5 min-w-0">
                    <span
                      className={`w-6 h-6 rounded-full flex items-center justify-center text-[11px] font-black shrink-0 tabular-nums ${
                        row.rank === 1
                          ? 'bg-[#F59E0B] text-white'
                          : row.isPlayer
                            ? 'bg-[#0EA5E9] text-white'
                            : 'bg-[#E2E8F0] text-[#475569]'
                      }`}
                    >
                      {row.rank}
                    </span>
                    <div className="min-w-0">
                      <div className="text-xs font-extrabold text-[#15325B] truncate">
                        {row.name}
                      </div>
                      <div className="text-[10.5px] font-bold text-[#64748B] truncate">
                        {row.subtitle}
                        {row.skin ? ` · ${BIRD_SKINS[row.skin].label}` : ''}
                      </div>
                    </div>
                  </div>
                  <span className="text-base font-black text-[#15325B] tabular-nums ml-2 shrink-0">
                    {row.score}
                  </span>
                </div>
              ))}
            </div>

            <div className="mt-4 flex gap-2">
              <button
                type="button"
                onClick={() => {
                  stateRef.current.mode = 'dailyChallenge';
                  startNewRunImmediately();
                }}
                className="flex-1 min-h-[44px] h-11 rounded-[12px] bg-[#0EA5E9] text-white font-black text-sm shadow-[0_3px_0_#0369A1] active:translate-y-0.5 cursor-pointer whitespace-nowrap"
              >
                Play Today&apos;s Seed
              </button>
            </div>
          </div>
        </div>
      )}

      {showMapsScreen && (
        <MapsScreen
          selectedMap={ui.gameMap}
          selectedBird={ui.skin}
          diamonds={ui.diamonds}
          totalPillars={ui.totalPillars}
          unlockedMaps={ui.unlockedMaps}
          onUnlockMap={(mapKey) => {
            const s = stateRef.current;
            const res = unlockMapWithDiamonds(
              mapKey,
              s.diamonds,
              s.unlockedMaps
            );
            if (!res.ok) return false;
            s.diamonds = res.diamonds;
            s.unlockedMaps = res.unlockedIds;
            saveDiamonds(s.diamonds);
            saveUnlockedMaps(s.unlockedMaps);
            s.gameMap = mapKey;
            saveSelectedMap(mapKey);

            // Evaluate achievements after map unlock
            const unlockedBirdsCount =
              BIRD_SKIN_ORDER.filter((b) => isBirdUnlocked(b, s.purchasedBirds))
                .length +
              PREMIUM_BIRD_SKIN_ORDER.filter((p) =>
                isPremiumSkinUnlocked(p, s.purchasedBirds)
              ).length;
            const unlockedMapsCountNow = GAME_MAP_ORDER.filter((m) =>
              isMapUnlocked(m, s.unlockedMaps)
            ).length;
            const { newlyUnlocked, bonusDiamonds } = evaluateNewAchievements(
              {
                totalPillars: s.totalPillars,
                bestScore: s.bestScore,
                goldenHearts: s.goldenHearts,
                unlockedBirdsCount,
                unlockedMapsCount: unlockedMapsCountNow,
              },
              s.unlockedAchievements
            );
            if (newlyUnlocked.length > 0) {
              s.unlockedAchievements = [
                ...s.unlockedAchievements,
                ...newlyUnlocked.map((a) => a.id),
              ];
              saveAchievements(s.unlockedAchievements);
              if (bonusDiamonds > 0) {
                s.diamonds += bonusDiamonds;
                saveDiamonds(s.diamonds);
              }
            }
            soundEngine.play('milestone');
            syncUi();
            return true;
          }}
          onSelectMap={(mapKey) => {
            if (!isMapUnlocked(mapKey, stateRef.current.unlockedMaps)) return;
            soundEngine.play('swoosh');
            saveSelectedMap(mapKey);
            stateRef.current.gameMap = mapKey;
            setShowMapsScreen(false);
            syncUi();
          }}
          onBack={() => {
            soundEngine.play('swoosh');
            setShowMapsScreen(false);
          }}
        />
      )}

      {showBirdsScreen && (
        <BirdsScreen
          selectedBird={ui.skin}
          selectedPremiumSkin={ui.premiumSkin}
          selectedMap={ui.gameMap}
          diamonds={ui.diamonds}
          totalHearts={ui.totalHearts}
          purchasedBirds={ui.purchasedBirds}
          birdUpgrades={ui.birdUpgrades}
          onSelectBird={(birdKey) => {
            if (!isBirdUnlocked(birdKey, stateRef.current.purchasedBirds)) return;
            saveSelectedBird(birdKey);
            saveSelectedPremiumBird(null);
            soundEngine.setSkin(birdKey, BIRD_SKINS[birdKey].pitchScale);
            soundEngine.play('flap');
            stateRef.current.skin = birdKey;
            stateRef.current.premiumSkin = null;
            setShowBirdsScreen(false);
            syncUi();
          }}
          onSelectPremiumSkin={(premSkin) => {
            if (
              !isPremiumSkinUnlocked(premSkin, stateRef.current.purchasedBirds)
            ) {
              return;
            }
            saveSelectedPremiumBird(premSkin);
            soundEngine.setSkin(
              stateRef.current.skin,
              PREMIUM_BIRD_SKINS[premSkin].pitchScale
            );
            soundEngine.play('flap');
            stateRef.current.premiumSkin = premSkin;
            setShowBirdsScreen(false);
            syncUi();
          }}
          onPurchaseBird={(birdKey) => {
            const s = stateRef.current;
            const res = unlockBirdWithDiamonds(
              birdKey,
              s.diamonds,
              s.purchasedBirds
            );
            if (!res.ok) return false;
            s.diamonds = res.diamonds;
            s.purchasedBirds = res.unlockedIds;
            saveDiamonds(s.diamonds);
            savePurchasedBirds(s.purchasedBirds);
            s.skin = birdKey;
            s.premiumSkin = null;
            saveSelectedBird(birdKey);
            saveSelectedPremiumBird(null);
            soundEngine.setSkin(birdKey, BIRD_SKINS[birdKey].pitchScale);

            const unlockedBirdsCountNow =
              BIRD_SKIN_ORDER.filter((b) => isBirdUnlocked(b, s.purchasedBirds))
                .length +
              PREMIUM_BIRD_SKIN_ORDER.filter((p) =>
                isPremiumSkinUnlocked(p, s.purchasedBirds)
              ).length;
            const unlockedMapsCountNow = GAME_MAP_ORDER.filter((m) =>
              isMapUnlocked(m, s.unlockedMaps)
            ).length;
            const { newlyUnlocked, bonusDiamonds } = evaluateNewAchievements(
              {
                totalPillars: s.totalPillars,
                bestScore: s.bestScore,
                goldenHearts: s.goldenHearts,
                unlockedBirdsCount: unlockedBirdsCountNow,
                unlockedMapsCount: unlockedMapsCountNow,
              },
              s.unlockedAchievements
            );
            if (newlyUnlocked.length > 0) {
              s.unlockedAchievements = [
                ...s.unlockedAchievements,
                ...newlyUnlocked.map((a) => a.id),
              ];
              saveAchievements(s.unlockedAchievements);
              if (bonusDiamonds > 0) {
                s.diamonds += bonusDiamonds;
                saveDiamonds(s.diamonds);
              }
            }
            soundEngine.play('milestone');
            syncUi();
            return true;
          }}
          onPurchasePremiumSkin={(premSkin) => {
            const s = stateRef.current;
            const res = unlockBirdWithDiamonds(
              premSkin,
              s.diamonds,
              s.purchasedBirds
            );
            if (!res.ok) return false;
            s.diamonds = res.diamonds;
            s.purchasedBirds = res.unlockedIds;
            saveDiamonds(s.diamonds);
            savePurchasedBirds(s.purchasedBirds);
            s.premiumSkin = premSkin;
            saveSelectedPremiumBird(premSkin);
            soundEngine.setSkin(
              s.skin,
              PREMIUM_BIRD_SKINS[premSkin].pitchScale
            );

            const unlockedBirdsCountNow =
              BIRD_SKIN_ORDER.filter((b) => isBirdUnlocked(b, s.purchasedBirds))
                .length +
              PREMIUM_BIRD_SKIN_ORDER.filter((p) =>
                isPremiumSkinUnlocked(p, s.purchasedBirds)
              ).length;
            const unlockedMapsCountNow = GAME_MAP_ORDER.filter((m) =>
              isMapUnlocked(m, s.unlockedMaps)
            ).length;
            const { newlyUnlocked, bonusDiamonds } = evaluateNewAchievements(
              {
                totalPillars: s.totalPillars,
                bestScore: s.bestScore,
                goldenHearts: s.goldenHearts,
                unlockedBirdsCount: unlockedBirdsCountNow,
                unlockedMapsCount: unlockedMapsCountNow,
              },
              s.unlockedAchievements
            );
            if (newlyUnlocked.length > 0) {
              s.unlockedAchievements = [
                ...s.unlockedAchievements,
                ...newlyUnlocked.map((a) => a.id),
              ];
              saveAchievements(s.unlockedAchievements);
              if (bonusDiamonds > 0) {
                s.diamonds += bonusDiamonds;
                saveDiamonds(s.diamonds);
              }
            }
            soundEngine.play('milestone');
            syncUi();
            return true;
          }}
          onUpgradeBird={(birdId) => {
            const s = stateRef.current;
            const res = upgradeBirdWithDiamonds(
              birdId,
              s.diamonds,
              s.birdUpgrades
            );
            if (!res.ok) return false;
            s.diamonds = res.diamonds;
            s.birdUpgrades = res.upgrades;
            saveDiamonds(s.diamonds);
            saveBirdUpgrades(s.birdUpgrades);
            soundEngine.play('milestone');
            syncUi();
            return true;
          }}
          onBack={() => {
            soundEngine.play('swoosh');
            setShowBirdsScreen(false);
          }}
        />
      )}

      {showLeaderboardModal && (
        <div className="absolute inset-0 z-40 bg-[#15325B]/45 backdrop-blur-[2px] flex items-center justify-center p-4">
          <div className="w-full max-w-[430px] max-h-[88dvh] overflow-y-auto p-4 sm:p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)]">
            <div className="flex items-start justify-between gap-3">
              <div className="min-w-0">
                <p className="text-[11px] font-extrabold tracking-widest text-[#0284C7] uppercase">
                  Progression &amp; Economy
                </p>
                <h2 className="text-xl font-black text-[#15325B] truncate">
                  Leaderboard &amp; Milestones
                </h2>
                <p className="text-[11px] font-bold text-[#64748B]">
                  Ranked by: Highest Lv → Lowest ♥ → Highest ◆ → Achievements
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowLeaderboardModal(false)}
                className="px-3 py-2 min-h-[38px] rounded-xl bg-[#F1F5F9] text-[#15325B] text-xs font-extrabold hover:bg-[#E2E8F0] cursor-pointer shrink-0 whitespace-nowrap"
              >
                Close
              </button>
            </div>

            <div className="mt-3 grid grid-cols-2 gap-1.5 p-1 rounded-xl bg-[#F1F5F9] border border-[#1E3A5F]/10">
              <button
                type="button"
                onClick={() => setLeaderboardTab('ranking')}
                className={`py-2 rounded-lg text-xs font-extrabold cursor-pointer ${
                  leaderboardTab === 'ranking'
                    ? 'bg-[#15325B] text-white shadow-sm'
                    : 'text-[#15325B]'
                }`}
              >
                Leaderboard (#{playerEconomyRow?.rank ?? '-'})
              </button>
              <button
                type="button"
                onClick={() => setLeaderboardTab('achievements')}
                className={`py-2 rounded-lg text-xs font-extrabold cursor-pointer ${
                  leaderboardTab === 'achievements'
                    ? 'bg-[#0284C7] text-white shadow-sm'
                    : 'text-[#15325B]'
                }`}
              >
                Achievements ({ui.unlockedAchievements.length}/{ACHIEVEMENTS.length})
              </button>
            </div>

            {leaderboardTab === 'ranking' ? (
              <div className="mt-3 space-y-1.5">
                {economyLeaderboard.map((row) => (
                  <div
                    key={row.id}
                    className={`flex items-center justify-between gap-2 px-3 py-2 rounded-xl border ${
                      row.isPlayer
                        ? 'bg-[#E0F2FE] border-[#0284C7]'
                        : 'bg-[#F8FAFC] border-[#1E3A5F]/10'
                    }`}
                  >
                    <div className="flex items-center gap-2.5 min-w-0">
                      <span
                        className={`w-6 h-6 rounded-full flex items-center justify-center text-[11px] font-black shrink-0 tabular-nums ${
                          row.rank === 1
                            ? 'bg-[#F59E0B] text-white'
                            : row.isPlayer
                              ? 'bg-[#0284C7] text-white'
                              : 'bg-[#E2E8F0] text-[#475569]'
                        }`}
                      >
                        {row.rank}
                      </span>
                      <div className="min-w-0">
                        <div className="text-xs font-extrabold text-[#15325B] truncate">
                          {row.name}
                          {row.isPlayer ? ' (You)' : ''}
                        </div>
                        <div className="text-[10.5px] font-bold text-[#64748B] truncate tabular-nums">
                          {row.achievementsCount} ach · Best {row.bestScore} ·{' '}
                          {row.totalPillars}p
                        </div>
                      </div>
                    </div>
                    <div className="flex items-center gap-1.5 shrink-0 text-[11px] font-black tabular-nums">
                      <span className="px-1.5 py-0.5 rounded bg-[#15325B] text-white">
                        LV {row.level}
                      </span>
                      <span className="px-1.5 py-0.5 rounded bg-[#FFF1F2] text-[#E5253A] border border-[#FECDD3]">
                        {row.heartsRemaining} ♥
                      </span>
                      <span className="px-1.5 py-0.5 rounded bg-[#E0F2FE] text-[#0284C7] border border-[#BAE6FD]">
                        {row.diamonds.toLocaleString()} ◆
                      </span>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <div className="mt-3 space-y-1.5">
                {ACHIEVEMENTS.map((ach) => {
                  const unlocked = ui.unlockedAchievements.includes(ach.id);
                  return (
                    <div
                      key={ach.id}
                      className={`flex items-center justify-between gap-2 px-3 py-2 rounded-xl border ${
                        unlocked
                          ? 'bg-[#F0FDF4] border-[#22C55E]/60'
                          : 'bg-[#F8FAFC] border-[#1E3A5F]/10'
                      }`}
                    >
                      <div className="min-w-0">
                        <div className="text-xs font-extrabold text-[#15325B] truncate">
                          {unlocked ? '✓ ' : ''}
                          {ach.title}
                        </div>
                        <div className="text-[10.5px] font-bold text-[#64748B] truncate">
                          {ach.description}
                        </div>
                      </div>
                      <span
                        className={`px-2 py-1 rounded-lg text-[11px] font-black shrink-0 tabular-nums ${
                          unlocked
                            ? 'bg-[#22C55E] text-white'
                            : 'bg-[#E0F2FE] text-[#0284C7]'
                        }`}
                      >
                        {unlocked ? 'Claimed' : `+${ach.diamondReward} ◆`}
                      </span>
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        </div>
      )}

      {showRankLadder && (
        <RankLadderModal
          goldenHearts={ui.goldenHearts}
          onClose={() => setShowRankLadder(false)}
        />
      )}
    </div>
  );
}

export default App;
