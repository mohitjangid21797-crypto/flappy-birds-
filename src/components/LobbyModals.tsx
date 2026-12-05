import { CoinIcon } from './CoinIcon';
import { HeartIcon } from './HeartIcon';
import { RankBadgeIcon } from './RankBadgeModal';
import {
  getNextRankBadge,
  getRankBadgeFromGoldenCoins,
  getRankDifficultySummary,
  getRankProgressPct,
  pillarsIntoCurrentLevel,
  pillarsRemainingToNextLevel,
  pillarsSpanForCurrentLevel,
  RANK_CATEGORIES,
  rankTitleForLevel,
} from '../game/types';

export function LevelProgressModal({
  playerLevel,
  highestLevel,
  totalPillars,
  totalLifelinesUsed,
  lifelinesToReachLevel,
  bestScore,
  onOpenAchievements,
  onClose,
}: {
  playerLevel: number;
  highestLevel: number;
  totalPillars: number;
  totalLifelinesUsed: number;
  lifelinesToReachLevel: number;
  bestScore: number;
  onOpenAchievements: () => void;
  onClose: () => void;
}) {
  const rankTitle = rankTitleForLevel(playerLevel);
  const into = pillarsIntoCurrentLevel(totalPillars);
  const span = pillarsSpanForCurrentLevel(totalPillars);
  const remaining = pillarsRemainingToNextLevel(totalPillars);
  const pct = Math.min(100, Math.round((into / Math.max(1, span)) * 100));
  const shownLifelines =
    playerLevel > 1 ? lifelinesToReachLevel : totalLifelinesUsed;

  return (
    <div
      className="absolute inset-0 z-40 bg-[#15325B]/45 backdrop-blur-[2px] flex items-center justify-center p-4"
      onClick={onClose}
    >
      <div
        className="animate-modal-in w-full max-w-[390px] max-h-[88dvh] flex flex-col p-4 sm:p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)]"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-center justify-between gap-3 shrink-0">
          <div className="flex items-center gap-3 min-w-0">
            <div className="w-12 h-12 rounded-2xl bg-gradient-to-b from-[#1E3A8A] to-[#0F172A] border-2 border-[#F59E0B] shadow-[0_4px_12px_rgba(15,39,68,0.28)] flex flex-col items-center justify-center shrink-0">
              <span className="text-[8.5px] font-black tracking-wider text-[#FDE047] leading-none">
                LV
              </span>
              <span className="text-lg font-black text-white leading-none tabular-nums mt-0.5">
                {playerLevel}
              </span>
            </div>
            <div className="min-w-0">
              <p className="text-[10px] font-extrabold tracking-widest text-[#0284C7] uppercase">
                Level Progression
              </p>
              <h2 className="text-lg font-black text-[#15325B] truncate">
                {rankTitle}
              </h2>
              <p className="text-[11px] font-bold text-[#64748B] truncate tabular-nums">
                {remaining} more pillars to reach LV {playerLevel + 1}
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="px-3 py-2 min-h-[38px] rounded-xl bg-[#F1F5F9] text-[#15325B] text-xs font-extrabold hover:bg-[#E2E8F0] cursor-pointer shrink-0 whitespace-nowrap"
          >
            Close
          </button>
        </div>

        {/* XP / Pillar Progress Bar */}
        <div className="mt-3.5 p-3 rounded-2xl bg-[#F0F9FF] border border-[#38BDF8]/40">
          <div className="flex items-center justify-between text-[11px] font-black text-[#0369A1] tabular-nums">
            <span>
              LV {playerLevel} → LV {playerLevel + 1}
            </span>
            <span>
              {into} / {span} Pillars ({pct}%)
            </span>
          </div>
          <div className="mt-2 h-2.5 w-full rounded-full bg-white border border-[#BAE6FD] overflow-hidden">
            <div
              className="h-full rounded-full bg-gradient-to-r from-[#38BDF8] to-[#0284C7] transition-all duration-300"
              style={{ width: `${pct}%` }}
            />
          </div>
          <p className="mt-1.5 text-[10.5px] font-bold text-[#475569]">
            Clearing sky pillars in any flight mode advances your Player Level,
            boosts flight speed, and increases rare Diamond drop intensity.
          </p>
        </div>

        {/* Key Career Stats */}
        <div className="mt-3 grid grid-cols-2 gap-2">
          <div className="p-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
            <div className="text-[10px] font-extrabold text-[#64748B] uppercase">
              Total Pillars
            </div>
            <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
              {totalPillars.toLocaleString()}
            </div>
          </div>
          <div className="p-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
            <div className="text-[10px] font-extrabold text-[#64748B] uppercase">
              Highest Level
            </div>
            <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
              LV {Math.max(playerLevel, highestLevel)}
            </div>
          </div>
          <div className="p-2.5 rounded-xl bg-[#FFF1F2] border border-[#F43F5E]/25">
            <div className="text-[10px] font-extrabold text-[#BE123C] uppercase">
              Lifelines to LV {playerLevel}
            </div>
            <div className="mt-0.5 inline-flex items-center gap-1.5 text-base font-black text-[#9F1239] tabular-nums">
              <HeartIcon size={14} filled />
              <span>{shownLifelines}</span>
            </div>
          </div>
          <div className="p-2.5 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10">
            <div className="text-[10px] font-extrabold text-[#64748B] uppercase">
              Best Run Score
            </div>
            <div className="mt-0.5 text-base font-black text-[#15325B] tabular-nums">
              {bestScore.toLocaleString()}
            </div>
          </div>
        </div>

        <div className="mt-3.5 flex gap-2">
          <button
            type="button"
            onClick={() => {
              onClose();
              onOpenAchievements();
            }}
            className="flex-1 min-h-[42px] px-3 py-2 rounded-xl bg-[#E0F2FE] border border-[#38BDF8] text-[#0369A1] text-xs font-black hover:bg-[#BAE6FD]/60 cursor-pointer whitespace-nowrap"
          >
            View Career Achievements →
          </button>
        </div>
      </div>
    </div>
  );
}

export function CoinRewardsModal({
  goldenCoins,
  bestScore,
  onOpenRankLadder,
  onClose,
}: {
  goldenCoins: number;
  bestScore: number;
  onOpenRankLadder: () => void;
  onClose: () => void;
}) {
  const current = getRankBadgeFromGoldenCoins(goldenCoins);
  const cat = RANK_CATEGORIES[current.category];
  const next = getNextRankBadge(current);
  const pct = getRankProgressPct(goldenCoins);

  return (
    <div
      className="absolute inset-0 z-40 bg-[#15325B]/45 backdrop-blur-[2px] flex items-center justify-center p-4"
      onClick={onClose}
    >
      <div
        className="animate-modal-in w-full max-w-[390px] max-h-[88dvh] flex flex-col p-4 sm:p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)]"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-center justify-between gap-3 shrink-0">
          <div className="flex items-center gap-3 min-w-0">
            <div className="w-12 h-12 rounded-2xl bg-gradient-to-b from-[#FEF3C7] to-[#FDE68A] border-2 border-[#F59E0B] shadow-[0_4px_12px_rgba(245,158,11,0.28)] flex items-center justify-center shrink-0">
              <CoinIcon size={28} />
            </div>
            <div className="min-w-0">
              <p className="text-[10px] font-extrabold tracking-widest text-[#D97706] uppercase">
                Golden Coins & Rank Power
              </p>
              <h2 className="text-lg font-black text-[#15325B] truncate tabular-nums">
                {goldenCoins.toLocaleString()} Golden Coins
              </h2>
              <p className="text-[11px] font-bold text-[#64748B] truncate tabular-nums">
                {next
                  ? `${next.requiredGoldenCoins - goldenCoins} more for ${next.label}`
                  : 'Maximum Grandmaster tier unlocked!'}
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="px-3 py-2 min-h-[38px] rounded-xl bg-[#F1F5F9] text-[#15325B] text-xs font-extrabold hover:bg-[#E2E8F0] cursor-pointer shrink-0 whitespace-nowrap"
          >
            Close
          </button>
        </div>

        {/* Current Rank Unlock Bar */}
        <div
          style={{
            backgroundColor: cat.badgeBgColor,
            borderColor: `${cat.primaryColor}80`,
          }}
          className="mt-3.5 p-3 rounded-2xl border"
        >
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2 min-w-0">
              <RankBadgeIcon badge={current} size={28} />
              <div className="min-w-0">
                <div
                  style={{ color: cat.darkColor }}
                  className="text-xs font-black truncate"
                >
                  Current Rank: {current.label}
                </div>
                <div className="text-[10px] font-bold text-[#475569] truncate">
                  {getRankDifficultySummary(current)}
                </div>
              </div>
            </div>
            <span className="text-[11px] font-black text-[#92400E] tabular-nums shrink-0">
              {pct}%
            </span>
          </div>
          <div className="mt-2 h-2 w-full rounded-full bg-white overflow-hidden">
            <div
              className="h-full rounded-full transition-all duration-300"
              style={{
                width: `${pct}%`,
                backgroundColor: cat.primaryColor,
              }}
            />
          </div>
        </div>

        {/* How Golden Coins are earned */}
        <div className="mt-3 space-y-1.5 text-xs">
          <div className="px-3 py-2 rounded-xl bg-[#FFFBEB] border border-[#F59E0B]/40 flex items-start gap-2">
            <CoinIcon size={15} className="mt-0.5 shrink-0" />
            <div>
              <div className="font-black text-[#92400E]">
                Flight Path Pickups
              </div>
              <p className="text-[10.5px] font-bold text-[#78350F]">
                Golden Coins spawn every 2 pillars in Coin Run, Speed Up &amp;
                Daily Challenge, and every 8 pillars in Classic.
              </p>
            </div>
          </div>
          <div className="px-3 py-2 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/10 flex items-center justify-between gap-2">
            <div>
              <div className="font-black text-[#15325B]">
                7-Tier Automatic Promotion
              </div>
              <p className="text-[10.5px] font-bold text-[#64748B]">
                Bronze → Silver → Gold → Platinum → Diamond → Heroic →
                Grandmaster
              </p>
            </div>
            <span className="px-2 py-1 rounded-lg bg-[#FEF3C7] text-[#92400E] text-[10.5px] font-black tabular-nums shrink-0">
              Best {bestScore}
            </span>
          </div>
        </div>

        <div className="mt-3.5 flex gap-2">
          <button
            type="button"
            onClick={() => {
              onClose();
              onOpenRankLadder();
            }}
            className="flex-1 min-h-[42px] px-3 py-2 rounded-xl bg-gradient-to-b from-[#F59E0B] to-[#D97706] border-b-[3px] border-[#92400E] text-white text-xs font-black hover:brightness-105 cursor-pointer whitespace-nowrap"
          >
            Inspect 7-Tier Rank Progression →
          </button>
        </div>
      </div>
    </div>
  );
}
