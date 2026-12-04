import { useEffect, useId, useState } from 'react';
import {
  getNextRankBadge,
  getRankDifficultySummary,
  getRankProgressPct,
  RANK_BADGES,
  RANK_CATEGORIES,
  RankBadge,
} from '../game/types';

export function RankBadgeIcon({
  badge,
  locked = false,
  size = 28,
  backFace = false,
  shineProgress = -1,
}: {
  badge: RankBadge;
  locked?: boolean;
  size?: number;
  backFace?: boolean;
  shineProgress?: number;
}) {
  const uid = useId().replace(/:/g, '');
  const cat = RANK_CATEGORIES[badge.category];
  const primary = locked ? '#94A3B8' : cat.primaryColor;
  const dark = locked ? '#475569' : cat.darkColor;
  const hi = locked ? '#E2E8F0' : cat.highlightColor;
  const showWings =
    badge.category === 'gold' ||
    badge.category === 'platinum' ||
    badge.category === 'diamond' ||
    badge.category === 'heroic' ||
    badge.category === 'grandmaster';
  const showCrown =
    badge.category === 'heroic' || badge.category === 'grandmaster';
  const subLabel =
    badge.category === 'heroic'
      ? '★'
      : badge.category === 'grandmaster'
        ? 'GM'
        : badge.romanSubrank;

  const gradId = `rank-grad-${uid}`;
  const clipId = `rank-clip-${uid}`;
  const sweepX = -8 + shineProgress * 56;

  // Reverse star points around center (20, 20) for 3D back-face during spin
  const backStarPoints = Array.from({ length: 8 }, (_, i) => {
    const r = i % 2 === 0 ? 6.8 : 2.9;
    const a = -Math.PI / 2 + i * (Math.PI / 4);
    return `${(20 + Math.cos(a) * r).toFixed(2)},${(20 + Math.sin(a) * r).toFixed(2)}`;
  }).join(' ');

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 40 40"
      aria-hidden="true"
      className="shrink-0"
    >
      <defs>
        <linearGradient id={gradId} x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" stopColor={backFace ? dark : hi} />
          <stop offset="52%" stopColor={primary} />
          <stop offset="100%" stopColor={backFace ? hi : dark} />
        </linearGradient>
        <clipPath id={clipId}>
          <polygon points="20,6 31,11 29,25 20,34 11,25 9,11" />
        </clipPath>
      </defs>

      {showWings && (
        <>
          <polygon
            points="10,16 3,13 6,21 10,23"
            fill={primary}
            stroke={dark}
            strokeWidth="1"
            strokeLinejoin="round"
          />
          <polygon
            points="30,16 37,13 34,21 30,23"
            fill={primary}
            stroke={dark}
            strokeWidth="1"
            strokeLinejoin="round"
          />
        </>
      )}

      {showCrown && (
        <polygon
          points="14,9 16,4 20,7 24,4 26,9"
          fill={hi}
          stroke={dark}
          strokeWidth="1"
          strokeLinejoin="round"
        />
      )}

      <polygon
        points="20,6 31,11 29,25 20,34 11,25 9,11"
        fill={`url(#${gradId})`}
        stroke={dark}
        strokeWidth="1.8"
        strokeLinejoin="round"
      />
      <polygon
        points="20,9 28,13 26.5,24 20,30.5 13.5,24 12,13"
        fill="none"
        stroke="rgba(255,255,255,0.55)"
        strokeWidth="1"
      />

      {backFace ? (
        <polygon points={backStarPoints} fill={hi} fillOpacity="0.92" />
      ) : (
        <text
          x="20"
          y="22.5"
          textAnchor="middle"
          fill="#FFFFFF"
          stroke="rgba(15,23,42,0.45)"
          strokeWidth="0.6"
          fontSize={subLabel.length > 2 ? '8' : '10'}
          fontWeight="900"
          fontFamily="system-ui, -apple-system, sans-serif"
        >
          {subLabel}
        </text>
      )}

      {shineProgress >= 0 && shineProgress <= 1 && (
        <polygon
          clipPath={`url(#${clipId})`}
          points={`${sweepX - 5},4 ${sweepX + 4},4 ${sweepX - 6},36 ${sweepX - 15},36`}
          fill="rgba(255,255,255,0.62)"
        />
      )}
    </svg>
  );
}

function easeOutBack(t: number): number {
  const c1 = 1.70158;
  const c3 = c1 + 1;
  return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2);
}

export function RankUp3DShowcase({
  badge,
  prevBadge,
  durationMs = 3600,
}: {
  badge: RankBadge;
  prevBadge?: RankBadge | null;
  durationMs?: number;
}) {
  const [progress, setProgress] = useState(0);
  const auraUid = useId().replace(/:/g, '');

  useEffect(() => {
    let rafId = 0;
    const start = performance.now();
    setProgress(0);

    const tick = (now: number) => {
      const p = Math.min(1, Math.max(0, (now - start) / durationMs));
      setProgress(p);
      if (p < 1) {
        rafId = requestAnimationFrame(tick);
      }
    };
    rafId = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(rafId);
  }, [badge.id, durationMs]);

  const cat = RANK_CATEGORIES[badge.category];
  const p = Math.max(0, Math.min(1, progress));
  const fadeIn = Math.min(1, p / 0.1);
  const fadeOut = p > 0.84 ? Math.max(0, (1 - p) / 0.16) : 1;
  const opacity = fadeIn * fadeOut;

  // Free Fire-style 3D double flip decelerating cleanly + idle floating tilt
  const spinPhase = Math.min(1, p / 0.48);
  const easedSpin = 1 - Math.pow(1 - spinPhase, 3);
  const idleYaw = spinPhase >= 1 ? Math.sin((p - 0.48) * 14) * 0.2 : 0;
  const spinY = easedSpin * (Math.PI * 4) + idleYaw;
  const tiltX =
    -0.14 +
    (1 - spinPhase) * Math.sin(spinPhase * Math.PI * 2) * 0.24 +
    (spinPhase >= 1 ? Math.cos((p - 0.48) * 10) * 0.08 : 0);

  let popScale = 1.04;
  if (p < 0.22) {
    popScale = 0.28 + 1.02 * easeOutBack(p / 0.22);
  } else if (p < 0.36) {
    popScale = 1.3 - 0.26 * ((p - 0.22) / 0.14);
  } else if (p > 0.86) {
    popScale = 1.04 - 0.18 * ((p - 0.86) / 0.14);
  } else {
    popScale = 1.04 + 0.03 * Math.sin((p - 0.36) * 12);
  }

  const showBackFace = Math.cos(spinY) < 0;
  const shineProgress = p >= 0.46 && p <= 0.78 ? (p - 0.46) / 0.32 : -1;

  const bannerT = Math.max(0, Math.min(1, (p - 0.14) / 0.22));
  const bannerEase = 1 - Math.pow(1 - bannerT, 3);
  const bannerSlide = (1 - bannerEase) * 18;

  const pulse = 1 + 0.12 * Math.sin(p * Math.PI * 6);
  const baseRot = p * Math.PI * 1.4;
  const cx = 95;
  const cy = 63;

  const renderShockwave = (start: number, end: number, ringColor: string) => {
    if (p < start || p > end) return null;
    const t = Math.max(0, Math.min(1, (p - start) / (end - start)));
    const r = 20 + t * 72;
    const alpha = (1 - t) * 0.85;
    return (
      <circle
        cx={cx}
        cy={cy}
        r={r}
        fill="none"
        stroke={ringColor}
        strokeOpacity={alpha}
        strokeWidth={3.2 * (1 - t * 0.6)}
      />
    );
  };

  return (
    <div
      style={{ opacity }}
      className="pointer-events-none flex flex-col items-center w-[290px] max-w-full"
    >
      <div className="relative w-[190px] h-[126px] flex items-center justify-center">
        <svg
          width="190"
          height="126"
          viewBox="0 0 190 126"
          className="absolute inset-0 overflow-visible"
          aria-hidden="true"
        >
          <defs>
            <radialGradient id={`rank-aura-${auraUid}`} cx="50%" cy="50%" r="50%">
              <stop offset="0%" stopColor={cat.highlightColor} stopOpacity="0.62" />
              <stop offset="55%" stopColor={cat.primaryColor} stopOpacity="0.34" />
              <stop offset="100%" stopColor={cat.primaryColor} stopOpacity="0" />
            </radialGradient>
          </defs>

          <circle
            cx={cx}
            cy={cy}
            r={52 * pulse}
            fill={`url(#rank-aura-${auraUid})`}
          />

          {Array.from({ length: 12 }, (_, i) => {
            const a = baseRot + (i * Math.PI * 2) / 12;
            const len = i % 2 === 0 ? 74 : 56;
            const x1 = (cx + Math.cos(a - 0.07) * len).toFixed(2);
            const y1 = (cy + Math.sin(a - 0.07) * len).toFixed(2);
            const x2 = (cx + Math.cos(a + 0.07) * len).toFixed(2);
            const y2 = (cy + Math.sin(a + 0.07) * len).toFixed(2);
            return (
              <polygon
                key={i}
                points={`${cx},${cy} ${x1},${y1} ${x2},${y2}`}
                fill={i % 2 === 0 ? cat.highlightColor : cat.primaryColor}
                fillOpacity={i % 2 === 0 ? 0.3 : 0.18}
              />
            );
          })}

          {renderShockwave(0.04, 0.44, cat.highlightColor)}
          {renderShockwave(0.14, 0.54, '#FFFFFF')}

          {Array.from({ length: 8 }, (_, s) => {
            const ang = p * Math.PI * 3 + s * (Math.PI / 4);
            const ox = cx + Math.cos(ang) * 62;
            const oy = cy + Math.sin(ang) * 24;
            const sz =
              (s % 2 === 0 ? 4.4 : 3.2) *
              (0.65 + 0.35 * Math.sin(p * Math.PI * 8 + s));
            const pts = [
              `${ox},${oy - sz}`,
              `${ox + sz * 0.35},${oy - sz * 0.35}`,
              `${ox + sz},${oy}`,
              `${ox + sz * 0.35},${oy + sz * 0.35}`,
              `${ox},${oy + sz}`,
              `${ox - sz * 0.35},${oy + sz * 0.35}`,
              `${ox - sz},${oy}`,
              `${ox - sz * 0.35},${oy - sz * 0.35}`,
            ].join(' ');
            return (
              <polygon
                key={s}
                points={pts}
                fill={s % 2 === 0 ? '#FFFFFF' : cat.highlightColor}
              />
            );
          })}
        </svg>

        <div
          style={{
            transform: `perspective(680px) scale(${popScale.toFixed(3)}) rotateX(${tiltX.toFixed(3)}rad) rotateY(${spinY.toFixed(3)}rad)`,
            transformStyle: 'preserve-3d',
          }}
          className="relative z-10 flex items-center justify-center"
        >
          <RankBadgeIcon
            badge={badge}
            size={84}
            backFace={showBackFace}
            shineProgress={shineProgress}
          />
        </div>
      </div>

      <div
        style={{
          opacity: bannerT,
          transform: `translateY(${bannerSlide.toFixed(1)}px)`,
          borderColor: cat.highlightColor,
          background: `linear-gradient(135deg, rgba(15,23,42,0.95) 0%, ${cat.darkColor}F5 100%)`,
          boxShadow: `0 6px 20px ${cat.primaryColor}70`,
        }}
        className="px-4 py-2 rounded-[14px] border-2 text-center w-auto max-w-full"
      >
        <div className="flex items-center justify-center gap-1.5 flex-wrap">
          <span
            style={{ color: cat.highlightColor }}
            className="text-[10px] font-black tracking-[0.14em] uppercase"
          >
            ▲ RANK UP! ▲
          </span>
          {prevBadge && (
            <span className="px-1.5 py-0.5 rounded bg-white/15 text-white text-[9px] font-extrabold whitespace-nowrap">
              {prevBadge.shortLabel} → {badge.shortLabel}
            </span>
          )}
        </div>
        <div className="mt-0.5 text-white text-[18px] font-black tracking-wide leading-tight uppercase">
          {badge.label}
        </div>
        <div className="text-[10px] font-bold text-white/85 tabular-nums">
          {getRankDifficultySummary(badge)}
        </div>
      </div>
    </div>
  );
}

export function RankProgressCardButton({
  badge,
  goldenHearts,
  earnedRun = 0,
  onClick,
}: {
  badge: RankBadge;
  goldenHearts: number;
  earnedRun?: number;
  onClick: () => void;
}) {
  const cat = RANK_CATEGORIES[badge.category];
  const nextBadge = getNextRankBadge(badge);
  const pct = getRankProgressPct(goldenHearts);

  return (
    <button
      type="button"
      onClick={onClick}
      style={{
        backgroundColor: cat.badgeBgColor,
        borderColor: `${cat.primaryColor}8C`,
      }}
      className="w-full px-2.5 py-2 rounded-xl border text-left hover:brightness-[0.99] active:scale-[0.99] transition-transform cursor-pointer"
    >
      <div className="flex items-center gap-2">
        <RankBadgeIcon badge={badge} size={28} />
        <div className="min-w-0 flex-1">
          <div className="flex items-center gap-1.5 flex-wrap">
            <span
              style={{ color: cat.darkColor }}
              className="text-xs font-black leading-tight whitespace-nowrap"
            >
              {badge.label}
            </span>
            <span className="px-1.5 py-0.5 rounded-md bg-[#FEF3C7] border border-[#F59E0B] text-[#92400E] text-[9.5px] font-black tabular-nums whitespace-nowrap">
              {earnedRun > 0
                ? `${goldenHearts} Golden ♥ (+${earnedRun})`
                : `${goldenHearts} Golden ♥`}
            </span>
          </div>
          <p className="mt-0.5 text-[10px] font-bold text-[#475569] truncate tabular-nums">
            {nextBadge
              ? `${nextBadge.requiredGoldenHearts - goldenHearts} Golden ♥ to ${nextBadge.label} · ${getRankDifficultySummary(badge)}`
              : `Peak Tier · ${getRankDifficultySummary(badge)}`}
          </p>
        </div>
        <span
          style={{ color: cat.darkColor }}
          className="text-[11px] font-black shrink-0 whitespace-nowrap"
        >
          Ranks ▸
        </span>
      </div>
      <div className="mt-1.5 h-1.5 w-full rounded-full bg-white overflow-hidden">
        <div
          className="h-full rounded-full transition-all duration-300"
          style={{
            width: `${pct}%`,
            backgroundColor: cat.primaryColor,
          }}
        />
      </div>
    </button>
  );
}

export function RankLadderModal({
  goldenHearts,
  onClose,
}: {
  goldenHearts: number;
  onClose: () => void;
}) {
  const current =
    RANK_BADGES.slice()
      .reverse()
      .find((b) => goldenHearts >= b.requiredGoldenHearts) ?? RANK_BADGES[0];
  const cat = RANK_CATEGORIES[current.category];
  const nextBadge = getNextRankBadge(current);
  const progressPct = getRankProgressPct(goldenHearts);

  return (
    <div className="absolute inset-0 z-40 bg-[#15325B]/45 backdrop-blur-[2px] flex items-center justify-center p-4">
      <div className="w-full max-w-[390px] max-h-[88dvh] flex flex-col p-4 sm:p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)]">
        <div className="flex items-center justify-between gap-2.5 shrink-0">
          <div className="flex items-center gap-2.5 min-w-0">
            <RankBadgeIcon badge={current} size={40} />
            <div className="min-w-0">
              <p className="text-[10px] font-extrabold tracking-widest text-[#F59E0B] uppercase">
                Competitive Rank Ladder
              </p>
              <h2 className="text-lg font-black text-[#15325B] truncate">
                {current.label} · {goldenHearts} Golden ♥
              </h2>
              <p className="text-[11px] font-bold text-[#64748B] truncate tabular-nums">
                {nextBadge
                  ? `${nextBadge.requiredGoldenHearts - goldenHearts} Golden ♥ needed for ${nextBadge.label}`
                  : 'Top Rank Achieved — Grandmaster!'}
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

        <div className="mt-3 h-2 w-full rounded-full bg-[#E2E8F0] overflow-hidden shrink-0">
          <div
            className="h-full rounded-full transition-all duration-300"
            style={{ width: `${progressPct}%`, backgroundColor: cat.primaryColor }}
          />
        </div>

        <div className="mt-2.5 px-3 py-2 rounded-xl bg-[#FFFBEB] border border-[#F59E0B]/45 text-[10.5px] font-bold text-[#92400E] shrink-0">
          Rare Golden Hearts spawn on maps (1 in every 4 heart spawns, every 40
          pillars in Classic) plus at 25-point score milestones. Higher ranks
          tighten pipe gaps and boost speed.
        </div>

        <div className="mt-3 overflow-y-auto space-y-1.5 pr-0.5 flex-1">
          {RANK_BADGES.map((b) => {
            const bCat = RANK_CATEGORIES[b.category];
            const isCurrent = b.index === current.index;
            const unlocked = goldenHearts >= b.requiredGoldenHearts;
            return (
              <div
                key={b.id}
                style={{
                  backgroundColor: isCurrent
                    ? bCat.badgeBgColor
                    : unlocked
                      ? '#F8FAFC'
                      : '#F1F5F9',
                  borderColor: isCurrent ? bCat.primaryColor : 'rgba(30,58,95,0.12)',
                }}
                className={`flex items-center justify-between gap-2 px-2.5 py-2 rounded-xl border ${
                  isCurrent ? 'border-[1.8px]' : ''
                }`}
              >
                <div className="flex items-center gap-2.5 min-w-0">
                  <RankBadgeIcon badge={b} locked={!unlocked} size={30} />
                  <div className="min-w-0">
                    <div className="flex items-center gap-1.5">
                      <span
                        style={{ color: unlocked ? bCat.darkColor : '#64748B' }}
                        className="text-xs font-black truncate"
                      >
                        {b.label}
                      </span>
                      {isCurrent && (
                        <span
                          style={{ backgroundColor: bCat.primaryColor }}
                          className="px-1.5 py-0.5 rounded text-[8.5px] font-black text-white uppercase shrink-0"
                        >
                          Current
                        </span>
                      )}
                    </div>
                    <p className="text-[10px] font-bold text-[#64748B] truncate tabular-nums">
                      {getRankDifficultySummary(b)}
                    </p>
                  </div>
                </div>
                <span
                  className={`px-2 py-1 rounded-lg border text-[10.5px] font-black tabular-nums shrink-0 whitespace-nowrap ${
                    unlocked
                      ? 'bg-[#FEF3C7] border-[#F59E0B] text-[#92400E]'
                      : 'bg-white border-[#CBD5E1] text-[#64748B]'
                  }`}
                >
                  {b.requiredGoldenHearts} ♥
                </span>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
