import { useMemo, useState } from 'react';
import {
  BIOME_NAMES,
  BIRD_SKINS,
  BirdSkin,
  GAME_MAP_ORDER,
  GameMap,
  getMapConfig,
  heartsIntoCurrentLevel,
  heartsSpanForCurrentLevel,
  isMapUnlocked,
  levelFromTotalHearts,
  MapConfig,
  pillarsPerHeartForLevel,
  rankTitleForLevel,
} from '../game/types';

function MiniMapPreviewSvg({ map }: { map: MapConfig }) {
  const cx = 320 * map.celestialX;
  const cy = 18 + 70 * map.celestialY;
  const cr = 13 * map.celestialScale;

  const backPath = (() => {
    switch (map.terrainStyle) {
      case 'alpinePeaks':
        return 'M0,104 L42,46 L88,88 L138,34 L188,86 L236,42 L284,84 L320,52 L320,128 L0,128 Z';
      case 'canyonMesas':
        return 'M0,104 L18,104 L26,56 L92,56 L102,94 L148,94 L158,48 L230,48 L242,92 L276,92 L286,62 L320,62 L320,128 L0,128 Z';
      case 'pineRidges':
        return 'M0,96 L18,70 L36,92 L54,62 L72,88 L90,56 L108,86 L126,64 L144,90 L162,58 L180,86 L198,64 L216,88 L234,54 L252,86 L270,62 L288,88 L306,66 L320,86 L320,128 L0,128 Z';
      case 'sandDunes':
        return 'M0,98 Q62,56 122,86 Q190,48 252,84 Q290,62 320,80 L320,128 L0,128 Z';
      case 'volcanicCaldera':
        return 'M0,104 L36,64 L68,78 L98,42 L134,82 L176,46 L210,74 L244,38 L280,82 L320,58 L320,128 L0,128 Z';
      case 'coralArches':
        return 'M0,98 Q38,54 74,84 Q118,46 164,82 Q212,50 256,82 Q292,56 320,84 L320,128 L0,128 Z';
      case 'cyberSkyline':
        return 'M0,104 L0,62 L36,62 L36,82 L54,82 L54,42 L96,42 L96,76 L122,76 L122,52 L166,52 L166,86 L190,86 L190,38 L236,38 L236,78 L266,78 L266,50 L304,50 L304,80 L320,80 L320,128 L0,128 Z';
      case 'floatingIslands':
        return 'M0,108 Q80,94 168,104 Q252,92 320,104 L320,128 L0,128 Z';
      case 'pyramidMonoliths':
        return 'M0,104 L28,104 L76,48 L124,104 L152,104 L204,42 L256,104 L284,104 L310,64 L320,76 L320,128 L0,128 Z';
      default:
        return 'M0,92 Q90,62 185,86 Q260,64 320,84 L320,128 L0,128 Z';
    }
  })();

  const frontPath = (() => {
    switch (map.terrainStyle) {
      case 'alpinePeaks':
        return 'M0,108 L56,74 L112,102 L168,68 L224,102 L278,72 L320,96 L320,128 L0,128 Z';
      case 'canyonMesas':
        return 'M0,108 L44,108 L52,78 L118,78 L126,104 L184,104 L192,72 L262,72 L272,104 L320,104 L320,128 L0,128 Z';
      case 'cyberSkyline':
        return 'M0,108 L18,108 L18,78 L62,78 L62,96 L94,96 L94,68 L140,68 L140,98 L174,98 L174,74 L218,74 L218,96 L252,96 L252,66 L296,66 L296,100 L320,100 L320,128 L0,128 Z';
      case 'pyramidMonoliths':
        return 'M0,108 L60,108 L104,72 L148,108 L194,108 L236,70 L280,108 L320,108 L320,128 L0,128 Z';
      default:
        return 'M0,104 Q110,82 224,100 Q282,88 320,98 L320,128 L0,128 Z';
    }
  })();

  const leadObstacle = map.obstacleMix[0] ?? 'emeraldCylinder';

  return (
    <svg
      viewBox="0 0 320 128"
      preserveAspectRatio="none"
      className="absolute inset-0 w-full h-full"
      aria-hidden="true"
    >
      {map.hasAurora && (
        <path
          d="M0,34 Q80,16 165,36 Q245,54 320,24 L320,48 Q245,74 165,54 Q80,36 0,52 Z"
          fill={map.swatchSecondary}
          opacity="0.28"
        />
      )}

      {map.hasRainbow && (
        <path
          d="M42,108 A128,96 0 0,1 286,108"
          fill="none"
          stroke="#FDE047"
          strokeWidth="6"
          opacity="0.28"
        />
      )}

      {map.celestialTheme === 'volcanicEclipse' ? (
        <g>
          <circle cx={cx} cy={cy} r={cr * 1.15} fill="#FB923C" opacity="0.45" />
          <circle cx={cx} cy={cy} r={cr * 0.85} fill="#1C0A12" stroke="#FDBA74" strokeWidth="2" />
        </g>
      ) : map.celestialTheme === 'auroraNight' ? (
        <g>
          <circle cx={cx} cy={cy} r={cr} fill="#EEF2FF" />
          <circle cx={cx + cr * 0.42} cy={cy - cr * 0.2} r={cr * 0.82} fill={map.skyColors[0]} />
        </g>
      ) : (
        <g>
          <circle cx={cx} cy={cy} r={cr * 1.45} fill={map.swatchSecondary} opacity="0.28" />
          <circle cx={cx} cy={cy} r={cr} fill={map.cloudFill} />
        </g>
      )}

      {map.hasRingedPlanet && (
        <g>
          <circle cx={320 - cx * 0.65} cy={28} r={9} fill={map.swatchSecondary} opacity="0.85" />
          <ellipse
            cx={320 - cx * 0.65}
            cy={28}
            rx={17}
            ry={4}
            fill="none"
            stroke="#FFFFFF"
            strokeWidth="1.5"
            opacity="0.7"
          />
        </g>
      )}

      <path d={backPath} fill={map.hillBack} />
      {map.terrainStyle === 'floatingIslands' && (
        <g fill={map.hillBack}>
          <path d="M28,46 L102,46 L86,62 L46,60 Z" />
          <path d="M168,36 L246,36 L226,54 L184,52 Z" />
        </g>
      )}
      <path d={frontPath} fill={map.hillFront} />

      {/* Atmosphere hint */}
      {map.atmosphereKind === 'rainShowers' || map.atmosphereKind === 'neonDataRain' ? (
        <g stroke="#FFFFFF" strokeWidth="1.4" opacity="0.55">
          <line x1="56" y1="18" x2="50" y2="34" />
          <line x1="126" y1="28" x2="120" y2="44" />
          <line x1="204" y1="16" x2="198" y2="32" />
          <line x1="282" y1="30" x2="276" y2="46" />
        </g>
      ) : map.atmosphereKind === 'snowfall' ||
        map.atmosphereKind === 'abyssBubbles' ||
        map.atmosphereKind === 'volcanicEmbers' ||
        map.atmosphereKind === 'fireflies' ? (
        <g
          fill={
            map.atmosphereKind === 'volcanicEmbers'
              ? '#FB923C'
              : map.atmosphereKind === 'fireflies'
                ? '#FDE047'
                : '#FFFFFF'
          }
          opacity="0.78"
        >
          <circle cx="48" cy="36" r="2.2" />
          <circle cx="118" cy="54" r="1.8" />
          <circle cx="176" cy="28" r="2.5" />
          <circle cx="268" cy="48" r="2.0" />
        </g>
      ) : null}

      {/* Signature Obstacle Preview */}
      {leadObstacle === 'crystalSpire' ? (
        <g stroke="#1E1B4B" strokeWidth="1.5">
          <polygon points="222,0 246,0 246,32 234,52 222,32" fill={map.pillarGradient[1]} />
          <polygon points="222,104 246,104 246,82 234,68 222,82" fill={map.pillarGradient[1]} />
        </g>
      ) : leadObstacle === 'skyDrone' ? (
        <g>
          <circle cx="234" cy="58" r="14" fill="#4338CA" stroke="#0F172A" strokeWidth="2" />
          <circle cx="234" cy="58" r="5" fill="#FB7185" />
        </g>
      ) : (
        <g>
          <rect
            x="220"
            y="0"
            width="24"
            height="42"
            fill={map.pillarGradient[1]}
            stroke={map.pillarBorder}
            strokeWidth="1.5"
          />
          <rect
            x="220"
            y="78"
            width="24"
            height="28"
            fill={map.pillarGradient[1]}
            stroke={map.pillarBorder}
            strokeWidth="1.5"
          />
        </g>
      )}

      {/* Ground */}
      <rect x="0" y="104" width="320" height="6" fill={map.grassBright} />
      <rect x="0" y="110" width="320" height="18" fill={map.soilMid} />
      {map.groundPattern === 'cyberCircuit' && (
        <polyline
          points="20,118 85,118 98,123 185,123"
          fill="none"
          stroke={map.grassBright}
          strokeWidth="1.5"
          opacity="0.7"
        />
      )}
    </svg>
  );
}

interface MapsScreenProps {
  selectedMap: GameMap;
  selectedBird: BirdSkin;
  totalHearts: number;
  onSelectMap: (map: GameMap) => void;
  onBack: () => void;
}

export function MapsScreen({
  selectedMap,
  selectedBird,
  totalHearts,
  onSelectMap,
  onBack,
}: MapsScreenProps) {
  const [lockedHint, setLockedHint] = useState<string | null>(null);
  // -1 = All (100), -2 = Unlocked, 0..9 = biome index
  const [filterMode, setFilterMode] = useState<number>(-1);

  const level = levelFromTotalHearts(totalHearts);
  const rankTitle = rankTitleForLevel(level);
  const intoLevel = heartsIntoCurrentLevel(totalHearts);
  const spanLevel = heartsSpanForCurrentLevel(totalHearts);
  const levelPct = Math.min(100, Math.round((intoLevel / spanLevel) * 100));
  const pillarsPerHeart = pillarsPerHeartForLevel(level);
  const unlockedCount = useMemo(
    () => GAME_MAP_ORDER.filter((m) => isMapUnlocked(m, totalHearts)).length,
    [totalHearts]
  );

  const visibleMaps = useMemo(() => {
    if (filterMode === -1) return GAME_MAP_ORDER;
    if (filterMode === -2) {
      return GAME_MAP_ORDER.filter((m) => isMapUnlocked(m, totalHearts));
    }
    return GAME_MAP_ORDER.filter(
      (m) => getMapConfig(m).biomeIndex === filterMode
    );
  }, [filterMode, totalHearts]);

  return (
    <div className="absolute inset-0 z-30 flex flex-col bg-[#EEF7FF] text-[#15325B] overflow-hidden">
      {/* Header */}
      <div className="bg-white border-b border-[#1E3A5F]/12 shadow-[0_4px_14px_rgba(15,39,68,0.06)] px-3.5 sm:px-4 py-3 shrink-0">
        <div className="max-w-5xl mx-auto">
          <div className="flex items-center justify-between gap-2.5">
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
                  STAGE MAPS ({GAME_MAP_ORDER.length})
                </h2>
                <p className="text-[11px] sm:text-[11.5px] font-bold text-[#475569] truncate tabular-nums">
                  {unlockedCount}/{GAME_MAP_ORDER.length} Unlocked · 1 ♥ every{' '}
                  {pillarsPerHeart} pillars (Lv {level})
                </p>
              </div>
            </div>

            <div className="px-3 py-1.5 min-h-[38px] rounded-xl bg-[#FFF1F2] border border-[#E5253A]/30 flex items-center gap-1.5 shrink-0">
              <span className="text-[#E5253A] text-sm font-black">♥</span>
              <span className="text-[#E5253A] text-sm font-black tabular-nums">
                {totalHearts}
              </span>
            </div>
          </div>

          {/* Hill Climb-style Rank Progress Bar */}
          <div className="mt-2.5 px-3 py-2 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/12">
            <div className="flex items-center justify-between gap-2 text-[11px] sm:text-[11.5px] font-extrabold">
              <div className="flex items-center gap-1.5 min-w-0">
                <span className="px-1.5 py-0.5 rounded bg-[#15325B] text-white text-[10px] font-black shrink-0 tabular-nums">
                  LV {level}
                </span>
                <span className="truncate">{rankTitle}</span>
              </div>
              <span className="text-[#475569] tabular-nums shrink-0">
                {intoLevel}/{spanLevel} ♥ to Lv {level + 1}
              </span>
            </div>
            <div className="mt-1.5 h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
              <div
                className="h-full rounded-full bg-[#E5253A] transition-all duration-300"
                style={{ width: `${levelPct}%` }}
              />
            </div>
          </div>

          {/* Biome Filter Bar */}
          <div className="mt-2 flex items-center gap-1.5 overflow-x-auto no-scrollbar pb-0.5">
            <button
              type="button"
              onClick={() => setFilterMode(-1)}
              className={`px-3 py-1.5 min-h-[34px] rounded-lg text-[11px] font-extrabold shrink-0 whitespace-nowrap cursor-pointer border ${
                filterMode === -1
                  ? 'bg-[#15325B] text-white border-[#15325B]'
                  : 'bg-[#F1F5F9] text-[#15325B] border-[#1E3A5F]/12'
              }`}
            >
              All ({GAME_MAP_ORDER.length})
            </button>
            <button
              type="button"
              onClick={() => setFilterMode(-2)}
              className={`px-3 py-1.5 min-h-[34px] rounded-lg text-[11px] font-extrabold shrink-0 whitespace-nowrap cursor-pointer border ${
                filterMode === -2
                  ? 'bg-[#15325B] text-white border-[#15325B]'
                  : 'bg-[#F1F5F9] text-[#15325B] border-[#1E3A5F]/12'
              }`}
            >
              Unlocked ({unlockedCount})
            </button>
            {BIOME_NAMES.map((biomeName, idx) => (
              <button
                key={biomeName}
                type="button"
                onClick={() => setFilterMode(idx)}
                className={`px-3 py-1.5 min-h-[34px] rounded-lg text-[11px] font-extrabold shrink-0 whitespace-nowrap cursor-pointer border ${
                  filterMode === idx
                    ? 'bg-[#15325B] text-white border-[#15325B]'
                    : 'bg-[#F1F5F9] text-[#15325B] border-[#1E3A5F]/12'
                }`}
              >
                {idx + 1}. {biomeName}
              </button>
            ))}
          </div>
        </div>
      </div>

      {lockedHint && (
        <div className="max-w-5xl mx-auto w-full px-3.5 sm:px-4 pt-2.5 shrink-0">
          <div className="px-3 py-2 rounded-xl bg-[#15325B] text-white text-xs font-extrabold text-center">
            {lockedHint}
          </div>
        </div>
      )}

      {/* Map Cards Grid */}
      <div className="flex-1 overflow-y-auto p-3.5 sm:p-4">
        <div className="max-w-5xl mx-auto grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3.5 sm:gap-4">
          {visibleMaps.map((mapKey) => {
            const map = getMapConfig(mapKey);
            const unlocked = isMapUnlocked(mapKey, totalHearts);
            const active = unlocked && selectedMap === mapKey;
            const birdMatches = map.recommendedBird === selectedBird;
            const recBird = BIRD_SKINS[map.recommendedBird];
            const req = map.requiredHearts;
            const remaining = Math.max(0, req - totalHearts);
            const pct =
              req <= 0
                ? 100
                : Math.min(100, Math.round((totalHearts / req) * 100));

            return (
              <button
                key={mapKey}
                type="button"
                onClick={() => {
                  if (!unlocked) {
                    setLockedHint(
                      `Need ${remaining} more ♥ (${totalHearts}/${req} ♥) to unlock #${map.stageNumber} ${map.label}!`
                    );
                    return;
                  }
                  setLockedHint(null);
                  onSelectMap(mapKey);
                }}
                className={`text-left rounded-[18px] bg-white overflow-hidden transition-transform active:scale-[0.99] cursor-pointer shadow-[0_4px_14px_rgba(15,39,68,0.08)] ${
                  active
                    ? 'border-2 border-[#0EA5E9]'
                    : 'border border-[#1E3A5F]/15'
                }`}
              >
                {/* Mini Biome Preview */}
                <div
                  className="relative h-28 w-full overflow-hidden"
                  style={{
                    background: `linear-gradient(180deg, ${map.skyColors[0]}, ${map.skyColors[1]}, ${map.skyColors[2]}, ${map.skyColors[3]})`,
                  }}
                >
                  <MiniMapPreviewSvg map={map} />

                  <span className="absolute top-2 left-2 px-2 py-0.5 rounded-lg bg-[#15325B]/85 text-white text-[10px] font-black tabular-nums">
                    #{map.stageNumber}
                  </span>

                  <span className="absolute bottom-2 left-2 px-2 py-0.5 rounded-md bg-black/55 text-white text-[9.5px] font-extrabold backdrop-blur-[2px]">
                    {map.traitLabel}
                  </span>

                  {!unlocked && (
                    <div className="absolute inset-0 bg-[#15325B]/45 flex items-center justify-center">
                      <span className="px-3 py-1.5 rounded-xl bg-[#15325B]/92 border border-white/40 text-white text-xs font-black tabular-nums">
                        🔒 {req} ♥ Required
                      </span>
                    </div>
                  )}

                  {active && (
                    <span className="absolute top-2 right-2 px-2 py-0.5 rounded-lg bg-[#0EA5E9] text-white text-[10px] font-black">
                      SELECTED
                    </span>
                  )}
                </div>

                {/* Details */}
                <div className="p-3">
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-[14.5px] font-black text-[#15325B] truncate">
                      {map.label}
                    </span>
                    <span
                      className={`text-xs font-black shrink-0 tabular-nums ${
                        unlocked ? 'text-[#10B981]' : 'text-[#E5253A]'
                      }`}
                    >
                      {req === 0 ? 'Starter' : `${req} ♥`}
                    </span>
                  </div>
                  <p className="mt-0.5 text-[11px] font-semibold text-[#64748B] truncate">
                    {map.biomeName} · {map.description}
                  </p>

                  <p
                    className={`mt-1.5 text-[10.5px] font-extrabold truncate ${
                      birdMatches ? 'text-[#15803D]' : 'text-[#475569]'
                    }`}
                  >
                    {birdMatches
                      ? `★ Best Match: ${recBird.label}`
                      : `Best Bird: ${recBird.label}`}
                  </p>

                  {!unlocked ? (
                    <div className="mt-2">
                      <div className="h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                        <div
                          className="h-full rounded-full bg-[#E5253A]"
                          style={{ width: `${pct}%` }}
                        />
                      </div>
                      <p className="mt-1 text-[10.5px] font-bold text-[#475569] tabular-nums">
                        {totalHearts}/{req} ♥ · Collect {remaining} more ♥
                      </p>
                    </div>
                  ) : (
                    <div
                      className={`mt-2 w-full min-h-[36px] flex items-center justify-center rounded-xl text-xs font-black text-white ${
                        active ? 'bg-[#15325B]' : 'bg-[#0EA5E9]'
                      }`}
                    >
                      {active ? 'Selected · Play' : 'Select Map'}
                    </div>
                  )}
                </div>
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
}
