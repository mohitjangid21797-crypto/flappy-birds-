import { useId } from 'react';

export interface CoinIconProps {
  size?: number;
  className?: string;
}

/**
 * Metallic 3D Golden Coin icon with beveled rim, center star emblem,
 * and specular highlight matching the in-game 3D collectible coin.
 */
export function CoinIcon({ size = 15, className = '' }: CoinIconProps) {
  const uid = useId().replace(/:/g, '');
  const rimGrad = `coin-rim-${uid}`;
  const faceGrad = `coin-face-${uid}`;

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 32 32"
      fill="none"
      aria-hidden="true"
      className={`inline-block shrink-0 align-middle drop-shadow-[0_1px_2px_rgba(180,83,9,0.4)] ${className}`}
    >
      <defs>
        <linearGradient id={rimGrad} x1="4" y1="3" x2="28" y2="29" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FEF08A" />
          <stop offset="55%" stopColor="#F59E0B" />
          <stop offset="100%" stopColor="#B45309" />
        </linearGradient>
        <linearGradient id={faceGrad} x1="6" y1="6" x2="26" y2="26" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FEF9C3" />
          <stop offset="45%" stopColor="#FBBF24" />
          <stop offset="100%" stopColor="#D97706" />
        </linearGradient>
      </defs>

      {/* Beveled depth shadow rim */}
      <circle cx="16.8" cy="17.2" r="13" fill="#92400E" />

      {/* Outer gold coin body */}
      <circle
        cx="16"
        cy="16"
        r="13"
        fill={`url(#${rimGrad})`}
        stroke="#78350F"
        strokeWidth="1.4"
      />

      {/* Recessed inner gold face */}
      <circle
        cx="16"
        cy="16"
        r="9.6"
        fill={`url(#${faceGrad})`}
        stroke="#B45309"
        strokeWidth="1"
      />

      {/* Center 5-point star */}
      <polygon
        points="16,9.5 17.8,13.4 22,13.9 18.9,16.8 19.7,21 16,18.9 12.3,21 13.1,16.8 10,13.9 14.2,13.4"
        fill="#FFFBEB"
        stroke="#B45309"
        strokeWidth="0.8"
        strokeLinejoin="round"
      />

      {/* Specular shine */}
      <ellipse
        cx="11.8"
        cy="10.2"
        rx="2.6"
        ry="1.2"
        transform="rotate(-32 11.8 10.2)"
        fill="#FFFFFF"
        fillOpacity="0.65"
      />
    </svg>
  );
}
