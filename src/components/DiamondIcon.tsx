import { useId } from 'react';

export interface DiamondIconProps {
  size?: number;
  className?: string;
}

/**
 * Multi-faceted sapphire/aqua crystal diamond icon matching Free Fire-style
 * rare currency gems (table facet, bezel triangles, pavilion facets, and
 * specular twinkle highlight).
 */
export function DiamondIcon({ size = 14, className = '' }: DiamondIconProps) {
  const uid = useId().replace(/:/g, '');
  const tableGrad = `dia-table-${uid}`;
  const crownL = `dia-crown-l-${uid}`;
  const crownR = `dia-crown-r-${uid}`;
  const pavL = `dia-pav-l-${uid}`;
  const pavC = `dia-pav-c-${uid}`;
  const pavR = `dia-pav-r-${uid}`;

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 32 32"
      fill="none"
      aria-hidden="true"
      className={`inline-block shrink-0 align-middle drop-shadow-[0_1px_2px_rgba(2,132,199,0.45)] ${className}`}
    >
      <defs>
        <linearGradient id={tableGrad} x1="8" y1="5" x2="24" y2="14" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FFFFFF" />
          <stop offset="45%" stopColor="#BAE6FD" />
          <stop offset="100%" stopColor="#38BDF8" />
        </linearGradient>
        <linearGradient id={crownL} x1="2" y1="5" x2="11" y2="13" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#E0F2FE" />
          <stop offset="100%" stopColor="#38BDF8" />
        </linearGradient>
        <linearGradient id={crownR} x1="21" y1="5" x2="30" y2="13" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#7DD3FC" />
          <stop offset="100%" stopColor="#0284C7" />
        </linearGradient>
        <linearGradient id={pavL} x1="2" y1="13" x2="16" y2="29" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#38BDF8" />
          <stop offset="100%" stopColor="#0369A1" />
        </linearGradient>
        <linearGradient id={pavC} x1="11" y1="13" x2="21" y2="29" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#7DD3FC" />
          <stop offset="55%" stopColor="#0EA5E9" />
          <stop offset="100%" stopColor="#075985" />
        </linearGradient>
        <linearGradient id={pavR} x1="21" y1="13" x2="30" y2="29" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#0284C7" />
          <stop offset="100%" stopColor="#0C4A6E" />
        </linearGradient>
      </defs>

      {/* Outer silhouette base */}
      <polygon points="8,5 24,5 30,13 16,29 2,13" fill="#0284C7" />

      {/* Crown left bevel */}
      <polygon points="8,5 11,13 2,13" fill={`url(#${crownL})`} />
      {/* Crown center-left trapezoid */}
      <polygon points="8,5 16,5 11,13" fill="#F0F9FF" />
      {/* Crown table center */}
      <polygon points="16,5 24,5 21,13 11,13" fill={`url(#${tableGrad})`} />
      {/* Crown right bevel */}
      <polygon points="24,5 30,13 21,13" fill={`url(#${crownR})`} />

      {/* Pavilion facets */}
      <polygon points="2,13 11,13 16,29" fill={`url(#${pavL})`} />
      <polygon points="11,13 21,13 16,29" fill={`url(#${pavC})`} />
      <polygon points="21,13 30,13 16,29" fill={`url(#${pavR})`} />

      {/* Internal crisp facet seams */}
      <path
        d="M2 13H30 M8 5L11 13L16 29L21 13L24 5 M11 13L16 5L21 13"
        stroke="#E0F2FE"
        strokeOpacity="0.68"
        strokeWidth="0.9"
        strokeLinejoin="round"
      />

      {/* Crisp deep sapphire rim outline */}
      <polygon
        points="8,5 24,5 30,13 16,29 2,13"
        stroke="#0C4A6E"
        strokeWidth="1.45"
        strokeLinejoin="round"
      />

      {/* Specular star glint on upper-left crown */}
      <path
        d="M11 4.2 L11.7 6.3 L13.8 7 L11.7 7.7 L11 9.8 L10.3 7.7 L8.2 7 L10.3 6.3 Z"
        fill="#FFFFFF"
      />
    </svg>
  );
}
