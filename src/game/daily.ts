import { BirdSkin } from './types';
import { progressStorage } from './progressStorage';

export interface DailyRunEntry {
  id: string;
  score: number;
  coinsCollected: number;
  skin: BirdSkin;
  timestamp: number;
}

export interface DailyChallengeStorage {
  dateKey: string;
  bestScore: number;
  attempts: number;
  runs: DailyRunEntry[];
}

export interface DailyCourseProfile {
  dateKey: string;
  seed: number;
  title: string;
  pipeSpeed: number;
  pipeGap: number;
  pipeSpacing: number;
}

const COURSE_TITLES = [
  'Emerald Gauntlet',
  'Propeller Canyon',
  'Beacon Blitz',
  'Pastel Horizon',
  'Skyline Drift',
  'Cloud Runner',
  'Golden Gate Run',
];

export function getDailyDateKey(now: Date = new Date()): string {
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function getCountdownToReset(now: Date = new Date()): string {
  const nextMidnight = new Date(
    now.getFullYear(),
    now.getMonth(),
    now.getDate() + 1,
    0,
    0,
    0,
    0
  );
  const diffSec = Math.max(
    0,
    Math.floor((nextMidnight.getTime() - now.getTime()) / 1000)
  );
  const h = String(Math.floor(diffSec / 3600)).padStart(2, '0');
  const m = String(Math.floor((diffSec % 3600) / 60)).padStart(2, '0');
  const s = String(diffSec % 60).padStart(2, '0');
  return `${h}:${m}:${s}`;
}

export function hashDateKey(dateKey: string): number {
  let hash = 2166136261;
  for (let i = 0; i < dateKey.length; i++) {
    hash ^= dateKey.charCodeAt(i);
    hash = Math.imul(hash, 16777619);
  }
  return hash >>> 0;
}

export function createSeededRng(seed: number): () => number {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export function getDailyCourseProfile(
  dateKey: string = getDailyDateKey()
): DailyCourseProfile {
  const seed = hashDateKey(dateKey);
  const rng = createSeededRng(seed);
  const titleIndex = Math.floor(rng() * COURSE_TITLES.length);
  const speedOffset = Math.floor(rng() * 22);
  const gapOffset = Math.floor(rng() * 14);
  const spacingOffset = Math.floor(rng() * 18);

  return {
    dateKey,
    seed,
    title: COURSE_TITLES[titleIndex],
    pipeSpeed: 214 + speedOffset,
    pipeGap: 142 + gapOffset,
    pipeSpacing: 248 + spacingOffset,
  };
}

export function loadDailyStorage(
  dateKey: string = getDailyDateKey()
): DailyChallengeStorage {
  const snapshot = progressStorage.load(dateKey);
  return {
    dateKey: snapshot.dailyStorage.dateKey,
    bestScore: snapshot.dailyStorage.bestScore,
    attempts: snapshot.dailyStorage.attempts,
    runs: snapshot.dailyStorage.runs.map((r) => ({
      ...r,
      skin: r.skin as BirdSkin,
    })),
  };
}

export function recordDailyRun(
  entry: Omit<DailyRunEntry, 'id' | 'timestamp'>,
  dateKey: string = getDailyDateKey()
): { storage: DailyChallengeStorage; isNewDailyBest: boolean } {
  const current = loadDailyStorage(dateKey);
  const newRun: DailyRunEntry = {
    ...entry,
    id: `${Date.now()}_${Math.random().toString(36).slice(2, 7)}`,
    timestamp: Date.now(),
  };

  const updatedRuns = [newRun, ...current.runs]
    .sort((a, b) => b.score - a.score || b.timestamp - a.timestamp)
    .slice(0, 10);

  const isNewDailyBest = entry.score > current.bestScore;
  const updated: DailyChallengeStorage = {
    dateKey,
    bestScore: Math.max(current.bestScore, entry.score),
    attempts: current.attempts + 1,
    runs: updatedRuns,
  };

  progressStorage.update(
    () => ({
      dailyStorage: {
        dateKey: updated.dateKey,
        bestScore: updated.bestScore,
        attempts: updated.attempts,
        runs: updated.runs,
      },
    }),
    { immediate: true }
  );

  return { storage: updated, isNewDailyBest };
}
