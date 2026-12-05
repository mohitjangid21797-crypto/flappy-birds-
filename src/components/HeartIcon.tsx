import { useId } from 'react';

export interface HeartIconProps {
  size?: number;
  filled?: boolean;
  className?: string;
}

/**
 * Glossy 3D Ruby Heart icon for the 3-heart lifeline HUD.
 * Renders a vibrant 3D beveled red heart when active, or a muted empty socket when lost.
 */
export function HeartIcon({
  size = 15,
  filled = true,
  className = '',
}: HeartIconProps) {
  const uid = useId().replace(/:/g, '');
  const bodyGrad = `heart-body-${uid}`;
  const emptyGrad = `heart-empty-${uid}`;

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 32 32"
      fill="none"
      aria-hidden="true"
      className={`inline-block shrink-0 align-middle transition-all duration-200 ${
        filled
          ? 'drop-shadow-[0_1px_3px_rgba(225,29,72,0.45)] scale-100'
          : 'opacity-45 scale-90'
      } ${className}`}
    >
      <defs>
        <linearGradient id={bodyGrad} x1="6" y1="5" x2="26" y2="28" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FDA4AF" />
          <stop offset="32%" stopColor="#F43F5E" />
          <stop offset="72%" stopColor="#E11D48" />
          <stop offset="100%" stopColor="#9F1239" />
        </linearGradient>
        <linearGradient id={emptyGrad} x1="6" y1="5" x2="26" y2="28" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#E2E8F0" />
          <stop offset="100%" stopColor="#94A3B8" />
        </linearGradient>
      </defs>

      {/* Beveled 3D depth shadow */}
      <path
        d="M16.5 27.6C16.5 27.6 5.4 20.5 5.4 12.1C5.4 8.2 8.4 5.3 12.1 5.3C14.3 5.3 15.8 6.4 16.5 7.7C17.2 6.4 18.7 5.3 20.9 5.3C24.6 5.3 27.6 8.2 27.6 12.1C27.6 20.5 16.5 27.6 16.5 27.6Z"
        fill={filled ? '#881337' : '#64748B'}
        fillOpacity={filled ? 0.55 : 0.3}
      />

      {/* Main Heart Body */}
      <path
        d="M16 26.8C16 26.8 4.8 19.6 4.8 11.3C4.8 7.5 7.8 4.6 11.5 4.6C13.7 4.6 15.2 5.7 16 7.1C16.8 5.7 18.3 4.6 20.5 4.6C24.2 4.6 27.2 7.5 27.2 11.3C27.2 19.6 16 26.8 16 26.8Z"
        fill={filled ? `url(#${bodyGrad})` : `url(#${emptyGrad})`}
        stroke={filled ? '#881337' : '#64748B'}
        strokeWidth="1.4"
        strokeLinejoin="round"
      />

      {/* Inner 3D facet highlight */}
      {filled && (
        <>
          <path
            d="M8.5 10.6C8.5 8.6 10.1 7.1 12.1 7.1C13.2 7.1 14.2 7.6 14.8 8.4"
            stroke="#FFF1F2"
            strokeWidth="1.9"
            strokeLinecap="round"
            strokeOpacity="0.72"
          />
          <ellipse
            cx="10.4"
            cy="9.2"
            rx="2.1"
            ry="1.05"
            transform="rotate(-28 10.4 9.2)"
            fill="#FFFFFF"
            fillOpacity="0.65"
          />
        </>
      )}
    </svg>
  );
}
