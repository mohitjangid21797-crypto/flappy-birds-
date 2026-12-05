import {
  DifficultyLevel,
  GameMode,
  GraphicsQuality,
  levelFromTotalPillars,
  MAX_BIRD_UPGRADE_LEVEL,
  normalizePurchasedBirds,
  normalizeUnlockedMaps,
  PlayerProgressionState,
} from './types';

export interface DailyAttemptSnapshot {
  id: string;
  score: number;
  coinsCollected: number;
  skin: string;
  timestamp: number;
}

export interface DailyStorageSnapshot {
  dateKey: string;
  bestScore: number;
  attempts: number;
  runs: DailyAttemptSnapshot[];
}

export interface PlayerProgressSnapshot {
  version: number;
  updatedAt: string;
  currentLevel: number;
  highestLevel: number;
  bestScore: number;
  bestDistance: number;
  totalDistance: number;
  totalPillars: number;
  totalDiamondsCollected: number;
  diamonds: number;
  goldenCoins: number;
  totalLifelinesUsed: number;
  lifelinesToReachLevel: number;
  unlockedMaps: string[];
  purchasedBirds: string[];
  birdUpgrades: Record<string, number>;
  selectedMap: string;
  selectedBird: string;
  selectedPremiumBird: string | null;
  unlockedAchievements: string[];
  difficulty: DifficultyLevel;
  mode: GameMode;
  muted: boolean;
  sfxEnabled: boolean;
  bgmEnabled: boolean;
  graphicsQuality: GraphicsQuality;
  dailyStorage: DailyStorageSnapshot;
}

export interface KeyValueStorageAdapter {
  getItem(key: string): string | null;
  setItem(key: string, value: string): void;
  removeItem?(key: string): void;
}

export const SAVE_VERSION = 2;
export const UNIFIED_SAVE_KEY = 'flappy_save_v2';
export const UNIFIED_BACKUP_KEY = 'flappy_save_v2_backup';

export const LEGACY_KEYS = {
  bestScore: 'flappy_best_score',
  difficulty: 'flappy_difficulty',
  mode: 'flappy_mode',
  muted: 'flappy_muted',
  sfxEnabled: 'flappy_sfx_enabled',
  bgmEnabled: 'flappy_bgm_enabled',
  graphicsQuality: 'flappy_graphics_quality',
  selectedBird: 'flappy_selected_bird',
  selectedPremiumBird: 'flappy_selected_premium_bird',
  selectedMap: 'flappy_selected_map',
  goldenCoins: 'flappy_golden_coins',
  goldenHearts: 'flappy_golden_hearts',
  diamonds: 'flappy_diamonds',
  totalDiamondsCollected: 'flappy_total_diamonds_collected',
  totalPillars: 'flappy_total_pillars',
  currentLevel: 'flappy_current_level',
  highestLevel: 'flappy_highest_level',
  bestDistance: 'flappy_best_distance',
  totalDistance: 'flappy_total_distance',
  purchasedBirds: 'flappy_purchased_birds',
  unlockedMaps: 'flappy_unlocked_maps',
  achievements: 'flappy_achievements',
  birdUpgrades: 'flappy_bird_upgrades',
  totalLifelinesUsed: 'flappy_total_lifelines_used',
  lifelinesToReachLevel: 'flappy_lifelines_to_reach_level',
  daily: 'flappy_daily_leaderboard_v1',
} as const;

const VALID_DIFFICULTIES = new Set<DifficultyLevel>(['easy', 'normal', 'hard']);
const VALID_GRAPHICS_QUALITIES = new Set<GraphicsQuality>([
  'low',
  'medium',
  'high',
]);
const VALID_MODES = new Set<GameMode>([
  'classic',
  'speedUp',
  'coinRun',
  'dailyChallenge',
]);

export function getUtcDateKey(now: Date = new Date()): string {
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function createEmptyDailySnapshot(
  dateKey: string = getUtcDateKey()
): DailyStorageSnapshot {
  return {
    dateKey,
    bestScore: 0,
    attempts: 0,
    runs: [],
  };
}

export function createDefaultProgressSnapshot(
  todayKey: string = getUtcDateKey()
): PlayerProgressSnapshot {
  return {
    version: SAVE_VERSION,
    updatedAt: new Date(0).toISOString(),
    currentLevel: 1,
    highestLevel: 1,
    bestScore: 0,
    bestDistance: 0,
    totalDistance: 0,
    totalPillars: 0,
    totalDiamondsCollected: 0,
    diamonds: 0,
    goldenCoins: 0,
    totalLifelinesUsed: 0,
    lifelinesToReachLevel: 0,
    unlockedMaps: ['skyPastel'],
    purchasedBirds: ['skyCap'],
    birdUpgrades: {},
    selectedMap: 'skyPastel',
    selectedBird: 'skyCap',
    selectedPremiumBird: null,
    unlockedAchievements: [],
    difficulty: 'normal',
    mode: 'coinRun',
    muted: false,
    sfxEnabled: true,
    bgmEnabled: true,
    graphicsQuality: 'high',
    dailyStorage: createEmptyDailySnapshot(todayKey),
  };
}

function clampNonNegInt(val: unknown, fallback = 0): number {
  if (typeof val === 'number' && Number.isFinite(val)) {
    return Math.max(0, Math.floor(val));
  }
  if (typeof val === 'string' && val.trim().length > 0) {
    const parsed = Number.parseInt(val, 10);
    if (Number.isFinite(parsed)) {
      return Math.max(0, parsed);
    }
  }
  return fallback;
}

function parseJsonSafe<T>(raw: string | null): T | null {
  if (!raw || raw.trim().length === 0) return null;
  try {
    return JSON.parse(raw) as T;
  } catch {
    return null;
  }
}

function parseStringArray(raw: unknown): string[] {
  if (Array.isArray(raw)) {
    return raw.filter((v): v is string => typeof v === 'string' && v.length > 0);
  }
  if (typeof raw === 'string') {
    const parsed = parseJsonSafe<unknown>(raw);
    if (Array.isArray(parsed)) {
      return parsed.filter(
        (v): v is string => typeof v === 'string' && v.length > 0
      );
    }
  }
  return [];
}

function parseUpgrades(raw: unknown): Record<string, number> {
  let obj: unknown = raw;
  if (typeof raw === 'string') {
    obj = parseJsonSafe<unknown>(raw);
  }
  if (!obj || typeof obj !== 'object' || Array.isArray(obj)) return {};
  const out: Record<string, number> = {};
  for (const [k, v] of Object.entries(obj as Record<string, unknown>)) {
    const lvl = clampNonNegInt(v, 0);
    if (k.length > 0 && lvl > 0) {
      out[k] = Math.min(MAX_BIRD_UPGRADE_LEVEL, lvl);
    }
  }
  return out;
}

export function normalizeModeId(rawMode: unknown): GameMode {
  if (rawMode === 'heartRun') return 'coinRun';
  if (typeof rawMode === 'string' && VALID_MODES.has(rawMode as GameMode)) {
    return rawMode as GameMode;
  }
  return 'coinRun';
}

export function sanitizeDailySnapshot(
  raw: unknown,
  todayKey: string = getUtcDateKey()
): DailyStorageSnapshot {
  if (!raw || typeof raw !== 'object') {
    return createEmptyDailySnapshot(todayKey);
  }
  const obj = raw as Record<string, unknown>;
  if (obj.dateKey !== todayKey) {
    return createEmptyDailySnapshot(todayKey);
  }
  const runsRaw = Array.isArray(obj.runs)
    ? obj.runs
    : Array.isArray(obj.history)
      ? obj.history
      : [];
  const runs: DailyAttemptSnapshot[] = [];
  for (let i = 0; i < runsRaw.length; i++) {
    const item = runsRaw[i];
    if (!item || typeof item !== 'object') continue;
    const h = item as Record<string, unknown>;
    const ts =
      typeof h.timestamp === 'number' && Number.isFinite(h.timestamp)
        ? h.timestamp
        : typeof h.timestamp === 'string'
          ? Date.parse(h.timestamp) || Date.now()
          : Date.now();
    runs.push({
      id:
        typeof h.id === 'string' && h.id.length > 0
          ? h.id
          : `${ts}_${i}`,
      score: clampNonNegInt(h.score, 0),
      coinsCollected: clampNonNegInt(h.coinsCollected ?? h.heartsCollected, 0),
      skin: typeof h.skin === 'string' && h.skin.length > 0 ? h.skin : 'skyCap',
      timestamp: ts,
    });
  }
  const bestScore = Math.max(
    clampNonNegInt(obj.bestScore, 0),
    runs.reduce((mx, row) => Math.max(mx, row.score), 0)
  );
  return {
    dateKey: todayKey,
    bestScore,
    attempts: Math.max(clampNonNegInt(obj.attempts, 0), runs.length),
    runs: runs.slice(0, 10),
  };
}

export function sanitizeProgressSnapshot(
  raw: (Partial<PlayerProgressSnapshot> & { goldenHearts?: number; mode?: string }) | null | undefined,
  todayKey: string = getUtcDateKey()
): PlayerProgressSnapshot {
  const base = createDefaultProgressSnapshot(todayKey);
  if (!raw || typeof raw !== 'object') return base;

  const totalPillars = clampNonNegInt(raw.totalPillars, base.totalPillars);
  const derivedLevel = levelFromTotalPillars(totalPillars);
  const savedCurrentLevel = clampNonNegInt(raw.currentLevel, derivedLevel);
  const currentLevel = Math.max(1, derivedLevel, savedCurrentLevel);
  const highestLevel = Math.max(
    currentLevel,
    clampNonNegInt(raw.highestLevel, currentLevel)
  );

  const selectedMap =
    typeof raw.selectedMap === 'string' && raw.selectedMap.length > 0
      ? raw.selectedMap
      : base.selectedMap;
  const selectedBird =
    typeof raw.selectedBird === 'string' && raw.selectedBird.length > 0
      ? raw.selectedBird
      : base.selectedBird;
  const selectedPremiumBird =
    typeof raw.selectedPremiumBird === 'string' &&
    raw.selectedPremiumBird.length > 0
      ? raw.selectedPremiumBird
      : null;

  const unlockedMapsSet = new Set<string>([
    ...normalizeUnlockedMaps(parseStringArray(raw.unlockedMaps)),
    selectedMap,
  ]);
  const purchasedBirdsSet = new Set<string>([
    ...normalizePurchasedBirds(parseStringArray(raw.purchasedBirds)),
    selectedBird,
  ]);
  if (selectedPremiumBird) {
    purchasedBirdsSet.add(selectedPremiumBird);
  }

  const diamonds = clampNonNegInt(raw.diamonds, 0);
  const totalDiamondsCollected = Math.max(
    diamonds,
    clampNonNegInt(raw.totalDiamondsCollected, diamonds)
  );
  const goldenCoins = Math.max(
    clampNonNegInt(raw.goldenCoins, 0),
    clampNonNegInt(raw.goldenHearts, 0)
  );
  const lifelinesToReachLevel = clampNonNegInt(raw.lifelinesToReachLevel, 0);
  const totalLifelinesUsed = Math.max(
    lifelinesToReachLevel,
    clampNonNegInt(raw.totalLifelinesUsed, 0)
  );

  const difficulty: DifficultyLevel = VALID_DIFFICULTIES.has(
    raw.difficulty as DifficultyLevel
  )
    ? (raw.difficulty as DifficultyLevel)
    : base.difficulty;

  const mode: GameMode = normalizeModeId(raw.mode);

  const bestDistance = clampNonNegInt(raw.bestDistance, 0);
  const totalDistance = Math.max(
    bestDistance,
    clampNonNegInt(raw.totalDistance, bestDistance)
  );
  const graphicsQuality: GraphicsQuality = VALID_GRAPHICS_QUALITIES.has(
    raw.graphicsQuality as GraphicsQuality
  )
    ? (raw.graphicsQuality as GraphicsQuality)
    : base.graphicsQuality;

  return {
    version: SAVE_VERSION,
    updatedAt:
      typeof raw.updatedAt === 'string' && raw.updatedAt.length > 0
        ? raw.updatedAt
        : new Date().toISOString(),
    currentLevel,
    highestLevel,
    bestScore: clampNonNegInt(raw.bestScore, 0),
    bestDistance,
    totalDistance,
    totalPillars,
    totalDiamondsCollected,
    diamonds,
    goldenCoins,
    totalLifelinesUsed,
    lifelinesToReachLevel,
    unlockedMaps: Array.from(unlockedMapsSet),
    purchasedBirds: Array.from(purchasedBirdsSet),
    birdUpgrades: parseUpgrades(raw.birdUpgrades),
    selectedMap,
    selectedBird,
    selectedPremiumBird,
    unlockedAchievements: Array.from(
      new Set(parseStringArray(raw.unlockedAchievements))
    ),
    difficulty,
    mode,
    muted: Boolean(raw.muted),
    sfxEnabled: raw.sfxEnabled === undefined ? true : Boolean(raw.sfxEnabled),
    bgmEnabled: raw.bgmEnabled === undefined ? true : Boolean(raw.bgmEnabled),
    graphicsQuality,
    dailyStorage: sanitizeDailySnapshot(raw.dailyStorage, todayKey),
  };
}

function getBrowserStorageAdapter(): KeyValueStorageAdapter | null {
  try {
    if (typeof window !== 'undefined' && window.localStorage) {
      return window.localStorage;
    }
    if (typeof globalThis !== 'undefined' && 'localStorage' in globalThis) {
      const ls = (globalThis as { localStorage?: KeyValueStorageAdapter })
        .localStorage;
      if (ls) return ls;
    }
  } catch {
    // storage may be disabled or blocked
  }
  return null;
}

export function mergeProgressSnapshots(
  existing: PlayerProgressSnapshot,
  candidate: PlayerProgressSnapshot
): PlayerProgressSnapshot {
  const unlockedMaps = Array.from(
    new Set([...existing.unlockedMaps, ...candidate.unlockedMaps, candidate.selectedMap])
  );
  const purchasedBirds = Array.from(
    new Set([
      ...existing.purchasedBirds,
      ...candidate.purchasedBirds,
      candidate.selectedBird,
      ...(candidate.selectedPremiumBird ? [candidate.selectedPremiumBird] : []),
    ])
  );
  const unlockedAchievements = Array.from(
    new Set([...existing.unlockedAchievements, ...candidate.unlockedAchievements])
  );
  const birdUpgrades: Record<string, number> = { ...existing.birdUpgrades };
  for (const [k, v] of Object.entries(candidate.birdUpgrades)) {
    birdUpgrades[k] = Math.min(
      MAX_BIRD_UPGRADE_LEVEL,
      Math.max(birdUpgrades[k] ?? 0, v)
    );
  }
  const totalPillars = Math.max(existing.totalPillars, candidate.totalPillars);
  const currentLevel = Math.max(
    candidate.currentLevel,
    levelFromTotalPillars(totalPillars)
  );
  const highestLevel = Math.max(
    existing.highestLevel,
    candidate.highestLevel,
    currentLevel
  );
  const totalLifelinesUsed = Math.max(
    existing.totalLifelinesUsed,
    candidate.totalLifelinesUsed
  );
  const lifelinesToReachLevel = Math.min(
    totalLifelinesUsed,
    candidate.currentLevel > existing.currentLevel
      ? candidate.lifelinesToReachLevel
      : existing.currentLevel > candidate.currentLevel
        ? existing.lifelinesToReachLevel
        : Math.max(existing.lifelinesToReachLevel, candidate.lifelinesToReachLevel)
  );

  let dailyStorage = candidate.dailyStorage;
  if (existing.dailyStorage.dateKey === candidate.dailyStorage.dateKey) {
    dailyStorage = {
      dateKey: candidate.dailyStorage.dateKey,
      bestScore: Math.max(
        existing.dailyStorage.bestScore,
        candidate.dailyStorage.bestScore
      ),
      attempts: Math.max(
        existing.dailyStorage.attempts,
        candidate.dailyStorage.attempts
      ),
      runs:
        candidate.dailyStorage.runs.length >=
        existing.dailyStorage.runs.length
          ? candidate.dailyStorage.runs
          : existing.dailyStorage.runs,
    };
  }

  const bestDistance = Math.max(existing.bestDistance, candidate.bestDistance);
  return {
    version: SAVE_VERSION,
    updatedAt: new Date().toISOString(),
    currentLevel,
    highestLevel,
    bestScore: Math.max(existing.bestScore, candidate.bestScore),
    bestDistance,
    totalDistance: Math.max(
      existing.totalDistance,
      candidate.totalDistance,
      bestDistance
    ),
    totalPillars,
    totalDiamondsCollected: Math.max(
      existing.totalDiamondsCollected,
      candidate.totalDiamondsCollected,
      candidate.diamonds
    ),
    diamonds: candidate.diamonds,
    goldenCoins: Math.max(existing.goldenCoins, candidate.goldenCoins),
    totalLifelinesUsed,
    lifelinesToReachLevel,
    unlockedMaps,
    purchasedBirds,
    birdUpgrades,
    selectedMap: candidate.selectedMap,
    selectedBird: candidate.selectedBird,
    selectedPremiumBird: candidate.selectedPremiumBird,
    unlockedAchievements,
    difficulty: candidate.difficulty,
    mode: candidate.mode,
    muted: candidate.muted,
    sfxEnabled: candidate.sfxEnabled,
    bgmEnabled: candidate.bgmEnabled,
    graphicsQuality: candidate.graphicsQuality,
    dailyStorage,
  };
}

export class ProgressStorageService {
  private adapter: KeyValueStorageAdapter | null;
  private cache: PlayerProgressSnapshot | null = null;
  private dirty = false;
  private writeRevision = 0;
  private debounceTimer: ReturnType<typeof setTimeout> | null = null;
  private readonly debounceMs: number;

  constructor(
    adapter?: KeyValueStorageAdapter | null,
    debounceMs: number = 1400
  ) {
    this.adapter = adapter === undefined ? getBrowserStorageAdapter() : adapter;
    this.debounceMs = debounceMs;
  }

  public setAdapter(adapter: KeyValueStorageAdapter | null): void {
    this.clearDebounceTimer();
    this.adapter = adapter;
    this.cache = null;
    this.dirty = false;
  }

  private clearDebounceTimer(): void {
    if (this.debounceTimer !== null) {
      clearTimeout(this.debounceTimer);
      this.debounceTimer = null;
    }
  }

  private safeRead(key: string): string | null {
    if (!this.adapter) return null;
    try {
      return this.adapter.getItem(key);
    } catch {
      return null;
    }
  }

  private safeWrite(key: string, value: string): boolean {
    if (!this.adapter) return false;
    try {
      this.adapter.setItem(key, value);
      return true;
    } catch {
      return false;
    }
  }

  private safeRemove(key: string): void {
    if (!this.adapter || !this.adapter.removeItem) return;
    try {
      this.adapter.removeItem(key);
    } catch {
      // ignore
    }
  }

  public load(todayKey: string = getUtcDateKey()): PlayerProgressSnapshot {
    if (this.cache && this.cache.dailyStorage.dateKey === todayKey) {
      return this.cache;
    }

    const primaryParsed = parseJsonSafe<Partial<PlayerProgressSnapshot> & { goldenHearts?: number; mode?: string }>(
      this.safeRead(UNIFIED_SAVE_KEY)
    );
    const backupParsed = parseJsonSafe<Partial<PlayerProgressSnapshot> & { goldenHearts?: number; mode?: string }>(
      this.safeRead(UNIFIED_BACKUP_KEY)
    );
    const baseParsed = primaryParsed ?? backupParsed;

    const legacyBestScore = clampNonNegInt(this.safeRead(LEGACY_KEYS.bestScore), 0);
    const legacyBestDist = clampNonNegInt(this.safeRead(LEGACY_KEYS.bestDistance), 0);
    const legacyTotalDist = clampNonNegInt(this.safeRead(LEGACY_KEYS.totalDistance), 0);
    const legacyTotalPillars = clampNonNegInt(this.safeRead(LEGACY_KEYS.totalPillars), 0);
    const legacyCurrentLvl = clampNonNegInt(this.safeRead(LEGACY_KEYS.currentLevel), 0);
    const legacyHighestLvl = clampNonNegInt(this.safeRead(LEGACY_KEYS.highestLevel), 0);
    const legacyDiamonds = clampNonNegInt(this.safeRead(LEGACY_KEYS.diamonds), 0);
    const legacyTotalDiamonds = clampNonNegInt(
      this.safeRead(LEGACY_KEYS.totalDiamondsCollected),
      0
    );
    const legacyGoldenCoins = Math.max(
      clampNonNegInt(this.safeRead(LEGACY_KEYS.goldenCoins), 0),
      clampNonNegInt(this.safeRead(LEGACY_KEYS.goldenHearts), 0)
    );
    const legacyMaps = parseStringArray(this.safeRead(LEGACY_KEYS.unlockedMaps));
    const legacyBirds = parseStringArray(this.safeRead(LEGACY_KEYS.purchasedBirds));
    const legacyAchs = parseStringArray(this.safeRead(LEGACY_KEYS.achievements));
    const legacyUpgrades = parseUpgrades(this.safeRead(LEGACY_KEYS.birdUpgrades));
    const legacySelectedMap = this.safeRead(LEGACY_KEYS.selectedMap);
    const legacySelectedBird = this.safeRead(LEGACY_KEYS.selectedBird);
    const legacySelectedPrem = this.safeRead(LEGACY_KEYS.selectedPremiumBird);
    const legacyDiff = this.safeRead(LEGACY_KEYS.difficulty);
    const legacyMode = this.safeRead(LEGACY_KEYS.mode);
    const legacyMuted = this.safeRead(LEGACY_KEYS.muted);
    const legacySfxEnabled = this.safeRead(LEGACY_KEYS.sfxEnabled);
    const legacyBgmEnabled = this.safeRead(LEGACY_KEYS.bgmEnabled);
    const legacyGraphicsQuality = this.safeRead(LEGACY_KEYS.graphicsQuality);
    const legacyDaily = parseJsonSafe<unknown>(this.safeRead(LEGACY_KEYS.daily));
    const legacyTotalLifelines = clampNonNegInt(
      this.safeRead(LEGACY_KEYS.totalLifelinesUsed),
      0
    );
    const legacyLifelinesToLevel = clampNonNegInt(
      this.safeRead(LEGACY_KEYS.lifelinesToReachLevel),
      0
    );

    const hasLegacyProgress =
      legacyBestScore > 0 ||
      legacyTotalDist > 0 ||
      legacyTotalPillars > 0 ||
      legacyDiamonds > 0 ||
      legacyGoldenCoins > 0 ||
      legacyTotalLifelines > 0 ||
      legacyLifelinesToLevel > 0 ||
      legacyMaps.length > 0 ||
      legacyBirds.length > 0 ||
      legacyAchs.length > 0 ||
      legacyDaily !== null ||
      legacySelectedMap !== null ||
      legacySelectedBird !== null ||
      legacySfxEnabled !== null ||
      legacyBgmEnabled !== null ||
      legacyGraphicsQuality !== null;

    let snapshot: PlayerProgressSnapshot;
    if (baseParsed) {
      const sanitizedPrimary = sanitizeProgressSnapshot(baseParsed, todayKey);
      if (hasLegacyProgress) {
        const legacySanitized = sanitizeProgressSnapshot(
          {
            currentLevel: legacyCurrentLvl,
            highestLevel: legacyHighestLvl,
            bestScore: legacyBestScore,
            bestDistance: legacyBestDist,
            totalDistance: Math.max(legacyTotalDist, legacyBestDist),
            totalPillars: legacyTotalPillars,
            diamonds: legacyDiamonds > 0 ? legacyDiamonds : sanitizedPrimary.diamonds,
            totalDiamondsCollected: Math.max(legacyTotalDiamonds, legacyDiamonds),
            goldenCoins: legacyGoldenCoins,
            totalLifelinesUsed: legacyTotalLifelines,
            lifelinesToReachLevel: legacyLifelinesToLevel,
            unlockedMaps: legacyMaps,
            purchasedBirds: legacyBirds,
            birdUpgrades: legacyUpgrades,
            selectedMap: legacySelectedMap ?? sanitizedPrimary.selectedMap,
            selectedBird: legacySelectedBird ?? sanitizedPrimary.selectedBird,
            selectedPremiumBird:
              legacySelectedPrem ?? sanitizedPrimary.selectedPremiumBird,
            unlockedAchievements: legacyAchs,
            difficulty: (legacyDiff as DifficultyLevel) ?? sanitizedPrimary.difficulty,
            mode: normalizeModeId(legacyMode ?? sanitizedPrimary.mode),
            muted: legacyMuted !== null ? legacyMuted === 'true' : sanitizedPrimary.muted,
            sfxEnabled:
              baseParsed.sfxEnabled !== undefined
                ? sanitizedPrimary.sfxEnabled
                : legacySfxEnabled !== null
                  ? legacySfxEnabled !== 'false'
                  : true,
            bgmEnabled:
              baseParsed.bgmEnabled !== undefined
                ? sanitizedPrimary.bgmEnabled
                : legacyBgmEnabled !== null
                  ? legacyBgmEnabled !== 'false'
                  : true,
            graphicsQuality:
              baseParsed.graphicsQuality !== undefined
                ? sanitizedPrimary.graphicsQuality
                : (legacyGraphicsQuality as GraphicsQuality) ??
                  sanitizedPrimary.graphicsQuality,
            dailyStorage: legacyDaily
              ? sanitizeDailySnapshot(legacyDaily, todayKey)
              : sanitizedPrimary.dailyStorage,
          },
          todayKey
        );
        snapshot = mergeProgressSnapshots(legacySanitized, sanitizedPrimary);
      } else {
        snapshot = sanitizedPrimary;
      }
      if (!primaryParsed && backupParsed) {
        this.writeImmediate(snapshot);
      }
    } else if (hasLegacyProgress) {
      snapshot = sanitizeProgressSnapshot(
        {
          currentLevel: legacyCurrentLvl,
          highestLevel: legacyHighestLvl,
          bestScore: legacyBestScore,
          bestDistance: legacyBestDist,
          totalDistance: Math.max(legacyTotalDist, legacyBestDist),
          totalPillars: legacyTotalPillars,
          diamonds: legacyDiamonds,
          totalDiamondsCollected: Math.max(legacyTotalDiamonds, legacyDiamonds),
          goldenCoins: legacyGoldenCoins,
          totalLifelinesUsed: legacyTotalLifelines,
          lifelinesToReachLevel: legacyLifelinesToLevel,
          unlockedMaps: legacyMaps,
          purchasedBirds: legacyBirds,
          birdUpgrades: legacyUpgrades,
          selectedMap: legacySelectedMap ?? undefined,
          selectedBird: legacySelectedBird ?? undefined,
          selectedPremiumBird: legacySelectedPrem,
          unlockedAchievements: legacyAchs,
          difficulty: (legacyDiff as DifficultyLevel) ?? undefined,
          mode: legacyMode ? normalizeModeId(legacyMode) : undefined,
          muted: legacyMuted === 'true',
          sfxEnabled: legacySfxEnabled !== 'false',
          bgmEnabled: legacyBgmEnabled !== 'false',
          graphicsQuality:
            (legacyGraphicsQuality as GraphicsQuality) ?? undefined,
          dailyStorage: legacyDaily
            ? sanitizeDailySnapshot(legacyDaily, todayKey)
            : undefined,
        },
        todayKey
      );
      this.writeImmediate(snapshot);
    } else {
      snapshot = createDefaultProgressSnapshot(todayKey);
    }

    this.cache = snapshot;
    this.dirty = false;
    return snapshot;
  }

  public getCached(): PlayerProgressSnapshot {
    return this.cache ?? this.load();
  }

  public reloadFromDisk(todayKey: string = getUtcDateKey()): PlayerProgressSnapshot {
    this.cache = null;
    this.dirty = false;
    return this.load(todayKey);
  }

  public update(
    updater: (prev: PlayerProgressSnapshot) => Partial<PlayerProgressSnapshot>,
    options: { immediate?: boolean } = {}
  ): PlayerProgressSnapshot {
    const current = this.getCached();
    const patch = updater(current);
    const todayKey =
      patch.dailyStorage?.dateKey ??
      current.dailyStorage.dateKey ??
      getUtcDateKey();

    const rawNext: PlayerProgressSnapshot = sanitizeProgressSnapshot(
      {
        ...current,
        ...patch,
        updatedAt: new Date().toISOString(),
      },
      todayKey
    );

    const merged = mergeProgressSnapshots(current, rawNext);
    if (typeof patch.diamonds === 'number') {
      merged.diamonds = Math.max(0, Math.floor(patch.diamonds));
    }
    if (patch.selectedPremiumBird !== undefined) {
      merged.selectedPremiumBird = patch.selectedPremiumBird;
    }
    if (patch.selectedBird !== undefined) {
      merged.selectedBird = patch.selectedBird;
    }
    if (patch.selectedMap !== undefined) {
      merged.selectedMap = patch.selectedMap;
    }
    if (patch.difficulty !== undefined) {
      merged.difficulty = patch.difficulty;
    }
    if (patch.mode !== undefined) {
      merged.mode = normalizeModeId(patch.mode);
    }
    if (patch.muted !== undefined) {
      merged.muted = patch.muted;
    }
    if (patch.sfxEnabled !== undefined) {
      merged.sfxEnabled = patch.sfxEnabled;
    }
    if (patch.bgmEnabled !== undefined) {
      merged.bgmEnabled = patch.bgmEnabled;
    }
    if (patch.graphicsQuality !== undefined) {
      merged.graphicsQuality = patch.graphicsQuality;
    }

    this.cache = merged;
    this.dirty = true;

    if (options.immediate !== false) {
      this.flush();
    } else {
      this.scheduleDebouncedSave();
    }
    return merged;
  }

  public scheduleDebouncedSave(): void {
    if (!this.dirty || this.debounceTimer !== null) return;
    this.debounceTimer = setTimeout(() => {
      this.debounceTimer = null;
      this.flush();
    }, this.debounceMs);
  }

  public flush(): boolean {
    this.clearDebounceTimer();
    if (!this.cache) return false;
    if (!this.dirty && this.safeRead(UNIFIED_SAVE_KEY) !== null) {
      return true;
    }
    const ok = this.writeImmediate(this.cache);
    if (ok) {
      this.dirty = false;
    }
    return ok;
  }

  private writeImmediate(snapshot: PlayerProgressSnapshot): boolean {
    if (!this.adapter) return false;
    this.writeRevision += 1;
    const rev = this.writeRevision;
    const payload = JSON.stringify(snapshot);
    const wrotePrimary = this.safeWrite(UNIFIED_SAVE_KEY, payload);
    if (rev !== this.writeRevision) return wrotePrimary;
    this.safeWrite(UNIFIED_BACKUP_KEY, payload);

    this.safeWrite(LEGACY_KEYS.bestScore, String(snapshot.bestScore));
    this.safeWrite(LEGACY_KEYS.bestDistance, String(snapshot.bestDistance));
    this.safeWrite(LEGACY_KEYS.totalDistance, String(snapshot.totalDistance));
    this.safeWrite(LEGACY_KEYS.currentLevel, String(snapshot.currentLevel));
    this.safeWrite(LEGACY_KEYS.highestLevel, String(snapshot.highestLevel));
    this.safeWrite(LEGACY_KEYS.totalPillars, String(snapshot.totalPillars));
    this.safeWrite(LEGACY_KEYS.diamonds, String(snapshot.diamonds));
    this.safeWrite(
      LEGACY_KEYS.totalDiamondsCollected,
      String(snapshot.totalDiamondsCollected)
    );
    this.safeWrite(LEGACY_KEYS.goldenCoins, String(snapshot.goldenCoins));
    this.safeWrite(LEGACY_KEYS.goldenHearts, String(snapshot.goldenCoins));
    this.safeWrite(
      LEGACY_KEYS.totalLifelinesUsed,
      String(snapshot.totalLifelinesUsed)
    );
    this.safeWrite(
      LEGACY_KEYS.lifelinesToReachLevel,
      String(snapshot.lifelinesToReachLevel)
    );
    this.safeWrite(
      LEGACY_KEYS.unlockedMaps,
      JSON.stringify(snapshot.unlockedMaps)
    );
    this.safeWrite(
      LEGACY_KEYS.purchasedBirds,
      JSON.stringify(snapshot.purchasedBirds)
    );
    this.safeWrite(
      LEGACY_KEYS.birdUpgrades,
      JSON.stringify(snapshot.birdUpgrades)
    );
    this.safeWrite(LEGACY_KEYS.selectedMap, snapshot.selectedMap);
    this.safeWrite(LEGACY_KEYS.selectedBird, snapshot.selectedBird);
    if (snapshot.selectedPremiumBird) {
      this.safeWrite(
        LEGACY_KEYS.selectedPremiumBird,
        snapshot.selectedPremiumBird
      );
    } else {
      this.safeRemove(LEGACY_KEYS.selectedPremiumBird);
    }
    this.safeWrite(
      LEGACY_KEYS.achievements,
      JSON.stringify(snapshot.unlockedAchievements)
    );
    this.safeWrite(LEGACY_KEYS.difficulty, snapshot.difficulty);
    this.safeWrite(LEGACY_KEYS.mode, snapshot.mode);
    this.safeWrite(LEGACY_KEYS.muted, String(snapshot.muted));
    this.safeWrite(LEGACY_KEYS.sfxEnabled, String(snapshot.sfxEnabled));
    this.safeWrite(LEGACY_KEYS.bgmEnabled, String(snapshot.bgmEnabled));
    this.safeWrite(LEGACY_KEYS.graphicsQuality, snapshot.graphicsQuality);
    this.safeWrite(LEGACY_KEYS.daily, JSON.stringify(snapshot.dailyStorage));
    return wrotePrimary;
  }

  public toProgressionState(): PlayerProgressionState {
    const s = this.getCached();
    return {
      totalPillars: s.totalPillars,
      diamonds: s.diamonds,
      goldenCoins: s.goldenCoins,
      unlockedMaps: s.unlockedMaps,
      purchasedBirds: s.purchasedBirds,
      unlockedAchievements: s.unlockedAchievements,
      birdUpgrades: s.birdUpgrades,
    };
  }
}

export const progressStorage = new ProgressStorageService();

let lifecycleHooksRegistered = false;

export function registerProgressLifecycleHooks(): () => void {
  if (typeof window === 'undefined' || typeof document === 'undefined') {
    return () => {};
  }
  if (lifecycleHooksRegistered) {
    return () => {};
  }
  lifecycleHooksRegistered = true;

  const onVisibilityChange = () => {
    if (document.visibilityState === 'hidden') {
      progressStorage.flush();
    }
  };
  const onPageHide = () => {
    progressStorage.flush();
  };
  const onBeforeUnload = () => {
    progressStorage.flush();
  };

  document.addEventListener('visibilitychange', onVisibilityChange);
  window.addEventListener('pagehide', onPageHide);
  window.addEventListener('beforeunload', onBeforeUnload);

  return () => {
    lifecycleHooksRegistered = false;
    document.removeEventListener('visibilitychange', onVisibilityChange);
    window.removeEventListener('pagehide', onPageHide);
    window.removeEventListener('beforeunload', onBeforeUnload);
  };
}
