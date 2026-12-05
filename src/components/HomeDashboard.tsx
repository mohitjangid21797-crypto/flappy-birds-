import { useEffect, useRef } from 'react';
import { drawCool3DBird } from '../game/renderer3d';
import {
  ACHIEVEMENTS,
  BIRD_RARITIES,
  BIRD_SKIN_ORDER,
  BIRD_SKINS,
  BirdSkin,
  DIFFICULTIES,
  DIFFICULTY_ORDER,
  DifficultyLevel,
  GAME_MAP_ORDER,
  GameMap,
  getBirdUpgradeLevel,
  getMapConfig,
  getNextRankBadge,
  getRankBadgeFromGoldenCoins,
  getRankProgressPct,
  GRAPHICS_QUALITIES,
  GraphicsQuality,
  isBirdUnlocked,
  isHomeTurfMatch,
  isMapUnlocked,
  isPremiumSkinUnlocked,
  pillarsIntoCurrentLevel,
  pillarsRemainingToNextLevel,
  pillarsSpanForCurrentLevel,
  PREMIUM_BIRD_SKIN_ORDER,
  PREMIUM_BIRD_SKINS,
  PremiumBirdSkin,
  RANK_CATEGORIES,
  rankTitleForLevel,
  resolveActiveBirdCapabilities,
} from '../game/types';
import { CoinIcon } from './CoinIcon';
import { DiamondIcon } from './DiamondIcon';
import { RankBadgeIcon } from './RankBadgeModal';

interface HomeDashboardProps {
  playerLevel: number;
  highestLevel: number;
  bestScore: number;
  bestDistance: number;
  totalDistance: number;
  totalPillars: number;
  diamonds: number;
  goldenCoins: number;
  unlockedMaps: string[];
  purchasedBirds: string[];
  unlockedAchievements: string[];
  birdUpgrades: Record<string, number>;
  selectedMap: GameMap;
  selectedBird: BirdSkin;
  selectedPremiumSkin: PremiumBirdSkin | null;
  sfxEnabled: boolean;
  bgmEnabled: boolean;
  muted: boolean;
  graphicsQuality: GraphicsQuality;
  difficulty: DifficultyLevel;
  onBack: () => void;
  onOpenBirds: () => void;
  onOpenAchievements: () => void;
  onOpenRankLadder: () => void;
  onToggleSfx: () => void;
  onToggleBgm: () => void;
  onToggleMuted: () => void;
  onSelectGraphicsQuality: (quality: GraphicsQuality) => void;
  onSelectDifficulty: (difficulty: DifficultyLevel) => void;
}

function DashboardBirdCanvas({
  skin,
  premiumSkin,
  width = 58,
  height = 46,
  scale = 0.72,
  animate = true,
}: {
  skin: BirdSkin;
  premiumSkin?: PremiumBirdSkin | null;
  width?: number;
  height?: number;
  scale?: number;
  animate?: boolean;
}) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const dpr = window.devicePixelRatio || 1;
    canvas.width = width * dpr;
    canvas.height = height * dpr;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const prefersReduced =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    const shouldAnimate = animate && !prefersReduced;

    let rafId = 0;
    const start = performance.now();

    const drawFrame = (now: number) => {
      const t = shouldAnimate ? (now - start) / 1000 : 0.4;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx.clearRect(0, 0, width, height);
      drawCool3DBird(ctx, {
        x: width * 0.46,
        y: height * 0.56 + (shouldAnimate ? Math.sin(t * 2.8) * 2.2 : 0),
        angle: -0.08 + (shouldAnimate ? Math.sin(t * 2.1) * 0.05 : 0),
        wingPhase: shouldAnimate ? t * 7.5 : 0.6,
        flapSquash: 0,
        hatBounce: shouldAnimate ? Math.max(0, Math.sin(t * 3.4) * 0.25) : 0,
        elapsedTime: t + 1,
        skin: premiumSkin ? PREMIUM_BIRD_SKINS[premiumSkin] : BIRD_SKINS[skin],
        scale,
        yaw3d: shouldAnimate ? Math.sin(t * 1.4) * 0.16 : 0.08,
        pitch3d: shouldAnimate ? Math.cos(t * 1.7) * 0.08 : 0,
      });
      if (shouldAnimate) {
        rafId = window.requestAnimationFrame(drawFrame);
      }
    };

    drawFrame(start);
    return () => {
      if (rafId) window.cancelAnimationFrame(rafId);
    };
  }, [skin, premiumSkin, width, height, scale, animate]);

  return (
    <canvas
      ref={canvasRef}
      style={{ width, height }}
      className="shrink-0"
      aria-hidden="true"
    />
  );
}

const QUALITY_LABELS: Record<GraphicsQuality, string> = {
  low: 'Low',
  medium: 'Medium',
  high: 'High',
};

export function HomeDashboard({
  playerLevel,
  highestLevel,
  bestScore,
  bestDistance,
  totalDistance,
  totalPillars,
  diamonds,
  goldenCoins,
  unlockedMaps,
  purchasedBirds,
  unlockedAchievements,
  birdUpgrades,
  selectedMap,
  selectedBird,
  selectedPremiumSkin,
  sfxEnabled,
  bgmEnabled,
  muted,
  graphicsQuality,
  difficulty,
  onBack,
  onOpenBirds,
  onOpenAchievements,
  onOpenRankLadder,
  onToggleSfx,
  onToggleBgm,
  onToggleMuted,
  onSelectGraphicsQuality,
  onSelectDifficulty,
}: HomeDashboardProps) {
  const activeBirdId = selectedPremiumSkin ?? selectedBird;
  const upgradeLv = getBirdUpgradeLevel(activeBirdId, birdUpgrades);
  const activeBird = resolveActiveBirdCapabilities(
    selectedBird,
    selectedPremiumSkin,
    upgradeLv
  );
  const activeMap = getMapConfig(selectedMap);
  const isHomeMatch = isHomeTurfMatch(selectedBird, selectedMap);

  const rankTitle = rankTitleForLevel(playerLevel);
  const intoLevel = pillarsIntoCurrentLevel(totalPillars);
  const spanLevel = pillarsSpanForCurrentLevel(totalPillars);
  const remainingPillars = pillarsRemainingToNextLevel(totalPillars);
  const levelProgressPct = Math.min(
    100,
    Math.round((intoLevel / spanLevel) * 100)
  );

  const competitiveRank = getRankBadgeFromGoldenCoins(goldenCoins);
  const nextCompetitiveRank = getNextRankBadge(competitiveRank);
  const rankCat = RANK_CATEGORIES[competitiveRank.category];
  const rankProgressPct = getRankProgressPct(goldenCoins);

  const unlockedGarageBirdsCount = BIRD_SKIN_ORDER.filter((b) =>
    isBirdUnlocked(b, purchasedBirds)
  ).length;
  const unlockedEliteBirdsCount = PREMIUM_BIRD_SKIN_ORDER.filter((p) =>
    isPremiumSkinUnlocked(p, purchasedBirds)
  ).length;
  const totalUnlockedBirds = unlockedGarageBirdsCount + unlockedEliteBirdsCount;
  const totalBirdsCount =
    BIRD_SKIN_ORDER.length + PREMIUM_BIRD_SKIN_ORDER.length;

  const unlockedMapsCount = GAME_MAP_ORDER.filter((m) =>
    isMapUnlocked(m, unlockedMaps)
  ).length;
  const totalMapsCount = GAME_MAP_ORDER.length;

  const unlockedAchievementsCount = ACHIEVEMENTS.filter((a) =>
    unlockedAchievements.includes(a.id)
  ).length;

  return (
    <div className="animate-screen-in absolute inset-0 z-30 flex flex-col bg-[#EEF7FF] text-[#15325B] overflow-hidden pt-[env(safe-area-inset-top)] pb-[env(safe-area-inset-bottom)]">
      {/* Compact Top Navigation Utility Bar (no redundant header bar or duplicate diamond badge) */}
      <div className="px-3.5 sm:px-4 pt-3 pb-1 shrink-0">
        <div className="max-w-4xl mx-auto flex items-center justify-start gap-2.5">
          <button
            type="button"
            onClick={onBack}
            className="px-3.5 py-2 min-h-[42px] rounded-xl bg-white hover:bg-[#F8FAFC] border border-[#1E3A5F]/15 shadow-[0_3px_10px_rgba(15,39,68,0.06)] text-[#15325B] text-xs font-extrabold flex items-center gap-1.5 cursor-pointer shrink-0 whitespace-nowrap"
          >
            <span>←</span>
            <span>Back</span>
          </button>
        </div>
      </div>

      {/* Scrollable Dashboard Content */}
      <div className="flex-1 overflow-y-auto px-3.5 sm:px-4 py-3">
        <div className="max-w-4xl mx-auto space-y-4">
          {/* A. Player Profile Card */}
          <section className="rounded-2xl bg-white border border-[#1E3A5F]/12 shadow-[0_6px_18px_rgba(15,39,68,0.06)] p-4">
            <div className="flex items-center justify-between gap-2 mb-3">
              <span className="text-[11px] font-black tracking-widest text-[#0284C7] uppercase">
                Player Profile
              </span>
              <span className="text-[11px] font-extrabold text-[#64748B] truncate">
                Stage #{activeMap.stageNumber} {activeMap.label}
              </span>
            </div>

            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
              <div className="flex items-center gap-3 min-w-0">
                <div
                  className={`w-16 h-16 rounded-2xl flex items-center justify-center border shrink-0 ${
                    isHomeMatch
                      ? 'bg-[#F0FDF4] border-[#22C55E]/60'
                      : 'bg-[#F0F9FF] border-[#38BDF8]/50'
                  }`}
                >
                  <DashboardBirdCanvas
                    skin={selectedBird}
                    premiumSkin={selectedPremiumSkin}
                    width={58}
                    height={46}
                    scale={0.76}
                  />
                </div>
                <div className="min-w-0">
                  <div className="flex items-center gap-2 flex-wrap">
                    <h3 className="text-lg font-black text-[#15325B] leading-tight">
                      You
                    </h3>
                    <span className="px-2 py-0.5 rounded-md bg-[#15325B] text-white text-[10.5px] font-black tabular-nums">
                      LV {playerLevel}
                    </span>
                    <span className="text-xs font-extrabold text-[#0284C7] truncate">
                      {rankTitle}
                    </span>
                  </div>
                  <p className="mt-0.5 text-xs font-bold text-[#64748B] truncate">
                    Equipped: {activeBird.label}
                    {upgradeLv > 0 ? ` +${upgradeLv}` : ''}
                    {isHomeMatch ? ' · ★ Home Match' : ''}
                  </p>
                  <div className="mt-2 max-w-[260px]">
                    <div className="flex items-center justify-between text-[10px] font-bold text-[#64748B] tabular-nums mb-1">
                      <span>Level Progress</span>
                      <span>
                        {intoLevel}/{spanLevel}p ({remainingPillars}p left)
                      </span>
                    </div>
                    <div className="h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                      <div
                        className="h-full rounded-full bg-[#0284C7] transition-all duration-300"
                        style={{ width: `${levelProgressPct}%` }}
                      />
                    </div>
                  </div>
                </div>
              </div>

              {/* 7-Rank Badge Card (replaces Leaderboard & Medal widget) */}
              <button
                type="button"
                onClick={onOpenRankLadder}
                style={{
                  backgroundColor: rankCat.badgeBgColor,
                  borderColor: `${rankCat.primaryColor}80`,
                }}
                className="flex items-center gap-3 px-3.5 py-2.5 rounded-xl border text-left hover:brightness-[0.99] active:scale-[0.99] transition-transform cursor-pointer shrink-0 min-w-[210px]"
              >
                <RankBadgeIcon badge={competitiveRank} size={42} />
                <div className="min-w-0 flex-1">
                  <div className="text-[10px] font-extrabold tracking-wider text-[#64748B] uppercase">
                    Current Rank
                  </div>
                  <div
                    style={{ color: rankCat.darkColor }}
                    className="text-sm font-black leading-tight"
                  >
                    {competitiveRank.label}
                  </div>
                  <div className="mt-0.5 flex items-center gap-1 text-[11px] font-bold text-[#475569] tabular-nums">
                    <CoinIcon size={12} />
                    <span>
                      {nextCompetitiveRank
                        ? `${goldenCoins}/${nextCompetitiveRank.requiredGoldenCoins} Coins → ${nextCompetitiveRank.label}`
                        : `${goldenCoins} Coins · Max Rank`}
                    </span>
                  </div>
                </div>
              </button>
            </div>

            {/* Profile Progression Stats */}
            <div className="mt-4 grid grid-cols-2 sm:grid-cols-5 gap-2">
              <div className="px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-[10.5px] font-bold text-[#64748B]">
                  Highest Level
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  LV {highestLevel}
                </div>
              </div>
              <div className="px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-[10.5px] font-bold text-[#64748B]">
                  High Score
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  {bestScore.toLocaleString()}
                </div>
              </div>
              <div className="px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-[10.5px] font-bold text-[#64748B]">
                  Best Distance
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  {bestDistance.toLocaleString()} m
                </div>
              </div>
              <div className="px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-[10.5px] font-bold text-[#64748B]">
                  Total Distance
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  {totalDistance.toLocaleString()} m
                </div>
              </div>
              <div className="col-span-2 sm:col-span-1 px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-[10.5px] font-bold text-[#64748B]">
                  Total Pillars
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  {totalPillars.toLocaleString()}
                </div>
              </div>
            </div>
          </section>

          {/* B. Game Resources (Strictly 4 unique cards) */}
          <section className="rounded-2xl bg-white border border-[#1E3A5F]/12 shadow-[0_6px_18px_rgba(15,39,68,0.06)] p-4">
            <div className="flex flex-wrap items-center justify-between gap-2 mb-3">
              <span className="text-[11px] font-black tracking-widest text-[#0284C7] uppercase">
                Game Resources
              </span>
              <span className="text-[10.5px] font-bold text-[#64748B]">
                Diamonds unlock maps &amp; birds · Golden Coins advance your Rank
              </span>
            </div>

            <div className="grid grid-cols-2 sm:grid-cols-4 gap-2.5">
              <div className="px-3 py-2.5 rounded-xl bg-[#F0F9FF] border border-[#38BDF8]/45">
                <div className="text-[10.5px] font-bold text-[#0369A1]">
                  Available Diamonds
                </div>
                <div className="mt-0.5 flex items-center gap-1.5 text-base font-black text-[#0284C7] tabular-nums">
                  <DiamondIcon size={15} />
                  <span>{diamonds.toLocaleString()}</span>
                </div>
              </div>

              <div className="px-3 py-2.5 rounded-xl bg-[#FFFBEB] border border-[#F59E0B]/45">
                <div className="text-[10.5px] font-bold text-[#92400E]">
                  Golden Coins
                </div>
                <div className="mt-0.5 flex items-center gap-1.5 text-base font-black text-[#B45309] tabular-nums">
                  <CoinIcon size={15} />
                  <span>{goldenCoins.toLocaleString()}</span>
                </div>
              </div>

              <div className="px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-[10.5px] font-bold text-[#64748B]">
                  Birds Unlocked
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  {totalUnlockedBirds}/{totalBirdsCount}
                </div>
              </div>

              <div className="px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-[10.5px] font-bold text-[#64748B]">
                  Maps Unlocked
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  {unlockedMapsCount}/{totalMapsCount}
                </div>
              </div>
            </div>
          </section>

          {/* C. Bird Collection (routes directly to Store -> Birds tab) */}
          <section className="rounded-2xl bg-white border border-[#1E3A5F]/12 shadow-[0_6px_18px_rgba(15,39,68,0.06)] p-4">
            <div className="flex flex-wrap items-center justify-between gap-2 mb-3">
              <div>
                <span className="text-[11px] font-black tracking-widest text-[#0284C7] uppercase">
                  Bird Collection
                </span>
                <p className="text-xs font-bold text-[#64748B] tabular-nums">
                  {totalUnlockedBirds} of {totalBirdsCount} unlocked · Unlock &amp; upgrade birds in Store with Diamonds
                </p>
              </div>
              <button
                type="button"
                onClick={onOpenBirds}
                className="px-3.5 py-2 min-h-[44px] rounded-xl bg-[#0EA5E9] hover:bg-[#0284C7] text-white text-xs font-black tracking-wide active:scale-[0.98] transition-transform cursor-pointer whitespace-nowrap"
              >
                Open Bird Store →
              </button>
            </div>

            <div className="grid grid-cols-2 sm:grid-cols-4 md:grid-cols-5 gap-2">
              {BIRD_SKIN_ORDER.map((birdKey) => {
                const cfg = BIRD_SKINS[birdKey];
                const rarityCfg = BIRD_RARITIES[cfg.rarity];
                const unlocked = isBirdUnlocked(birdKey, purchasedBirds);
                const equipped = !selectedPremiumSkin && selectedBird === birdKey;
                return (
                  <button
                    key={birdKey}
                    type="button"
                    onClick={onOpenBirds}
                    className={`p-2 rounded-xl border text-left transition-colors cursor-pointer flex flex-col items-center ${
                      equipped
                        ? 'bg-[#EFF6FF] border-[#0EA5E9]'
                        : unlocked
                          ? 'bg-[#F8FAFC] border-[#1E3A5F]/12 hover:bg-[#F1F5F9]'
                          : 'bg-[#F8FAFC]/65 border-[#1E3A5F]/10 opacity-80 hover:opacity-100'
                    }`}
                  >
                    <div className={unlocked ? '' : 'grayscale opacity-75'}>
                      <DashboardBirdCanvas
                        skin={birdKey}
                        width={54}
                        height={42}
                        scale={0.62}
                        animate={equipped}
                      />
                    </div>
                    <div className="mt-1 w-full text-center text-[11px] font-black text-[#15325B] truncate">
                      {cfg.label}
                    </div>
                    <div
                      style={{ color: rarityCfg.color }}
                      className="text-[9.5px] font-extrabold"
                    >
                      {rarityCfg.label}
                    </div>
                    <div className="mt-1 text-[10px] font-black tabular-nums">
                      {equipped ? (
                        <span className="text-[#0284C7]">Equipped</span>
                      ) : unlocked ? (
                        <span className="text-[#16A34A]">Unlocked</span>
                      ) : (
                        <span className="inline-flex items-center gap-0.5 text-[#475569]">
                          <span>Locked · {cfg.diamondPrice.toLocaleString()}</span>
                          <DiamondIcon size={10} />
                        </span>
                      )}
                    </div>
                  </button>
                );
              })}

              {PREMIUM_BIRD_SKIN_ORDER.map((premKey) => {
                const cfg = PREMIUM_BIRD_SKINS[premKey];
                const rarityCfg = BIRD_RARITIES[cfg.rarity];
                const unlocked = isPremiumSkinUnlocked(premKey, purchasedBirds);
                const equipped = selectedPremiumSkin === premKey;
                return (
                  <button
                    key={premKey}
                    type="button"
                    onClick={onOpenBirds}
                    className={`p-2 rounded-xl border text-left transition-colors cursor-pointer flex flex-col items-center ${
                      equipped
                        ? 'bg-[#FFFBEB] border-[#F59E0B]'
                        : unlocked
                          ? 'bg-[#F8FAFC] border-[#1E3A5F]/12 hover:bg-[#F1F5F9]'
                          : 'bg-[#F8FAFC]/65 border-[#1E3A5F]/10 opacity-80 hover:opacity-100'
                    }`}
                  >
                    <div className={unlocked ? '' : 'grayscale opacity-75'}>
                      <DashboardBirdCanvas
                        skin={selectedBird}
                        premiumSkin={premKey}
                        width={54}
                        height={42}
                        scale={0.62}
                        animate={equipped}
                      />
                    </div>
                    <div className="mt-1 w-full text-center text-[11px] font-black text-[#15325B] truncate">
                      {cfg.label}
                    </div>
                    <div
                      style={{ color: rarityCfg.color }}
                      className="text-[9.5px] font-extrabold"
                    >
                      {rarityCfg.label}
                    </div>
                    <div className="mt-1 text-[10px] font-black tabular-nums">
                      {equipped ? (
                        <span className="text-[#D97706]">Equipped</span>
                      ) : unlocked ? (
                        <span className="text-[#16A34A]">Unlocked</span>
                      ) : (
                        <span className="inline-flex items-center gap-0.5 text-[#475569]">
                          <span>Locked · {cfg.diamondPrice.toLocaleString()}</span>
                          <DiamondIcon size={10} />
                        </span>
                      )}
                    </div>
                  </button>
                );
              })}
            </div>
          </section>

          {/* D. Achievements & Rank Progression + E. Settings Side-by-Side */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {/* D. Achievements & 7-Rank Progression */}
            <section className="rounded-2xl bg-white border border-[#1E3A5F]/12 shadow-[0_6px_18px_rgba(15,39,68,0.06)] p-4 flex flex-col justify-between gap-3">
              <div>
                <div className="flex items-center justify-between gap-2">
                  <span className="text-[11px] font-black tracking-widest text-[#0284C7] uppercase">
                    Achievements &amp; Rank Progression
                  </span>
                  <span className="px-2 py-0.5 rounded-md bg-[#E0F2FE] text-[#0369A1] text-[10px] font-black tabular-nums">
                    {unlockedAchievementsCount}/{ACHIEVEMENTS.length} Unlocked
                  </span>
                </div>

                <div
                  style={{
                    backgroundColor: rankCat.badgeBgColor,
                    borderColor: `${rankCat.primaryColor}66`,
                  }}
                  className="mt-3 p-3 rounded-xl border"
                >
                  <div className="flex items-center gap-3">
                    <RankBadgeIcon badge={competitiveRank} size={44} />
                    <div className="min-w-0 flex-1">
                      <div
                        style={{ color: rankCat.darkColor }}
                        className="text-sm font-black"
                      >
                        {competitiveRank.label} Rank
                      </div>
                      <div className="text-xs font-bold text-[#475569] tabular-nums">
                        {nextCompetitiveRank
                          ? `${nextCompetitiveRank.requiredGoldenCoins - goldenCoins} Golden Coins to ${nextCompetitiveRank.label}`
                          : 'Grandmaster — Highest Rank Reached!'}
                      </div>
                      <div className="mt-0.5 text-[10px] font-bold text-[#64748B]">
                        Bronze · Silver · Gold · Platinum · Diamond · Heroic · Grandmaster
                      </div>
                    </div>
                  </div>
                  <div className="mt-2.5 h-1.5 w-full rounded-full bg-white overflow-hidden">
                    <div
                      className="h-full rounded-full transition-all duration-300"
                      style={{
                        width: `${rankProgressPct}%`,
                        backgroundColor: rankCat.primaryColor,
                      }}
                    />
                  </div>
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                <button
                  type="button"
                  onClick={onOpenAchievements}
                  className="w-full min-h-[46px] px-3.5 rounded-xl bg-[#15325B] hover:bg-[#1E3A5F] text-white text-xs font-black tracking-wide active:scale-[0.98] transition-transform cursor-pointer whitespace-nowrap"
                >
                  Achievements →
                </button>
                <button
                  type="button"
                  onClick={onOpenRankLadder}
                  className="w-full min-h-[46px] px-3.5 rounded-xl bg-[#FEF3C7] hover:bg-[#FDE68A] border border-[#F59E0B]/60 text-[#92400E] text-xs font-black tracking-wide active:scale-[0.98] transition-transform cursor-pointer whitespace-nowrap"
                >
                  7-Rank Ladder ▸
                </button>
              </div>
            </section>

            {/* E. Settings Card */}
            <section className="rounded-2xl bg-white border border-[#1E3A5F]/12 shadow-[0_6px_18px_rgba(15,39,68,0.06)] p-4 space-y-2.5">
              <div>
                <span className="text-[11px] font-black tracking-widest text-[#0284C7] uppercase">
                  Settings
                </span>
              </div>

              <div className="flex items-center justify-between gap-3 p-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="min-w-0">
                  <div className="text-xs font-black text-[#15325B]">
                    Sound Effects
                  </div>
                  <div className="text-[10.5px] font-semibold text-[#64748B]">
                    Flaps, scores, purchases &amp; milestones
                  </div>
                </div>
                <button
                  type="button"
                  role="switch"
                  aria-checked={sfxEnabled}
                  aria-label="Sound Effects"
                  onClick={onToggleSfx}
                  className={`relative w-12 h-7 rounded-full transition-colors cursor-pointer shrink-0 ${
                    sfxEnabled ? 'bg-[#0284C7]' : 'bg-[#CBD5E1]'
                  }`}
                >
                  <span
                    className={`absolute top-1 left-1 w-5 h-5 rounded-full bg-white shadow transition-transform ${
                      sfxEnabled ? 'translate-x-5' : 'translate-x-0'
                    }`}
                  />
                </button>
              </div>

              <div className="flex items-center justify-between gap-3 p-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="min-w-0">
                  <div className="text-xs font-black text-[#15325B]">
                    Background Music
                  </div>
                  <div className="text-[10.5px] font-semibold text-[#64748B]">
                    Melodic flight soundtrack
                  </div>
                </div>
                <button
                  type="button"
                  role="switch"
                  aria-checked={bgmEnabled}
                  aria-label="Background Music"
                  onClick={onToggleBgm}
                  className={`relative w-12 h-7 rounded-full transition-colors cursor-pointer shrink-0 ${
                    bgmEnabled ? 'bg-[#6366F1]' : 'bg-[#CBD5E1]'
                  }`}
                >
                  <span
                    className={`absolute top-1 left-1 w-5 h-5 rounded-full bg-white shadow transition-transform ${
                      bgmEnabled ? 'translate-x-5' : 'translate-x-0'
                    }`}
                  />
                </button>
              </div>

              <div className="flex items-center justify-between gap-3 p-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="min-w-0">
                  <div className="text-xs font-black text-[#15325B]">
                    Master Audio
                  </div>
                  <div className="text-[10.5px] font-semibold text-[#64748B]">
                    Global volume output ({muted ? 'Muted' : 'Active'})
                  </div>
                </div>
                <button
                  type="button"
                  role="switch"
                  aria-checked={!muted}
                  aria-label="Master Audio"
                  onClick={onToggleMuted}
                  className={`relative w-12 h-7 rounded-full transition-colors cursor-pointer shrink-0 ${
                    !muted ? 'bg-[#10B981]' : 'bg-[#CBD5E1]'
                  }`}
                >
                  <span
                    className={`absolute top-1 left-1 w-5 h-5 rounded-full bg-white shadow transition-transform ${
                      !muted ? 'translate-x-5' : 'translate-x-0'
                    }`}
                  />
                </button>
              </div>

              <div className="p-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-xs font-black text-[#15325B] mb-1.5">
                  Graphics Quality
                </div>
                <div className="grid grid-cols-3 gap-1.5 p-1 rounded-xl bg-[#E2E8F0]/70">
                  {GRAPHICS_QUALITIES.map((q) => {
                    const active = graphicsQuality === q;
                    return (
                      <button
                        key={q}
                        type="button"
                        onClick={() => onSelectGraphicsQuality(q)}
                        className={`min-h-[38px] rounded-lg text-xs font-extrabold whitespace-nowrap cursor-pointer transition-colors ${
                          active
                            ? 'bg-[#15325B] text-white shadow-sm'
                            : 'text-[#15325B] hover:bg-white/70'
                        }`}
                      >
                        {QUALITY_LABELS[q]}
                      </button>
                    );
                  })}
                </div>
              </div>

              <div className="p-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-xs font-black text-[#15325B] mb-1.5">
                  Arcade Difficulty
                </div>
                <div className="grid grid-cols-3 gap-1.5 p-1 rounded-xl bg-[#E2E8F0]/70">
                  {DIFFICULTY_ORDER.map((diffKey) => {
                    const cfg = DIFFICULTIES[diffKey];
                    const active = difficulty === diffKey;
                    return (
                      <button
                        key={diffKey}
                        type="button"
                        onClick={() => onSelectDifficulty(diffKey)}
                        style={
                          active ? { backgroundColor: cfg.accentColor } : undefined
                        }
                        className={`min-h-[38px] rounded-lg text-xs font-extrabold whitespace-nowrap cursor-pointer transition-colors ${
                          active
                            ? 'text-white shadow-sm'
                            : 'text-[#15325B] hover:bg-white/70'
                        }`}
                      >
                        {cfg.label}
                      </button>
                    );
                  })}
                </div>
              </div>
            </section>
          </div>
        </div>
      </div>
    </div>
  );
}
