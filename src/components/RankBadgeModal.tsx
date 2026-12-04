import { useEffect, useId, useState } from 'react';
import {
  getNextRankBadge,
  getRankBadgeFromGoldenCoins,
  getRankDifficultySummary,
  getRankProgressPct,
  RANK_BADGES,
  RANK_CATEGORIES,
  RankBadge,
  rankTitleForLevel,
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
  const showGrandWings =
    badge.category === 'heroic' || badge.category === 'grandmaster';
  const showCrown =
    badge.category === 'heroic' || badge.category === 'grandmaster';

  const gradId = `rank-grad-${uid}`;
  const clipId = `rank-clip-${uid}`;
  const sweepX = -8 + shineProgress * 56;

  // Reverse star points around center (20, 20) for 3D back-face during spin
  const backStarPoints = Array.from({ length: 8 }, (_, i) => {
    const r = i % 2 === 0 ? 6.8 : 2.9;
    const a = -Math.PI / 2 + i * (Math.PI / 4);
    return `${(20 + Math.cos(a) * r).toFixed(2)},${(20 + Math.sin(a) * r).toFixed(2)}`;
  }).join(' ');

  const renderCoreEmblem = () => {
    if (backFace) {
      return <polygon points={backStarPoints} fill={hi} fillOpacity="0.92" />;
    }
    switch (badge.category) {
      case 'bronze':
        return (
          <g fill="none" stroke="#FFFFFF" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round">
            <polyline points="15.5,20.5 20,16 24.5,20.5" />
            <polyline points="16.5,24.5 20,21 23.5,24.5" opacity="0.82" />
          </g>
        );
      case 'silver':
        return (
          <g>
            <polygon
              points="20,13.5 25,19.5 20,25.5 15,19.5"
              fill="#FFFFFF"
              fillOpacity="0.92"
              stroke={dark}
              strokeWidth="0.9"
            />
            <polygon points="20,16 22.8,19.5 20,23 17.2,19.5" fill={primary} />
          </g>
        );
      case 'gold':
        return (
          <polygon
            points="20,12.5 22,17.2 27,17.5 23.2,20.8 24.4,25.8 20,23 15.6,25.8 16.8,20.8 13,17.5 18,17.2"
            fill="#FFFFFF"
            stroke={dark}
            strokeWidth="0.9"
            strokeLinejoin="round"
          />
        );
      case 'platinum':
        return (
          <g>
            <polygon
              points="20,12.5 26,16.5 26,22.5 20,26.5 14,22.5 14,16.5"
              fill="#FFFFFF"
              fillOpacity="0.92"
              stroke={dark}
              strokeWidth="0.9"
            />
            <polygon
              points="20,15 23.5,19.5 20,24 16.5,19.5"
              fill="#0EA5E9"
              fillOpacity="0.72"
            />
          </g>
        );
      case 'diamond':
        return (
          <g>
            <polygon
              points="16.5,14 23.5,14 26.5,18.5 20,26.5 13.5,18.5"
              fill="#FFFFFF"
              stroke={dark}
              strokeWidth="0.9"
              strokeLinejoin="round"
            />
            <polygon
              points="16.5,14 23.5,14 21.5,18.5 18.5,18.5"
              fill={hi}
            />
            <line
              x1="13.5"
              y1="18.5"
              x2="26.5"
              y2="18.5"
              stroke={primary}
              strokeWidth="1"
            />
          </g>
        );
      case 'heroic':
        return (
          <g>
            <polygon
              points="20,12 22.3,16.8 27.5,17.3 23.6,20.9 24.8,26 20,23.2 15.2,26 16.4,20.9 12.5,17.3 17.7,16.8"
              fill={hi}
              stroke={dark}
              strokeWidth="0.9"
              strokeLinejoin="round"
            />
            <circle cx="20" cy="19.5" r="2.2" fill="#FFFFFF" />
          </g>
        );
      case 'grandmaster':
        return (
          <g>
            <polygon
              points="14.5,24 14.5,16.5 17.5,19 20,14 22.5,19 25.5,16.5 25.5,24"
              fill={hi}
              stroke={dark}
              strokeWidth="0.9"
              strokeLinejoin="round"
            />
            <circle cx="20" cy="21" r="2" fill="#FFFFFF" />
          </g>
        );
    }
  };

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
            points={showGrandWings ? '10,14 1.5,10.5 4.5,18.5 10,23.5' : '10,16 3,13 6,21 10,23'}
            fill={primary}
            stroke={dark}
            strokeWidth="1"
            strokeLinejoin="round"
          />
          <polygon
            points={showGrandWings ? '30,14 38.5,10.5 35.5,18.5 30,23.5' : '30,16 37,13 34,21 30,23'}
            fill={primary}
            stroke={dark}
            strokeWidth="1"
            strokeLinejoin="round"
          />
        </>
      )}

      {showCrown && (
        <polygon
          points="13.5,9 15.5,3.5 20,6.5 24.5,3.5 26.5,9"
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

      {renderCoreEmblem()}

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
              {prevBadge.label} → {badge.label}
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

export function LevelUp3DShowcase({
  level,
  prevLevel,
  durationMs = 2200,
}: {
  level: number;
  prevLevel?: number | null;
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
  }, [level, durationMs]);

  const p = Math.max(0, Math.min(1, progress));
  const fadeIn = Math.min(1, p / 0.12);
  const fadeOut = p > 0.85 ? Math.max(0, (1 - p) / 0.15) : 1;
  const opacity = fadeIn * fadeOut;

  // Dramatic 3D tilt & double-flip entrance settling into poised depth perspective
  const spinPhase = Math.min(1, p / 0.45);
  const easedSpin = 1 - Math.pow(1 - spinPhase, 3);
  const idleYaw = spinPhase >= 1 ? Math.sin((p - 0.45) * 11) * 0.16 : 0;
  const rotY = easedSpin * Math.PI * 2 + idleYaw;
  const rotX = -0.1 + (1 - spinPhase) * Math.sin(spinPhase * Math.PI * 2) * 0.22;

  let popScale = 1.0;
  if (p < 0.24) {
    popScale = 0.3 + 0.94 * easeOutBack(p / 0.24);
  } else if (p < 0.38) {
    popScale = 1.24 - 0.22 * ((p - 0.24) / 0.14);
  } else {
    popScale = 1.02 + 0.03 * Math.sin((p - 0.38) * 10);
  }

  const bannerT = Math.max(0, Math.min(1, (p - 0.12) / 0.24));
  const bannerEase = 1 - Math.pow(1 - bannerT, 3);
  const bannerSlide = (1 - bannerEase) * 20;
  const pulse = 1 + 0.1 * Math.sin(p * Math.PI * 6);
  const baseRot = p * Math.PI * 1.2;
  const cx = 110;
  const cy = 70;
  const shineProgress = p >= 0.4 && p <= 0.78 ? (p - 0.4) / 0.38 : -1;
  const title = rankTitleForLevel(level);

  const renderShockwave = (start: number, end: number, ringColor: string) => {
    if (p < start || p > end) return null;
    const t = Math.max(0, Math.min(1, (p - start) / (end - start)));
    const r = 24 + t * 82;
    const alpha = (1 - t) * 0.88;
    return (
      <circle
        cx={cx}
        cy={cy}
        r={r}
        fill="none"
        stroke={ringColor}
        strokeOpacity={alpha}
        strokeWidth={3.6 * (1 - t * 0.6)}
      />
    );
  };

  return (
    <div
      style={{ opacity }}
      className="pointer-events-none flex flex-col items-center w-[310px] max-w-full"
    >
      <div className="relative w-[220px] h-[140px] flex items-center justify-center">
        <svg
          width="220"
          height="140"
          viewBox="0 0 220 140"
          className="absolute inset-0 overflow-visible"
          aria-hidden="true"
        >
          <defs>
            <radialGradient id={`lv-aura-${auraUid}`} cx="50%" cy="50%" r="50%">
              <stop offset="0%" stopColor="#FEF08A" stopOpacity="0.68" />
              <stop offset="50%" stopColor="#F59E0B" stopOpacity="0.34" />
              <stop offset="100%" stopColor="#0EA5E9" stopOpacity="0" />
            </radialGradient>
          </defs>

          <circle cx={cx} cy={cy} r={60 * pulse} fill={`url(#lv-aura-${auraUid})`} />

          {Array.from({ length: 14 }, (_, i) => {
            const a = baseRot + (i * Math.PI * 2) / 14;
            const len = i % 2 === 0 ? 86 : 64;
            const x1 = (cx + Math.cos(a - 0.065) * len).toFixed(2);
            const y1 = (cy + Math.sin(a - 0.065) * len).toFixed(2);
            const x2 = (cx + Math.cos(a + 0.065) * len).toFixed(2);
            const y2 = (cy + Math.sin(a + 0.065) * len).toFixed(2);
            return (
              <polygon
                key={i}
                points={`${cx},${cy} ${x1},${y1} ${x2},${y2}`}
                fill={i % 2 === 0 ? '#FEF08A' : '#38BDF8'}
                fillOpacity={i % 2 === 0 ? 0.34 : 0.22}
              />
            );
          })}

          {renderShockwave(0.03, 0.42, '#FEF08A')}
          {renderShockwave(0.12, 0.52, '#38BDF8')}
          {renderShockwave(0.22, 0.62, '#FFFFFF')}

          {Array.from({ length: 10 }, (_, s) => {
            const ang = p * Math.PI * 3.2 + s * (Math.PI / 5);
            const ox = cx + Math.cos(ang) * 70;
            const oy = cy + Math.sin(ang) * 28;
            const sz =
              (s % 2 === 0 ? 4.8 : 3.2) *
              (0.65 + 0.35 * Math.sin(p * Math.PI * 9 + s));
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
                fill={s % 2 === 0 ? '#FFFFFF' : '#FDE047'}
              />
            );
          })}
        </svg>

        <div
          style={{
            transform: `perspective(720px) scale(${popScale.toFixed(3)}) rotateX(${rotX.toFixed(3)}rad) rotateY(${rotY.toFixed(3)}rad)`,
            transformStyle: 'preserve-3d',
          }}
          className="relative z-10 flex items-center justify-center"
        >
          <div className="relative w-[108px] h-[108px] flex items-center justify-center">
            <svg width="108" height="108" viewBox="0 0 100 100" aria-hidden="true">
              <defs>
                <linearGradient id={`lv-body-${auraUid}`} x1="0%" y1="0%" x2="100%" y2="100%">
                  <stop offset="0%" stopColor="#FEF08A" />
                  <stop offset="48%" stopColor="#F59E0B" />
                  <stop offset="100%" stopColor="#B45309" />
                </linearGradient>
                <linearGradient id={`lv-core-${auraUid}`} x1="0%" y1="0%" x2="0%" y2="100%">
                  <stop offset="0%" stopColor="#1E3A8A" />
                  <stop offset="100%" stopColor="#0F172A" />
                </linearGradient>
                <clipPath id={`lv-clip-${auraUid}`}>
                  <polygon points="50,6 84,22 92,58 70,90 30,90 8,58 16,22" />
                </clipPath>
              </defs>
              {/* Extruded 3D depth rim */}
              <polygon
                points="50,11 84,27 92,63 70,95 30,95 8,63 16,27"
                fill="#78350F"
              />
              {/* Metallic golden chassis */}
              <polygon
                points="50,6 84,22 92,58 70,90 30,90 8,58 16,22"
                fill={`url(#lv-body-${auraUid})`}
                stroke="#78350F"
                strokeWidth="2.4"
                strokeLinejoin="round"
              />
              {/* Dark recessed numeral well */}
              <polygon
                points="50,15 76,28 82,56 65,81 35,81 18,56 24,28"
                fill={`url(#lv-core-${auraUid})`}
                stroke="#FDE68A"
                strokeWidth="1.6"
                strokeLinejoin="round"
              />
              <text
                x="50"
                y="34"
                textAnchor="middle"
                fill="#FDE047"
                fontSize="10"
                fontWeight="900"
                letterSpacing="1.6"
                fontFamily="system-ui, -apple-system, sans-serif"
              >
                LEVEL
              </text>
              <text
                x="50"
                y="65"
                textAnchor="middle"
                fill="#FFFFFF"
                fontSize={level >= 10 ? '28' : '33'}
                fontWeight="900"
                fontFamily="system-ui, -apple-system, sans-serif"
              >
                {level}
              </text>
              {shineProgress >= 0 && shineProgress <= 1 && (
                <polygon
                  clipPath={`url(#lv-clip-${auraUid})`}
                  points={`${-20 + shineProgress * 140},0 ${-4 + shineProgress * 140},0 ${-28 + shineProgress * 140},100 ${-44 + shineProgress * 140},100`}
                  fill="rgba(255,255,255,0.52)"
                />
              )}
            </svg>
          </div>
        </div>
      </div>

      <div
        style={{
          opacity: bannerT,
          transform: `translateY(${bannerSlide.toFixed(1)}px)`,
          boxShadow: '0 8px 26px rgba(245, 158, 11, 0.45)',
        }}
        className="px-5 py-2.5 rounded-[16px] border-2 border-[#FEF08A] bg-gradient-to-br from-[#0F172A]/95 via-[#1E293B]/95 to-[#78350F]/95 text-center w-auto max-w-full"
      >
        <div className="flex items-center justify-center gap-1.5 flex-wrap">
          <span className="text-[10.5px] font-black tracking-[0.16em] text-[#FEF08A] uppercase">
            ▲ LEVEL UP! ▲
          </span>
          {prevLevel != null && (
            <span className="px-1.5 py-0.5 rounded bg-white/15 text-white text-[9.5px] font-extrabold tabular-nums">
              LV {prevLevel} → LV {level}
            </span>
          )}
        </div>
        <div className="mt-0.5 text-white text-[18px] font-black tracking-wide leading-tight uppercase">
          Level {level} · {title}
        </div>
        <div className="text-[10px] font-bold text-[#BAE6FD]">
          Flight speed & Diamond rarity increased
        </div>
      </div>
    </div>
  );
}

export function RankProgressCardButton({
  badge,
  goldenCoins,
  earnedRun = 0,
  onClick,
}: {
  badge: RankBadge;
  goldenCoins: number;
  earnedRun?: number;
  onClick: () => void;
}) {
  const cat = RANK_CATEGORIES[badge.category];
  const nextBadge = getNextRankBadge(badge);
  const pct = getRankProgressPct(goldenCoins);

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
                ? `${goldenCoins} Coins (+${earnedRun})`
                : `${goldenCoins} Coins`}
            </span>
          </div>
          <p className="mt-0.5 text-[10px] font-bold text-[#475569] truncate tabular-nums">
            {nextBadge
              ? `${nextBadge.requiredGoldenCoins - goldenCoins} Coins to ${nextBadge.label} · ${getRankDifficultySummary(badge)}`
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
  goldenCoins,
  onClose,
}: {
  goldenCoins: number;
  onClose: () => void;
}) {
  const current = getRankBadgeFromGoldenCoins(goldenCoins);
  const cat = RANK_CATEGORIES[current.category];
  const nextBadge = getNextRankBadge(current);
  const progressPct = getRankProgressPct(goldenCoins);

  return (
    <div className="absolute inset-0 z-40 bg-[#15325B]/45 backdrop-blur-[2px] flex items-center justify-center p-4">
      <div className="w-full max-w-[390px] max-h-[88dvh] flex flex-col p-4 sm:p-5 rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)]">
        <div className="flex items-center justify-between gap-2.5 shrink-0">
          <div className="flex items-center gap-2.5 min-w-0">
            <RankBadgeIcon badge={current} size={40} />
            <div className="min-w-0">
              <p className="text-[10px] font-extrabold tracking-widest text-[#F59E0B] uppercase">
                7-Tier Rank Progression
              </p>
              <h2 className="text-lg font-black text-[#15325B] truncate">
                {current.label} · {goldenCoins} Coins
              </h2>
              <p className="text-[11px] font-bold text-[#64748B] truncate tabular-nums">
                {nextBadge
                  ? `${nextBadge.requiredGoldenCoins - goldenCoins} Golden Coins needed for ${nextBadge.label}`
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
          Collect Golden Coins along flight paths (every 2 pillars in Coin Run,
          Speed Up & Daily Challenge, and every 8 pillars in Classic) to advance
          automatically through all 7 ranks.
        </div>

        <div className="mt-3 overflow-y-auto space-y-1.5 pr-0.5 flex-1">
          {RANK_BADGES.map((b) => {
            const bCat = RANK_CATEGORIES[b.category];
            const isCurrent = b.index === current.index;
            const unlocked = goldenCoins >= b.requiredGoldenCoins;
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
                  {b.requiredGoldenCoins} Coins
                </span>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
