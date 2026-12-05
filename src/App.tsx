import { useCallback, useEffect, useRef, useState } from 'react';
import { CoinIcon } from './components/CoinIcon';
import { DiamondIcon } from './components/DiamondIcon';
import { HeartIcon } from './components/HeartIcon';
import { HomeDashboard } from './components/HomeDashboard';
import {
  OfflineIndicator,
  PWAInstallButton,
} from './components/PWAInstallButton';
import {
  CoinRewardsModal,
  LevelProgressModal,
} from './components/LobbyModals';
import {
  LevelUp3DShowcase,
  RankBadgeIcon,
  RankLadderModal,
  RankProgressCardButton,
  RankUp3DShowcase,
} from './components/RankBadgeModal';
import { SettingsModal } from './components/SettingsModal';
import { SplashInitResult, SplashScreen } from './components/SplashScreen';
import { StoreScreen, StoreTab } from './components/StoreScreen';
import {
  createSeededRng,
  DailyChallengeStorage,
  getCountdownToReset,
  getDailyCourseProfile,
  getDailyDateKey,
  loadDailyStorage,
  recordDailyRun,
} from './game/daily';
import { renderFlappyScene } from './game/renderer3d';
import {
  flushPlayerProgress,
  initProgressPersistence,
  loadPlayerProgressSnapshot,
  saveAchievements,
  saveBestDistance,
  saveBestScore,
  saveBgmEnabled,
  saveBirdUpgrades,
  saveCurrentLevel,
  saveDiamonds,
  saveDifficulty,
  saveGoldenCoins,
  saveGraphicsQuality,
  saveHighestLevel,
  saveLifelinesToReachLevel,
  saveMode,
  saveMuted,
  savePurchasedBirds,
  saveSelectedBird,
  saveSelectedMap,
  saveSelectedPremiumBird,
  saveSfxEnabled,
  saveTotalDiamondsCollected,
  saveTotalDistance,
  saveTotalLifelinesUsed,
  saveTotalPillars,
  saveUnlockedMaps,
  soundEngine,
} from './game/sfx';
import {
  ACHIEVEMENTS,
  AchievementDef,
  applyDifficultyToGameModes,
  BIRD_SKIN_ORDER,
  BIRD_SKINS,
  BirdSkin,
  coinBobAmplitudeForLevel,
  coinBobSpeedForLevel,
  coinCollectRadiusForLevel,
  CoinPickup,
  coinVerticalOffsetForLevel,
  diamondBobAmplitudeForLevel,
  diamondBobSpeedForLevel,
  diamondCollectRadiusForLevel,
  diamondDropChanceForLevel,
  diamondJackpotChanceForLevel,
  DiamondPickup,
  diamondVerticalOffsetForLevel,
  DIFFICULTIES,
  DifficultyLevel,
  distanceMetersFromScroll,
  evaluateNewAchievements,
  FlapParticle,
  FloatingFeedback,
  GAME_MAP_ORDER,
  GAME_MODES,
  GameMap,
  GameMode,
  GamePhase,
  getBirdUpgradeLevel,
  GraphicsQuality,
  getMapConfig,
  getModeConfig,
  getObstacleHeartDamage,
  getPipeBoundsAt,
  getRankBadgeFromGoldenCoins,
  getRankDifficultySummary,
  isBirdUnlocked,
  isHomeTurfMatch,
  isMapUnlocked,
  isPremiumSkinUnlocked,
  levelFromTotalPillars,
  MAX_LIFELINE_HEARTS,
  ObstacleKind,
  PHYSICS,
  pillarsIntoCurrentLevel,
  pillarsPerDiamondForLevel,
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

function resolveSelectedMap(saved: string, unlockedMaps: readonly string[]): GameMap {
  if (saved && GAME_MAP_ORDER.includes(saved as GameMap)) {
    const mapKey = saved as GameMap;
    if (isMapUnlocked(mapKey, unlockedMaps)) return mapKey;
  }
  return 'skyPastel';
}

function resolveSelectedBird(saved: string, purchasedBirds: readonly string[]): BirdSkin {
  if (saved && saved in BIRD_SKINS) {
    const bird = saved as BirdSkin;
    if (isBirdUnlocked(bird, purchasedBirds)) return bird;
  }
  return 'skyCap';
}

function resolveSelectedPremiumSkin(
  saved: string | null,
  purchasedBirds: readonly string[]
): PremiumBirdSkin | null {
  if (saved && saved in PREMIUM_BIRD_SKINS) {
    const skin = saved as PremiumBirdSkin;
    if (isPremiumSkinUnlocked(skin, purchasedBirds)) return skin;
  }
  return null;
}

function resolveDifficulty(saved: string): DifficultyLevel {
  if (saved === 'easy' || saved === 'normal' || saved === 'hard') {
    applyDifficultyToGameModes(saved);
    return saved;
  }
  applyDifficultyToGameModes('normal');
  return 'normal';
}

function resolveMode(saved: string): GameMode {
  if (saved === 'heartRun') return 'coinRun';
  if (saved in GAME_MODES) {
    return saved as GameMode;
  }
  return 'coinRun';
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
  hearts: number;
  bestDistance: number;
  totalDistance: number;
  distanceMeters: number;
  coinsCollectedRun: number;
  goldenCoins: number;
  goldenCoinsEarnedRun: number;
  diamonds: number;
  totalDiamondsCollected: number;
  diamondsEarnedRun: number;
  totalPillars: number;
  pillarsClearedRun: number;
  totalLifelinesUsed: number;
  lifelinesToReachLevel: number;
  unlockedMaps: string[];
  purchasedBirds: string[];
  birdUpgrades: Record<string, number>;
  unlockedAchievements: string[];
  runUnlockedAchievements: AchievementDef[];
  playerLevel: number;
  highestLevel: number;
  levelUpHoldTimer: number;
  levelShowcaseKey: number;
  levelBannerTimer: number;
  bannerLevel: number;
  bannerPrevLevel: number | null;
  bannerAchievementText: string | null;
  rankBannerTimer: number;
  bannerRank: RankBadge | null;
  bannerPrevRank: RankBadge | null;
  rankShowcaseKey: number;
  runUnlockedRank: RankBadge | null;
  isNewBest: boolean;
  isNewDailyBest: boolean;
  dailyStorage: DailyChallengeStorage;
  muted: boolean;
  sfxEnabled: boolean;
  bgmEnabled: boolean;
  graphicsQuality: GraphicsQuality;
  speedMultiplier: number;
  scorePop: number;
}

function AnimatedCounter({
  value,
  format = false,
}: {
  value: number;
  format?: boolean;
}) {
  const [display, setDisplay] = useState(value);
  const displayRef = useRef(value);
  displayRef.current = display;

  useEffect(() => {
    const prefersReduced =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    if (prefersReduced || value === displayRef.current) {
      setDisplay(value);
      return;
    }
    if (value < displayRef.current) {
      setDisplay(value);
      return;
    }

    const from = displayRef.current;
    const to = value;
    const start = performance.now();
    const duration = 220;
    let rafId = 0;

    const tick = (now: number) => {
      const t = Math.min(1, (now - start) / duration);
      const eased = 1 - Math.pow(1 - t, 3);
      const next = Math.round(from + (to - from) * eased);
      setDisplay(next);
      if (t < 1) {
        rafId = window.requestAnimationFrame(tick);
      }
    };

    rafId = window.requestAnimationFrame(tick);
    return () => window.cancelAnimationFrame(rafId);
  }, [value]);

  return <>{format ? display.toLocaleString() : display}</>;
}

export function App() {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const containerRef = useRef<HTMLDivElement | null>(null);

  const [splashDone, setSplashDone] = useState(false);
  const [mutePopping, setMutePopping] = useState(false);
  const [showDailyBoard, setShowDailyBoard] = useState(false);
  const [showStoreScreen, setShowStoreScreen] = useState(false);
  const [storeInitialTab, setStoreInitialTab] = useState<StoreTab>('maps');
  const [showHomeScreen, setShowHomeScreen] = useState(false);
  const [showRankLadder, setShowRankLadder] = useState(false);
  const [showLevelModal, setShowLevelModal] = useState(false);
  const [showCoinsModal, setShowCoinsModal] = useState(false);
  const [showAchievementsModal, setShowAchievementsModal] = useState(false);
  const [showSettingsModal, setShowSettingsModal] = useState(false);
  const [levelPopping, setLevelPopping] = useState(false);
  const [rankPopping, setRankPopping] = useState(false);
  const prevHudLevelRef = useRef<number | null>(null);
  const prevHudRankIdRef = useRef<string | null>(null);
  const [dailyCountdown, setDailyCountdown] = useState(() =>
    getCountdownToReset()
  );
  const mutePopTimerRef = useRef<number | null>(null);

  const initialSnap = useRef(loadPlayerProgressSnapshot());
  const initialGoldenCoins = useRef<number>(initialSnap.current.goldenCoins);
  const initialDiamonds = useRef<number>(initialSnap.current.diamonds);
  const initialTotalDiamondsCollected = useRef<number>(
    initialSnap.current.totalDiamondsCollected
  );
  const initialTotalPillars = useRef<number>(initialSnap.current.totalPillars);
  const initialTotalLifelinesUsed = useRef<number>(
    initialSnap.current.totalLifelinesUsed
  );
  const initialLifelinesToReachLevel = useRef<number>(
    initialSnap.current.lifelinesToReachLevel
  );
  const initialBestDistance = useRef<number>(initialSnap.current.bestDistance);
  const initialTotalDistance = useRef<number>(initialSnap.current.totalDistance);
  const initialRestoredLevel = useRef<number>(
    Math.max(
      levelFromTotalPillars(initialSnap.current.totalPillars),
      initialSnap.current.currentLevel,
      initialSnap.current.highestLevel
    )
  );
  const initialUnlockedMaps = useRef<string[]>(
    initialSnap.current.unlockedMaps
  );
  const initialPurchasedBirds = useRef<string[]>(
    initialSnap.current.purchasedBirds
  );
  const initialBirdUpgrades = useRef<Record<string, number>>(
    initialSnap.current.birdUpgrades
  );
  const initialUnlockedAchievements = useRef<string[]>(
    initialSnap.current.unlockedAchievements
  );
  const initialMap = useRef<GameMap>(
    resolveSelectedMap(
      initialSnap.current.selectedMap,
      initialSnap.current.unlockedMaps
    )
  );
  const initialBird = useRef<BirdSkin>(
    resolveSelectedBird(
      initialSnap.current.selectedBird,
      initialSnap.current.purchasedBirds
    )
  );
  const initialPremiumSkin = useRef<PremiumBirdSkin | null>(
    resolveSelectedPremiumSkin(
      initialSnap.current.selectedPremiumBird,
      initialSnap.current.purchasedBirds
    )
  );
  const initialDifficulty = useRef<DifficultyLevel>(
    resolveDifficulty(initialSnap.current.difficulty)
  );
  const initialMode = useRef<GameMode>(resolveMode(initialSnap.current.mode));
  const initialMuted = useRef<boolean>(initialSnap.current.muted);
  const initialSfxEnabled = useRef<boolean>(initialSnap.current.sfxEnabled);
  const initialBgmEnabled = useRef<boolean>(initialSnap.current.bgmEnabled);
  const initialGraphicsQuality = useRef<GraphicsQuality>(
    initialSnap.current.graphicsQuality
  );
  const initialDailyDateKey = useRef<string>(getDailyDateKey());
  const initialDailyStorage = useRef<DailyChallengeStorage>(
    loadDailyStorage(initialDailyDateKey.current)
  );

  useEffect(() => {
    soundEngine.muted = initialMuted.current;
    soundEngine.sfxEnabled = initialSfxEnabled.current;
    soundEngine.bgmEnabled = initialBgmEnabled.current;
    const active = resolveActiveBirdCapabilities(
      initialBird.current,
      initialPremiumSkin.current,
      getBirdUpgradeLevel(
        initialPremiumSkin.current ?? initialBird.current,
        initialBirdUpgrades.current
      )
    );
    soundEngine.setSkin(initialBird.current, active.pitchScale);
    const cleanupPersistence = initProgressPersistence();
    return () => {
      cleanupPersistence();
    };
  }, []);

  const [ui, setUi] = useState<UiSnapshot>(() => ({
    phase: 'ready',
    mode: initialMode.current,
    difficulty: initialDifficulty.current,
    skin: initialBird.current,
    premiumSkin: initialPremiumSkin.current,
    gameMap: initialMap.current,
    score: 0,
    bestScore: initialSnap.current.bestScore,
    hearts: MAX_LIFELINE_HEARTS,
    bestDistance: initialBestDistance.current,
    totalDistance: initialTotalDistance.current,
    distanceMeters: 0,
    coinsCollectedRun: 0,
    goldenCoins: initialGoldenCoins.current,
    goldenCoinsEarnedRun: 0,
    diamonds: initialDiamonds.current,
    totalDiamondsCollected: initialTotalDiamondsCollected.current,
    diamondsEarnedRun: 0,
    totalPillars: initialTotalPillars.current,
    pillarsClearedRun: 0,
    totalLifelinesUsed: initialTotalLifelinesUsed.current,
    lifelinesToReachLevel: initialLifelinesToReachLevel.current,
    unlockedMaps: initialUnlockedMaps.current,
    purchasedBirds: initialPurchasedBirds.current,
    birdUpgrades: initialBirdUpgrades.current,
    unlockedAchievements: initialUnlockedAchievements.current,
    runUnlockedAchievements: [],
    playerLevel: initialRestoredLevel.current,
    highestLevel: initialRestoredLevel.current,
    levelUpHoldTimer: 0,
    levelShowcaseKey: 0,
    levelBannerTimer: 0,
    bannerLevel: initialRestoredLevel.current,
    bannerPrevLevel: null,
    bannerAchievementText: null,
    rankBannerTimer: 0,
    bannerRank: null,
    bannerPrevRank: null,
    rankShowcaseKey: 0,
    runUnlockedRank: null,
    isNewBest: false,
    isNewDailyBest: false,
    dailyStorage: initialDailyStorage.current,
    muted: initialMuted.current,
    sfxEnabled: initialSfxEnabled.current,
    bgmEnabled: initialBgmEnabled.current,
    graphicsQuality: initialGraphicsQuality.current,
    speedMultiplier: 1,
    scorePop: 0,
  }));

  const stateRef = useRef({
    width: 800,
    height: 600,
    elapsedTime: 0,
    worldScroll: 0,
    runDistanceOffset: 0,
    distanceMeters: 0,
    bestDistance: initialBestDistance.current,
    totalDistance: initialTotalDistance.current,
    graphicsQuality: initialGraphicsQuality.current,
    phase: 'ready' as GamePhase,
    mode: initialMode.current,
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
    bestScore: initialSnap.current.bestScore,
    hearts: MAX_LIFELINE_HEARTS,
    invulnTimer: 0,
    currentLevel: initialRestoredLevel.current,
    highestLevel: initialRestoredLevel.current,
    coinsCollectedRun: 0,
    pillarsSinceLastCoin: 0,
    pillarsSinceLastDiamond: 0,
    coinSpawnsCount: 0,
    diamondSpawnsCount: 0,
    goldenCoins: initialGoldenCoins.current,
    goldenCoinsEarnedRun: 0,
    diamonds: initialDiamonds.current,
    totalDiamondsCollected: initialTotalDiamondsCollected.current,
    diamondsEarnedRun: 0,
    totalPillars: initialTotalPillars.current,
    pillarsClearedRun: 0,
    totalLifelinesUsed: initialTotalLifelinesUsed.current,
    lifelinesToReachLevel: initialLifelinesToReachLevel.current,
    unlockedMaps: initialUnlockedMaps.current,
    purchasedBirds: initialPurchasedBirds.current,
    birdUpgrades: initialBirdUpgrades.current,
    unlockedAchievements: initialUnlockedAchievements.current,
    runUnlockedAchievements: [] as AchievementDef[],
    levelUpHoldTimer: 0,
    levelUpGraceTimer: 0,
    levelShowcaseKey: 0,
    levelBannerTimer: 0,
    bannerLevel: initialRestoredLevel.current,
    bannerPrevLevel: null as number | null,
    bannerAchievementText: null as string | null,
    rankBannerTimer: 0,
    bannerRank: null as RankBadge | null,
    bannerPrevRank: null as RankBadge | null,
    rankShowcaseKey: 0,
    runUnlockedRank: null as RankBadge | null,
    pipesSpawnedCount: 0,
    isNewBest: false,
    isNewDailyBest: false,
    dailyDateKey: initialDailyDateKey.current,
    dailyStorage: initialDailyStorage.current,
    dailyRng: createSeededRng(
      getDailyCourseProfile(initialDailyDateKey.current).seed
    ),
    gameOverCooldown: 0,
    flashAlpha: 0,
    shakeTimer: 0,
    shakeX: 0,
    shakeY: 0,
    pipes: [] as PipePair[],
    coins: [] as CoinPickup[],
    diamondPickups: [] as DiamondPickup[],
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
      getBirdUpgradeLevel(s.premiumSkin ?? s.skin, s.birdUpgrades)
    );
  }, []);

  const syncUi = useCallback(() => {
    const s = stateRef.current;
    const cfg = GAME_MODES[s.mode];
    const birdCfg = resolveActiveBirdCapabilities(
      s.skin,
      s.premiumSkin,
      getBirdUpgradeLevel(s.premiumSkin ?? s.skin, s.birdUpgrades)
    );
    const mapCfg = getMapConfig(s.gameMap);
    const rank = getRankBadgeFromGoldenCoins(s.goldenCoins);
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
      hearts: s.hearts,
      bestDistance: s.bestDistance,
      totalDistance: s.totalDistance,
      distanceMeters: s.distanceMeters,
      coinsCollectedRun: s.coinsCollectedRun,
      goldenCoins: s.goldenCoins,
      goldenCoinsEarnedRun: s.goldenCoinsEarnedRun,
      diamonds: s.diamonds,
      totalDiamondsCollected: s.totalDiamondsCollected,
      diamondsEarnedRun: s.diamondsEarnedRun,
      totalPillars: s.totalPillars,
      pillarsClearedRun: s.pillarsClearedRun,
      totalLifelinesUsed: s.totalLifelinesUsed,
      lifelinesToReachLevel: s.lifelinesToReachLevel,
      unlockedMaps: s.unlockedMaps,
      purchasedBirds: s.purchasedBirds,
      birdUpgrades: s.birdUpgrades,
      unlockedAchievements: s.unlockedAchievements,
      runUnlockedAchievements: s.runUnlockedAchievements,
      playerLevel: Math.max(
        levelFromTotalPillars(s.totalPillars),
        s.currentLevel
      ),
      highestLevel: s.highestLevel,
      levelUpHoldTimer: s.levelUpHoldTimer,
      levelShowcaseKey: s.levelShowcaseKey,
      levelBannerTimer: s.levelBannerTimer,
      bannerLevel: s.bannerLevel,
      bannerPrevLevel: s.bannerPrevLevel,
      bannerAchievementText: s.bannerAchievementText,
      rankBannerTimer: s.rankBannerTimer,
      bannerRank: s.bannerRank,
      bannerPrevRank: s.bannerPrevRank,
      rankShowcaseKey: s.rankShowcaseKey,
      runUnlockedRank: s.runUnlockedRank,
      isNewBest: s.isNewBest,
      isNewDailyBest: s.isNewDailyBest,
      dailyStorage: s.dailyStorage,
      muted: soundEngine.muted,
      sfxEnabled: soundEngine.sfxEnabled,
      bgmEnabled: soundEngine.bgmEnabled,
      graphicsQuality: s.graphicsQuality,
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

    const mapCfg = getMapConfig(s.gameMap);
    const rank = getRankBadgeFromGoldenCoins(s.goldenCoins);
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

    const playerLevel = Math.max(
      levelFromTotalPillars(s.totalPillars),
      s.currentLevel
    );

    // Golden Coins spawn cleanly along the flight path
    s.pillarsSinceLastCoin += 1;
    const coinInterval = cfg.coinsEnabled
      ? PHYSICS.goldenCoinSpawnInterval
      : PHYSICS.classicGoldenCoinPillars;
    let spawnedCoinOnPipe = false;
    if (s.pillarsSinceLastCoin >= coinInterval) {
      s.pillarsSinceLastCoin = 0;
      s.coinSpawnsCount += 1;
      spawnedCoinOnPipe = true;
      const coinCenterY = Math.max(
        58,
        Math.min(
          groundTop - 58,
          kind === 'skyDrone'
            ? gapY > groundTop * 0.5
              ? gapY - 76
              : gapY + 76
            : gapY +
              coinVerticalOffsetForLevel(playerLevel, s.pipesSpawnedCount)
        )
      );
      s.coins.push({
        x: x + PHYSICS.pipeWidth / 2,
        baseY: coinCenterY,
        phase: rand() * Math.PI * 2,
        bobAmplitude: coinBobAmplitudeForLevel(playerLevel),
        bobSpeed: coinBobSpeedForLevel(playerLevel),
        collectRadius: coinCollectRadiusForLevel(playerLevel),
        value: 1,
        collected: false,
      });
    }

    // Free Fire-style rare Diamond spawn cadence: interval & rarity scale strictly with level
    s.pillarsSinceLastDiamond += 1;
    const diamondInterval = pillarsPerDiamondForLevel(playerLevel);
    if (s.pillarsSinceLastDiamond >= diamondInterval) {
      s.pillarsSinceLastDiamond = 0;
      if (rand() < diamondDropChanceForLevel(playerLevel)) {
        s.diamondSpawnsCount += 1;
        const diamondCenterY = Math.max(
          58,
          Math.min(
            groundTop - 58,
            kind === 'skyDrone'
              ? gapY > groundTop * 0.5
                ? gapY - 84
                : gapY + 84
              : gapY +
                diamondVerticalOffsetForLevel(playerLevel, s.pipesSpawnedCount)
          )
        );
        const value = rand() < diamondJackpotChanceForLevel(playerLevel) ? 2 : 1;
        s.diamondPickups.push({
          x: x + PHYSICS.pipeWidth / 2 + (spawnedCoinOnPipe ? 28 : 0),
          baseY: diamondCenterY,
          phase: rand() * Math.PI * 2,
          bobAmplitude: diamondBobAmplitudeForLevel(playerLevel),
          bobSpeed: diamondBobSpeedForLevel(playerLevel),
          collectRadius: diamondCollectRadiusForLevel(playerLevel),
          value,
          collected: false,
        });
      }
    }
  }, []);

  const startNewRunImmediately = useCallback(() => {
    const s = stateRef.current;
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
    s.hearts = MAX_LIFELINE_HEARTS;
    s.invulnTimer = 0;
    s.distanceMeters = 0;
    s.runDistanceOffset = s.worldScroll;
    s.coinsCollectedRun = 0;
    s.goldenCoinsEarnedRun = 0;
    s.diamondsEarnedRun = 0;
    s.pillarsClearedRun = 0;
    s.runUnlockedAchievements = [];
    s.coinSpawnsCount = 0;
    s.diamondSpawnsCount = 0;
    s.pillarsSinceLastCoin = 0;
    s.pillarsSinceLastDiamond = 0;
    s.pipesSpawnedCount = 0;
    s.flapSquash = 0;
    s.hatBounce = 0;
    s.scorePop = 0;
    s.isNewBest = false;
    s.isNewDailyBest = false;
    s.runUnlockedRank = null;
    s.bannerAchievementText = null;
    s.bannerPrevLevel = null;
    s.bannerRank = null;
    s.bannerPrevRank = null;
    s.levelUpHoldTimer = 0;
    s.levelUpGraceTimer = 0;
    s.levelBannerTimer = 0;
    s.rankBannerTimer = 0;
    s.pipes = [];
    s.coins = [];
    s.diamondPickups = [];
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
    setShowStoreScreen(false);
    setShowHomeScreen(false);
    setShowRankLadder(false);
    setShowLevelModal(false);
    setShowCoinsModal(false);
    setShowAchievementsModal(false);
    setShowSettingsModal(false);
    syncUi();
  }, [syncUi]);

  const flap = useCallback(() => {
    const s = stateRef.current;
    if (
      !splashDone ||
      showDailyBoard ||
      showStoreScreen ||
      showHomeScreen ||
      showRankLadder ||
      showLevelModal ||
      showCoinsModal ||
      showAchievementsModal ||
      showSettingsModal
    ) {
      return;
    }
    if (s.phase === 'paused' || s.phase === 'dying') return;
    if (s.phase === 'playing' && s.levelUpHoldTimer > 0) return;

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
    const rank = getRankBadgeFromGoldenCoins(s.goldenCoins);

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
      s.hearts = MAX_LIFELINE_HEARTS;
      s.invulnTimer = 0;
      s.distanceMeters = 0;
      s.runDistanceOffset = s.worldScroll;
      s.coinsCollectedRun = 0;
      s.goldenCoinsEarnedRun = 0;
      s.diamondsEarnedRun = 0;
      s.pillarsClearedRun = 0;
      s.runUnlockedAchievements = [];
      s.coinSpawnsCount = 0;
      s.diamondSpawnsCount = 0;
      s.pillarsSinceLastCoin = 0;
      s.pillarsSinceLastDiamond = 0;
      s.pipesSpawnedCount = 0;
      s.isNewBest = false;
      s.isNewDailyBest = false;
      s.runUnlockedRank = null;
      s.bannerAchievementText = null;
      s.bannerPrevLevel = null;
      s.bannerRank = null;
      s.bannerPrevRank = null;
      s.levelUpHoldTimer = 0;
      s.levelUpGraceTimer = 0;
      s.levelBannerTimer = 0;
      s.rankBannerTimer = 0;
      s.pipes = [];
      s.coins = [];
      s.diamondPickups = [];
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
    showAchievementsModal,
    showCoinsModal,
    showDailyBoard,
    showHomeScreen,
    showLevelModal,
    showRankLadder,
    showSettingsModal,
    showStoreScreen,
    splashDone,
    spawnPipe,
    startNewRunImmediately,
    syncUi,
  ]);

  const handleSplashComplete = useCallback(
    (result: SplashInitResult) => {
      const s = stateRef.current;
      const snap = result.snapshot;
      const restoredLevel = Math.max(
        levelFromTotalPillars(snap.totalPillars),
        snap.currentLevel,
        snap.highestLevel
      );
      s.bestScore = snap.bestScore;
      s.bestDistance = snap.bestDistance;
      s.totalDistance = snap.totalDistance;
      s.totalPillars = snap.totalPillars;
      s.totalLifelinesUsed = snap.totalLifelinesUsed;
      s.lifelinesToReachLevel = snap.lifelinesToReachLevel;
      s.currentLevel = restoredLevel;
      s.highestLevel = Math.max(snap.highestLevel, restoredLevel);
      s.diamonds = snap.diamonds;
      s.totalDiamondsCollected = snap.totalDiamondsCollected;
      s.goldenCoins = snap.goldenCoins;
      s.unlockedMaps = snap.unlockedMaps;
      s.purchasedBirds = snap.purchasedBirds;
      s.birdUpgrades = snap.birdUpgrades;
      s.unlockedAchievements = snap.unlockedAchievements;
      s.gameMap = resolveSelectedMap(snap.selectedMap, snap.unlockedMaps);
      s.skin = resolveSelectedBird(snap.selectedBird, snap.purchasedBirds);
      s.premiumSkin = resolveSelectedPremiumSkin(
        snap.selectedPremiumBird,
        snap.purchasedBirds
      );
      s.difficulty = resolveDifficulty(snap.difficulty);
      s.mode = resolveMode(snap.mode);
      s.graphicsQuality = snap.graphicsQuality;
      s.dailyDateKey = result.dailyDateKey;
      s.dailyStorage = result.dailyStorage;

      applyDifficultyToGameModes(s.difficulty);
      soundEngine.muted = snap.muted;
      soundEngine.sfxEnabled = snap.sfxEnabled;
      soundEngine.bgmEnabled = snap.bgmEnabled;
      const active = resolveActiveBirdCapabilities(
        s.skin,
        s.premiumSkin,
        getBirdUpgradeLevel(s.premiumSkin ?? s.skin, s.birdUpgrades)
      );
      soundEngine.setSkin(s.skin, active.pitchScale);
      setSplashDone(true);
      syncUi();
    },
    [syncUi]
  );

  const restartRunImmediately = useCallback(() => {
    startNewRunImmediately();
    flap();
  }, [flap, startNewRunImmediately]);

  const togglePause = useCallback(() => {
    const s = stateRef.current;
    if (s.phase === 'playing') {
      s.phase = 'paused';
      soundEngine.setPaused(true);
      saveTotalDistance(s.totalDistance, true);
      flushPlayerProgress();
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
    saveMuted(soundEngine.muted);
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

  const toggleSfx = useCallback(() => {
    const next = !soundEngine.sfxEnabled;
    soundEngine.sfxEnabled = next;
    saveSfxEnabled(next);
    if (next && !soundEngine.muted) {
      soundEngine.play('swoosh');
    }
    syncUi();
  }, [syncUi]);

  const toggleBgm = useCallback(() => {
    const next = !soundEngine.bgmEnabled;
    soundEngine.bgmEnabled = next;
    saveBgmEnabled(next);
    if (next && !soundEngine.muted && stateRef.current.phase === 'playing') {
      soundEngine.startBgm(true);
    }
    if (soundEngine.sfxEnabled && !soundEngine.muted) {
      soundEngine.play('swoosh');
    }
    syncUi();
  }, [syncUi]);

  const selectGraphicsQuality = useCallback(
    (quality: GraphicsQuality) => {
      stateRef.current.graphicsQuality = quality;
      saveGraphicsQuality(quality);
      soundEngine.play('swoosh');
      syncUi();
    },
    [syncUi]
  );

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if (!splashDone || e.repeat) return;
      const s = stateRef.current;
      if (e.code === 'Space' || e.code === 'ArrowUp' || e.code === 'KeyW') {
        e.preventDefault();
        if (s.phase === 'gameOver' && s.gameOverCooldown <= 0) {
          startNewRunImmediately();
        } else {
          flap();
        }
      } else if (e.code === 'KeyP' || e.code === 'Escape') {
        if (e.code === 'Escape' && showSettingsModal) {
          e.preventDefault();
          setShowSettingsModal(false);
        } else if (e.code === 'Escape' && showRankLadder) {
          e.preventDefault();
          setShowRankLadder(false);
        } else if (e.code === 'Escape' && showLevelModal) {
          e.preventDefault();
          setShowLevelModal(false);
        } else if (e.code === 'Escape' && showCoinsModal) {
          e.preventDefault();
          setShowCoinsModal(false);
        } else if (e.code === 'Escape' && showAchievementsModal) {
          e.preventDefault();
          setShowAchievementsModal(false);
        } else if (e.code === 'Escape' && showDailyBoard) {
          e.preventDefault();
          setShowDailyBoard(false);
        } else if (e.code === 'Escape' && showStoreScreen) {
          e.preventDefault();
          setShowStoreScreen(false);
        } else if (e.code === 'Escape' && showHomeScreen) {
          e.preventDefault();
          setShowHomeScreen(false);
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
  }, [
    flap,
    showAchievementsModal,
    showCoinsModal,
    showDailyBoard,
    showHomeScreen,
    showLevelModal,
    showRankLadder,
    showSettingsModal,
    showStoreScreen,
    splashDone,
    startNewRunImmediately,
    togglePause,
  ]);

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
          goldenCoins: s.goldenCoins,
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
          s.totalDiamondsCollected += bonusDiamonds;
          if (includeRunRewards) {
            s.diamondsEarnedRun += bonusDiamonds;
          }
          saveDiamonds(s.diamonds);
          saveTotalDiamondsCollected(s.totalDiamondsCollected);
        }
        s.bannerAchievementText = `${newlyUnlocked[0].title} (+${bonusDiamonds} Diamonds)`;
        if (s.levelBannerTimer <= 0) {
          s.bannerLevel = Math.max(
            levelFromTotalPillars(s.totalPillars),
            s.currentLevel
          );
          s.levelBannerTimer = 3.0;
        }
        const birdX = getBirdX(s.width);
        if (s.phase === 'playing') {
          s.feedbacks.push({
            x: birdX,
            y: s.birdY - 56,
            text: `★ ${newlyUnlocked[0].title} +${bonusDiamonds} GEM`,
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
      if (s.distanceMeters > s.bestDistance) {
        s.bestDistance = s.distanceMeters;
      }
      saveBestDistance(s.bestDistance, true);
      saveTotalDistance(s.totalDistance, true);
      checkAndAwardAchievements(true);
      if (s.mode === 'dailyChallenge') {
        const todayKey = getDailyDateKey();
        const { storage, isNewDailyBest } = recordDailyRun(
          {
            score: s.score,
            coinsCollected: s.coinsCollectedRun,
            skin: s.skin,
          },
          todayKey
        );
        s.dailyDateKey = todayKey;
        s.dailyStorage = storage;
        s.isNewDailyBest = isNewDailyBest;
      }
      flushPlayerProgress();
      soundEngine.stopBgm();
      syncUi();
    };

    const awardDiamonds = (amount: number) => {
      if (amount <= 0) return;
      const s = stateRef.current;
      s.diamonds += amount;
      s.totalDiamondsCollected += amount;
      s.diamondsEarnedRun += amount;
      saveDiamonds(s.diamonds);
      saveTotalDiamondsCollected(s.totalDiamondsCollected);
    };

    const awardGoldenCoins = (amount: number): boolean => {
      if (amount <= 0) return false;
      const s = stateRef.current;
      const prevCoins = s.goldenCoins;
      const prevRank = getRankBadgeFromGoldenCoins(prevCoins);
      s.goldenCoins += amount;
      s.goldenCoinsEarnedRun += amount;
      saveGoldenCoins(s.goldenCoins);
      const promoted = rankPromotedBetween(prevCoins, s.goldenCoins);
      if (promoted) {
        const birdX = getBirdX(s.width);
        const cat = RANK_CATEGORIES[promoted.category];
        s.bannerPrevRank = prevRank;
        s.bannerRank = promoted;
        s.runUnlockedRank = promoted;
        s.rankShowcaseKey += 1;
        s.rankBannerTimer = 3.6;
        s.flashAlpha = Math.max(s.flashAlpha, 0.42);
        soundEngine.play('rankUp');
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
      s.score += points;
      s.scorePop = 1;
      if (s.score > s.bestScore) {
        s.bestScore = s.score;
        s.isNewBest = true;
        saveBestScore(s.bestScore);
      }

      if (isPillarClear) {
        const prevLevel = Math.max(
          levelFromTotalPillars(s.totalPillars),
          s.currentLevel
        );
        s.totalPillars += 1;
        s.pillarsClearedRun += 1;
        saveTotalPillars(s.totalPillars);
        const newLevel = Math.max(
          levelFromTotalPillars(s.totalPillars),
          prevLevel
        );
        s.currentLevel = newLevel;
        s.highestLevel = Math.max(s.highestLevel, newLevel);

        if (newLevel > prevLevel) {
          s.lifelinesToReachLevel = s.totalLifelinesUsed;
          saveCurrentLevel(s.currentLevel);
          saveHighestLevel(s.highestLevel);
          saveLifelinesToReachLevel(s.lifelinesToReachLevel);
          flushPlayerProgress();
          const birdX = getBirdX(s.width);
          s.bannerPrevLevel = prevLevel;
          s.bannerLevel = newLevel;
          s.bannerAchievementText = null;
          s.levelShowcaseKey += 1;
          s.levelUpHoldTimer = 2.2;
          s.levelBannerTimer = 2.2;
          s.flashAlpha = Math.max(s.flashAlpha, 0.38);
          soundEngine.play('levelUp');
          s.feedbacks.push({
            x: birdX,
            y: s.birdY - 40,
            text: `LEVEL UP! LV ${newLevel}`,
            color: '#F59E0B',
            life: 1.5,
            maxLife: 1.5,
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
              life: 0.72,
              maxLife: 0.72,
              color:
                i % 3 === 0
                  ? '#F59E0B'
                  : i % 3 === 1
                    ? '#38BDF8'
                    : '#FFFFFF',
            });
          }
          syncUi();
        }
      }

      checkAndAwardAchievements(true);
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

    const applyObstacleDamage = (
      damage: number,
      hitPipe: PipePair | null,
      hitGround: boolean
    ) => {
      const s = stateRef.current;
      const groundTop = getGroundTop(s.height);
      const birdX = getBirdX(s.width);
      const skin = getActiveBirdCfg();
      const hitR = PHYSICS.birdHitRadius * skin.hitRadiusScale;

      const prevHearts = s.hearts;
      const nextHearts = Math.max(0, prevHearts - damage);
      const heartsLost = Math.max(0, prevHearts - nextHearts);
      s.hearts = nextHearts;
      if (heartsLost > 0) {
        s.totalLifelinesUsed += heartsLost;
        saveTotalLifelinesUsed(s.totalLifelinesUsed);
      }
      if (s.hearts <= 0) {
        triggerCrash(hitGround);
        return;
      }

      s.invulnTimer = 1.4;
      soundEngine.play('hit');
      s.flashAlpha = 0.45;
      s.shakeTimer = 0.16;

      for (let i = 0; i < 12; i++) {
        const angle = (Math.PI * 2 * i) / 12 + Math.random() * 0.25;
        const spd = 80 + Math.random() * 140;
        s.particles.push({
          x: birdX,
          y: s.birdY,
          vx: Math.cos(angle) * spd,
          vy: Math.sin(angle) * spd - 45,
          size: 4.5 + Math.random() * 3,
          life: 0.42 + Math.random() * 0.2,
          maxLife: 0.62,
          color: i % 2 === 0 ? '#F43F5E' : '#FFFFFF',
        });
      }

      s.feedbacks.push({
        x: birdX,
        y: s.birdY - 36,
        text: damage > 1 ? `-${damage} HEARTS!` : '-1 HEART',
        color: '#E53E3E',
        life: 1.25,
        maxLife: 1.25,
      });

      if (hitGround) {
        s.birdY = groundTop - hitR - 4;
        s.birdVelocity = -360;
      } else if (hitPipe) {
        if (hitPipe.kind === 'skyDrone') {
          const { gapCenterY } = getPipeBoundsAt(hitPipe, s.elapsedTime);
          s.birdVelocity = s.birdY < gapCenterY ? -260 : 120;
        } else {
          const { topBottom, bottomTop, gapCenterY } = getPipeBoundsAt(
            hitPipe,
            s.elapsedTime
          );
          const safeMin = topBottom + hitR + 6;
          const safeMax = bottomTop - hitR - 6;
          if (safeMin <= safeMax) {
            s.birdY = Math.max(safeMin, Math.min(safeMax, s.birdY));
          } else {
            s.birdY = gapCenterY;
          }
          s.birdY = Math.max(hitR + 8, Math.min(groundTop - hitR - 8, s.birdY));
          s.birdVelocity = -180;
        }
      }
      syncUi();
    };

    const frame = (now: number) => {
      const dt = Math.min(0.033, Math.max(0, (now - lastTime) / 1000));
      lastTime = now;

      const s = stateRef.current;
      const cfg = GAME_MODES[s.mode];
      const birdCfg = getActiveBirdCfg();
      const mapCfg = getMapConfig(s.gameMap);
      const homeMatch = isHomeTurfMatch(s.skin, s.gameMap);
      const baseGravity =
        PHYSICS.gravity *
        birdCfg.gravityScale *
        (s.mode === 'dailyChallenge' ? 1 : mapCfg.gravityScale);
      const hitR = PHYSICS.birdHitRadius * birdCfg.hitRadiusScale;
      const groundTop = getGroundTop(s.height);
      const birdX = getBirdX(s.width);
      const dailyProfile =
        s.mode === 'dailyChallenge'
          ? getDailyCourseProfile(s.dailyDateKey)
          : null;
      const rank = getRankBadgeFromGoldenCoins(s.goldenCoins);
      const baseSpeed = dailyProfile
        ? dailyProfile.pipeSpeed
        : cfg.pipeSpeed * birdCfg.speedScale * mapCfg.speedScale * rank.speedScale;
      const spacing = dailyProfile ? dailyProfile.pipeSpacing : cfg.pipeSpacing;

      if (s.phase !== 'paused') {
        s.elapsedTime += dt;
        const targetBokeh = s.phase === 'playing' ? 1 : 0;
        s.bokehAlpha +=
          (targetBokeh - s.bokehAlpha) * Math.min(1, dt * 2.6);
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
          if (s.levelUpHoldTimer > 0) {
            // Pause gameplay smoothly during the 3D Level-Up celebration
            s.levelUpHoldTimer = Math.max(0, s.levelUpHoldTimer - dt);
            s.wingPhase += dt * 12;
            if (s.levelUpHoldTimer === 0) {
              s.birdVelocity = Math.min(0, s.birdVelocity);
              s.levelUpGraceTimer = 0.65;
              syncUi();
            }
          } else {
            if (s.invulnTimer > 0) {
              s.invulnTimer = Math.max(0, s.invulnTimer - dt);
            }
            let effectiveGravity = baseGravity;
            if (s.levelUpGraceTimer > 0) {
              s.levelUpGraceTimer = Math.max(0, s.levelUpGraceTimer - dt);
              const ramp = 0.42 + 0.58 * (1 - s.levelUpGraceTimer / 0.65);
              effectiveGravity *= ramp;
            }

            const speed = cfg.accelerates
              ? baseSpeed + Math.min(120, s.score * 4)
              : baseSpeed;
            s.worldScroll += speed * dt;
            const runDist = distanceMetersFromScroll(
              Math.max(0, s.worldScroll - s.runDistanceOffset)
            );
            if (runDist > s.distanceMeters) {
              const delta = runDist - s.distanceMeters;
              s.distanceMeters = runDist;
              s.totalDistance += delta;
              saveTotalDistance(s.totalDistance, false);
              if (runDist > s.bestDistance) {
                s.bestDistance = runDist;
                saveBestDistance(s.bestDistance, false);
              }
            }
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
                if (s.levelUpHoldTimer <= 0) {
                  soundEngine.play(
                    s.score > 0 && s.score % 10 === 0 ? 'milestone' : 'score'
                  );
                }
                scoreChanged = true;
              }
            }
            s.pipes = s.pipes.filter((p) => p.x >= -PHYSICS.pipeWidth - 40);

            for (const c of s.coins) {
              c.x -= speed * dt;
              if (!c.collected) {
                const bobSpeed = c.bobSpeed ?? 4.0;
                const bobAmp = c.bobAmplitude ?? 6;
                const baseCollectRadius = c.collectRadius ?? 34;
                const collectRadius =
                  baseCollectRadius *
                  birdCfg.coinMagnetScale *
                  (homeMatch ? 1.15 : 1.0);
                const cy =
                  c.baseY + Math.sin(s.elapsedTime * bobSpeed + c.phase) * bobAmp;
                const dx = c.x - birdX;
                const dy = cy - s.birdY;
                if (dx * dx + dy * dy <= collectRadius * collectRadius) {
                  c.collected = true;
                  s.coinsCollectedRun += c.value;
                  const promotedRank = awardGoldenCoins(c.value);
                  incrementScore(1, false);
                  s.feedbacks.push({
                    x: c.x,
                    y: cy - 18,
                    text: '+1 COIN',
                    color: '#D97706',
                    life: 1.1,
                    maxLife: 1.1,
                  });
                  checkAndAwardAchievements(true);
                  if (!promotedRank && s.levelUpHoldTimer <= 0) {
                    soundEngine.play('coin');
                  }
                  for (let i = 0; i < 12; i++) {
                    const a = ((Math.PI * 2) / 12) * i;
                    const spd = 70 + Math.random() * 85;
                    s.particles.push({
                      x: c.x,
                      y: cy,
                      vx: Math.cos(a) * spd,
                      vy: Math.sin(a) * spd - 30,
                      size: 5 + Math.random() * 3,
                      life: 0.45,
                      maxLife: 0.45,
                      color: i % 2 === 0 ? '#FDE047' : '#FFFFFF',
                    });
                  }
                  scoreChanged = true;
                }
              }
            }
            s.coins = s.coins.filter((c) => !c.collected && c.x >= -40);

            for (const d of s.diamondPickups) {
              d.x -= speed * dt;
              if (!d.collected) {
                const dyOsc =
                  d.baseY + Math.sin(s.elapsedTime * d.bobSpeed + d.phase) * d.bobAmplitude;
                const collectRadius =
                  d.collectRadius * (homeMatch ? 1.08 : 1.0);
                const dx = d.x - birdX;
                const dy = dyOsc - s.birdY;
                if (dx * dx + dy * dy <= collectRadius * collectRadius) {
                  d.collected = true;
                  awardDiamonds(d.value);
                  s.feedbacks.push({
                    x: d.x,
                    y: dyOsc - 22,
                    text: d.value > 1 ? `+${d.value} RARE GEMS!` : '+1 GEM',
                    color: '#0284C7',
                    life: 1.2,
                    maxLife: 1.2,
                  });
                  soundEngine.play('milestone');
                  for (let i = 0; i < 14; i++) {
                    const a = ((Math.PI * 2) / 14) * i;
                    const spd = 80 + Math.random() * 95;
                    s.particles.push({
                      x: d.x,
                      y: dyOsc,
                      vx: Math.cos(a) * spd,
                      vy: Math.sin(a) * spd - 35,
                      size: 5 + Math.random() * 3,
                      life: 0.5,
                      maxLife: 0.5,
                      color:
                        i % 3 === 0
                          ? '#38BDF8'
                          : i % 3 === 1
                            ? '#BAE6FD'
                            : '#FFFFFF',
                    });
                  }
                  scoreChanged = true;
                }
              }
            }
            s.diamondPickups = s.diamondPickups.filter(
              (d) => !d.collected && d.x >= -40
            );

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
              if (s.invulnTimer > 0) {
                s.birdY = groundTop - hitR - 2;
                s.birdVelocity = -280;
              } else {
                applyObstacleDamage(1, null, true);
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
                applyObstacleDamage(
                  getObstacleHeartDamage(hitPipe.kind),
                  hitPipe,
                  false
                );
              }
            }
          }
        } else if (s.phase === 'dying') {
          s.birdVelocity = Math.min(
            PHYSICS.maxFallSpeed * 1.25,
            s.birdVelocity + baseGravity * 1.15 * dt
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
            pipes: s.pipes,
            coins: s.coins,
            diamonds: s.diamondPickups,
            clouds: s.clouds,
            particles: s.particles,
            feedbacks: s.feedbacks,
            flashAlpha: s.flashAlpha,
            shakeX: s.shakeX,
            shakeY: s.shakeY,
            bokehAlpha: s.bokehAlpha,
            sessionDuration: s.elapsedTime,
            graphicsQuality: s.graphicsQuality,
            invulnTimer: s.invulnTimer,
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
  const currentRankBadge = getRankBadgeFromGoldenCoins(ui.goldenCoins);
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
  const activeDifficultyCfg = DIFFICULTIES[ui.difficulty];
  const activeMapCfg = getMapConfig(ui.gameMap);
  const activeBirdCfg = resolveActiveBirdCapabilities(
    ui.skin,
    ui.premiumSkin,
    getBirdUpgradeLevel(ui.premiumSkin ?? ui.skin, ui.birdUpgrades)
  );
  const isHomeMatch = isHomeTurfMatch(ui.skin, ui.gameMap);
  const pillarsIntoLvl = pillarsIntoCurrentLevel(ui.totalPillars);
  const pillarsSpanLvl = pillarsSpanForCurrentLevel(ui.totalPillars);
  const pillarsRemainingLvl = pillarsRemainingToNextLevel(ui.totalPillars);
  const levelProgressPct = Math.min(
    100,
    Math.round((pillarsIntoLvl / pillarsSpanLvl) * 100)
  );
  const rankTitle = rankTitleForLevel(ui.playerLevel);

  useEffect(() => {
    if (!splashDone) return;
    if (
      prevHudLevelRef.current !== null &&
      ui.playerLevel > prevHudLevelRef.current
    ) {
      setLevelPopping(true);
      const timer = window.setTimeout(() => setLevelPopping(false), 650);
      prevHudLevelRef.current = ui.playerLevel;
      return () => window.clearTimeout(timer);
    }
    prevHudLevelRef.current = ui.playerLevel;
  }, [splashDone, ui.playerLevel]);

  useEffect(() => {
    if (!splashDone) return;
    if (
      prevHudRankIdRef.current !== null &&
      currentRankBadge.id !== prevHudRankIdRef.current
    ) {
      setRankPopping(true);
      const timer = window.setTimeout(() => setRankPopping(false), 650);
      prevHudRankIdRef.current = currentRankBadge.id;
      return () => window.clearTimeout(timer);
    }
    prevHudRankIdRef.current = currentRankBadge.id;
  }, [splashDone, currentRankBadge.id]);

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

      {/* Live Playing HUD (Responsive SafeArea 3-Zone Top Bar + Below-HUD Economy Strip) */}
      {(ui.phase === 'playing' ||
        ui.phase === 'dying' ||
        ui.phase === 'paused') && (
        <div
          className="pointer-events-none absolute top-[max(0.5rem,env(safe-area-inset-top))] sm:top-4 z-20 flex flex-col gap-1.5"
          style={{
            left: 'max(0.5rem, env(safe-area-inset-left))',
            right: 'max(0.5rem, env(safe-area-inset-right))',
          }}
        >
          {/* Row 1: Top-Left Level · Top-Center Score · Top-Right Golden Coins */}
          <div className="grid grid-cols-[1fr_auto_1fr] items-start gap-1.5 sm:gap-3">
            {/* Top-Left: Level Indicator (+ 7-Rank & Stage) */}
            <div className="flex justify-start min-w-0">
              <div className="inline-flex items-center gap-1.5 px-2 py-1 sm:px-3 sm:py-1.5 rounded-xl bg-white/94 backdrop-blur-sm border border-[#1E3A5F]/15 shadow-[0_3px_10px_rgba(15,39,68,0.12)] max-w-full min-w-0">
                <span className="px-1.5 py-0.5 rounded-md bg-[#15325B] text-white text-[10px] sm:text-[11px] font-black shrink-0 tabular-nums">
                  LV {ui.playerLevel}
                </span>
                <span
                  style={{
                    backgroundColor: currentRankCategory.badgeBgColor,
                    borderColor: `${currentRankCategory.primaryColor}B3`,
                    color: currentRankCategory.darkColor,
                  }}
                  className="hidden sm:inline-flex items-center gap-1 px-1.5 py-0.5 rounded-md border text-[10px] font-black shrink-0 whitespace-nowrap"
                >
                  <RankBadgeIcon badge={currentRankBadge} size={13} />
                  <span>{currentRankBadge.label}</span>
                </span>
                <span className="hidden md:inline text-[12px] font-extrabold text-[#15325B] truncate">
                  {ui.mode === 'dailyChallenge'
                    ? `${activeModeCfg.label} · ${dailyCourse.title} · #${activeMapCfg.stageNumber} ${activeMapCfg.label}`
                    : `${activeModeCfg.label} · ${activeDifficultyCfg.label} · #${activeMapCfg.stageNumber} ${activeMapCfg.label}`}
                </span>
                {activeModeCfg.accelerates && (
                  <span className="hidden md:inline text-xs font-black text-[#0EA5E9] tabular-nums shrink-0">
                    {ui.speedMultiplier.toFixed(1)}x
                  </span>
                )}
              </div>
            </div>

            {/* Top-Center: Current Score (always centered & unobstructed) */}
            <div className="flex justify-center px-1 sm:px-2 shrink-0">
              <span
                style={{
                  transform: `scale(${1 + ui.scorePop * 0.24})`,
                }}
                className="font-display arcade-stroke text-[38px] sm:text-[50px] font-black leading-none tracking-wider text-[#E53E3E] tabular-nums"
              >
                <AnimatedCounter value={ui.score} />
              </span>
            </div>

            {/* Top-Right: Golden Coins Counter (+ Desktop Controls) */}
            <div className="flex items-center justify-end gap-1.5 sm:gap-2 min-w-0">
              <div
                className="inline-flex items-center gap-1.5 px-2.5 py-1.5 rounded-xl bg-white/95 backdrop-blur-sm border border-[#F59E0B]/55 shadow-[0_3px_10px_rgba(15,39,68,0.14)] shrink-0"
                aria-label={`Golden Coins: ${ui.goldenCoins}`}
              >
                <CoinIcon size={16} />
                <span className="text-xs sm:text-[13px] font-black text-[#B45309] tabular-nums">
                  <AnimatedCounter value={ui.goldenCoins} format />
                </span>
                {ui.goldenCoinsEarnedRun > 0 && (
                  <span className="hidden sm:inline text-[10px] font-black text-[#D97706] tabular-nums">
                    (+{ui.goldenCoinsEarnedRun})
                  </span>
                )}
              </div>

              {/* Desktop inline Mute & Pause */}
              <div className="pointer-events-auto hidden md:flex items-center gap-1.5 shrink-0">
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
                    <svg viewBox="0 0 24 24" className="w-5 h-5" fill="currentColor">
                      <path d="M16.5 12c0-1.77-1.02-3.29-2.5-4.03v2.21l2.45 2.45c.03-.2.05-.41.05-.63zm2.5 0c0 .94-.2 1.82-.54 2.64l1.51 1.51C20.63 14.91 21 13.5 21 12c0-4.28-2.99-7.86-7-8.77v2.06c2.89.86 5 3.54 5 6.71zM4.27 3L3 4.27 7.73 9H3v6h4l5 5v-6.73l4.25 4.25c-.67.52-1.42.93-2.25 1.18v2.06c1.38-.31 2.63-.95 3.69-1.81L19.73 21 21 19.73l-9-9L4.27 3zM12 4L9.91 6.09 12 8.18V4z" />
                    </svg>
                  ) : (
                    <svg viewBox="0 0 24 24" className="w-5 h-5" fill="currentColor">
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
            </div>
          </div>

          {/* Row 2 (Below HUD): 3-Heart Lifelines + Diamond Balance + Stage Info & Mobile Mute/Pause */}
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-1.5 min-w-0 max-w-full">
              <div
                className={`inline-flex items-center gap-1 px-2 py-1 rounded-xl backdrop-blur-sm border shadow-[0_2px_8px_rgba(15,39,68,0.1)] shrink-0 ${
                  ui.hearts <= 1
                    ? 'bg-[#FFF1F2]/95 border-[#E11D48]/60'
                    : 'bg-white/92 border-[#1E3A5F]/15'
                }`}
                aria-label={`Lifelines: ${ui.hearts} of ${MAX_LIFELINE_HEARTS}`}
              >
                {Array.from({ length: MAX_LIFELINE_HEARTS }).map((_, idx) => (
                  <HeartIcon key={idx} size={13} filled={idx < ui.hearts} />
                ))}
              </div>
              <div className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-xl bg-white/92 backdrop-blur-sm border border-[#1E3A5F]/15 shadow-[0_2px_8px_rgba(15,39,68,0.1)] min-w-0 max-w-full">
                <span className="inline-flex items-center gap-1 text-[#0284C7] text-[11px] font-black shrink-0 tabular-nums">
                  <DiamondIcon size={12} />
                  <span>{ui.diamonds.toLocaleString()}</span>
                </span>
                <span
                  style={{ color: currentRankCategory.darkColor }}
                  className="sm:hidden text-[10px] font-black shrink-0"
                >
                  · {currentRankBadge.label}
                </span>
                <span className="md:hidden text-[10px] font-bold text-[#475569] truncate">
                  · #{activeMapCfg.stageNumber} {activeMapCfg.label}
                  {activeModeCfg.accelerates
                    ? ` · ${ui.speedMultiplier.toFixed(1)}x`
                    : ''}
                  {isHomeMatch ? ' · ★' : ''}
                </span>
              </div>
            </div>

            <div className="pointer-events-auto flex md:hidden items-center gap-1.5 shrink-0">
              <button
                type="button"
                onClick={toggleMute}
                title={ui.muted ? 'Unmute Sound' : 'Mute Sound'}
                aria-label={ui.muted ? 'Unmute Sound' : 'Mute Sound'}
                className={`w-10 h-10 rounded-xl bg-white/95 border border-[#1E3A5F]/15 shadow-[0_3px_10px_rgba(15,39,68,0.12)] flex items-center justify-center text-[#15325B] hover:bg-white transition-transform duration-150 ease-out active:scale-90 cursor-pointer shrink-0 ${
                  mutePopping ? 'scale-[1.12]' : 'scale-100'
                }`}
              >
                {ui.muted ? (
                  <svg viewBox="0 0 24 24" className="w-5 h-5" fill="currentColor">
                    <path d="M16.5 12c0-1.77-1.02-3.29-2.5-4.03v2.21l2.45 2.45c.03-.2.05-.41.05-.63zm2.5 0c0 .94-.2 1.82-.54 2.64l1.51 1.51C20.63 14.91 21 13.5 21 12c0-4.28-2.99-7.86-7-8.77v2.06c2.89.86 5 3.54 5 6.71zM4.27 3L3 4.27 7.73 9H3v6h4l5 5v-6.73l4.25 4.25c-.67.52-1.42.93-2.25 1.18v2.06c1.38-.31 2.63-.95 3.69-1.81L19.73 21 21 19.73l-9-9L4.27 3zM12 4L9.91 6.09 12 8.18V4z" />
                  </svg>
                ) : (
                  <svg viewBox="0 0 24 24" className="w-5 h-5" fill="currentColor">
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
                  className="w-10 h-10 rounded-xl bg-white/95 border border-[#1E3A5F]/15 shadow-[0_3px_10px_rgba(15,39,68,0.12)] flex items-center justify-center text-[#15325B] hover:bg-white active:scale-90 cursor-pointer shrink-0"
                >
                  {ui.phase === 'paused' ? (
                    <svg viewBox="0 0 24 24" className="w-5 h-5" fill="currentColor">
                      <path d="M8 5v14l11-7z" />
                    </svg>
                  ) : (
                    <svg viewBox="0 0 24 24" className="w-5 h-5" fill="currentColor">
                      <path d="M6 19h4V5H6v14zm8-14v14h4V5h-4z" />
                    </svg>
                  )}
                </button>
              )}
            </div>
          </div>
        </div>
      )}

      {/* Achievement Toast Banner */}
      {(ui.phase === 'playing' ||
        ui.phase === 'dying' ||
        ui.phase === 'paused') &&
        ui.levelBannerTimer > 0 &&
        ui.bannerAchievementText &&
        ui.levelUpHoldTimer <= 0 && (
          <div className="pointer-events-none absolute top-[104px] md:top-[92px] inset-x-3 flex flex-col items-center gap-1.5 z-10">
            <div className="px-3.5 py-1.5 sm:px-4 sm:py-2 rounded-2xl bg-[#15325B]/95 border-2 border-[#38BDF8] shadow-[0_6px_16px_rgba(15,39,68,0.28)] flex items-center gap-2 text-white text-[11.5px] sm:text-[13px] font-black tracking-wide max-w-full">
              <span className="text-[#38BDF8] shrink-0">★</span>
              <span className="truncate">
                ACHIEVEMENT: {ui.bannerAchievementText}
              </span>
            </div>
          </div>
        )}

      {/* Cinematic 3D Level-Up Showcase (Pauses gameplay cleanly during animation) */}
      {ui.phase === 'playing' && ui.levelUpHoldTimer > 0 && (
        <div className="pointer-events-none fixed inset-0 z-40 bg-[#0F172A]/25 backdrop-blur-[1.5px] flex items-center justify-center p-4">
          <LevelUp3DShowcase
            key={ui.levelShowcaseKey}
            level={ui.bannerLevel}
            prevLevel={ui.bannerPrevLevel}
            durationMs={2200}
          />
        </div>
      )}

      {/* 3D Rank-Up Showcase */}
      {(ui.phase === 'playing' ||
        ui.phase === 'dying' ||
        ui.phase === 'paused' ||
        ui.phase === 'gameOver') &&
        ui.rankBannerTimer > 0 &&
        ui.bannerRank &&
        ui.levelUpHoldTimer <= 0 && (
          <div className="pointer-events-none absolute top-[112px] md:top-[96px] inset-x-3 flex justify-center z-40">
            <RankUp3DShowcase
              key={ui.rankShowcaseKey}
              badge={ui.bannerRank}
              prevBadge={ui.bannerPrevRank}
            />
          </div>
        )}

      {/* Top-Right Mute Control on Game Over screen */}
      {ui.phase === 'gameOver' && (
        <div className="absolute top-[max(0.75rem,env(safe-area-inset-top))] right-[max(0.75rem,env(safe-area-inset-right))] sm:top-4 sm:right-4 z-20 flex items-center gap-1.5 sm:gap-2">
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
        </div>
      )}

      {/* Clean Main Home Screen: Free Fire Top HUD + Logo + Mode Selector + Prominent PLAY + Store & Home */}
      {ui.phase === 'ready' && (
        <div
          className="pointer-events-none absolute inset-0 z-10 overflow-y-auto pt-[max(0.5rem,env(safe-area-inset-top))] pb-[max(0.85rem,env(safe-area-inset-bottom))] sm:pt-3.5 md:pb-[78px]"
          style={{
            paddingLeft: 'max(0.625rem, env(safe-area-inset-left))',
            paddingRight: 'max(0.625rem, env(safe-area-inset-right))',
          }}
        >
          <div className="min-h-full flex flex-col items-center justify-between gap-2.5 sm:gap-3">
            {/* Top Stack: Player Information Bar cleanly above Tap Flying Bird Logo */}
            <div className="pointer-events-none w-full flex flex-col items-center gap-2.5 sm:gap-3.5 shrink-0">
              <header className="pointer-events-none w-full max-w-[960px] flex flex-wrap items-center justify-between gap-1.5 sm:gap-2.5">
                {/* Top Left: Player Rank & Dimensional Level */}
                <div className="pointer-events-auto flex items-center gap-1.5 sm:gap-2 min-w-0">
                  {/* Metallic 3D Rank Badge Button */}
                  <button
                    type="button"
                    onClick={() => {
                      soundEngine.play('swoosh');
                      setShowRankLadder(true);
                    }}
                    aria-label={`Player Rank: ${currentRankBadge.label}. View rank progression`}
                    style={{
                      background: `linear-gradient(180deg, #FFFFFF 0%, ${currentRankCategory.badgeBgColor} 100%)`,
                      borderColor: currentRankCategory.primaryColor,
                      boxShadow: `0 3px 0 ${currentRankCategory.darkColor}40, 0 6px 14px rgba(15,39,68,0.14)`,
                    }}
                    className={`group min-h-[36px] sm:min-h-[44px] px-1.5 sm:px-3 py-1 rounded-xl border-[1.5px] flex items-center gap-1 sm:gap-2 hover:brightness-[1.02] active:translate-y-0.5 transition-all cursor-pointer shrink-0 ${
                      rankPopping ? 'animate-hud-pop' : ''
                    }`}
                  >
                    <div className="drop-shadow-[0_2px_3px_rgba(15,39,68,0.22)] shrink-0">
                      <RankBadgeIcon badge={currentRankBadge} size={20} />
                    </div>
                    <div className="text-left leading-none min-w-0">
                      <div className="hidden min-[380px]:block text-[8px] sm:text-[9px] font-black tracking-wider uppercase text-[#64748B]">
                        Rank
                      </div>
                      <div
                        style={{ color: currentRankCategory.darkColor }}
                        className="text-[11px] sm:text-[13px] font-black tracking-tight whitespace-nowrap sm:mt-0.5"
                      >
                        {currentRankBadge.label}
                      </div>
                    </div>
                  </button>

                  {/* Dimensional Gaming Level Indicator */}
                  <button
                    type="button"
                    onClick={() => {
                      soundEngine.play('swoosh');
                      setShowLevelModal(true);
                    }}
                    aria-label={`Player Level ${ui.playerLevel}. View level progress`}
                    className={`min-h-[36px] sm:min-h-[44px] px-1.5 sm:px-3 py-1 rounded-xl bg-gradient-to-b from-[#1E3A8A] via-[#172D6B] to-[#0F172A] border border-[#38BDF8]/55 shadow-[0_3px_0_#0A1124,0_6px_14px_rgba(15,39,68,0.22)] flex items-center gap-1.5 sm:gap-2 hover:brightness-110 active:translate-y-0.5 transition-all cursor-pointer shrink-0 ${
                      levelPopping ? 'animate-hud-pop' : ''
                    }`}
                  >
                    <div className="w-5 h-5 sm:w-7 sm:h-7 rounded-lg bg-gradient-to-b from-[#FEF08A] via-[#F59E0B] to-[#B45309] border border-[#78350F] shadow-inner flex flex-col items-center justify-center shrink-0">
                      <span className="hidden sm:block text-[7px] font-black leading-none text-[#451A03] tracking-wider">
                        LV
                      </span>
                      <span className="text-[10.5px] sm:text-[12px] font-black leading-none text-white drop-shadow-[0_1px_1px_rgba(69,26,3,0.8)] tabular-nums">
                        {ui.playerLevel}
                      </span>
                    </div>
                    <div className="text-left leading-none min-w-[38px] sm:min-w-[68px]">
                      <div className="flex items-center justify-between gap-1">
                        <span className="text-[10px] sm:text-xs font-black text-white whitespace-nowrap tabular-nums">
                          LV {ui.playerLevel}
                        </span>
                        <span className="hidden sm:inline text-[9.5px] font-extrabold text-[#BAE6FD] tabular-nums">
                          {levelProgressPct}%
                        </span>
                      </div>
                      <div className="mt-1 h-1 sm:h-1.5 w-full rounded-full bg-white/15 overflow-hidden">
                        <div
                          className="h-full rounded-full bg-gradient-to-r from-[#38BDF8] to-[#FDE047] transition-all duration-300"
                          style={{ width: `${Math.max(8, levelProgressPct)}%` }}
                        />
                      </div>
                    </div>
                  </button>
                </div>

                {/* Top Right: Gold Coins, Diamonds & Utility Controls */}
                <div className="pointer-events-auto flex items-center gap-1 sm:gap-2 min-w-0 ml-auto">
                  {/* Gold Coins Pill */}
                  <button
                    type="button"
                    onClick={() => {
                      soundEngine.play('swoosh');
                      setShowCoinsModal(true);
                    }}
                    aria-label={`Golden Coins: ${ui.goldenCoins}. View coin rewards`}
                    className="min-h-[36px] sm:min-h-[44px] px-1.5 sm:px-3 py-1 rounded-xl bg-gradient-to-b from-[#FFFBEB] via-[#FEF3C7] to-[#FDE68A] border-[1.5px] border-[#F59E0B] shadow-[0_3px_0_#D97706,0_6px_14px_rgba(180,83,9,0.18)] flex items-center gap-1 sm:gap-1.5 hover:brightness-[1.03] active:translate-y-0.5 transition-all cursor-pointer shrink-0"
                  >
                    <CoinIcon size={15} />
                    <div className="text-left leading-none">
                      <div className="hidden sm:block text-[8.5px] font-black tracking-wider uppercase text-[#B45309]">
                        Coins
                      </div>
                      <div className="text-[11px] sm:text-[13px] font-black text-[#78350F] tabular-nums whitespace-nowrap">
                        <AnimatedCounter value={ui.goldenCoins} format />
                      </div>
                    </div>
                  </button>

                  {/* Diamonds Pill (Opens Store) */}
                  <button
                    type="button"
                    onClick={() => {
                      soundEngine.play('swoosh');
                      setStoreInitialTab('maps');
                      setShowStoreScreen(true);
                    }}
                    aria-label={`Diamonds: ${ui.diamonds}. Open Store`}
                    className="min-h-[36px] sm:min-h-[44px] px-1.5 sm:px-3 py-1 rounded-xl bg-gradient-to-b from-[#F0F9FF] via-[#E0F2FE] to-[#BAE6FD] border-[1.5px] border-[#0284C7] shadow-[0_3px_0_#0369A1,0_6px_14px_rgba(2,132,199,0.2)] flex items-center gap-1 sm:gap-1.5 hover:brightness-[1.03] active:translate-y-0.5 transition-all cursor-pointer shrink-0"
                  >
                    <DiamondIcon size={15} />
                    <div className="text-left leading-none">
                      <div className="hidden sm:block text-[8.5px] font-black tracking-wider uppercase text-[#0369A1]">
                        Diamonds
                      </div>
                      <div className="text-[11px] sm:text-[13px] font-black text-[#0C4A6E] tabular-nums whitespace-nowrap">
                        <AnimatedCounter value={ui.diamonds} format />
                      </div>
                    </div>
                    <span
                      aria-hidden="true"
                      className="w-3.5 h-3.5 sm:w-4 sm:h-4 rounded-full bg-[#0284C7] text-white text-[10px] sm:text-[11px] font-black leading-none flex items-center justify-center shadow-sm shrink-0"
                    >
                      +
                    </span>
                  </button>

                  <PWAInstallButton />

                  <button
                    type="button"
                    onClick={toggleMute}
                    title={ui.muted ? 'Unmute Sound' : 'Mute Sound'}
                    aria-label={ui.muted ? 'Unmute Sound' : 'Mute Sound'}
                    className={`w-[36px] h-[36px] sm:w-[44px] sm:h-[44px] rounded-xl bg-white/95 border border-[#1E3A5F]/15 shadow-[0_3px_0_#CBD5E1,0_6px_12px_rgba(15,39,68,0.12)] flex items-center justify-center text-[#15325B] hover:bg-white transition-transform duration-150 ease-out active:scale-90 cursor-pointer shrink-0 ${
                      mutePopping ? 'scale-[1.12]' : 'scale-100'
                    }`}
                  >
                    {ui.muted ? (
                      <svg viewBox="0 0 24 24" className="w-4 h-4 sm:w-5 sm:h-5" fill="currentColor">
                        <path d="M16.5 12c0-1.77-1.02-3.29-2.5-4.03v2.21l2.45 2.45c.03-.2.05-.41.05-.63zm2.5 0c0 .94-.2 1.82-.54 2.64l1.51 1.51C20.63 14.91 21 13.5 21 12c0-4.28-2.99-7.86-7-8.77v2.06c2.89.86 5 3.54 5 6.71zM4.27 3L3 4.27 7.73 9H3v6h4l5 5v-6.73l4.25 4.25c-.67.52-1.42.93-2.25 1.18v2.06c1.38-.31 2.63-.95 3.69-1.81L19.73 21 21 19.73l-9-9L4.27 3zM12 4L9.91 6.09 12 8.18V4z" />
                      </svg>
                    ) : (
                      <svg viewBox="0 0 24 24" className="w-4 h-4 sm:w-5 sm:h-5" fill="currentColor">
                        <path d="M3 9v6h4l5 5V4L7 9H3zm13.5 3c0-1.77-1.02-3.29-2.5-4.03v8.05c1.48-.73 2.5-2.25 2.5-4.02zM14 3.23v2.06c2.89.86 5 3.54 5 6.71s-2.11 5.85-5 6.71v2.06c4.01-.91 7-4.49 7-8.77s-2.99-7.86-7-8.77z" />
                      </svg>
                    )}
                  </button>
                </div>
              </header>

              {/* Tap Flying Bird Logo cleanly below Top HUD */}
              <div className="pointer-events-none flex flex-col items-center text-center shrink-0">
                <div className="flex items-center justify-center gap-2 sm:gap-3">
                  <img
                    src="/app-logo.png"
                    alt="Tap Flying Bird logo"
                    referrerPolicy="no-referrer"
                    className="w-10 h-10 sm:w-14 sm:h-14 rounded-2xl border-2 border-white shadow-[0_6px_16px_rgba(14,37,68,0.24)] object-cover shrink-0"
                  />
                  <h1 className="font-display outlined-title text-[22px] min-[380px]:text-[26px] sm:text-[42px] font-black leading-none tracking-wide whitespace-nowrap">
                    TAP FLYING BIRD
                  </h1>
                </div>
              </div>
            </div>

            <div className="pointer-events-auto w-full max-w-[420px] sm:max-w-[500px] shrink-0 flex flex-col items-center gap-2">
              <div className="w-full rounded-[22px] bg-white/95 backdrop-blur-sm border border-[#1E3A5F]/15 shadow-[0_12px_32px_rgba(15,39,68,0.18)] p-2.5 sm:p-3.5 flex flex-col gap-2 sm:gap-2.5">
                {/* Game Mode Selection */}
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
                          saveMode(modeKey);
                          syncUi();
                        }}
                        className={`px-2 py-1.5 sm:py-2 min-h-[38px] sm:min-h-[40px] rounded-lg text-[11.5px] sm:text-xs font-extrabold whitespace-nowrap transition-colors cursor-pointer ${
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

                {ui.mode === 'dailyChallenge' && (
                  <button
                    type="button"
                    onClick={() => {
                      soundEngine.play('swoosh');
                      setDailyCountdown(getCountdownToReset());
                      setShowDailyBoard(true);
                    }}
                    className="w-full px-3.5 py-2 min-h-[38px] sm:min-h-[40px] rounded-xl bg-[#FFFBEB] border border-[#F59E0B]/60 text-[#92400E] text-xs font-extrabold hover:bg-[#FEF3C7] active:scale-[0.99] transition-transform cursor-pointer flex items-center justify-center gap-2"
                  >
                    <span className="truncate">
                      Daily Course · {dailyCourse.title}
                    </span>
                    {ui.dailyStorage.bestScore > 0 && (
                      <span className="px-1.5 py-0.5 rounded bg-[#F59E0B] text-[10px] font-black text-white tabular-nums shrink-0">
                        Best {ui.dailyStorage.bestScore}
                      </span>
                    )}
                  </button>
                )}

                {/* Prominent 3D PLAY Button */}
                <button
                  type="button"
                  onClick={flap}
                  className="relative animate-play-3d w-full shrink-0 min-h-[54px] sm:min-h-[58px] rounded-2xl border-b-[5px] border-[#0369A1] active:border-b-[2px] active:translate-y-[3px] bg-gradient-to-b from-[#38BDF8] to-[#0284C7] hover:from-[#0EA5E9] hover:to-[#0369A1] text-white font-display text-lg sm:text-xl font-black tracking-widest transition-[background-color,transform] duration-100 cursor-pointer flex items-center justify-center gap-2"
                >
                  <span
                    aria-hidden="true"
                    className="pointer-events-none absolute inset-0 overflow-hidden rounded-2xl"
                  >
                    <span className="play-3d-sheen absolute inset-y-0 left-0 w-1/3 bg-gradient-to-r from-transparent via-white/35 to-transparent" />
                  </span>
                  <svg viewBox="0 0 24 24" className="w-6 h-6 shrink-0 relative" fill="currentColor">
                    <path d="M8 5v14l11-7z" />
                  </svg>
                  <span className="relative leading-none">PLAY</span>
                </button>

                {/* Strictly Two Navigation Buttons below PLAY: Store & Home */}
                <div className="grid grid-cols-2 gap-2 sm:gap-2.5">
                  <button
                    type="button"
                    onClick={() => {
                      soundEngine.play('swoosh');
                      setStoreInitialTab('maps');
                      setShowStoreScreen(true);
                    }}
                    className="min-h-[46px] sm:min-h-[48px] px-3 sm:px-3.5 rounded-xl bg-[#F8FAFC] hover:bg-[#F1F5F9] border border-[#1E3A5F]/15 shadow-[0_2px_0_#CBD5E1] flex items-center justify-center gap-2 text-sm font-black text-[#15325B] active:translate-y-0.5 transition-all cursor-pointer whitespace-nowrap"
                  >
                    <svg
                      viewBox="0 0 24 24"
                      className="w-5 h-5 text-[#0284C7] shrink-0"
                      fill="none"
                      stroke="currentColor"
                      strokeWidth="2.1"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                    >
                      <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z" />
                      <line x1="3" y1="6" x2="21" y2="6" />
                      <path d="M16 10a4 4 0 0 1-8 0" />
                    </svg>
                    <span>Store</span>
                  </button>

                  <button
                    type="button"
                    onClick={() => {
                      soundEngine.play('swoosh');
                      setShowHomeScreen(true);
                    }}
                    className="min-h-[46px] sm:min-h-[48px] px-3 sm:px-3.5 rounded-xl bg-[#F8FAFC] hover:bg-[#F1F5F9] border border-[#1E3A5F]/15 shadow-[0_2px_0_#CBD5E1] flex items-center justify-center gap-2 text-sm font-black text-[#15325B] active:translate-y-0.5 transition-all cursor-pointer whitespace-nowrap"
                  >
                    <svg
                      viewBox="0 0 24 24"
                      className="w-5 h-5 text-[#0284C7] shrink-0"
                      fill="none"
                      stroke="currentColor"
                      strokeWidth="2.1"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                    >
                      <path d="M3 10.5L12 3l9 7.5" />
                      <path d="M5 9.5V20a1 1 0 0 0 1 1h4v-6h4v6h4a1 1 0 0 0 1-1V9.5" />
                    </svg>
                    <span>Home</span>
                  </button>
                </div>
              </div>

              <p className="pointer-events-none text-[10.5px] sm:text-[11px] font-bold text-[#15325B]/85 text-center max-w-full truncate px-2">
                {isHomeMatch
                  ? `★ Home Turf Match · ${activeBirdCfg.label} · Tap Play, Sky, or Space`
                  : `#${activeMapCfg.stageNumber} ${activeMapCfg.label} · ${activeBirdCfg.label} · Tap Play, Sky, or Space`}
              </p>
            </div>
          </div>
        </div>
      )}

      {/* Paused Modal */}
      {ui.phase === 'paused' && (
        <div className="absolute inset-0 z-30 bg-[#15325B]/45 backdrop-blur-[2px] flex items-center justify-center p-4">
          <div className="animate-modal-in w-full max-w-[330px] p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)] text-center">
            <h2 className="text-2xl font-black text-[#15325B]">
              Game Paused
            </h2>
            <p className="mt-1 text-xs font-bold text-[#64748B]">
              #{activeMapCfg.stageNumber} {activeMapCfg.label} ·{' '}
              {activeBirdCfg.label}
            </p>
            <div className="mt-5 space-y-2.5">
              <button
                type="button"
                onClick={togglePause}
                className="w-full min-h-[46px] rounded-[14px] bg-[#7FB836] text-white font-black text-base shadow-[0_4px_0_#365915] active:translate-y-0.5 cursor-pointer whitespace-nowrap"
              >
                Resume
              </button>
              <div className="grid grid-cols-2 gap-2.5">
                <button
                  type="button"
                  onClick={restartRunImmediately}
                  className="min-h-[44px] rounded-[14px] bg-[#E53E3E] text-white font-black text-sm shadow-[0_4px_0_#B91C1C] active:translate-y-0.5 cursor-pointer whitespace-nowrap"
                >
                  Restart
                </button>
                <button
                  type="button"
                  onClick={startNewRunImmediately}
                  className="min-h-[44px] rounded-[14px] bg-[#F1F5F9] border border-[#1E3A5F]/15 text-[#15325B] font-black text-sm shadow-[0_4px_0_#CBD5E1] active:translate-y-0.5 cursor-pointer whitespace-nowrap"
                >
                  Home
                </button>
              </div>
              <button
                type="button"
                onClick={() => {
                  soundEngine.play('swoosh');
                  setShowSettingsModal(true);
                }}
                className="w-full min-h-[44px] rounded-[14px] bg-[#E0F2FE] border border-[#38BDF8]/60 text-[#0369A1] font-black text-sm active:scale-[0.98] cursor-pointer whitespace-nowrap"
              >
                Settings &amp; Audio
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Game Over Modal (Zero Leaderboard / Medals) */}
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
              <div className="flex items-center gap-2 shrink-0">
                <span
                  className="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded-md bg-[#FFF1F2] border border-[#E11D48]/30 text-[#BE123C] text-[10px] font-black tabular-nums"
                  title="Lifelines remaining"
                >
                  {Array.from({ length: MAX_LIFELINE_HEARTS }).map((_, idx) => (
                    <HeartIcon key={idx} size={10} filled={idx < ui.hearts} />
                  ))}
                </span>
                <span className="inline-flex items-center gap-1 text-[#0284C7] font-black tabular-nums">
                  <DiamondIcon size={13} />
                  <span>{ui.diamonds.toLocaleString()}</span>
                </span>
              </div>
            </div>

            <div className="mt-4 flex items-center justify-between gap-3">
              {/* Current 7-Rank Badge Summary */}
              <div className="flex flex-col items-center">
                <span className="text-[10px] font-extrabold tracking-widest text-[#64748B]">
                  PLAYER RANK
                </span>
                <div className="mt-1.5 flex items-center justify-center">
                  <RankBadgeIcon badge={currentRankBadge} size={56} />
                </div>
                <span
                  style={{ color: currentRankCategory.darkColor }}
                  className="mt-1 text-xs font-black"
                >
                  {currentRankBadge.label}
                </span>
                <span className="inline-flex items-center gap-1 text-[10px] font-bold text-[#92400E] tabular-nums">
                  <CoinIcon size={11} />
                  <span>{ui.goldenCoins} Coins</span>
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
                  <span className="inline-flex items-center gap-1 text-[#0284C7]">
                    <span>+{ui.diamondsEarnedRun}</span>
                    <DiamondIcon size={11} />
                  </span>
                  <span className="inline-flex items-center gap-1 text-[#B45309]">
                    <span>+{ui.goldenCoinsEarnedRun}</span>
                    <CoinIcon size={11} />
                  </span>
                  <span className="text-[#475569]">
                    +{ui.pillarsClearedRun}p · {ui.distanceMeters}m
                  </span>
                </div>
                <div className="mt-0.5 text-[10px] font-bold text-[#64748B] tabular-nums">
                  Best Distance: {ui.bestDistance}m · Total Gems: {ui.totalDiamondsCollected.toLocaleString()}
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
                    Today&apos;s Best: {ui.dailyStorage.bestScore} ·{' '}
                    {ui.dailyStorage.attempts} runs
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
                  Daily Log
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
                goldenCoins={ui.goldenCoins}
                earnedRun={ui.goldenCoinsEarnedRun}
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
                    <span className="inline-flex items-center gap-1 text-[#0284C7] shrink-0 tabular-nums">
                      <span>+{ach.diamondReward}</span>
                      <DiamondIcon size={12} />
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
                  setStoreInitialTab('maps');
                  setShowStoreScreen(true);
                }}
                className="px-4 min-h-[48px] h-12 rounded-[14px] bg-[#F1F5F9] border border-[#1E3A5F]/15 text-[#15325B] font-black text-xs shadow-[0_4px_0_#CBD5E1] active:translate-y-0.5 cursor-pointer whitespace-nowrap"
              >
                Store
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

      {/* Daily Challenge Personal History Modal (No Leaderboard / Rankings) */}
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

            <div className="mt-3 grid grid-cols-2 gap-2 text-center">
              <div className="p-2.5 rounded-xl bg-[#FFFBEB] border border-[#F59E0B]/45">
                <div className="text-[10px] font-extrabold text-[#92400E]">
                  TODAY&apos;S BEST SCORE
                </div>
                <div className="text-xl font-black text-[#B45309] tabular-nums">
                  {ui.dailyStorage.bestScore}
                </div>
              </div>
              <div className="p-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/12">
                <div className="text-[10px] font-extrabold text-[#64748B]">
                  TODAY&apos;S ATTEMPTS
                </div>
                <div className="text-xl font-black text-[#15325B] tabular-nums">
                  {ui.dailyStorage.attempts}
                </div>
              </div>
            </div>

            <div className="mt-3 space-y-1.5">
              {ui.dailyStorage.runs.length === 0 ? (
                <div className="px-3 py-4 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10 text-center text-xs font-bold text-[#64748B]">
                  No runs recorded today yet. Fly today&apos;s seeded course to set your daily best!
                </div>
              ) : (
                ui.dailyStorage.runs.map((run) => {
                  const isBest =
                    run.score > 0 && run.score === ui.dailyStorage.bestScore;
                  return (
                    <div
                      key={run.id}
                      className={`flex items-center justify-between px-3 py-2 rounded-xl border ${
                        isBest
                          ? 'bg-[#FEF3C7] border-[#F59E0B]'
                          : 'bg-[#F8FAFC] border-[#1E3A5F]/10'
                      }`}
                    >
                      <div className="min-w-0">
                        <div className="flex items-center gap-1.5">
                          <span className="text-xs font-extrabold text-[#15325B] truncate">
                            {BIRD_SKINS[run.skin]?.label ?? 'Sky Cap'}
                          </span>
                          {isBest && (
                            <span className="px-1.5 py-0.5 rounded bg-[#F59E0B] text-white text-[9px] font-black uppercase">
                              Best
                            </span>
                          )}
                        </div>
                        <div className="inline-flex items-center gap-1 text-[10.5px] font-bold text-[#64748B] tabular-nums">
                          <CoinIcon size={11} />
                          <span>{run.coinsCollected} Golden Coins</span>
                        </div>
                      </div>
                      <span className="text-base font-black text-[#15325B] tabular-nums ml-2 shrink-0">
                        {run.score} pts
                      </span>
                    </div>
                  );
                })
              )}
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
                Play Today&apos;s Course
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Standalone Achievements & Milestones Modal */}
      {showAchievementsModal && (
        <div className="absolute inset-0 z-40 bg-[#15325B]/45 backdrop-blur-[2px] flex items-center justify-center p-4">
          <div className="w-full max-w-[430px] max-h-[88dvh] overflow-y-auto p-4 sm:p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)]">
            <div className="flex items-start justify-between gap-3">
              <div className="min-w-0">
                <p className="text-[11px] font-extrabold tracking-widest text-[#0284C7] uppercase">
                  Career Milestones
                </p>
                <h2 className="text-xl font-black text-[#15325B] truncate">
                  Achievements ({ui.unlockedAchievements.length}/{ACHIEVEMENTS.length})
                </h2>
                <p className="text-[11px] font-bold text-[#64748B]">
                  Complete milestones to earn rare Diamond rewards
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowAchievementsModal(false)}
                className="px-3 py-2 min-h-[38px] rounded-xl bg-[#F1F5F9] text-[#15325B] text-xs font-extrabold hover:bg-[#E2E8F0] cursor-pointer shrink-0 whitespace-nowrap"
              >
                Close
              </button>
            </div>

            <div className="mt-3 space-y-1.5">
              {ACHIEVEMENTS.map((ach) => {
                const unlocked = ui.unlockedAchievements.includes(ach.id);
                return (
                  <div
                    key={ach.id}
                    className={`flex items-center justify-between gap-2 px-3 py-2.5 rounded-xl border ${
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
                      className={`inline-flex items-center gap-1 px-2 py-1 rounded-lg text-[11px] font-black shrink-0 tabular-nums ${
                        unlocked
                          ? 'bg-[#22C55E] text-white'
                          : 'bg-[#E0F2FE] text-[#0284C7]'
                      }`}
                    >
                      {unlocked ? (
                        'Claimed'
                      ) : (
                        <>
                          <span>+{ach.diamondReward}</span>
                          <DiamondIcon size={11} />
                        </>
                      )}
                    </span>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      )}

      {showHomeScreen && (
        <HomeDashboard
          playerLevel={ui.playerLevel}
          highestLevel={ui.highestLevel}
          bestScore={ui.bestScore}
          bestDistance={ui.bestDistance}
          totalDistance={ui.totalDistance}
          totalPillars={ui.totalPillars}
          totalLifelinesUsed={ui.totalLifelinesUsed}
          lifelinesToReachLevel={ui.lifelinesToReachLevel}
          diamonds={ui.diamonds}
          goldenCoins={ui.goldenCoins}
          unlockedMaps={ui.unlockedMaps}
          purchasedBirds={ui.purchasedBirds}
          unlockedAchievements={ui.unlockedAchievements}
          birdUpgrades={ui.birdUpgrades}
          selectedMap={ui.gameMap}
          selectedBird={ui.skin}
          selectedPremiumSkin={ui.premiumSkin}
          sfxEnabled={ui.sfxEnabled}
          bgmEnabled={ui.bgmEnabled}
          muted={ui.muted}
          graphicsQuality={ui.graphicsQuality}
          difficulty={ui.difficulty}
          onBack={() => {
            soundEngine.play('swoosh');
            setShowHomeScreen(false);
          }}
          onOpenAchievements={() => {
            soundEngine.play('swoosh');
            setShowAchievementsModal(true);
          }}
          onOpenRankLadder={() => {
            soundEngine.play('swoosh');
            setShowRankLadder(true);
          }}
          onToggleSfx={toggleSfx}
          onToggleBgm={toggleBgm}
          onToggleMuted={toggleMute}
          onSelectGraphicsQuality={selectGraphicsQuality}
          onSelectDifficulty={(diffKey) => {
            soundEngine.play('swoosh');
            saveDifficulty(diffKey);
            applyDifficultyToGameModes(diffKey);
            stateRef.current.difficulty = diffKey;
            syncUi();
          }}
        />
      )}

      {showStoreScreen && (
        <StoreScreen
          initialTab={storeInitialTab}
          selectedMap={ui.gameMap}
          selectedBird={ui.skin}
          selectedPremiumSkin={ui.premiumSkin}
          diamonds={ui.diamonds}
          totalPillars={ui.totalPillars}
          unlockedMaps={ui.unlockedMaps}
          purchasedBirds={ui.purchasedBirds}
          birdUpgrades={ui.birdUpgrades}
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
                goldenCoins: s.goldenCoins,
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
                s.totalDiamondsCollected += bonusDiamonds;
                saveDiamonds(s.diamonds);
                saveTotalDiamondsCollected(s.totalDiamondsCollected);
              }
            }
            soundEngine.play('mapUnlock');
            syncUi();
            return true;
          }}
          onSelectMap={(mapKey) => {
            if (!isMapUnlocked(mapKey, stateRef.current.unlockedMaps)) return;
            soundEngine.play('swoosh');
            saveSelectedMap(mapKey);
            stateRef.current.gameMap = mapKey;
            setShowStoreScreen(false);
            syncUi();
          }}
          onSelectBird={(birdKey) => {
            if (!isBirdUnlocked(birdKey, stateRef.current.purchasedBirds)) return;
            saveSelectedBird(birdKey);
            saveSelectedPremiumBird(null);
            soundEngine.setSkin(birdKey, BIRD_SKINS[birdKey].pitchScale);
            soundEngine.play('flap');
            stateRef.current.skin = birdKey;
            stateRef.current.premiumSkin = null;
            setShowStoreScreen(false);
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
            setShowStoreScreen(false);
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
                goldenCoins: s.goldenCoins,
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
                s.totalDiamondsCollected += bonusDiamonds;
                saveDiamonds(s.diamonds);
                saveTotalDiamondsCollected(s.totalDiamondsCollected);
              }
            }
            soundEngine.play('birdUnlock');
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
                goldenCoins: s.goldenCoins,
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
                s.totalDiamondsCollected += bonusDiamonds;
                saveDiamonds(s.diamonds);
                saveTotalDiamondsCollected(s.totalDiamondsCollected);
              }
            }
            soundEngine.play('birdUnlock');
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
            setShowStoreScreen(false);
          }}
        />
      )}

      {showSettingsModal && (
        <SettingsModal
          sfxEnabled={ui.sfxEnabled}
          bgmEnabled={ui.bgmEnabled}
          muted={ui.muted}
          graphicsQuality={ui.graphicsQuality}
          difficulty={ui.difficulty}
          onToggleSfx={toggleSfx}
          onToggleBgm={toggleBgm}
          onToggleMuted={toggleMute}
          onSelectGraphicsQuality={selectGraphicsQuality}
          onSelectDifficulty={(diffKey) => {
            soundEngine.play('swoosh');
            saveDifficulty(diffKey);
            applyDifficultyToGameModes(diffKey);
            stateRef.current.difficulty = diffKey;
            syncUi();
          }}
          onClose={() => {
            soundEngine.play('swoosh');
            setShowSettingsModal(false);
          }}
        />
      )}

      {showRankLadder && (
        <RankLadderModal
          goldenCoins={ui.goldenCoins}
          onClose={() => setShowRankLadder(false)}
        />
      )}

      {showLevelModal && (
        <LevelProgressModal
          playerLevel={ui.playerLevel}
          highestLevel={ui.highestLevel}
          totalPillars={ui.totalPillars}
          totalLifelinesUsed={ui.totalLifelinesUsed}
          lifelinesToReachLevel={ui.lifelinesToReachLevel}
          bestScore={ui.bestScore}
          onOpenAchievements={() => {
            soundEngine.play('swoosh');
            setShowAchievementsModal(true);
          }}
          onClose={() => setShowLevelModal(false)}
        />
      )}

      {showCoinsModal && (
        <CoinRewardsModal
          goldenCoins={ui.goldenCoins}
          bestScore={ui.bestScore}
          onOpenRankLadder={() => {
            soundEngine.play('swoosh');
            setShowRankLadder(true);
          }}
          onClose={() => setShowCoinsModal(false)}
        />
      )}

      {!splashDone && <SplashScreen onComplete={handleSplashComplete} />}
    </div>
  );
}

export default App;
