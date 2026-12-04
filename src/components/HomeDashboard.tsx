import { useEffect, useRef } from 'react';
import { drawCool3DBird } from '../game/renderer3d';
import {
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
  getMedalDisplayName,
  getRankBadgeFromGoldenHearts,
  isBirdUnlocked,
  isHomeTurfMatch,
  isMapUnlocked,
  isPremiumSkinUnlocked,
  MedalTier,
  PHYSICS,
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
import { DiamondIcon } from './DiamondIcon';
import { RankBadgeIcon } from './RankBadgeModal';
import { RankMedalIcon } from './RankMedalIcon';

interface HomeDashboardProps {
  playerLevel: number;
  highestLevel: number;
  bestScore: number;
  bestDistance: number;
  totalPillars: number;
  diamonds: number;
  totalDiamondsCollected: number;
  totalHearts: number;
  lastHeartsRemaining: number;
  goldenHearts: number;
  unlockedMaps: string[];
  purchasedBirds: string[];
  birdUpgrades: Record<string, number>;
  selectedMap: GameMap;
  selectedBird: BirdSkin;
  selectedPremiumSkin: PremiumBirdSkin | null;
  leaderboardRank: number;
  medal: MedalTier;
  sfxEnabled: boolean;
  muted: boolean;
  difficulty: DifficultyLevel;
  onBack: () => void;
  onOpenBirds: () => void;
  onOpenLeaderboard: () => void;
  onOpenRankLadder: () => void;
  onToggleSfx: () => void;
  onToggleMuted: () => void;
  onSelectDifficulty: (difficulty: DifficultyLevel) => void;
}

function DashboardBirdCanvas({
  skin,
  premiumSkin,
  width = 58,
  height = 46,
  scale = 0.72,
}: {
  skin: BirdSkin;
  premiumSkin?: PremiumBirdSkin | null;
  width?: number;
  height?: number;
  scale?: number;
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
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, width, height);
    drawCool3DBird(ctx, {
      x: width * 0.46,
      y: height * 0.56,
      angle: -0.08,
      wingPhase: 0.6,
      flapSquash: 0,
      hatBounce: 0,
      elapsedTime: 1,
      skin: premiumSkin ? PREMIUM_BIRD_SKINS[premiumSkin] : BIRD_SKINS[skin],
      scale,
    });
  }, [skin, premiumSkin, width, height, scale]);

  return (
    <canvas
      ref={canvasRef}
      style={{ width, height }}
      className="shrink-0"
      aria-hidden="true"
    />
  );
}

export function HomeDashboard({
  playerLevel,
  highestLevel,
  bestScore,
  bestDistance,
  totalPillars,
  diamonds,
  totalDiamondsCollected,
  totalHearts,
  lastHeartsRemaining,
  goldenHearts,
  unlockedMaps,
  purchasedBirds,
  birdUpgrades,
  selectedMap,
  selectedBird,
  selectedPremiumSkin,
  leaderboardRank,
  medal,
  sfxEnabled,
  muted,
  difficulty,
  onBack,
  onOpenBirds,
  onOpenLeaderboard,
  onOpenRankLadder,
  onToggleSfx,
  onToggleMuted,
  onSelectDifficulty,
}: HomeDashboardProps) {
  const activeBirdId = selectedPremiumSkin ?? selectedBird;
  const upgradeLv = getBirdUpgradeLevel(activeBirdId, birdUpgrades);
  const activeBird = resolveActiveBirdCapabilities(
    selectedBird,
    selectedPremiumSkin,
    totalHearts,
    upgradeLv
  );
  const maxLifelines = Math.max(PHYSICS.maxHearts, activeBird.maxHearts);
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

  const competitiveRank = getRankBadgeFromGoldenHearts(goldenHearts);
  const rankCat = RANK_CATEGORIES[competitiveRank.category];
  const medalName = getMedalDisplayName(medal);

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

  return (
    <div className="animate-screen-in absolute inset-0 z-30 flex flex-col bg-[#EEF7FF] text-[#15325B] overflow-hidden pt-[env(safe-area-inset-top)] pb-[env(safe-area-inset-bottom)]">
      {/* Header */}
      <div className="bg-white border-b border-[#1E3A5F]/12 shadow-[0_4px_14px_rgba(15,39,68,0.06)] px-3.5 sm:px-4 py-3 shrink-0">
        <div className="max-w-4xl mx-auto flex items-center justify-between gap-2.5">
          <div className="flex items-center gap-2.5 min-w-0">
            <button
              type="button"
              onClick={onBack}
              className="px-3 py-2 min-h-[44px] rounded-xl bg-[#F1F5F9] hover:bg-[#E2E8F0] text-[#15325B] text-xs font-extrabold flex items-center gap-1.5 cursor-pointer shrink-0 whitespace-nowrap"
            >
              <span>←</span>
              <span>Back</span>
            </button>
            <div className="min-w-0">
              <h2 className="text-base sm:text-xl font-black tracking-wide leading-tight truncate">
                PLAYER HOME
              </h2>
              <p className="text-[11px] sm:text-[11.5px] font-bold text-[#64748B] truncate">
                Profile · Resources · Birds · Leaderboard · Settings
              </p>
            </div>
          </div>

          <div className="flex items-center gap-1.5 shrink-0">
            <div className="px-2.5 py-1.5 min-h-[38px] rounded-xl bg-[#E0F2FE] border border-[#0284C7]/35 flex items-center gap-1.5 tabular-nums">
              <DiamondIcon size={15} />
              <span className="text-[#0369A1] text-xs sm:text-sm font-black">
                {diamonds.toLocaleString()}
              </span>
            </div>
          </div>
        </div>
      </div>

      {/* Scrollable Dashboard Content */}
      <div className="flex-1 overflow-y-auto px-3.5 sm:px-4 py-4">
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

              {/* Current Rank & Rank-Based Medal */}
              <div className="flex items-center justify-between sm:justify-end gap-3 px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/12 shrink-0">
                <RankMedalIcon tier={medal} size={42} />
                <div className="text-left sm:text-right">
                  <div className="text-[10px] font-extrabold tracking-wider text-[#64748B] uppercase">
                    Leaderboard #{leaderboardRank}
                  </div>
                  <div className="text-sm font-black text-[#15325B]">
                    {medalName}
                  </div>
                  <button
                    type="button"
                    onClick={onOpenRankLadder}
                    style={{ color: rankCat.darkColor }}
                    className="mt-0.5 inline-flex items-center gap-1 text-[11px] font-black hover:underline cursor-pointer"
                  >
                    <RankBadgeIcon badge={competitiveRank} size={14} />
                    <span>{competitiveRank.label}</span>
                    <span>({goldenHearts} Golden ♥)</span>
                  </button>
                </div>
              </div>
            </div>

            {/* Profile Progression Stats */}
            <div className="mt-4 grid grid-cols-2 sm:grid-cols-4 gap-2">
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
                  Total Pillars
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  {totalPillars.toLocaleString()}
                </div>
              </div>
            </div>
          </section>

          {/* B. Game Resources */}
          <section className="rounded-2xl bg-white border border-[#1E3A5F]/12 shadow-[0_6px_18px_rgba(15,39,68,0.06)] p-4">
            <div className="flex items-center justify-between gap-2 mb-3">
              <span className="text-[11px] font-black tracking-widest text-[#0284C7] uppercase">
                Game Resources
              </span>
              <span className="text-[10.5px] font-bold text-[#64748B]">
                Diamonds unlock maps &amp; birds · Hearts are lifelines only
              </span>
            </div>

            <div className="grid grid-cols-2 sm:grid-cols-5 gap-2">
              <div className="px-3 py-2.5 rounded-xl bg-[#F0F9FF] border border-[#38BDF8]/45">
                <div className="text-[10.5px] font-bold text-[#0369A1]">
                  Available Diamonds
                </div>
                <div className="mt-0.5 flex items-center gap-1.5 text-base font-black text-[#0284C7] tabular-nums">
                  <DiamondIcon size={15} />
                  <span>{diamonds.toLocaleString()}</span>
                </div>
              </div>

              <div className="px-3 py-2.5 rounded-xl bg-[#FFF1F2] border border-[#FDA4AF]/70">
                <div className="text-[10.5px] font-bold text-[#9F1239]">
                  Hearts / Lifelines
                </div>
                <div className="mt-0.5 flex items-center gap-1 text-base font-black text-[#E5253A] tabular-nums">
                  <span>♥</span>
                  <span>{totalHearts.toLocaleString()}</span>
                  <span className="text-[10.5px] font-bold text-[#9F1239]/80">
                    ({lastHeartsRemaining}/{maxLifelines})
                  </span>
                </div>
              </div>

              <div className="px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-[10.5px] font-bold text-[#64748B]">
                  Diamonds Earned
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  {totalDiamondsCollected.toLocaleString()}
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

              <div className="col-span-2 sm:col-span-1 px-3 py-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                <div className="text-[10.5px] font-bold text-[#64748B]">
                  Maps Unlocked
                </div>
                <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
                  {unlockedMapsCount}/{totalMapsCount}
                </div>
              </div>
            </div>
          </section>

          {/* C. Bird Collection */}
          <section className="rounded-2xl bg-white border border-[#1E3A5F]/12 shadow-[0_6px_18px_rgba(15,39,68,0.06)] p-4">
            <div className="flex flex-wrap items-center justify-between gap-2 mb-3">
              <div>
                <span className="text-[11px] font-black tracking-widest text-[#0284C7] uppercase">
                  Bird Collection
                </span>
                <p className="text-xs font-bold text-[#64748B] tabular-nums">
                  {totalUnlockedBirds} of {totalBirdsCount} unlocked · Unlock
                  rare, epic &amp; legendary birds with Diamonds
                </p>
              </div>
              <button
                type="button"
                onClick={onOpenBirds}
                className="px-3.5 py-2 min-h-[44px] rounded-xl bg-[#0EA5E9] hover:bg-[#0284C7] text-white text-xs font-black tracking-wide active:scale-[0.98] transition-transform cursor-pointer whitespace-nowrap"
              >
                Open Bird Collection →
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

          {/* D. Leaderboard & E. Settings Side-by-Side on Wide Screens */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {/* D. Leaderboard Card */}
            <section className="rounded-2xl bg-white border border-[#1E3A5F]/12 shadow-[0_6px_18px_rgba(15,39,68,0.06)] p-4 flex flex-col justify-between gap-3">
              <div>
                <span className="text-[11px] font-black tracking-widest text-[#0284C7] uppercase">
                  Leaderboard &amp; Rank Medals
                </span>
                <div className="mt-3 flex items-center gap-3 p-3 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
                  <RankMedalIcon tier={medal} size={46} />
                  <div className="min-w-0">
                    <div className="text-sm font-black text-[#15325B] tabular-nums">
                      Current Position: #{leaderboardRank}
                    </div>
                    <div className="text-xs font-extrabold text-[#0284C7]">
                      Medal: {medalName}
                    </div>
                    <div className="mt-0.5 text-[10.5px] font-bold text-[#64748B]">
                      #1 Platinum · #2 Diamond · #3 Gold · #4 Silver · #5 Bronze
                    </div>
                  </div>
                </div>
              </div>

              <button
                type="button"
                onClick={onOpenLeaderboard}
                className="w-full min-h-[46px] px-4 rounded-xl bg-[#15325B] hover:bg-[#1E3A5F] text-white text-xs font-black tracking-wide active:scale-[0.98] transition-transform cursor-pointer whitespace-nowrap"
              >
                Open Leaderboard &amp; Milestones →
              </button>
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
                    Master Audio &amp; Music
                  </div>
                  <div className="text-[10.5px] font-semibold text-[#64748B]">
                    Background music &amp; overall volume
                  </div>
                </div>
                <button
                  type="button"
                  role="switch"
                  aria-checked={!muted}
                  aria-label="Master Audio & Music"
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
