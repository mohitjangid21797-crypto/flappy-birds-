export type GamePhase = 'ready' | 'playing' | 'paused' | 'dying' | 'gameOver';

export type GameMode = 'heartRun' | 'classic' | 'speedUp' | 'dailyChallenge';

export type DifficultyLevel = 'easy' | 'normal' | 'hard';

export interface DifficultyConfig {
  id: DifficultyLevel;
  label: string;
  speedDelta: number;
  gapDelta: number;
  accentColor: string;
}

export const DIFFICULTIES: Record<DifficultyLevel, DifficultyConfig> = {
  easy: {
    id: 'easy',
    label: 'Easy',
    speedDelta: -30,
    gapDelta: 24,
    accentColor: '#10B981',
  },
  normal: {
    id: 'normal',
    label: 'Normal',
    speedDelta: 0,
    gapDelta: 0,
    accentColor: '#0EA5E9',
  },
  hard: {
    id: 'hard',
    label: 'Hard',
    speedDelta: 38,
    gapDelta: -22,
    accentColor: '#E53E3E',
  },
};

export const DIFFICULTY_ORDER: DifficultyLevel[] = ['easy', 'normal', 'hard'];

export type BirdSkin = 'skyCap' | 'solarAce' | 'emeraldJet';

export type ObstacleKind =
  | 'emeraldCylinder'
  | 'hoverPropellerGate'
  | 'beaconTower'
  | 'crystalSpire'
  | 'teslaCoil'
  | 'skyDrone';

export type MedalTier = 'NONE' | 'BRONZE' | 'SILVER' | 'GOLD' | 'PLATINUM';

export interface ModeConfig {
  id: GameMode;
  label: string;
  subtitle: string;
  pipeSpeed: number;
  pipeGap: number;
  pipeSpacing: number;
  heartsEnabled: boolean;
  accelerates: boolean;
}

export const BASE_GAME_MODES: Record<GameMode, ModeConfig> = {
  heartRun: {
    id: 'heartRun',
    label: 'Heart Run',
    subtitle: '3D moving gates & collectible hearts (Max ♥♥♥ every 10 pts)',
    pipeSpeed: 215,
    pipeGap: 156,
    pipeSpacing: 268,
    heartsEnabled: true,
    accelerates: false,
  },
  classic: {
    id: 'classic',
    label: 'Classic',
    subtitle: 'Pure 1-life arcade run through 3D sky pillars',
    pipeSpeed: 220,
    pipeGap: 148,
    pipeSpacing: 256,
    heartsEnabled: false,
    accelerates: false,
  },
  speedUp: {
    id: 'speedUp',
    label: 'Speed Up',
    subtitle: 'Speed ramps up every point + shield hearts (Max ♥♥♥ every 10 pts)',
    pipeSpeed: 210,
    pipeGap: 152,
    pipeSpacing: 262,
    heartsEnabled: true,
    accelerates: true,
  },
  dailyChallenge: {
    id: 'dailyChallenge',
    label: 'Daily Challenge',
    subtitle: 'Fixed 24h seeded layout — compare your daily scores',
    pipeSpeed: 220,
    pipeGap: 148,
    pipeSpacing: 256,
    heartsEnabled: true,
    accelerates: false,
  },
};

export const GAME_MODES: Record<GameMode, ModeConfig> = {
  heartRun: { ...BASE_GAME_MODES.heartRun },
  classic: { ...BASE_GAME_MODES.classic },
  speedUp: { ...BASE_GAME_MODES.speedUp },
  dailyChallenge: { ...BASE_GAME_MODES.dailyChallenge },
};

export function getModeConfig(
  mode: GameMode,
  difficulty: DifficultyLevel
): ModeConfig {
  const base = BASE_GAME_MODES[mode];
  if (mode === 'dailyChallenge') {
    return { ...base };
  }
  const diff = DIFFICULTIES[difficulty];
  return {
    ...base,
    pipeSpeed: base.pipeSpeed + diff.speedDelta,
    pipeGap: base.pipeGap + diff.gapDelta,
  };
}

export function applyDifficultyToGameModes(difficulty: DifficultyLevel): void {
  const diff = DIFFICULTIES[difficulty];
  for (const modeKey of Object.keys(BASE_GAME_MODES) as GameMode[]) {
    if (modeKey === 'dailyChallenge') {
      GAME_MODES[modeKey].pipeSpeed = BASE_GAME_MODES[modeKey].pipeSpeed;
      GAME_MODES[modeKey].pipeGap = BASE_GAME_MODES[modeKey].pipeGap;
      continue;
    }
    GAME_MODES[modeKey].pipeSpeed =
      BASE_GAME_MODES[modeKey].pipeSpeed + diff.speedDelta;
    GAME_MODES[modeKey].pipeGap =
      BASE_GAME_MODES[modeKey].pipeGap + diff.gapDelta;
  }
}

export interface SkinPalette {
  id: BirdSkin;
  label: string;
  primaryLight: string;
  primaryMid: string;
  primaryDark: string;
  hatCrown: string;
  hatShade: string;
}

export const BIRD_SKINS: Record<BirdSkin, SkinPalette> = {
  skyCap: {
    id: 'skyCap',
    label: 'Sky Cap',
    primaryLight: '#A8ECFF',
    primaryMid: '#42C2FA',
    primaryDark: '#177BB8',
    hatCrown: '#A8703C',
    hatShade: '#6B411C',
  },
  solarAce: {
    id: 'solarAce',
    label: 'Solar Ace',
    primaryLight: '#FFF099',
    primaryMid: '#F59E0B',
    primaryDark: '#B45309',
    hatCrown: '#334155',
    hatShade: '#1E293B',
  },
  emeraldJet: {
    id: 'emeraldJet',
    label: 'Emerald Jet',
    primaryLight: '#A7F3D0',
    primaryMid: '#10B981',
    primaryDark: '#047857',
    hatCrown: '#B91C1C',
    hatShade: '#7F1D1D',
  },
};

export const PHYSICS = {
  gravity: 1480,
  flapVelocity: -455,
  maxFallSpeed: 620,
  groundHeight: 82,
  birdHitRadius: 15,
  pipeWidth: 72,
  pipeCapOverhang: 6,
  pipeCapHeight: 28,
  obstacle3dDepth: 12,
  skyDroneHitRadius: 24,
  maxHearts: 3,
  maxHeartsMilestoneScore: 10,
};

export interface PipePair {
  x: number;
  baseGapCenterY: number;
  gapHeight: number;
  kind: ObstacleKind;
  hoverAmplitude: number;
  hoverSpeed: number;
  phase: number;
  gapPulseAmplitude?: number;
  gapPulseSpeed?: number;
  passed: boolean;
}

export interface HeartPickup {
  x: number;
  baseY: number;
  phase: number;
  collected: boolean;
}

export interface SkyCloud {
  x: number;
  y: number;
  scale: number;
  speedFactor: number;
}

export type ParticleKind = 'burst' | 'trail' | 'feather';

export interface FlapParticle {
  x: number;
  y: number;
  vx: number;
  vy: number;
  size: number;
  life: number;
  maxLife: number;
  color: string;
  kind?: ParticleKind;
  gravity?: number;
  drag?: number;
  rotation?: number;
  spin?: number;
}

export interface FloatingFeedback {
  x: number;
  y: number;
  text: string;
  color: string;
  life: number;
  maxLife: number;
}

export function getPipeBoundsAt(
  pipe: PipePair,
  elapsedTime: number
): { topBottom: number; bottomTop: number; gapCenterY: number } {
  const offset =
    pipe.hoverAmplitude > 0.01
      ? Math.sin(elapsedTime * pipe.hoverSpeed + pipe.phase) *
        pipe.hoverAmplitude
      : 0;
  const gapPulseAmp = pipe.gapPulseAmplitude ?? 0;
  const gapPulseSpd = pipe.gapPulseSpeed ?? 0;
  const gapDelta =
    gapPulseAmp > 0.01
      ? Math.sin(elapsedTime * gapPulseSpd + pipe.phase) * gapPulseAmp
      : 0;
  const gapCenterY = pipe.baseGapCenterY + offset;
  const halfGap = (pipe.gapHeight + gapDelta) / 2;
  return {
    gapCenterY,
    topBottom: gapCenterY - halfGap,
    bottomTop: gapCenterY + halfGap,
  };
}

export function getMedalFromScore(score: number): MedalTier {
  if (score >= 40) return 'PLATINUM';
  if (score >= 30) return 'GOLD';
  if (score >= 20) return 'SILVER';
  if (score >= 10) return 'BRONZE';
  return 'NONE';
}

export type GameMap =
  | 'skyPastel'
  | 'sunsetCanyon'
  | 'emeraldForest'
  | 'midnightAurora'
  | 'volcanicEmber';

export type CelestialTheme =
  | 'dayNightCycle'
  | 'goldenSunset'
  | 'mintDaylight'
  | 'auroraNight'
  | 'volcanicEclipse';

export interface MapConfig {
  id: GameMap;
  label: string;
  unlockLevel: number;
  swatchPrimary: string;
  swatchSecondary: string;
  celestialTheme: CelestialTheme;
  skyColors: [string, string, string, string];
  hillBack: string;
  hillFront: string;
  cloudHalo: string;
  cloudFill: string;
  grassBright: string;
  grassShadow: string;
  soilTop: string;
  soilMid: string;
  soilBottom: string;
  soilPebble: string;
  pillarGradient: [string, string, string, string, string];
  pillarSideShadow: string;
  pillarRim: string;
  pillarBorder: string;
  baseStarIntensity: number;
}

export const GAME_MAPS: Record<GameMap, MapConfig> = {
  skyPastel: {
    id: 'skyPastel',
    label: 'Sunny Sky',
    unlockLevel: 1,
    swatchPrimary: '#56C8FA',
    swatchSecondary: '#F5C3D3',
    celestialTheme: 'dayNightCycle',
    skyColors: ['#56C8FA', '#86DAFC', '#BCEDFF', '#E5F8FF'],
    hillBack: '#FADDE6',
    hillFront: '#F5C3D3',
    cloudHalo: '#B8E6FA',
    cloudFill: '#FFFFFF',
    grassBright: '#18CA00',
    grassShadow: '#0A8F00',
    soilTop: '#8C5D32',
    soilMid: '#CFA774',
    soilBottom: '#6B421D',
    soilPebble: '#472A10',
    pillarGradient: ['#47721E', '#7FB836', '#DCFA8E', '#7FB836', '#365915'],
    pillarSideShadow: '#2B4D12',
    pillarRim: '#DCFA8E',
    pillarBorder: '#1A2D0C',
    baseStarIntensity: 0.22,
  },
  sunsetCanyon: {
    id: 'sunsetCanyon',
    label: 'Sunset Canyon',
    unlockLevel: 2,
    swatchPrimary: '#FF7E5F',
    swatchSecondary: '#FFD166',
    celestialTheme: 'goldenSunset',
    skyColors: ['#7C3AED', '#E1646B', '#FB923C', '#FDE68A'],
    hillBack: '#E07A5F',
    hillFront: '#B5493A',
    cloudHalo: '#FDBA74',
    cloudFill: '#FFEDD5',
    grassBright: '#F59E0B',
    grassShadow: '#B45309',
    soilTop: '#9A3412',
    soilMid: '#D97706',
    soilBottom: '#7C2D12',
    soilPebble: '#431407',
    pillarGradient: ['#9A3412', '#EA580C', '#FED7AA', '#EA580C', '#7C2D12'],
    pillarSideShadow: '#431407',
    pillarRim: '#FDE68A',
    pillarBorder: '#2A0C04',
    baseStarIntensity: 0.45,
  },
  emeraldForest: {
    id: 'emeraldForest',
    label: 'Emerald Canopy',
    unlockLevel: 3,
    swatchPrimary: '#10B981',
    swatchSecondary: '#A7F3D0',
    celestialTheme: 'mintDaylight',
    skyColors: ['#0EA5E9', '#34D399', '#A7F3D0', '#ECFDF5'],
    hillBack: '#6EE7B7',
    hillFront: '#10B981',
    cloudHalo: '#A7F3D0',
    cloudFill: '#F0FDF4',
    grassBright: '#10B981',
    grassShadow: '#047857',
    soilTop: '#5C4033',
    soilMid: '#8B5E3C',
    soilBottom: '#3E2723',
    soilPebble: '#271812',
    pillarGradient: ['#065F46', '#059669', '#6EE7B7', '#059669', '#064E3B'],
    pillarSideShadow: '#022C22',
    pillarRim: '#A7F3D0',
    pillarBorder: '#052E16',
    baseStarIntensity: 0.14,
  },
  midnightAurora: {
    id: 'midnightAurora',
    label: 'Aurora Night',
    unlockLevel: 4,
    swatchPrimary: '#4F46E5',
    swatchSecondary: '#2DD4BF',
    celestialTheme: 'auroraNight',
    skyColors: ['#06081F', '#151946', '#271B5B', '#3B1F6E'],
    hillBack: '#312E81',
    hillFront: '#1E1B4B',
    cloudHalo: '#4338CA',
    cloudFill: '#C7D2FE',
    grassBright: '#2DD4BF',
    grassShadow: '#0F766E',
    soilTop: '#312E81',
    soilMid: '#4338CA',
    soilBottom: '#1E1B4B',
    soilPebble: '#6366F1',
    pillarGradient: ['#115E59', '#14B8A6', '#99F6E4', '#14B8A6', '#134E4A'],
    pillarSideShadow: '#042F2E',
    pillarRim: '#5EEAD4',
    pillarBorder: '#082F49',
    baseStarIntensity: 1.0,
  },
  volcanicEmber: {
    id: 'volcanicEmber',
    label: 'Ember Peaks',
    unlockLevel: 5,
    swatchPrimary: '#DC2626',
    swatchSecondary: '#F97316',
    celestialTheme: 'volcanicEclipse',
    skyColors: ['#1E0A14', '#6B1426', '#C2410C', '#FDBA74'],
    hillBack: '#581C2C',
    hillFront: '#320E19',
    cloudHalo: '#9A3412',
    cloudFill: '#FED7AA',
    grassBright: '#EA580C',
    grassShadow: '#9A3412',
    soilTop: '#3F1D2B',
    soilMid: '#572638',
    soilBottom: '#260E17',
    soilPebble: '#FB923C',
    pillarGradient: ['#3F1D2B', '#7F1D1D', '#FCA5A5', '#7F1D1D', '#270F1B'],
    pillarSideShadow: '#180810',
    pillarRim: '#FDBA74',
    pillarBorder: '#1F0910',
    baseStarIntensity: 0.65,
  },
};

export const GAME_MAP_ORDER: GameMap[] = [
  'skyPastel',
  'sunsetCanyon',
  'emeraldForest',
  'midnightAurora',
  'volcanicEmber',
];

const LEVEL_THRESHOLDS = [0, 3, 7, 12, 18];

export function totalHeartsForLevel(level: number): number {
  if (level <= 1) return 0;
  if (level <= LEVEL_THRESHOLDS.length) {
    return LEVEL_THRESHOLDS[level - 1];
  }
  return LEVEL_THRESHOLDS[LEVEL_THRESHOLDS.length - 1] + (level - LEVEL_THRESHOLDS.length) * 7;
}

export function levelFromTotalHearts(totalHearts: number): number {
  if (totalHearts <= 0) return 1;
  for (let lvl = LEVEL_THRESHOLDS.length; lvl >= 1; lvl--) {
    if (totalHearts >= LEVEL_THRESHOLDS[lvl - 1]) {
      if (lvl === LEVEL_THRESHOLDS.length && totalHearts > LEVEL_THRESHOLDS[LEVEL_THRESHOLDS.length - 1]) {
        return LEVEL_THRESHOLDS.length + Math.floor((totalHearts - LEVEL_THRESHOLDS[LEVEL_THRESHOLDS.length - 1]) / 7);
      }
      return lvl;
    }
  }
  return 1;
}

export function heartsIntoCurrentLevel(totalHearts: number): number {
  const lvl = levelFromTotalHearts(totalHearts);
  return Math.max(0, totalHearts - totalHeartsForLevel(lvl));
}

export function heartsSpanForCurrentLevel(totalHearts: number): number {
  const lvl = levelFromTotalHearts(totalHearts);
  return Math.max(1, totalHeartsForLevel(lvl + 1) - totalHeartsForLevel(lvl));
}

export function isMapUnlocked(map: GameMap, level: number): boolean {
  return level >= GAME_MAPS[map].unlockLevel;
}

export function mapUnlockedAtLevel(level: number): GameMap | null {
  for (const m of GAME_MAP_ORDER) {
    if (GAME_MAPS[m].unlockLevel === level) return m;
  }
  return null;
}

export function nextLockedMap(level: number): GameMap | null {
  for (const m of GAME_MAP_ORDER) {
    if (GAME_MAPS[m].unlockLevel > level) return m;
  }
  return null;
}

