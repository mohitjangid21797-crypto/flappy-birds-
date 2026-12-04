import { useId } from 'react';
import { getMedalDisplayName, MedalTier } from '../game/types';

export interface RankMedalIconProps {
  tier: MedalTier;
  size?: number;
  className?: string;
}

/**
 * Visually distinct leaderboard rank medals:
 * - Platinum (1st): Luminous white-silver platinum medallion with icy cyan crown star
 * - Diamond (2nd): Faceted blue-sapphire gem set inside a cobalt-azure medallion
 * - Gold (3rd): Warm golden metallic medallion with crimson ribbon & radiant star
 * - Silver (4th): Brushed cool metallic silver medallion with steel-blue ribbon
 * - Bronze (5th): Burnished copper-bronze metallic medallion with warm umber ribbon
 * - No Medal (6th+): Muted unranked ring
 */
export function RankMedalIcon({
  tier,
  size = 32,
  className = '',
}: RankMedalIconProps) {
  const uid = useId().replace(/:/g, '');
  const medalName = getMedalDisplayName(tier);

  if (tier === 'NONE') {
    return (
      <svg
        width={size}
        height={size}
        viewBox="0 0 36 36"
        fill="none"
        role="img"
        aria-label={medalName}
        className={`inline-block shrink-0 ${className}`}
      >
        <circle
          cx="18"
          cy="19"
          r="11.5"
          fill="#F1F5F9"
          stroke="#CBD5E1"
          strokeWidth="1.6"
          strokeDasharray="3 2.5"
        />
        <path
          d="M13.5 19H22.5"
          stroke="#94A3B8"
          strokeWidth="2.2"
          strokeLinecap="round"
        />
      </svg>
    );
  }

  const palette =
    tier === 'PLATINUM'
      ? {
          ribbonL: '#0F172A',
          ribbonR: '#1E293B',
          ribbonStripe: '#38BDF8',
          rimHi: '#FFFFFF',
          rimMid: '#CBD5E1',
          rimLo: '#64748B',
          faceHi: '#FFFFFF',
          faceMid: '#E2E8F0',
          faceLo: '#94A3B8',
          innerRing: '#38BDF8',
          stroke: '#334155',
        }
      : tier === 'DIAMOND'
        ? {
            ribbonL: '#1E3A8A',
            ribbonR: '#1D4ED8',
            ribbonStripe: '#7DD3FC',
            rimHi: '#E0F2FE',
            rimMid: '#38BDF8',
            rimLo: '#0369A1',
            faceHi: '#E0F2FE',
            faceMid: '#0EA5E9',
            faceLo: '#075985',
            innerRing: '#BAE6FD',
            stroke: '#0C4A6E',
          }
        : tier === 'GOLD'
          ? {
              ribbonL: '#B91C1C',
              ribbonR: '#991B1B',
              ribbonStripe: '#FDE68A',
              rimHi: '#FEF3C7',
              rimMid: '#F59E0B',
              rimLo: '#B45309',
              faceHi: '#FEF9C3',
              faceMid: '#FBBF24',
              faceLo: '#D97706',
              innerRing: '#FFFBEB',
              stroke: '#78350F',
            }
          : tier === 'SILVER'
            ? {
                ribbonL: '#334155',
                ribbonR: '#1E293B',
                ribbonStripe: '#E2E8F0',
                rimHi: '#FFFFFF',
                rimMid: '#CBD5E1',
                rimLo: '#64748B',
                faceHi: '#F8FAFC',
                faceMid: '#CBD5E1',
                faceLo: '#94A3B8',
                innerRing: '#F1F5F9',
                stroke: '#475569',
              }
            : {
                ribbonL: '#7C2D12',
                ribbonR: '#9A3412',
                ribbonStripe: '#FED7AA',
                rimHi: '#FFEDD5',
                rimMid: '#EA9B56',
                rimLo: '#9A3412',
                faceHi: '#FED7AA',
                faceMid: '#CD7F32',
                faceLo: '#9A3412',
                innerRing: '#FFEDD5',
                stroke: '#7C2D12',
              };

  const rimGrad = `medal-rim-${uid}`;
  const faceGrad = `medal-face-${uid}`;

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 36 36"
      fill="none"
      role="img"
      aria-label={`${medalName} Medal`}
      className={`inline-block shrink-0 drop-shadow-[0_2px_4px_rgba(15,39,68,0.2)] ${className}`}
    >
      <defs>
        <linearGradient id={rimGrad} x1="6" y1="8" x2="30" y2="33" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor={palette.rimHi} />
          <stop offset="50%" stopColor={palette.rimMid} />
          <stop offset="100%" stopColor={palette.rimLo} />
        </linearGradient>
        <linearGradient id={faceGrad} x1="9" y1="10" x2="27" y2="30" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor={palette.faceHi} />
          <stop offset="55%" stopColor={palette.faceMid} />
          <stop offset="100%" stopColor={palette.faceLo} />
        </linearGradient>
      </defs>

      {/* Top V-Ribbon */}
      <polygon points="10,2 16,2 18,10 13,10" fill={palette.ribbonL} />
      <polygon points="20,2 26,2 23,10 18,10" fill={palette.ribbonR} />
      <polygon points="12.5,2 14.3,2 16.3,10 14.8,10" fill={palette.ribbonStripe} fillOpacity="0.85" />
      <polygon points="21.7,2 23.5,2 21.2,10 19.7,10" fill={palette.ribbonStripe} fillOpacity="0.85" />

      {/* Ribbon Clasp */}
      <rect
        x="14.5"
        y="7.8"
        width="7"
        height="2.8"
        rx="1"
        fill={`url(#${rimGrad})`}
        stroke={palette.stroke}
        strokeWidth="0.9"
      />

      {/* Outer Metallic Bezel */}
      <circle
        cx="18"
        cy="21"
        r="12"
        fill={`url(#${rimGrad})`}
        stroke={palette.stroke}
        strokeWidth="1.4"
      />

      {/* Inner Medallion Face */}
      <circle
        cx="18"
        cy="21"
        r="9.2"
        fill={`url(#${faceGrad})`}
        stroke={palette.innerRing}
        strokeOpacity="0.75"
        strokeWidth="0.9"
      />

      {/* Tier-Specific Centerpiece */}
      {tier === 'PLATINUM' && (
        <>
          {/* 8-point platinum star + mini top crown */}
          <path
            d="M14 14.3 L15.2 12 L18 13.7 L20.8 12 L22 14.3 Z"
            fill="#0284C7"
            stroke="#0F172A"
            strokeWidth="0.7"
            strokeLinejoin="round"
          />
          <path
            d="M18 15.2 L19.4 18.8 L23.2 19 L20.3 21.4 L21.3 25.1 L18 23.1 L14.7 25.1 L15.7 21.4 L12.8 19 L16.6 18.8 Z"
            fill="#FFFFFF"
            stroke="#0284C7"
            strokeWidth="1"
            strokeLinejoin="round"
          />
        </>
      )}

      {tier === 'DIAMOND' && (
        <>
          {/* Faceted blue crystal diamond inside the medallion */}
          <polygon
            points="14,16 22,16 25,19.8 18,27.2 11,19.8"
            fill="#E0F2FE"
            stroke="#0C4A6E"
            strokeWidth="1"
            strokeLinejoin="round"
          />
          <polygon points="14,16 22,16 20.2,19.8 15.8,19.8" fill="#FFFFFF" />
          <polygon points="11,19.8 15.8,19.8 18,27.2" fill="#38BDF8" />
          <polygon points="15.8,19.8 20.2,19.8 18,27.2" fill="#0284C7" />
          <polygon points="20.2,19.8 25,19.8 18,27.2" fill="#0369A1" />
        </>
      )}

      {tier === 'GOLD' && (
        <path
          d="M18 14.5 L19.7 18.2 L23.8 18.7 L20.8 21.5 L21.6 25.6 L18 23.6 L14.4 25.6 L15.2 21.5 L12.2 18.7 L16.3 18.2 Z"
          fill="#FFFBEB"
          stroke="#92400E"
          strokeWidth="1"
          strokeLinejoin="round"
        />
      )}

      {tier === 'SILVER' && (
        <path
          d="M18 15.1 L22.2 17 L21.4 22.3 L18 25.7 L14.6 22.3 L13.8 17 Z"
          fill="#FFFFFF"
          stroke="#475569"
          strokeWidth="1.1"
          strokeLinejoin="round"
        />
      )}

      {tier === 'BRONZE' && (
        <path
          d="M18 15.2 L19.4 18.6 L23.1 19 L20.3 21.5 L21.1 25.1 L18 23.3 L14.9 25.1 L15.7 21.5 L12.9 19 L16.6 18.6 Z"
          fill="#FFEDD5"
          stroke="#7C2D12"
          strokeWidth="1"
          strokeLinejoin="round"
        />
      )}

      {/* Subtle diagonal specular sheen */}
      <path
        d="M10.5 16.5 A8.5 8.5 0 0 1 20.5 12.2"
        stroke="#FFFFFF"
        strokeOpacity="0.7"
        strokeWidth="1.3"
        strokeLinecap="round"
      />
    </svg>
  );
}
