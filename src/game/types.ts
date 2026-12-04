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

export type BirdSkin =
  | 'skyCap'
  | 'solarAce'
  | 'emeraldJet'
  | 'auroraOwl'
  | 'emberPhoenix'
  | 'frostGlider'
  | 'duneSwift'
  | 'coralDiver'
  | 'neonCyber'
  | 'cosmicVoid';

export type BirdHeadgear =
  | 'fedora'
  | 'goggles'
  | 'flameCrest'
  | 'beanie'
  | 'cyberVisor'
  | 'cosmicHalo'
  | 'royalCrown'
  | 'phantomCowl'
  | 'seraphHalo'
  | 'prismTiara';

export type PremiumBirdSkin =
  | 'royalSovereign'
  | 'shadowPhantom'
  | 'heartSeraph'
  | 'prismaticApex';

export type ObstacleKind =
  | 'emeraldCylinder'
  | 'hoverPropellerGate'
  | 'beaconTower'
  | 'crystalSpire'
  | 'teslaCoil'
  | 'skyDrone';

export function getObstacleDamageHearts(kind: ObstacleKind): number {
  return kind === 'teslaCoil' || kind === 'skyDrone' ? 2 : 1;
}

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
    subtitle: '3D moving gates & collectible hearts (Max ♥ every 10 pts)',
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
    subtitle: 'Speed ramps up every point + shield hearts (Max ♥ every 10 pts)',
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

export interface BirdCapabilities {
  id: BirdSkin;
  label: string;
  role: string;
  capabilitySummary: string;
  homeBiomeIndex: number;
  homeBiomeName: string;
  unlockHearts: number;
  shopPrice: number;
  gravityScale: number;
  flapScale: number;
  speedScale: number;
  hitRadiusScale: number;
  heartMagnetScale: number;
  startingHearts: number;
  maxHearts: number;
  invulnDuration: number;
  heartChargeBonusEvery: number;
  pitchScale: number;
  headgear: BirdHeadgear;
  primaryLight: string;
  primaryMid: string;
  primaryDark: string;
  hatCrown: string;
  hatShade: string;
  accentGlow: string;
  upgradeLevel?: number;
  heartMasteryTier?: number;
}

export type SkinPalette = BirdCapabilities;

export const BIRD_SKINS: Record<BirdSkin, BirdCapabilities> = {
  skyCap: {
    id: 'skyCap',
    label: 'Sky Cap',
    role: 'Balanced All-Rounder',
    capabilitySummary: 'Steady lift & crisp control across calm valley winds',
    homeBiomeIndex: 0,
    homeBiomeName: 'Sunny Skylands',
    unlockHearts: 0,
    shopPrice: 0,
    gravityScale: 1.0,
    flapScale: 1.0,
    speedScale: 1.0,
    hitRadiusScale: 1.0,
    heartMagnetScale: 1.0,
    startingHearts: 1,
    maxHearts: 3,
    invulnDuration: 1.35,
    heartChargeBonusEvery: 0,
    pitchScale: 1.0,
    headgear: 'fedora',
    primaryLight: '#A8ECFF',
    primaryMid: '#42C2FA',
    primaryDark: '#177BB8',
    hatCrown: '#A8703C',
    hatShade: '#6B411C',
    accentGlow: '#56C8FA',
  },
  solarAce: {
    id: 'solarAce',
    label: 'Solar Ace',
    role: 'Canyon Thermal Glider',
    capabilitySummary: 'Low-gravity glide & +8% lift to master deep canyons',
    homeBiomeIndex: 1,
    homeBiomeName: 'Sunset Canyons',
    unlockHearts: 0,
    shopPrice: 0,
    gravityScale: 0.88,
    flapScale: 1.08,
    speedScale: 1.0,
    hitRadiusScale: 0.96,
    heartMagnetScale: 1.1,
    startingHearts: 1,
    maxHearts: 3,
    invulnDuration: 1.45,
    heartChargeBonusEvery: 0,
    pitchScale: 0.9,
    headgear: 'fedora',
    primaryLight: '#FFF099',
    primaryMid: '#F59E0B',
    primaryDark: '#B45309',
    hatCrown: '#334155',
    hatShade: '#1E293B',
    accentGlow: '#FBBF24',
  },
  emeraldJet: {
    id: 'emeraldJet',
    label: 'Emerald Jet',
    role: 'Canopy Turbo Dart',
    capabilitySummary: '+12% cruise speed & 10% slimmer frame for tight gates',
    homeBiomeIndex: 2,
    homeBiomeName: 'Emerald Canopy',
    unlockHearts: 0,
    shopPrice: 0,
    gravityScale: 1.05,
    flapScale: 1.04,
    speedScale: 1.12,
    hitRadiusScale: 0.9,
    heartMagnetScale: 1.05,
    startingHearts: 1,
    maxHearts: 3,
    invulnDuration: 1.35,
    heartChargeBonusEvery: 0,
    pitchScale: 1.12,
    headgear: 'fedora',
    primaryLight: '#A7F3D0',
    primaryMid: '#10B981',
    primaryDark: '#047857',
    hatCrown: '#B91C1C',
    hatShade: '#7F1D1D',
    accentGlow: '#34D399',
  },
  auroraOwl: {
    id: 'auroraOwl',
    label: 'Aurora Owl',
    role: 'Polar Magnet Seeker',
    capabilitySummary: '1.55x wide Heart Magnet + 2 starting shield hearts',
    homeBiomeIndex: 3,
    homeBiomeName: 'Aurora Night',
    unlockHearts: 150,
    shopPrice: 40,
    gravityScale: 0.92,
    flapScale: 1.02,
    speedScale: 1.0,
    hitRadiusScale: 0.95,
    heartMagnetScale: 1.55,
    startingHearts: 2,
    maxHearts: 3,
    invulnDuration: 1.55,
    heartChargeBonusEvery: 5,
    pitchScale: 0.95,
    headgear: 'goggles',
    primaryLight: '#C7D2FE',
    primaryMid: '#6366F1',
    primaryDark: '#312E81',
    hatCrown: '#14B8A6',
    hatShade: '#0F766E',
    accentGlow: '#2DD4BF',
  },
  emberPhoenix: {
    id: 'emberPhoenix',
    label: 'Ember Phoenix',
    role: 'Armored Firebird',
    capabilitySummary: '4 Max Shields, 2 starting ♥ & 2.0s Flame Shield aura',
    homeBiomeIndex: 4,
    homeBiomeName: 'Ember Peaks',
    unlockHearts: 300,
    shopPrice: 70,
    gravityScale: 1.02,
    flapScale: 1.06,
    speedScale: 1.04,
    hitRadiusScale: 0.96,
    heartMagnetScale: 1.15,
    startingHearts: 2,
    maxHearts: 4,
    invulnDuration: 2.0,
    heartChargeBonusEvery: 0,
    pitchScale: 0.86,
    headgear: 'flameCrest',
    primaryLight: '#FED7AA',
    primaryMid: '#EF4444',
    primaryDark: '#991B1B',
    hatCrown: '#F59E0B',
    hatShade: '#B45309',
    accentGlow: '#FB923C',
  },
  frostGlider: {
    id: 'frostGlider',
    label: 'Frost Penguin',
    role: 'Arctic Wind Stabilizer',
    capabilitySummary: 'Heavy wind-cutting stability & 1.85s Frost Barrier',
    homeBiomeIndex: 5,
    homeBiomeName: 'Glacier Tundra',
    unlockHearts: 500,
    shopPrice: 110,
    gravityScale: 1.06,
    flapScale: 1.08,
    speedScale: 0.98,
    hitRadiusScale: 0.94,
    heartMagnetScale: 1.2,
    startingHearts: 2,
    maxHearts: 3,
    invulnDuration: 1.85,
    heartChargeBonusEvery: 5,
    pitchScale: 0.92,
    headgear: 'beanie',
    primaryLight: '#F0F9FF',
    primaryMid: '#38BDF8',
    primaryDark: '#0369A1',
    hatCrown: '#EC4899',
    hatShade: '#9D174D',
    accentGlow: '#BAE6FD',
  },
  duneSwift: {
    id: 'duneSwift',
    label: 'Dune Swift',
    role: 'Desert Micro-Sprinter',
    capabilitySummary: 'Smallest hitbox (0.84x) & crisp micro-tap agility',
    homeBiomeIndex: 6,
    homeBiomeName: 'Golden Dunes',
    unlockHearts: 750,
    shopPrice: 160,
    gravityScale: 0.94,
    flapScale: 0.95,
    speedScale: 1.08,
    hitRadiusScale: 0.84,
    heartMagnetScale: 1.2,
    startingHearts: 1,
    maxHearts: 3,
    invulnDuration: 1.5,
    heartChargeBonusEvery: 4,
    pitchScale: 1.18,
    headgear: 'goggles',
    primaryLight: '#FEF3C7',
    primaryMid: '#D97706',
    primaryDark: '#78350F',
    hatCrown: '#06B6D4',
    hatShade: '#0E7490',
    accentGlow: '#FDE68A',
  },
  coralDiver: {
    id: 'coralDiver',
    label: 'Coral Pelagic',
    role: 'Abyssal Buoyant Flyer',
    capabilitySummary: '0.80x ultra-buoyant float, 1.35x magnet & 4 Max Shields',
    homeBiomeIndex: 7,
    homeBiomeName: 'Coral Abyss',
    unlockHearts: 1050,
    shopPrice: 220,
    gravityScale: 0.8,
    flapScale: 0.96,
    speedScale: 0.98,
    hitRadiusScale: 0.9,
    heartMagnetScale: 1.35,
    startingHearts: 2,
    maxHearts: 4,
    invulnDuration: 1.75,
    heartChargeBonusEvery: 4,
    pitchScale: 1.04,
    headgear: 'goggles',
    primaryLight: '#CCFBF1',
    primaryMid: '#14B8A6',
    primaryDark: '#0F766E',
    hatCrown: '#F43F5E',
    hatShade: '#9F1239',
    accentGlow: '#5EEAD4',
  },
  neonCyber: {
    id: 'neonCyber',
    label: 'Neon Cyber',
    role: 'Heart Overdrive Drone',
    capabilitySummary: 'Fast heart-pillar charge (+33%) & 0.88x precision hull',
    homeBiomeIndex: 8,
    homeBiomeName: 'Neon Skyline',
    unlockHearts: 1400,
    shopPrice: 300,
    gravityScale: 0.96,
    flapScale: 1.02,
    speedScale: 1.1,
    hitRadiusScale: 0.88,
    heartMagnetScale: 1.35,
    startingHearts: 2,
    maxHearts: 4,
    invulnDuration: 1.75,
    heartChargeBonusEvery: 3,
    pitchScale: 1.22,
    headgear: 'cyberVisor',
    primaryLight: '#F5D0FE',
    primaryMid: '#D946EF',
    primaryDark: '#701A75',
    hatCrown: '#22D3EE',
    hatShade: '#0E7490',
    accentGlow: '#22D3EE',
  },
  cosmicVoid: {
    id: 'cosmicVoid',
    label: 'Cosmic Void',
    role: 'Apex Starlight Champion',
    capabilitySummary: 'Apex stats: 0.86x glide, 0.86x hitbox, 1.5x magnet, 4 Max ♥',
    homeBiomeIndex: 9,
    homeBiomeName: 'Cosmic Void',
    unlockHearts: 1800,
    shopPrice: 400,
    gravityScale: 0.86,
    flapScale: 1.04,
    speedScale: 1.08,
    hitRadiusScale: 0.86,
    heartMagnetScale: 1.5,
    startingHearts: 2,
    maxHearts: 4,
    invulnDuration: 2.0,
    heartChargeBonusEvery: 3,
    pitchScale: 1.08,
    headgear: 'cosmicHalo',
    primaryLight: '#E9D5FF',
    primaryMid: '#8B5CF6',
    primaryDark: '#3B0764',
    hatCrown: '#FDE047',
    hatShade: '#CA8A04',
    accentGlow: '#C084FC',
  },
};

export const BIRD_SKIN_ORDER: BirdSkin[] = [
  'skyCap',
  'solarAce',
  'emeraldJet',
  'auroraOwl',
  'emberPhoenix',
  'frostGlider',
  'duneSwift',
  'coralDiver',
  'neonCyber',
  'cosmicVoid',
];

export interface PremiumBirdSkinConfig {
  id: PremiumBirdSkin;
  label: string;
  role: string;
  capabilitySummary: string;
  modifierBadges: string[];
  shopPrice: number;
  gravityScale: number;
  flapScale: number;
  speedScale: number;
  hitRadiusScale: number;
  heartMagnetScale: number;
  startingHearts: number;
  maxHearts: number;
  invulnDuration: number;
  heartChargeBonusEvery: number;
  pitchScale: number;
  headgear: BirdHeadgear;
  primaryLight: string;
  primaryMid: string;
  primaryDark: string;
  hatCrown: string;
  hatShade: string;
  accentGlow: string;
}

export const PREMIUM_BIRD_SKINS: Record<PremiumBirdSkin, PremiumBirdSkinConfig> = {
  royalSovereign: {
    id: 'royalSovereign',
    label: 'Royal Sovereign',
    role: 'Gilded Shield Guardian',
    capabilitySummary: '+1 Starting ♥, 1.80s Golden Shield, 1.20x Magnet & +4% Lift',
    modifierBadges: ['+1 Start ♥', '1.80s Shield', '1.20x Magnet', '+4% Lift'],
    shopPrice: 25,
    gravityScale: 0.96,
    flapScale: 1.04,
    speedScale: 1.0,
    hitRadiusScale: 0.94,
    heartMagnetScale: 1.2,
    startingHearts: 2,
    maxHearts: 3,
    invulnDuration: 1.8,
    heartChargeBonusEvery: 5,
    pitchScale: 0.96,
    headgear: 'royalCrown',
    primaryLight: '#FEF08A',
    primaryMid: '#F59E0B',
    primaryDark: '#92400E',
    hatCrown: '#FDE047',
    hatShade: '#B45309',
    accentGlow: '#FBBF24',
  },
  shadowPhantom: {
    id: 'shadowPhantom',
    label: 'Shadow Phantom',
    role: 'Stealth Precision Flyer',
    capabilitySummary: '-14% Precision Hitbox (0.86x), +8% Speed & fast heart charge',
    modifierBadges: ['-14% Hitbox', '+8% Speed', '0.94x Glide', 'Bonus ♥/4p'],
    shopPrice: 45,
    gravityScale: 0.94,
    flapScale: 1.02,
    speedScale: 1.08,
    hitRadiusScale: 0.86,
    heartMagnetScale: 1.25,
    startingHearts: 1,
    maxHearts: 3,
    invulnDuration: 1.65,
    heartChargeBonusEvery: 4,
    pitchScale: 1.14,
    headgear: 'phantomCowl',
    primaryLight: '#DDD6FE',
    primaryMid: '#6D28D9',
    primaryDark: '#1E1B4B',
    hatCrown: '#F43F5E',
    hatShade: '#0F172A',
    accentGlow: '#A855F7',
  },
  heartSeraph: {
    id: 'heartSeraph',
    label: 'Heart Seraph',
    role: 'Radiant Heart Harvester',
    capabilitySummary: '1.50x Heart Magnet, 4 Max Shields, 2 Start ♥ & rapid ♥ spawn',
    modifierBadges: ['1.50x Magnet', '4 Max ♥', '2 Start ♥', 'Bonus ♥/3p'],
    shopPrice: 75,
    gravityScale: 0.9,
    flapScale: 1.04,
    speedScale: 1.02,
    hitRadiusScale: 0.9,
    heartMagnetScale: 1.5,
    startingHearts: 2,
    maxHearts: 4,
    invulnDuration: 1.9,
    heartChargeBonusEvery: 3,
    pitchScale: 1.06,
    headgear: 'seraphHalo',
    primaryLight: '#FFE4E6',
    primaryMid: '#FB7185',
    primaryDark: '#9F1239',
    hatCrown: '#FDE047',
    hatShade: '#E11D48',
    accentGlow: '#FDA4AF',
  },
  prismaticApex: {
    id: 'prismaticApex',
    label: 'Prismatic Apex',
    role: 'Diamond Prism Champion',
    capabilitySummary: '0.84x Feather Glide, 0.85x Hitbox, 4 Max ♥ & 2.10s Prism Shield',
    modifierBadges: ['0.84x Glide', '-15% Hitbox', '4 Max ♥', '2.10s Shield'],
    shopPrice: 110,
    gravityScale: 0.84,
    flapScale: 1.05,
    speedScale: 1.06,
    hitRadiusScale: 0.85,
    heartMagnetScale: 1.45,
    startingHearts: 2,
    maxHearts: 4,
    invulnDuration: 2.1,
    heartChargeBonusEvery: 3,
    pitchScale: 1.1,
    headgear: 'prismTiara',
    primaryLight: '#CFFAFE',
    primaryMid: '#06B6D4',
    primaryDark: '#164E63',
    hatCrown: '#67E8F9',
    hatShade: '#0E7490',
    accentGlow: '#22D3EE',
  },
};

export const PREMIUM_BIRD_SKIN_ORDER: PremiumBirdSkin[] = [
  'royalSovereign',
  'shadowPhantom',
  'heartSeraph',
  'prismaticApex',
];

export const MAX_BIRD_UPGRADE_LEVEL = 5;
export const BIRD_UPGRADE_COSTS = [10, 20, 35, 55, 80] as const;

export function getBirdUpgradeCost(currentLevel: number): number {
  if (currentLevel < 0 || currentLevel >= MAX_BIRD_UPGRADE_LEVEL) return 0;
  return BIRD_UPGRADE_COSTS[currentLevel];
}

export function getBirdUpgradeLevel(
  birdId: string,
  upgrades: Record<string, number>
): number {
  const raw = upgrades[birdId] ?? 0;
  return Math.max(0, Math.min(MAX_BIRD_UPGRADE_LEVEL, Math.floor(raw)));
}

export function getHeartMasteryTier(totalHearts: number): number {
  if (totalHearts >= 300) return 5;
  if (totalHearts >= 150) return 4;
  if (totalHearts >= 75) return 3;
  if (totalHearts >= 30) return 2;
  if (totalHearts >= 10) return 1;
  return 0;
}

export function getNextHeartMasteryThreshold(totalHearts: number): number | null {
  for (const t of [10, 30, 75, 150, 300]) {
    if (totalHearts < t) return t;
  }
  return null;
}

export function resolveActiveBirdCapabilities(
  baseBird: BirdSkin,
  premiumSkin: PremiumBirdSkin | null,
  totalHearts = 0,
  upgradeLevel = 0
): BirdCapabilities {
  const base = BIRD_SKINS[baseBird];
  const prem = premiumSkin ? PREMIUM_BIRD_SKINS[premiumSkin] : null;
  const raw: BirdCapabilities = prem
    ? {
        ...base,
        label: prem.label,
        role: prem.role,
        capabilitySummary: prem.capabilitySummary,
        shopPrice: prem.shopPrice,
        gravityScale: prem.gravityScale,
        flapScale: prem.flapScale,
        speedScale: prem.speedScale,
        hitRadiusScale: prem.hitRadiusScale,
        heartMagnetScale: prem.heartMagnetScale,
        startingHearts: prem.startingHearts,
        maxHearts: prem.maxHearts,
        invulnDuration: prem.invulnDuration,
        heartChargeBonusEvery: prem.heartChargeBonusEvery,
        pitchScale: prem.pitchScale,
        headgear: prem.headgear,
        primaryLight: prem.primaryLight,
        primaryMid: prem.primaryMid,
        primaryDark: prem.primaryDark,
        hatCrown: prem.hatCrown,
        hatShade: prem.hatShade,
        accentGlow: prem.accentGlow,
      }
    : base;

  const clampedUpgrade = Math.max(0, Math.min(MAX_BIRD_UPGRADE_LEVEL, Math.floor(upgradeLevel)));
  const masteryTier = getHeartMasteryTier(totalHearts);
  if (clampedUpgrade === 0 && masteryTier === 0) {
    return { ...raw, upgradeLevel: 0, heartMasteryTier: 0 };
  }

  const bonusMaxHearts =
    (clampedUpgrade >= 5 ? 2 : clampedUpgrade >= 2 ? 1 : 0) +
    (masteryTier >= 3 ? 1 : 0);
  const nextMaxHearts =
    Math.max(PHYSICS.maxHearts, raw.maxHearts) + bonusMaxHearts;
  const bonusStartHearts =
    (clampedUpgrade >= 4 ? 1 : 0) + (masteryTier >= 4 ? 1 : 0);
  const nextStartingHearts = Math.max(
    1,
    Math.min(nextMaxHearts, raw.startingHearts + bonusStartHearts)
  );

  const clamp = (v: number, lo: number, hi: number) =>
    Math.max(lo, Math.min(hi, v));
  const nextGravityScale = clamp(
    raw.gravityScale - clampedUpgrade * 0.02 - masteryTier * 0.01,
    0.7,
    1.25
  );
  const nextFlapScale = clamp(
    raw.flapScale + clampedUpgrade * 0.015 + masteryTier * 0.008,
    0.85,
    1.3
  );
  const nextSpeedScale = clamp(
    raw.speedScale + clampedUpgrade * 0.02 + masteryTier * 0.01,
    0.85,
    1.3
  );
  const nextHitRadiusScale = clamp(
    raw.hitRadiusScale - clampedUpgrade * 0.02 - masteryTier * 0.015,
    0.72,
    1.1
  );
  const nextMagnetScale = clamp(
    raw.heartMagnetScale + clampedUpgrade * 0.08 + masteryTier * 0.05,
    1.0,
    2.25
  );
  const nextInvuln =
    raw.invulnDuration + clampedUpgrade * 0.15 + masteryTier * 0.08;

  let nextChargeEvery = raw.heartChargeBonusEvery;
  if (clampedUpgrade >= 5 || masteryTier >= 5) {
    nextChargeEvery =
      nextChargeEvery === 0 ? 4 : Math.max(2, nextChargeEvery - 1);
  } else if ((clampedUpgrade >= 3 || masteryTier >= 2) && nextChargeEvery === 0) {
    nextChargeEvery = 5;
  }

  return {
    ...raw,
    gravityScale: nextGravityScale,
    flapScale: nextFlapScale,
    speedScale: nextSpeedScale,
    hitRadiusScale: nextHitRadiusScale,
    heartMagnetScale: nextMagnetScale,
    startingHearts: nextStartingHearts,
    maxHearts: nextMaxHearts,
    invulnDuration: nextInvuln,
    heartChargeBonusEvery: nextChargeEvery,
    upgradeLevel: clampedUpgrade,
    heartMasteryTier: masteryTier,
  };
}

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
  goldenHeartSpawnInterval: 4,
  classicGoldenHeartPillars: 40,
  goldenHeartMilestoneScore: 25,
};

export function isGoldenHeartSpawnIndex(spawnIndex: number): boolean {
  return (
    spawnIndex > 0 && spawnIndex % PHYSICS.goldenHeartSpawnInterval === 0
  );
}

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
  bobAmplitude?: number;
  bobSpeed?: number;
  collectRadius?: number;
  isGolden?: boolean;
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

export type GameMap = string;

export type CelestialTheme =
  | 'dayNightCycle'
  | 'goldenSunset'
  | 'mintDaylight'
  | 'auroraNight'
  | 'volcanicEclipse'
  | 'glacierSun'
  | 'desertMirage'
  | 'abyssGlow'
  | 'neonGridMoon'
  | 'cosmicNebula';

export type TerrainStyle =
  | 'rollingHills'
  | 'alpinePeaks'
  | 'canyonMesas'
  | 'pineRidges'
  | 'sandDunes'
  | 'volcanicCaldera'
  | 'coralArches'
  | 'cyberSkyline'
  | 'floatingIslands'
  | 'pyramidMonoliths';

export type AtmosphereKind =
  | 'sunlitSparkles'
  | 'driftingPetals'
  | 'rainShowers'
  | 'snowfall'
  | 'volcanicEmbers'
  | 'fireflies'
  | 'abyssBubbles'
  | 'sandHaze'
  | 'neonDataRain'
  | 'meteorShower';

export type GroundPattern =
  | 'classicTurf'
  | 'canyonBricks'
  | 'mossCobble'
  | 'frostedIce'
  | 'duneRipples'
  | 'basaltPlates'
  | 'coralBed'
  | 'cyberCircuit';

export interface MapConfig {
  id: GameMap;
  stageNumber: number;
  biomeIndex: number;
  biomeName: string;
  label: string;
  description: string;
  traitLabel: string;
  requiredHearts: number;
  recommendedBird: BirdSkin;
  gravityScale: number;
  speedScale: number;
  gapDelta: number;
  swatchPrimary: string;
  swatchSecondary: string;
  celestialTheme: CelestialTheme;
  celestialX: number;
  celestialY: number;
  celestialScale: number;
  hasRainbow: boolean;
  hasAurora: boolean;
  hasRingedPlanet: boolean;
  terrainStyle: TerrainStyle;
  atmosphereKind: AtmosphereKind;
  groundPattern: GroundPattern;
  obstacleMix: ObstacleKind[];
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

interface BiomeBlueprint {
  name: string;
  recommendedBird: BirdSkin;
  celestialTheme: CelestialTheme;
  gravityScale: number;
  speedScale: number;
  gapDelta: number;
  baseStarIntensity: number;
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
  swatchPrimary: string;
  swatchSecondary: string;
  stageNames: string[];
  stageFlavor: string[];
}

function hexToRgb(hex: string): [number, number, number] {
  const clean = hex.replace('#', '');
  const n = parseInt(clean, 16);
  return [(n >> 16) & 0xff, (n >> 8) & 0xff, n & 0xff];
}

function rgbToHex(r: number, g: number, b: number): string {
  const cr = Math.max(0, Math.min(255, Math.round(r)));
  const cg = Math.max(0, Math.min(255, Math.round(g)));
  const cb = Math.max(0, Math.min(255, Math.round(b)));
  return (
    '#' +
    cr.toString(16).padStart(2, '0') +
    cg.toString(16).padStart(2, '0') +
    cb.toString(16).padStart(2, '0')
  ).toUpperCase();
}

function rgbToHsl(r: number, g: number, b: number): [number, number, number] {
  const rn = r / 255;
  const gn = g / 255;
  const bn = b / 255;
  const max = Math.max(rn, gn, bn);
  const min = Math.min(rn, gn, bn);
  const l = (max + min) / 2;
  if (max === min) return [0, 0, l];
  const d = max - min;
  const s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
  let h = 0;
  if (max === rn) {
    h = (gn - bn) / d + (gn < bn ? 6 : 0);
  } else if (max === gn) {
    h = (bn - rn) / d + 2;
  } else {
    h = (rn - gn) / d + 4;
  }
  return [h * 60, s, l];
}

function hslToRgb(h: number, s: number, l: number): [number, number, number] {
  const hn = (((h % 360) + 360) % 360) / 360;
  if (s <= 0.0001) {
    const v = l * 255;
    return [v, v, v];
  }
  const q = l < 0.5 ? l * (1 + s) : l + s - l * s;
  const p = 2 * l - q;
  const hue2rgb = (t: number) => {
    let tn = t;
    if (tn < 0) tn += 1;
    if (tn > 1) tn -= 1;
    if (tn < 1 / 6) return p + (q - p) * 6 * tn;
    if (tn < 1 / 2) return q;
    if (tn < 2 / 3) return p + (q - p) * (2 / 3 - tn) * 6;
    return p;
  };
  return [
    hue2rgb(hn + 1 / 3) * 255,
    hue2rgb(hn) * 255,
    hue2rgb(hn - 1 / 3) * 255,
  ];
}

function shiftHslHex(
  hex: string,
  hueDelta: number,
  satDelta = 0,
  lightDelta = 0,
  minSat = 0
): string {
  const [r, g, b] = hexToRgb(hex);
  const [h, s, l] = rgbToHsl(r, g, b);
  const nh = h + hueDelta;
  const ns = Math.max(minSat, Math.min(0.96, s + satDelta));
  const nl = Math.max(0.05, Math.min(0.95, l + lightDelta));
  const [nr, ng, nb] = hslToRgb(nh, ns, nl);
  return rgbToHex(nr, ng, nb);
}

export const BIOME_NAMES = [
  'Sunny Skylands',
  'Sunset Canyons',
  'Emerald Canopy',
  'Aurora Night',
  'Ember Peaks',
  'Glacier Tundra',
  'Golden Dunes',
  'Coral Abyss',
  'Neon Skyline',
  'Cosmic Void',
] as const;

const BIOME_BLUEPRINTS: BiomeBlueprint[] = [
  {
    name: 'Sunny Skylands',
    recommendedBird: 'skyCap',
    celestialTheme: 'dayNightCycle',
    gravityScale: 1.0,
    speedScale: 1.0,
    gapDelta: 0,
    baseStarIntensity: 0.22,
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
    swatchPrimary: '#56C8FA',
    swatchSecondary: '#F5C3D3',
    stageNames: [
      'Sunny Sky',
      'Breeze Meadow',
      'Clover Valley',
      'Pastel Ridge',
      'Daisy Basin',
      'Cloudstep Hill',
      'Rainbow Terrace',
      'Zephyr Plains',
      'Dewdrop Crest',
      'Skyline Spire',
    ],
    stageFlavor: [
      'Pastel daytime valley with smooth breeze',
      'Rolling meadow thermals & crisp gates',
      'Sweet clover fields beneath high cumulus',
      'Soft pink ridges at midday glow',
      'Sunlit flower basin & gentle gusts',
      'Elevated cloud terraces above the hills',
      'Prismatic horizon after spring rain',
      'Open wind plains built for clean rhythm',
      'Cool morning mist along green cliffs',
      'High citadel towers of the Skylands',
    ],
  },
  {
    name: 'Sunset Canyons',
    recommendedBird: 'solarAce',
    celestialTheme: 'goldenSunset',
    gravityScale: 1.06,
    speedScale: 1.03,
    gapDelta: 0,
    baseStarIntensity: 0.45,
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
    swatchPrimary: '#FF7E5F',
    swatchSecondary: '#FFD166',
    stageNames: [
      'Sunset Canyon',
      'Copper Mesa',
      'Amber Gorge',
      'Saffron Cliffs',
      'Redrock Arch',
      'Dusk Ravine',
      'Crimson Butte',
      'Sunflare Pass',
      'Cinnabar Gap',
      'Horizon Overlook',
    ],
    stageFlavor: [
      'Warm canyon ridges at golden dusk',
      'Steep copper plateaus & warm downdrafts',
      'Glowing amber stone towers over the gorge',
      'Saffron-lit cliffs requiring steady lift',
      'Ancient sandstone arches in low sun',
      'Narrow evening ravine with heavy air',
      'Towering crimson spires in twilight haze',
      'Blazing pass right below the setting sun',
      'Deep red canyon bends & pulsing gates',
      'Summit edge overlooking the dusk sea',
    ],
  },
  {
    name: 'Emerald Canopy',
    recommendedBird: 'emeraldJet',
    celestialTheme: 'mintDaylight',
    gravityScale: 1.0,
    speedScale: 1.02,
    gapDelta: -6,
    baseStarIntensity: 0.14,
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
    swatchPrimary: '#10B981',
    swatchSecondary: '#A7F3D0',
    stageNames: [
      'Emerald Canopy',
      'Jade Fernwood',
      'Mossy Hollow',
      'Bamboo Corridor',
      'Rainforest Mist',
      'Verdant Falls',
      'Vinewood Trail',
      'Dewleaf Crown',
      'Malachite Deep',
      'Worldtree Summit',
    ],
    stageFlavor: [
      'Lush canopy skies & misty peaks',
      'Tight fern gaps demanding agile flight',
      'Shaded timber arches & hovering gates',
      'Slender bamboo pillars in quick succession',
      'Humid waterfall haze & brisk currents',
      'Emerald cascades beside ancient ruins',
      'Tangled canopy lanes built for slim flyers',
      'Sunbeams piercing high jungle leaves',
      'Dense green heartland with nimble turns',
      'Crown of the ancient forest colossus',
    ],
  },
  {
    name: 'Aurora Night',
    recommendedBird: 'auroraOwl',
    celestialTheme: 'auroraNight',
    gravityScale: 0.96,
    speedScale: 1.02,
    gapDelta: -2,
    baseStarIntensity: 1.0,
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
    swatchPrimary: '#4F46E5',
    swatchSecondary: '#2DD4BF',
    stageNames: [
      'Aurora Night',
      'Polar Twilight',
      'Starlight Fjord',
      'Borealis Veil',
      'Moonlit Ridge',
      'Comet Drift',
      'Cobalt Horizon',
      'Nocturne Basin',
      'Prism Zenith',
      'Midnight Crown',
    ],
    stageFlavor: [
      'Starlit polar sky & glowing ribbons',
      'Faint northern lights over indigo hills',
      'Mirror-still fjords under crescent moon',
      'Rippling teal ribbons across dark skies',
      'Silvery peaks where drifting hearts shine',
      'Streaking meteor trails in calm night air',
      'Electric indigo clouds & crystal towers',
      'Deep polar valley favoring wide magnets',
      'Radiant violet bands overhead',
      'Highest midnight observatory of the North',
    ],
  },
  {
    name: 'Ember Peaks',
    recommendedBird: 'emberPhoenix',
    celestialTheme: 'volcanicEclipse',
    gravityScale: 1.04,
    speedScale: 1.07,
    gapDelta: -4,
    baseStarIntensity: 0.65,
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
    swatchPrimary: '#DC2626',
    swatchSecondary: '#F97316',
    stageNames: [
      'Ember Peaks',
      'Basalt Caldera',
      'Magma Vent',
      'Ashfall Ridge',
      'Obsidian Spire',
      'Sulfur Basin',
      'Pyroclast Gorge',
      'Cinder Crown',
      'Eclipse Crater',
      'Inferno Citadel',
    ],
    stageFlavor: [
      'Blazing caldera horizon & ash winds',
      'Cracked volcanic rim above molten pools',
      'Rising heat plumes & heavy armor tests',
      'Smoldering skies thick with glowing embers',
      'Sharp obsidian monoliths in red eclipse',
      'Golden-orange vents beneath dark ash',
      'Fast thermal streams through basalt walls',
      'Fiery ring peak demanding shield endurance',
      'Solar eclipse over the volcano heart',
      'Citadel forged inside the final crater',
    ],
  },
  {
    name: 'Glacier Tundra',
    recommendedBird: 'frostGlider',
    celestialTheme: 'glacierSun',
    gravityScale: 1.05,
    speedScale: 1.04,
    gapDelta: -4,
    baseStarIntensity: 0.35,
    skyColors: ['#0284C7', '#7DD3FC', '#E0F2FE', '#F8FAFC'],
    hillBack: '#BAE6FD',
    hillFront: '#7DD3FC',
    cloudHalo: '#E0F2FE',
    cloudFill: '#FFFFFF',
    grassBright: '#38BDF8',
    grassShadow: '#0284C7',
    soilTop: '#64748B',
    soilMid: '#94A3B8',
    soilBottom: '#334155',
    soilPebble: '#E2E8F0',
    pillarGradient: ['#075985', '#0EA5E9', '#E0F2FE', '#0EA5E9', '#0C4A6E'],
    pillarSideShadow: '#082F49',
    pillarRim: '#F0F9FF',
    pillarBorder: '#0F172A',
    swatchPrimary: '#38BDF8',
    swatchSecondary: '#E0F2FE',
    stageNames: [
      'Frostfang Pass',
      'Crystal Iceberg',
      'Snowdrift Shelf',
      'Permafrost Gorge',
      'Glacial Vault',
      'Whiteout Ridge',
      'Icicle Cavern',
      'Rimewind Plain',
      'Diamond Crevasse',
      'Absolute Zero',
    ],
    stageFlavor: [
      'Crisp frozen pass with bracing headwinds',
      'Translucent ice monoliths gleaming bright',
      'Deep polar snowfields & icy currents',
      'Carved blue ice canyons at high noon',
      'Sparkling frost chambers in Arctic sun',
      'Sweeping snow squalls over tundra hills',
      'Hanging crystal stalactites & slick gates',
      'Sub-zero gales favoring armored stability',
      'Refracted glacier prisms in clear air',
      'Frozen summit at the pole of the world',
    ],
  },
  {
    name: 'Golden Dunes',
    recommendedBird: 'duneSwift',
    celestialTheme: 'desertMirage',
    gravityScale: 1.0,
    speedScale: 1.06,
    gapDelta: -8,
    baseStarIntensity: 0.18,
    skyColors: ['#0369A1', '#38BDF8', '#FDE68A', '#FEF3C7'],
    hillBack: '#FCD34D',
    hillFront: '#D97706',
    cloudHalo: '#FDE68A',
    cloudFill: '#FFFBEB',
    grassBright: '#FBBF24',
    grassShadow: '#B45309',
    soilTop: '#B45309',
    soilMid: '#F59E0B',
    soilBottom: '#78350F',
    soilPebble: '#451A03',
    pillarGradient: ['#92400E', '#D97706', '#FEF3C7', '#D97706', '#78350F'],
    pillarSideShadow: '#451A03',
    pillarRim: '#FDE68A',
    pillarBorder: '#290E02',
    swatchPrimary: '#F59E0B',
    swatchSecondary: '#FEF3C7',
    stageNames: [
      'Golden Dunes',
      'Mirage Oasis',
      'Sandstone Gate',
      'Sirocco Trail',
      'Sunbeam Obelisk',
      'Dune Sea',
      'Pharaoh Vault',
      'Dustdevil Canyon',
      'Sphinx Horizon',
      'Solar Pyramid',
    ],
    stageFlavor: [
      'Endless sculpted dunes & narrow stone gates',
      'Palm mirage shimmering above hot sand',
      'Carved desert columns with tight precision',
      'Swift desert winds rushing over golden crests',
      'Tall sun-baked obelisks casting sharp shadows',
      'Rolling waves of gold beneath clear blue sky',
      'Gilded sandstone pillars guarding treasure',
      'Swirling sand currents through tight gaps',
      'Ancient desert monument at noon blaze',
      'Apex temple spire rising above the sands',
    ],
  },
  {
    name: 'Coral Abyss',
    recommendedBird: 'coralDiver',
    celestialTheme: 'abyssGlow',
    gravityScale: 1.1,
    speedScale: 0.98,
    gapDelta: -4,
    baseStarIntensity: 0.72,
    skyColors: ['#042F2E', '#0F766E', '#14B8A6', '#5EEAD4'],
    hillBack: '#0D9488',
    hillFront: '#115E59',
    cloudHalo: '#2DD4BF',
    cloudFill: '#99F6E4',
    grassBright: '#FB7185',
    grassShadow: '#BE123C',
    soilTop: '#0F766E',
    soilMid: '#14B8A6',
    soilBottom: '#042F2E',
    soilPebble: '#FDE047',
    pillarGradient: ['#881337', '#E11D48', '#FECDD3', '#E11D48', '#4C0519'],
    pillarSideShadow: '#4C0519',
    pillarRim: '#FDA4AF',
    pillarBorder: '#2D0310',
    swatchPrimary: '#14B8A6',
    swatchSecondary: '#FB7185',
    stageNames: [
      'Coral Reef',
      'Lagoon Trench',
      'Pearl Grotto',
      'Kelp Cathedral',
      'Tidepool Arch',
      'Anemone Spire',
      'Sunken Temple',
      'Biolume Shelf',
      'Leviathan Deep',
      'Abyssal Crown',
    ],
    stageFlavor: [
      'Vibrant coral spires beneath teal currents',
      'Heavy ocean pull testing buoyant flyers',
      'Luminous pearls & rising sea bubbles',
      'Swaying emerald kelp & glowing reef gates',
      'Sun-dappled ocean shallows & drifting hearts',
      'Rose-coral pillars pulsing with sea light',
      'Forgotten marble ruins under blue depths',
      'Glowing deep-sea plankton & drifting rays',
      'High-pressure trench requiring smooth float',
      'Deepest glowing sanctum of the reef',
    ],
  },
  {
    name: 'Neon Skyline',
    recommendedBird: 'neonCyber',
    celestialTheme: 'neonGridMoon',
    gravityScale: 1.02,
    speedScale: 1.1,
    gapDelta: -4,
    baseStarIntensity: 0.9,
    skyColors: ['#0F0728', '#3B0764', '#A21CAF', '#EC4899'],
    hillBack: '#4C1D95',
    hillFront: '#1E1B4B',
    cloudHalo: '#E879F9',
    cloudFill: '#FAE8FF',
    grassBright: '#22D3EE',
    grassShadow: '#0891B2',
    soilTop: '#1E1B4B',
    soilMid: '#312E81',
    soilBottom: '#09090B',
    soilPebble: '#F472B6',
    pillarGradient: ['#164E63', '#06B6D4', '#A5F3FC', '#06B6D4', '#083344'],
    pillarSideShadow: '#042F2E',
    pillarRim: '#67E8F9',
    pillarBorder: '#020617',
    swatchPrimary: '#D946EF',
    swatchSecondary: '#22D3EE',
    stageNames: [
      'Neon Boulevard',
      'Synthwave Rooftops',
      'Cyber Monorail',
      'Laser Grid',
      'Holo Plaza',
      'Hyperloop Tower',
      'Chrome Overpass',
      'Circuit District',
      'Pulse Core',
      'Mainframe Spire',
    ],
    stageFlavor: [
      'Electric magenta sunset & high-speed lanes',
      'Synthwave skyline glowing in laser cyan',
      'Rapid cyber towers built for overdrive flyers',
      'Precision grid pillars humming with voltage',
      'Holographic billboards over violet haze',
      'Superfast skyway with pulsing tesla arcs',
      'Mirrored chrome skyscrapers at midnight',
      'Neon circuit boards beneath glowing moon',
      'Charged energy sector for fast heart farming',
      'Pinnacle spire of the digital metropolis',
    ],
  },
  {
    name: 'Cosmic Void',
    recommendedBird: 'cosmicVoid',
    celestialTheme: 'cosmicNebula',
    gravityScale: 0.95,
    speedScale: 1.12,
    gapDelta: -6,
    baseStarIntensity: 1.0,
    skyColors: ['#02010A', '#1E103C', '#4C1D95', '#7C3AED'],
    hillBack: '#2E1065',
    hillFront: '#170B3B',
    cloudHalo: '#A855F7',
    cloudFill: '#F3E8FF',
    grassBright: '#C084FC',
    grassShadow: '#7E22CE',
    soilTop: '#1E103C',
    soilMid: '#3B0764',
    soilBottom: '#090314',
    soilPebble: '#FDE047',
    pillarGradient: ['#3B0764', '#7C3AED', '#DDD6FE', '#7C3AED', '#1E103C'],
    pillarSideShadow: '#0F0524',
    pillarRim: '#E9D5FF',
    pillarBorder: '#050112',
    swatchPrimary: '#8B5CF6',
    swatchSecondary: '#FDE047',
    stageNames: [
      'Starlight Rift',
      'Nebula Drift',
      'Pulsar Belt',
      'Quasar Gate',
      'Astral Horizon',
      'Meteor Halo',
      'Supernova Rim',
      'Eclipse Crown',
      'Celestial Vault',
      'Omega Singularity',
    ],
    stageFlavor: [
      'Deep cosmic rift lit by distant galaxies',
      'Violet nebula clouds & swift astral gates',
      'Spinning pulsar beacons in zero-dust void',
      'Radiant energy columns across starfields',
      'Event horizon edge built for apex flyers',
      'Golden asteroid ribbons & narrow portals',
      'Exploding starlight casting prism hues',
      'Shadowed crown of twin eclipsing moons',
      'Ancient starforge at the edge of space',
      'Stage 100 — ultimate test of mastery',
    ],
  },
];

const LEGACY_MAP_IDS: Record<number, string> = {
  0: 'skyPastel',
  10: 'sunsetCanyon',
  20: 'emeraldForest',
  30: 'midnightAurora',
  40: 'volcanicEmber',
};

export function requiredHeartsForMapIndex(index: number): number {
  if (index <= 0) return 0;
  if (index === 1) return 100;
  return 100 + (index - 1) * 25 + Math.floor(((index - 1) * (index - 2)) / 2);
}

const TERRAIN_STYLES: TerrainStyle[] = [
  'rollingHills',
  'alpinePeaks',
  'canyonMesas',
  'pineRidges',
  'sandDunes',
  'volcanicCaldera',
  'coralArches',
  'cyberSkyline',
  'floatingIslands',
  'pyramidMonoliths',
];

const TERRAIN_LABELS: Record<TerrainStyle, string> = {
  rollingHills: 'Rolling Hills',
  alpinePeaks: 'Alpine Peaks',
  canyonMesas: 'Mesa Cliffs',
  pineRidges: 'Pine Ridges',
  sandDunes: 'Dune Waves',
  volcanicCaldera: 'Caldera Crags',
  coralArches: 'Coral Arches',
  cyberSkyline: 'Cyber Towers',
  floatingIslands: 'Sky Islands',
  pyramidMonoliths: 'Temple Ruins',
};

const ATMOSPHERE_KINDS: AtmosphereKind[] = [
  'sunlitSparkles',
  'driftingPetals',
  'rainShowers',
  'snowfall',
  'volcanicEmbers',
  'fireflies',
  'abyssBubbles',
  'sandHaze',
  'neonDataRain',
  'meteorShower',
];

const ATMOSPHERE_LABELS: Record<AtmosphereKind, string> = {
  sunlitSparkles: 'Sunlit Air',
  driftingPetals: 'Petal Breeze',
  rainShowers: 'Sky Rain',
  snowfall: 'Snowfall',
  volcanicEmbers: 'Ember Plumes',
  fireflies: 'Fireflies',
  abyssBubbles: 'Sea Bubbles',
  sandHaze: 'Sand Mist',
  neonDataRain: 'Neon Pulse',
  meteorShower: 'Meteors',
};

const GROUND_PATTERNS: GroundPattern[] = [
  'classicTurf',
  'canyonBricks',
  'mossCobble',
  'frostedIce',
  'duneRipples',
  'basaltPlates',
  'coralBed',
  'cyberCircuit',
];

const CELESTIAL_THEMES: CelestialTheme[] = [
  'dayNightCycle',
  'goldenSunset',
  'mintDaylight',
  'auroraNight',
  'volcanicEclipse',
  'glacierSun',
  'desertMirage',
  'abyssGlow',
  'neonGridMoon',
  'cosmicNebula',
];

const OBSTACLE_MIXES: ObstacleKind[][] = [
  ['emeraldCylinder', 'crystalSpire', 'hoverPropellerGate', 'skyDrone', 'teslaCoil', 'beaconTower'],
  ['crystalSpire', 'crystalSpire', 'emeraldCylinder', 'skyDrone', 'crystalSpire', 'beaconTower'],
  ['hoverPropellerGate', 'emeraldCylinder', 'hoverPropellerGate', 'beaconTower', 'skyDrone', 'hoverPropellerGate'],
  ['teslaCoil', 'beaconTower', 'teslaCoil', 'skyDrone', 'crystalSpire', 'teslaCoil'],
  ['skyDrone', 'emeraldCylinder', 'skyDrone', 'hoverPropellerGate', 'skyDrone', 'teslaCoil'],
  ['beaconTower', 'beaconTower', 'hoverPropellerGate', 'emeraldCylinder', 'teslaCoil', 'beaconTower'],
  ['crystalSpire', 'teslaCoil', 'skyDrone', 'crystalSpire', 'teslaCoil', 'hoverPropellerGate'],
  ['skyDrone', 'teslaCoil', 'crystalSpire', 'hoverPropellerGate', 'beaconTower', 'skyDrone'],
];

const TERRAIN_PERM = [0, 3, 1, 7, 4, 8, 2, 9, 5, 6];
const ATMOS_PERM = [0, 1, 5, 2, 9, 6, 3, 7, 4, 8];
const CELESTIAL_PERM = [0, 2, 6, 1, 5, 8, 3, 7, 4, 9];
const SKY_HUE_SHIFTS = [0, 26, -34, 52, -62, 84, -92, 118, -138, 164];
const HILL_HUE_SHIFTS = [0, -28, 38, -54, 68, -82, 102, -118, 144, -156];
const PILLAR_HUE_SHIFTS = [0, 42, -48, 86, -96, 128, -134, 166, -172, 196];
const SKY_LIGHT_SHIFTS = [0, 0.03, -0.05, 0.04, -0.08, 0.02, -0.10, 0.01, -0.12, -0.15];

const ALL_MAPS_LIST: MapConfig[] = [];
const ALL_MAPS_RECORD: Record<string, MapConfig> = {};

for (let b = 0; b < BIOME_BLUEPRINTS.length; b++) {
  const bp = BIOME_BLUEPRINTS[b];
  for (let s = 0; s < 10; s++) {
    const idx = b * 10 + s;
    const stageNumber = idx + 1;
    const id =
      LEGACY_MAP_IDS[idx] ?? `map_${String(stageNumber).padStart(3, '0')}`;

    const terrainStyle =
      idx === 0 ? 'rollingHills' : TERRAIN_STYLES[(b * 3 + TERRAIN_PERM[s]) % 10];
    const atmosphereKind =
      idx === 0 ? 'sunlitSparkles' : ATMOSPHERE_KINDS[(b * 7 + ATMOS_PERM[s]) % 10];
    const groundPattern =
      idx === 0 ? 'classicTurf' : GROUND_PATTERNS[(b * 3 + s) % 8];
    const celestialTheme =
      idx === 0
        ? 'dayNightCycle'
        : CELESTIAL_THEMES[(b + CELESTIAL_PERM[s] + (s >= 5 ? 1 : 0)) % 10];
    const obstacleMix = OBSTACLE_MIXES[(idx * 3 + s) % OBSTACLE_MIXES.length];

    const skyHue = idx === 0 ? 0 : SKY_HUE_SHIFTS[s] + ((idx * 11) % 24) - 12;
    const skyLight = idx === 0 ? 0 : SKY_LIGHT_SHIFTS[s];
    const hillHue = idx === 0 ? 0 : HILL_HUE_SHIFTS[s] + ((idx * 7) % 20) - 10;
    const pillarHue = idx === 0 ? 0 : PILLAR_HUE_SHIFTS[s] + ((idx * 13) % 22) - 11;
    const groundHue = idx === 0 ? 0 : (hillHue * 0.6 + pillarHue * 0.4);

    const skyColors: [string, string, string, string] =
      idx === 0
        ? [...bp.skyColors]
        : [
            shiftHslHex(bp.skyColors[0], skyHue, 0.08, skyLight * 0.9, 0.22),
            shiftHslHex(bp.skyColors[1], skyHue + 8, 0.06, skyLight * 0.7, 0.22),
            shiftHslHex(bp.skyColors[2], skyHue - 6, 0.04, skyLight * 0.5, 0.18),
            shiftHslHex(bp.skyColors[3], skyHue + 14, 0.04, skyLight * 0.35, 0.16),
          ];

    const starIntensity =
      idx === 0
        ? bp.baseStarIntensity
        : Math.max(
            0.08,
            Math.min(
              1.0,
              bp.baseStarIntensity +
                (skyLight < -0.05 ? 0.35 : -0.1) +
                (atmosphereKind === 'meteorShower' || celestialTheme === 'cosmicNebula'
                  ? 0.25
                  : 0)
            )
          );

    const celestialX =
      idx === 0 ? 0.14 : 0.14 + (((idx * 37 + s * 17) % 72) / 100);
    const celestialY =
      idx === 0 ? 0.18 : 0.14 + (((idx * 23 + b * 11) % 22) / 100);
    const celestialScale =
      idx === 0 ? 1.0 : 0.8 + (((idx * 19 + s * 7) % 42) / 100);

    const hasRainbow =
      idx > 0 && (s === 6 || atmosphereKind === 'rainShowers' && b < 4);
    const hasAurora =
      celestialTheme === 'auroraNight' ||
      (idx > 0 && (s === 8 || atmosphereKind === 'meteorShower') && starIntensity > 0.42);
    const hasRingedPlanet =
      celestialTheme === 'cosmicNebula' || (idx > 0 && (s === 5 || s === 9));

    const speedScale =
      idx === 0
        ? 1.0
        : Number(
            (
              bp.speedScale +
              ((s % 5) - 1.5) * 0.025 +
              Math.floor(idx / 20) * 0.012
            ).toFixed(3)
          );
    const gravityScale =
      idx === 0
        ? 1.0
        : Number(
            (bp.gravityScale + (((s * 3) % 5) - 2) * 0.022).toFixed(3)
          );
    const gapDelta =
      idx === 0 ? 0 : bp.gapDelta - Math.floor(s / 3) * 2;

    const mapCfg: MapConfig = {
      id,
      stageNumber,
      biomeIndex: b,
      biomeName: bp.name,
      label: bp.stageNames[s],
      description: bp.stageFlavor[s],
      traitLabel: `${TERRAIN_LABELS[terrainStyle]} · ${ATMOSPHERE_LABELS[atmosphereKind]}`,
      requiredHearts: requiredHeartsForMapIndex(idx),
      recommendedBird: bp.recommendedBird,
      gravityScale,
      speedScale,
      gapDelta,
      swatchPrimary: skyColors[0],
      swatchSecondary:
        idx === 0
          ? bp.swatchSecondary
          : shiftHslHex(bp.hillFront, hillHue, 0.14, 0.04, 0.25),
      celestialTheme,
      celestialX,
      celestialY,
      celestialScale,
      hasRainbow,
      hasAurora,
      hasRingedPlanet,
      terrainStyle,
      atmosphereKind,
      groundPattern,
      obstacleMix,
      skyColors,
      hillBack:
        idx === 0
          ? bp.hillBack
          : shiftHslHex(bp.hillBack, hillHue, 0.1, skyLight * 0.45, 0.2),
      hillFront:
        idx === 0
          ? bp.hillFront
          : shiftHslHex(bp.hillFront, hillHue + 10, 0.12, skyLight * 0.45, 0.22),
      cloudHalo:
        idx === 0
          ? bp.cloudHalo
          : shiftHslHex(bp.cloudHalo, skyHue * 0.7, 0.06, skyLight * 0.3),
      cloudFill:
        idx === 0
          ? bp.cloudFill
          : shiftHslHex(bp.cloudFill, skyHue * 0.4, 0.04, skyLight * 0.2),
      grassBright:
        idx === 0
          ? bp.grassBright
          : shiftHslHex(bp.grassBright, groundHue, 0.1, 0.02, 0.25),
      grassShadow:
        idx === 0
          ? bp.grassShadow
          : shiftHslHex(bp.grassShadow, groundHue, 0.08, -0.02, 0.22),
      soilTop:
        idx === 0
          ? bp.soilTop
          : shiftHslHex(bp.soilTop, groundHue * 0.5, 0.05, skyLight * 0.2),
      soilMid:
        idx === 0
          ? bp.soilMid
          : shiftHslHex(bp.soilMid, groundHue * 0.5, 0.05, skyLight * 0.2),
      soilBottom:
        idx === 0
          ? bp.soilBottom
          : shiftHslHex(bp.soilBottom, groundHue * 0.5, 0.04, skyLight * 0.15),
      soilPebble:
        idx === 0
          ? bp.soilPebble
          : shiftHslHex(bp.soilPebble, groundHue * 0.5, 0.06, 0.03),
      pillarGradient:
        idx === 0
          ? [...bp.pillarGradient]
          : [
              shiftHslHex(bp.pillarGradient[0], pillarHue, 0.08, -0.02, 0.24),
              shiftHslHex(bp.pillarGradient[1], pillarHue, 0.12, 0, 0.28),
              shiftHslHex(bp.pillarGradient[2], pillarHue, 0.08, 0.04, 0.2),
              shiftHslHex(bp.pillarGradient[3], pillarHue, 0.12, 0, 0.28),
              shiftHslHex(bp.pillarGradient[4], pillarHue, 0.08, -0.02, 0.24),
            ],
      pillarSideShadow:
        idx === 0
          ? bp.pillarSideShadow
          : shiftHslHex(bp.pillarSideShadow, pillarHue, 0.06, 0, 0.2),
      pillarRim:
        idx === 0
          ? bp.pillarRim
          : shiftHslHex(bp.pillarRim, pillarHue, 0.08, 0.02, 0.22),
      pillarBorder:
        idx === 0
          ? bp.pillarBorder
          : shiftHslHex(bp.pillarBorder, pillarHue, 0.04, 0),
      baseStarIntensity: starIntensity,
    };
    ALL_MAPS_LIST.push(mapCfg);
    ALL_MAPS_RECORD[id] = mapCfg;
  }
}

export const GAME_MAPS: Record<GameMap, MapConfig> = ALL_MAPS_RECORD;
export const GAME_MAP_ORDER: GameMap[] = ALL_MAPS_LIST.map((m) => m.id);

export function getMapConfig(mapId: GameMap): MapConfig {
  return GAME_MAPS[mapId] ?? ALL_MAPS_LIST[0];
}

export function getAvailableHearts(
  totalHearts: number,
  spentHearts: number
): number {
  return Math.max(0, totalHearts - Math.max(0, spentHearts));
}

export function isBirdUnlocked(
  bird: BirdSkin,
  totalHearts: number,
  purchasedIds: readonly string[] = []
): boolean {
  return (
    totalHearts >= BIRD_SKINS[bird].unlockHearts ||
    purchasedIds.includes(bird)
  );
}

export function isPremiumSkinUnlocked(
  skin: PremiumBirdSkin,
  purchasedIds: readonly string[]
): boolean {
  return purchasedIds.includes(skin);
}

export function isHomeTurfMatch(bird: BirdSkin, mapId: GameMap): boolean {
  return getMapConfig(mapId).recommendedBird === bird;
}

// Hill Climb-style escalating rank thresholds (each rank requires noticeably more hearts)
const LEVEL_THRESHOLDS = [
  0, 1, 3, 7, 14, 25, 40, 60, 85, 115, 155, 205, 265, 340, 430, 540, 670, 820,
];

const RANK_TITLES = [
  'Rookie Pilot',
  'Sky Hopper',
  'Cloud Drifter',
  'Ridge Glider',
  'Canyon Flyer',
  'Gale Striker',
  'Storm Chaser',
  'Solar Ace',
  'Aurora Legend',
  'Sky Monarch',
];

export function rankTitleForLevel(level: number): string {
  const idx = Math.max(0, Math.min(RANK_TITLES.length - 1, level - 1));
  return RANK_TITLES[idx];
}

export function totalHeartsForLevel(level: number): number {
  if (level <= 1) return 0;
  if (level <= LEVEL_THRESHOLDS.length) {
    return LEVEL_THRESHOLDS[level - 1];
  }
  let total = LEVEL_THRESHOLDS[LEVEL_THRESHOLDS.length - 1];
  for (let l = LEVEL_THRESHOLDS.length + 1; l <= level; l++) {
    total += 150 + (l - LEVEL_THRESHOLDS.length) * 35;
  }
  return total;
}

export function levelFromTotalHearts(totalHearts: number): number {
  if (totalHearts <= 0) return 1;
  for (let lvl = LEVEL_THRESHOLDS.length; lvl >= 1; lvl--) {
    if (totalHearts >= LEVEL_THRESHOLDS[lvl - 1]) {
      if (
        lvl === LEVEL_THRESHOLDS.length &&
        totalHearts > LEVEL_THRESHOLDS[LEVEL_THRESHOLDS.length - 1]
      ) {
        let curLvl = LEVEL_THRESHOLDS.length;
        while (totalHearts >= totalHeartsForLevel(curLvl + 1)) {
          curLvl += 1;
        }
        return curLvl;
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

export function pillarsPerHeartForLevel(level: number): number {
  if (level <= 1) return 25;
  return 25 + (level - 1) * 10 + Math.floor(((level - 1) * (level - 2) * 3) / 2);
}

export function heartBobAmplitudeForLevel(level: number): number {
  return 6 + Math.min(28, Math.max(0, level - 1) * 5);
}

export function heartBobSpeedForLevel(level: number): number {
  return 4.2 + Math.min(3.8, Math.max(0, level - 1) * 0.65);
}

export function heartCollectRadiusForLevel(level: number): number {
  return Math.max(22, 33 - Math.max(0, level - 1) * 1.5);
}

export function heartVerticalOffsetForLevel(
  level: number,
  spawnIndex: number
): number {
  if (level <= 1) return 0;
  const dir = spawnIndex % 2 === 0 ? 1 : -1;
  return dir * Math.min(34, (level - 1) * 7);
}

export function isMapUnlocked(map: GameMap, totalHearts: number): boolean {
  return totalHearts >= getMapConfig(map).requiredHearts;
}

export function mapUnlockedBetween(
  prevTotalHearts: number,
  newTotalHearts: number
): GameMap | null {
  for (const m of ALL_MAPS_LIST) {
    if (m.requiredHearts > 0 && prevTotalHearts < m.requiredHearts && newTotalHearts >= m.requiredHearts) {
      return m.id;
    }
  }
  return null;
}

export function nextLockedMap(totalHearts: number): GameMap | null {
  for (const m of ALL_MAPS_LIST) {
    if (m.requiredHearts > totalHearts) return m.id;
  }
  return null;
}

export function birdUnlockedBetween(
  prevTotalHearts: number,
  newTotalHearts: number
): BirdSkin | null {
  for (const b of BIRD_SKIN_ORDER) {
    const req = BIRD_SKINS[b].unlockHearts;
    if (req > 0 && prevTotalHearts < req && newTotalHearts >= req) {
      return b;
    }
  }
  return null;
}

export type RankCategory =
  | 'bronze'
  | 'silver'
  | 'gold'
  | 'platinum'
  | 'diamond'
  | 'heroic'
  | 'grandmaster';

export interface RankCategoryConfig {
  id: RankCategory;
  title: string;
  primaryColor: string;
  darkColor: string;
  highlightColor: string;
  badgeBgColor: string;
}

export const RANK_CATEGORIES: Record<RankCategory, RankCategoryConfig> = {
  bronze: {
    id: 'bronze',
    title: 'Bronze',
    primaryColor: '#CD7F32',
    darkColor: '#78350F',
    highlightColor: '#FDE68A',
    badgeBgColor: '#FFFBEB',
  },
  silver: {
    id: 'silver',
    title: 'Silver',
    primaryColor: '#94A3B8',
    darkColor: '#334155',
    highlightColor: '#F8FAFC',
    badgeBgColor: '#F8FAFC',
  },
  gold: {
    id: 'gold',
    title: 'Gold',
    primaryColor: '#F59E0B',
    darkColor: '#92400E',
    highlightColor: '#FEF08A',
    badgeBgColor: '#FEF3C7',
  },
  platinum: {
    id: 'platinum',
    title: 'Platinum',
    primaryColor: '#06B6D4',
    darkColor: '#164E63',
    highlightColor: '#CFFAFE',
    badgeBgColor: '#ECFEFF',
  },
  diamond: {
    id: 'diamond',
    title: 'Diamond',
    primaryColor: '#3B82F6',
    darkColor: '#1E3A8A',
    highlightColor: '#DBEAFE',
    badgeBgColor: '#EFF6FF',
  },
  heroic: {
    id: 'heroic',
    title: 'Heroic',
    primaryColor: '#E11D48',
    darkColor: '#881337',
    highlightColor: '#FDE047',
    badgeBgColor: '#FFF1F2',
  },
  grandmaster: {
    id: 'grandmaster',
    title: 'Grandmaster',
    primaryColor: '#EA580C',
    darkColor: '#7F1D1D',
    highlightColor: '#FEF08A',
    badgeBgColor: '#FFF7ED',
  },
};

export interface RankBadge {
  index: number;
  id: string;
  category: RankCategory;
  label: string;
  shortLabel: string;
  romanSubrank: string;
  requiredGoldenHearts: number;
  speedScale: number;
  gapDelta: number;
  motionScale: number;
  hazardChance: number;
}

export const RANK_BADGES: RankBadge[] = [
  {
    index: 0,
    id: 'bronze1',
    category: 'bronze',
    label: 'Bronze I',
    shortLabel: 'BRZ I',
    romanSubrank: 'I',
    requiredGoldenHearts: 0,
    speedScale: 1.0,
    gapDelta: 0,
    motionScale: 1.0,
    hazardChance: 0.0,
  },
  {
    index: 1,
    id: 'bronze2',
    category: 'bronze',
    label: 'Bronze II',
    shortLabel: 'BRZ II',
    romanSubrank: 'II',
    requiredGoldenHearts: 2,
    speedScale: 1.01,
    gapDelta: -1,
    motionScale: 1.02,
    hazardChance: 0.0,
  },
  {
    index: 2,
    id: 'bronze3',
    category: 'bronze',
    label: 'Bronze III',
    shortLabel: 'BRZ III',
    romanSubrank: 'III',
    requiredGoldenHearts: 5,
    speedScale: 1.02,
    gapDelta: -3,
    motionScale: 1.05,
    hazardChance: 0.04,
  },
  {
    index: 3,
    id: 'silver1',
    category: 'silver',
    label: 'Silver I',
    shortLabel: 'SLV I',
    romanSubrank: 'I',
    requiredGoldenHearts: 9,
    speedScale: 1.04,
    gapDelta: -5,
    motionScale: 1.08,
    hazardChance: 0.08,
  },
  {
    index: 4,
    id: 'silver2',
    category: 'silver',
    label: 'Silver II',
    shortLabel: 'SLV II',
    romanSubrank: 'II',
    requiredGoldenHearts: 14,
    speedScale: 1.055,
    gapDelta: -7,
    motionScale: 1.11,
    hazardChance: 0.12,
  },
  {
    index: 5,
    id: 'silver3',
    category: 'silver',
    label: 'Silver III',
    shortLabel: 'SLV III',
    romanSubrank: 'III',
    requiredGoldenHearts: 20,
    speedScale: 1.07,
    gapDelta: -9,
    motionScale: 1.14,
    hazardChance: 0.16,
  },
  {
    index: 6,
    id: 'gold1',
    category: 'gold',
    label: 'Gold I',
    shortLabel: 'GLD I',
    romanSubrank: 'I',
    requiredGoldenHearts: 28,
    speedScale: 1.09,
    gapDelta: -11,
    motionScale: 1.17,
    hazardChance: 0.2,
  },
  {
    index: 7,
    id: 'gold2',
    category: 'gold',
    label: 'Gold II',
    shortLabel: 'GLD II',
    romanSubrank: 'II',
    requiredGoldenHearts: 37,
    speedScale: 1.11,
    gapDelta: -13,
    motionScale: 1.2,
    hazardChance: 0.24,
  },
  {
    index: 8,
    id: 'gold3',
    category: 'gold',
    label: 'Gold III',
    shortLabel: 'GLD III',
    romanSubrank: 'III',
    requiredGoldenHearts: 47,
    speedScale: 1.125,
    gapDelta: -15,
    motionScale: 1.23,
    hazardChance: 0.28,
  },
  {
    index: 9,
    id: 'gold4',
    category: 'gold',
    label: 'Gold IV',
    shortLabel: 'GLD IV',
    romanSubrank: 'IV',
    requiredGoldenHearts: 58,
    speedScale: 1.14,
    gapDelta: -17,
    motionScale: 1.26,
    hazardChance: 0.31,
  },
  {
    index: 10,
    id: 'platinum1',
    category: 'platinum',
    label: 'Platinum I',
    shortLabel: 'PLT I',
    romanSubrank: 'I',
    requiredGoldenHearts: 72,
    speedScale: 1.16,
    gapDelta: -19,
    motionScale: 1.28,
    hazardChance: 0.34,
  },
  {
    index: 11,
    id: 'platinum2',
    category: 'platinum',
    label: 'Platinum II',
    shortLabel: 'PLT II',
    romanSubrank: 'II',
    requiredGoldenHearts: 88,
    speedScale: 1.18,
    gapDelta: -21,
    motionScale: 1.3,
    hazardChance: 0.37,
  },
  {
    index: 12,
    id: 'platinum3',
    category: 'platinum',
    label: 'Platinum III',
    shortLabel: 'PLT III',
    romanSubrank: 'III',
    requiredGoldenHearts: 106,
    speedScale: 1.2,
    gapDelta: -23,
    motionScale: 1.32,
    hazardChance: 0.4,
  },
  {
    index: 13,
    id: 'platinum4',
    category: 'platinum',
    label: 'Platinum IV',
    shortLabel: 'PLT IV',
    romanSubrank: 'IV',
    requiredGoldenHearts: 126,
    speedScale: 1.22,
    gapDelta: -25,
    motionScale: 1.34,
    hazardChance: 0.43,
  },
  {
    index: 14,
    id: 'platinum5',
    category: 'platinum',
    label: 'Platinum V',
    shortLabel: 'PLT V',
    romanSubrank: 'V',
    requiredGoldenHearts: 148,
    speedScale: 1.24,
    gapDelta: -27,
    motionScale: 1.36,
    hazardChance: 0.46,
  },
  {
    index: 15,
    id: 'diamond1',
    category: 'diamond',
    label: 'Diamond I',
    shortLabel: 'DIA I',
    romanSubrank: 'I',
    requiredGoldenHearts: 175,
    speedScale: 1.26,
    gapDelta: -29,
    motionScale: 1.38,
    hazardChance: 0.49,
  },
  {
    index: 16,
    id: 'diamond2',
    category: 'diamond',
    label: 'Diamond II',
    shortLabel: 'DIA II',
    romanSubrank: 'II',
    requiredGoldenHearts: 205,
    speedScale: 1.28,
    gapDelta: -31,
    motionScale: 1.4,
    hazardChance: 0.52,
  },
  {
    index: 17,
    id: 'diamond3',
    category: 'diamond',
    label: 'Diamond III',
    shortLabel: 'DIA III',
    romanSubrank: 'III',
    requiredGoldenHearts: 238,
    speedScale: 1.3,
    gapDelta: -33,
    motionScale: 1.42,
    hazardChance: 0.55,
  },
  {
    index: 18,
    id: 'diamond4',
    category: 'diamond',
    label: 'Diamond IV',
    shortLabel: 'DIA IV',
    romanSubrank: 'IV',
    requiredGoldenHearts: 275,
    speedScale: 1.32,
    gapDelta: -35,
    motionScale: 1.44,
    hazardChance: 0.58,
  },
  {
    index: 19,
    id: 'diamond5',
    category: 'diamond',
    label: 'Diamond V',
    shortLabel: 'DIA V',
    romanSubrank: 'V',
    requiredGoldenHearts: 315,
    speedScale: 1.34,
    gapDelta: -37,
    motionScale: 1.46,
    hazardChance: 0.61,
  },
  {
    index: 20,
    id: 'heroic',
    category: 'heroic',
    label: 'Heroic',
    shortLabel: 'HERO',
    romanSubrank: '★',
    requiredGoldenHearts: 365,
    speedScale: 1.38,
    gapDelta: -40,
    motionScale: 1.5,
    hazardChance: 0.65,
  },
  {
    index: 21,
    id: 'grandmaster',
    category: 'grandmaster',
    label: 'Grandmaster',
    shortLabel: 'GM',
    romanSubrank: '♛',
    requiredGoldenHearts: 425,
    speedScale: 1.44,
    gapDelta: -44,
    motionScale: 1.56,
    hazardChance: 0.72,
  },
];

export function getRankDifficultySummary(badge: RankBadge): string {
  if (badge.index === 0) return 'Base Speed · Standard Gap';
  const spd = `${badge.speedScale.toFixed(2)}x Spd`;
  const gap = `${Math.round(badge.gapDelta)}px Gap`;
  const hazPct = Math.round(badge.hazardChance * 100);
  return hazPct > 0 ? `${spd} · ${gap} · +${hazPct}% Hazards` : `${spd} · ${gap}`;
}

export function getRankBadgeFromGoldenHearts(goldenHearts: number): RankBadge {
  const gh = Math.max(0, goldenHearts);
  for (let i = RANK_BADGES.length - 1; i >= 0; i--) {
    if (gh >= RANK_BADGES[i].requiredGoldenHearts) {
      return RANK_BADGES[i];
    }
  }
  return RANK_BADGES[0];
}

export function getNextRankBadge(current: RankBadge): RankBadge | null {
  if (current.index + 1 >= RANK_BADGES.length) return null;
  return RANK_BADGES[current.index + 1];
}

export function getRankProgressPct(goldenHearts: number): number {
  const cur = getRankBadgeFromGoldenHearts(goldenHearts);
  const nxt = getNextRankBadge(cur);
  if (!nxt) return 100;
  const span = Math.max(1, nxt.requiredGoldenHearts - cur.requiredGoldenHearts);
  return Math.max(
    0,
    Math.min(100, Math.round(((goldenHearts - cur.requiredGoldenHearts) / span) * 100))
  );
}

export function rankPromotedBetween(
  prevGoldenHearts: number,
  newGoldenHearts: number
): RankBadge | null {
  const prev = getRankBadgeFromGoldenHearts(prevGoldenHearts);
  const next = getRankBadgeFromGoldenHearts(newGoldenHearts);
  return next.index > prev.index ? next : null;
}
