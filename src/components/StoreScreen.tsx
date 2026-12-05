import { useEffect, useMemo, useRef, useState } from 'react';
import { drawCool3DBird } from '../game/renderer3d';
import {
  BIRD_RARITIES,
  BIRD_RARITY_ORDER,
  BIRD_SKIN_ORDER,
  BIRD_SKINS,
  BirdRarity,
  BirdSkin,
  GAME_MAP_ORDER,
  GameMap,
  getBirdUpgradeCost,
  getBirdUpgradeLevel,
  getMapConfig,
  isBirdUnlocked,
  isMapUnlocked,
  isPremiumSkinUnlocked,
  levelFromTotalPillars,
  MAP_TIER_ORDER,
  MAP_TIERS,
  MapConfig,
  MapTier,
  MAX_BIRD_UPGRADE_LEVEL,
  pillarsIntoCurrentLevel,
  pillarsRemainingToNextLevel,
  pillarsSpanForCurrentLevel,
  PREMIUM_BIRD_SKIN_ORDER,
  PREMIUM_BIRD_SKINS,
  PremiumBirdSkin,
  rankTitleForLevel,
  resolveActiveBirdCapabilities,
} from '../game/types';
import { BirdShop } from './BirdShop';
import { DiamondIcon } from './DiamondIcon';

export type StoreTab = 'maps' | 'birds';
type MapFilterMode = 'all' | 'unlocked' | MapTier;
type BirdsSectionTab = 'all' | 'shop' | 'garage';

export interface StoreScreenProps {
  initialTab?: StoreTab;
  selectedMap: GameMap;
  selectedBird: BirdSkin;
  selectedPremiumSkin: PremiumBirdSkin | null;
  diamonds: number;
  totalPillars: number;
  unlockedMaps: string[];
  purchasedBirds: string[];
  birdUpgrades: Record<string, number>;
  onUnlockMap: (map: GameMap) => boolean;
  onSelectMap: (map: GameMap) => void;
  onSelectBird: (bird: BirdSkin) => void;
  onSelectPremiumSkin: (skin: PremiumBirdSkin) => void;
  onPurchaseBird: (bird: BirdSkin) => boolean;
  onPurchasePremiumSkin: (skin: PremiumBirdSkin) => boolean;
  onUpgradeBird: (birdId: string, label: string) => boolean;
  onBack: () => void;
}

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
          <circle cx={cx} cy={cy} r={cr * 1.15} fill="#FB923C" opacity="0.45">
            <animate attributeName="opacity" values="0.35;0.58;0.35" dur="3.4s" repeatCount="indefinite" />
          </circle>
          <circle cx={cx} cy={cy} r={cr * 0.85} fill="#1C0A12" stroke="#FDBA74" strokeWidth="2" />
        </g>
      ) : map.celestialTheme === 'auroraNight' ? (
        <g>
          <circle cx={cx} cy={cy} r={cr} fill="#EEF2FF" />
          <circle cx={cx + cr * 0.42} cy={cy - cr * 0.2} r={cr * 0.82} fill={map.skyColors[0]} />
        </g>
      ) : (
        <g>
          <circle cx={cx} cy={cy} r={cr * 1.45} fill={map.swatchSecondary} opacity="0.28">
            <animate attributeName="r" values={`${cr * 1.35};${cr * 1.62};${cr * 1.35}`} dur="3.8s" repeatCount="indefinite" />
          </circle>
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

function BirdThumbCanvas({ bird }: { bird: BirdSkin }) {
  const ref = useRef<HTMLCanvasElement | null>(null);
  useEffect(() => {
    const canvas = ref.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const prefersReduced =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    const shouldAnimate = !prefersReduced;

    let rafId = 0;
    const start = performance.now();

    const renderFrame = (now: number) => {
      const t = shouldAnimate ? (now - start) / 1000 : 0.4;
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      drawCool3DBird(ctx, {
        x: canvas.width * 0.46,
        y: canvas.height * 0.56 + (shouldAnimate ? Math.sin(t * 2.6) * 2.2 : 0),
        angle: -0.08 + (shouldAnimate ? Math.sin(t * 2.1) * 0.045 : 0),
        wingPhase: shouldAnimate ? t * 7.2 : 0.6,
        flapSquash: 0,
        hatBounce: shouldAnimate ? Math.max(0, Math.sin(t * 3.1) * 0.25) : 0,
        elapsedTime: t + 1.0,
        skin: BIRD_SKINS[bird],
        scale: 0.72,
        yaw3d: shouldAnimate ? Math.sin(t * 1.4) * 0.14 : 0.08,
        pitch3d: shouldAnimate ? Math.cos(t * 1.6) * 0.07 : 0,
      });
      if (shouldAnimate) {
        rafId = window.requestAnimationFrame(renderFrame);
      }
    };

    renderFrame(start);
    return () => {
      if (rafId) window.cancelAnimationFrame(rafId);
    };
  }, [bird]);

  return (
    <canvas
      ref={ref}
      width={72}
      height={56}
      className="w-[68px] h-[54px] shrink-0"
      aria-hidden="true"
    />
  );
}

type InspectTarget =
  | { kind: 'fleet'; bird: BirdSkin }
  | { kind: 'elite'; skin: PremiumBirdSkin };

type PendingPurchase =
  | { kind: 'map'; mapKey: GameMap; label: string; category: string; cost: number }
  | { kind: 'fleet'; birdKey: BirdSkin; label: string; category: string; cost: number }
  | { kind: 'elite'; skin: PremiumBirdSkin; label: string; category: string; cost: number }
  | {
      kind: 'upgrade';
      birdId: string;
      label: string;
      category: string;
      targetLevel: number;
      cost: number;
    };

function InteractiveBirdInspectCanvas({
  target,
  yaw,
  pitch,
}: {
  target: InspectTarget;
  yaw: number;
  pitch: number;
}) {
  const ref = useRef<HTMLCanvasElement | null>(null);
  const yawRef = useRef(yaw);
  const pitchRef = useRef(pitch);
  yawRef.current = yaw;
  pitchRef.current = pitch;

  useEffect(() => {
    const canvas = ref.current;
    if (!canvas) return;
    const dpr = window.devicePixelRatio || 1;
    const w = 220;
    const h = 164;
    canvas.width = w * dpr;
    canvas.height = h * dpr;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const prefersReduced =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    let rafId = 0;
    const start = performance.now();

    const drawFrame = (now: number) => {
      const t = prefersReduced ? 0.4 : (now - start) / 1000;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx.clearRect(0, 0, w, h);

      const skinCfg =
        target.kind === 'elite'
          ? PREMIUM_BIRD_SKINS[target.skin]
          : BIRD_SKINS[target.bird];

      // Subtle stage pedestal glow under the 3D bird
      const glow = ctx.createRadialGradient(w * 0.5, h * 0.78, 8, w * 0.5, h * 0.78, 72);
      glow.addColorStop(0, `${skinCfg.accentGlow}55`);
      glow.addColorStop(1, 'rgba(255,255,255,0)');
      ctx.fillStyle = glow;
      ctx.beginPath();
      ctx.ellipse(w * 0.5, h * 0.78, 72, 18, 0, 0, Math.PI * 2);
      ctx.fill();

      drawCool3DBird(ctx, {
        x: w * 0.5,
        y: h * 0.48 + (prefersReduced ? 0 : Math.sin(t * 2.5) * 4),
        angle: (prefersReduced ? 0 : Math.sin(t * 1.9) * 0.05) + pitchRef.current * 0.35,
        wingPhase: prefersReduced ? 0.6 : t * 7.8,
        flapSquash: 0,
        hatBounce: prefersReduced ? 0 : Math.max(0, Math.sin(t * 3.0) * 0.25),
        elapsedTime: t + 1.0,
        skin: skinCfg,
        scale: 1.85,
        yaw3d: yawRef.current,
        pitch3d: pitchRef.current,
      });

      if (!prefersReduced) {
        rafId = window.requestAnimationFrame(drawFrame);
      }
    };

    drawFrame(start);
    return () => {
      if (rafId) window.cancelAnimationFrame(rafId);
    };
  }, [target]);

  return (
    <canvas
      ref={ref}
      style={{ width: 220, height: 164 }}
      className="mx-auto block pointer-events-none"
      aria-hidden="true"
    />
  );
}

export function StoreScreen({
  initialTab = 'maps',
  selectedMap,
  selectedBird,
  selectedPremiumSkin,
  diamonds,
  totalPillars,
  unlockedMaps,
  purchasedBirds,
  birdUpgrades,
  onUnlockMap,
  onSelectMap,
  onSelectBird,
  onSelectPremiumSkin,
  onPurchaseBird,
  onPurchasePremiumSkin,
  onUpgradeBird,
  onBack,
}: StoreScreenProps) {
  const [storeTab, setStoreTab] = useState<StoreTab>(initialTab);
  const [mapFilter, setMapFilter] = useState<MapFilterMode>('all');
  const [birdsSection, setBirdsSection] = useState<BirdsSectionTab>('all');
  const [rarityFilter, setRarityFilter] = useState<BirdRarity | 'all'>('all');
  const [feedbackMsg, setFeedbackMsg] = useState<{
    text: string;
    isError: boolean;
  } | null>(null);
  const [justUnlockedId, setJustUnlockedId] = useState<string | null>(null);
  const [inspectTarget, setInspectTarget] = useState<InspectTarget | null>(null);
  const [inspectYaw, setInspectYaw] = useState(0.24);
  const [inspectPitch, setInspectPitch] = useState(0.06);
  const dragStateRef = useRef<{
    active: boolean;
    lastX: number;
    lastY: number;
  }>({ active: false, lastX: 0, lastY: 0 });
  const [pendingPurchase, setPendingPurchase] = useState<PendingPurchase | null>(
    null
  );
  const unlockingRef = useRef(false);
  const unlockAnimTimerRef = useRef<number | null>(null);

  useEffect(() => {
    setStoreTab(initialTab);
  }, [initialTab]);

  useEffect(() => {
    return () => {
      if (unlockAnimTimerRef.current !== null) {
        window.clearTimeout(unlockAnimTimerRef.current);
      }
    };
  }, []);

  const triggerUnlockHighlight = (id: string) => {
    setJustUnlockedId(id);
    if (unlockAnimTimerRef.current !== null) {
      window.clearTimeout(unlockAnimTimerRef.current);
    }
    unlockAnimTimerRef.current = window.setTimeout(() => {
      setJustUnlockedId(null);
      unlockAnimTimerRef.current = null;
    }, 700);
  };

  const level = levelFromTotalPillars(totalPillars);
  const rankTitle = rankTitleForLevel(level);
  const intoLevel = pillarsIntoCurrentLevel(totalPillars);
  const spanLevel = pillarsSpanForCurrentLevel(totalPillars);
  const remainingPillars = pillarsRemainingToNextLevel(totalPillars);
  const levelPct = Math.min(100, Math.round((intoLevel / spanLevel) * 100));

  const unlockedMapsCount = useMemo(
    () => GAME_MAP_ORDER.filter((m) => isMapUnlocked(m, unlockedMaps)).length,
    [unlockedMaps]
  );

  const visibleMaps = useMemo(() => {
    if (mapFilter === 'all') return GAME_MAP_ORDER;
    if (mapFilter === 'unlocked') {
      return GAME_MAP_ORDER.filter((m) => isMapUnlocked(m, unlockedMaps));
    }
    return GAME_MAP_ORDER.filter((m) => getMapConfig(m).mapTier === mapFilter);
  }, [mapFilter, unlockedMaps]);

  const unlockedGarageCount = BIRD_SKIN_ORDER.filter((b) =>
    isBirdUnlocked(b, purchasedBirds)
  ).length;
  const unlockedShopCount = PREMIUM_BIRD_SKIN_ORDER.filter((s) =>
    isPremiumSkinUnlocked(s, purchasedBirds)
  ).length;
  const totalBirdsCount = BIRD_SKIN_ORDER.length + PREMIUM_BIRD_SKIN_ORDER.length;

  const visibleGarageBirds = BIRD_SKIN_ORDER.filter(
    (b) => rarityFilter === 'all' || BIRD_SKINS[b].rarity === rarityFilter
  );
  const currentMapCfg = getMapConfig(selectedMap);
  const recommended = BIRD_SKINS[currentMapCfg.recommendedBird];

  const openInspectModal = (target: InspectTarget) => {
    setInspectYaw(0.24);
    setInspectPitch(0.06);
    setInspectTarget(target);
  };

  const handleMapAction = (mapKey: GameMap) => {
    if (unlockingRef.current) return;
    const map = getMapConfig(mapKey);
    const unlocked = isMapUnlocked(mapKey, unlockedMaps);
    if (unlocked) {
      setFeedbackMsg(null);
      onSelectMap(mapKey);
      return;
    }
    if (diamonds < map.diamondPrice) {
      const deficit = map.diamondPrice - diamonds;
      setFeedbackMsg({
        text: `Need ${deficit.toLocaleString()} more Diamonds (${diamonds.toLocaleString()}/${map.diamondPrice.toLocaleString()}) to unlock #${map.stageNumber} ${map.label}.`,
        isError: true,
      });
      return;
    }
    setPendingPurchase({
      kind: 'map',
      mapKey,
      label: `#${map.stageNumber} ${map.label}`,
      category: `${map.biomeName} Map`,
      cost: map.diamondPrice,
    });
  };

  const handleBuyPremium = (skin: PremiumBirdSkin) => {
    if (unlockingRef.current) return;
    const cfg = PREMIUM_BIRD_SKINS[skin];
    if (isPremiumSkinUnlocked(skin, purchasedBirds)) {
      onSelectPremiumSkin(skin);
      return;
    }
    if (diamonds < cfg.diamondPrice) {
      const deficit = cfg.diamondPrice - diamonds;
      setFeedbackMsg({
        text: `Need ${deficit.toLocaleString()} more Diamonds (${diamonds.toLocaleString()}/${cfg.diamondPrice.toLocaleString()}) to unlock ${cfg.label}.`,
        isError: true,
      });
      return;
    }
    setPendingPurchase({
      kind: 'elite',
      skin,
      label: cfg.label,
      category: `${BIRD_RARITIES[cfg.rarity].label} Elite Bird`,
      cost: cfg.diamondPrice,
    });
  };

  const handleBuyGarageBird = (birdKey: BirdSkin) => {
    if (unlockingRef.current) return;
    const cfg = BIRD_SKINS[birdKey];
    if (isBirdUnlocked(birdKey, purchasedBirds)) {
      onSelectBird(birdKey);
      return;
    }
    if (diamonds < cfg.diamondPrice) {
      const deficit = cfg.diamondPrice - diamonds;
      setFeedbackMsg({
        text: `Need ${deficit.toLocaleString()} more Diamonds (${diamonds.toLocaleString()}/${cfg.diamondPrice.toLocaleString()}) to unlock ${cfg.label}.`,
        isError: true,
      });
      return;
    }
    setPendingPurchase({
      kind: 'fleet',
      birdKey,
      label: cfg.label,
      category: `${BIRD_RARITIES[cfg.rarity].label} Fleet Bird`,
      cost: cfg.diamondPrice,
    });
  };

  const handleUpgrade = (birdId: string, label: string) => {
    if (unlockingRef.current) return;
    const currentLv = getBirdUpgradeLevel(birdId, birdUpgrades);
    if (currentLv >= MAX_BIRD_UPGRADE_LEVEL) return;
    const cost = getBirdUpgradeCost(currentLv);
    if (diamonds < cost) {
      const deficit = cost - diamonds;
      setFeedbackMsg({
        text: `Need ${deficit.toLocaleString()} more Diamonds to upgrade ${label} to Lv ${currentLv + 1} (${diamonds.toLocaleString()}/${cost.toLocaleString()}).`,
        isError: true,
      });
      return;
    }
    setPendingPurchase({
      kind: 'upgrade',
      birdId,
      label,
      category: `Upgrade to Lv ${currentLv + 1}`,
      targetLevel: currentLv + 1,
      cost,
    });
  };

  const executeConfirmedPurchase = () => {
    const item = pendingPurchase;
    if (!item || unlockingRef.current) return;
    setPendingPurchase(null);
    unlockingRef.current = true;
    try {
      if (item.kind === 'map') {
        const ok = onUnlockMap(item.mapKey);
        if (ok) {
          triggerUnlockHighlight(item.mapKey);
          setFeedbackMsg({
            text: `Map Unlocked! ${item.label} is ready to fly.`,
            isError: false,
          });
        }
      } else if (item.kind === 'elite') {
        const ok = onPurchasePremiumSkin(item.skin);
        if (ok) {
          const cfg = PREMIUM_BIRD_SKINS[item.skin];
          triggerUnlockHighlight(item.skin);
          setFeedbackMsg({
            text: `Bird Unlocked! ${cfg.label} (${BIRD_RARITIES[cfg.rarity].label}) equipped.`,
            isError: false,
          });
        }
      } else if (item.kind === 'fleet') {
        const ok = onPurchaseBird(item.birdKey);
        if (ok) {
          const cfg = BIRD_SKINS[item.birdKey];
          triggerUnlockHighlight(item.birdKey);
          setFeedbackMsg({
            text: `Bird Unlocked! ${cfg.label} (${BIRD_RARITIES[cfg.rarity].label}) equipped.`,
            isError: false,
          });
        }
      } else if (item.kind === 'upgrade') {
        const ok = onUpgradeBird(item.birdId, item.label);
        if (ok) {
          triggerUnlockHighlight(item.birdId);
          setFeedbackMsg({
            text: `Upgraded ${item.label} to Lv ${item.targetLevel} for ${item.cost} Diamonds!`,
            isError: false,
          });
        }
      }
    } finally {
      window.setTimeout(() => {
        unlockingRef.current = false;
      }, 220);
    }
  };

  return (
    <div className="animate-screen-in absolute inset-0 z-30 flex flex-col bg-[#EEF7FF] text-[#15325B] overflow-hidden pt-[env(safe-area-inset-top)] pb-[env(safe-area-inset-bottom)]">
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
                  STORE
                </h2>
                <p className="text-[11px] sm:text-[11.5px] font-bold text-[#475569] truncate tabular-nums">
                  {unlockedMapsCount}/{GAME_MAP_ORDER.length} Maps ·{' '}
                  {unlockedGarageCount + unlockedShopCount}/{totalBirdsCount} Birds
                </p>
              </div>
            </div>

            <div className="px-3 py-1.5 min-h-[38px] rounded-xl bg-[#E0F2FE] border border-[#0284C7]/35 flex items-center gap-1.5 shrink-0 tabular-nums">
              <DiamondIcon size={16} />
              <span className="text-[#0369A1] text-sm font-black">
                {diamonds.toLocaleString()}
              </span>
            </div>
          </div>

          {/* Segmented Maps / Birds Switcher */}
          <div
            role="tablist"
            aria-label="Store Categories"
            className="mt-2.5 grid grid-cols-2 gap-1 p-1 rounded-xl bg-[#F1F5F9] border border-[#1E3A5F]/12"
          >
            <button
              type="button"
              role="tab"
              aria-selected={storeTab === 'maps'}
              onClick={() => {
                setStoreTab('maps');
                setFeedbackMsg(null);
              }}
              className={`min-h-[40px] rounded-lg text-xs sm:text-sm font-black whitespace-nowrap cursor-pointer transition-colors ${
                storeTab === 'maps'
                  ? 'bg-[#15325B] text-white shadow-sm'
                  : 'text-[#15325B] hover:bg-white/75'
              }`}
            >
              Maps ({unlockedMapsCount}/{GAME_MAP_ORDER.length})
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={storeTab === 'birds'}
              onClick={() => {
                setStoreTab('birds');
                setFeedbackMsg(null);
              }}
              className={`min-h-[40px] rounded-lg text-xs sm:text-sm font-black whitespace-nowrap cursor-pointer transition-colors ${
                storeTab === 'birds'
                  ? 'bg-[#15325B] text-white shadow-sm'
                  : 'text-[#15325B] hover:bg-white/75'
              }`}
            >
              Birds ({unlockedGarageCount + unlockedShopCount}/{totalBirdsCount})
            </button>
          </div>

          {storeTab === 'maps' ? (
            <>
              <div className="mt-2.5 px-3 py-2 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/12">
                <div className="flex items-center justify-between gap-2 text-[11px] sm:text-[11.5px] font-extrabold">
                  <div className="flex items-center gap-1.5 min-w-0">
                    <span className="px-1.5 py-0.5 rounded bg-[#15325B] text-white text-[10px] font-black shrink-0 tabular-nums">
                      LV {level}
                    </span>
                    <span className="truncate">{rankTitle}</span>
                  </div>
                  <span className="text-[#475569] tabular-nums shrink-0">
                    {intoLevel}/{spanLevel} pillars ({remainingPillars} to Lv {level + 1})
                  </span>
                </div>
                <div className="mt-1.5 h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                  <div
                    className="h-full rounded-full bg-[#0284C7] transition-all duration-300"
                    style={{ width: `${levelPct}%` }}
                  />
                </div>
              </div>

              <div className="mt-2 flex items-center gap-1.5 overflow-x-auto no-scrollbar pb-0.5">
                <button
                  type="button"
                  onClick={() => setMapFilter('all')}
                  className={`px-3 py-1.5 min-h-[34px] rounded-lg text-[11px] font-extrabold shrink-0 whitespace-nowrap cursor-pointer border ${
                    mapFilter === 'all'
                      ? 'bg-[#15325B] text-white border-[#15325B]'
                      : 'bg-[#F1F5F9] text-[#15325B] border-[#1E3A5F]/12'
                  }`}
                >
                  All ({GAME_MAP_ORDER.length})
                </button>
                <button
                  type="button"
                  onClick={() => setMapFilter('unlocked')}
                  className={`px-3 py-1.5 min-h-[34px] rounded-lg text-[11px] font-extrabold shrink-0 whitespace-nowrap cursor-pointer border ${
                    mapFilter === 'unlocked'
                      ? 'bg-[#15325B] text-white border-[#15325B]'
                      : 'bg-[#F1F5F9] text-[#15325B] border-[#1E3A5F]/12'
                  }`}
                >
                  Unlocked ({unlockedMapsCount})
                </button>
                {MAP_TIER_ORDER.map((tierId) => {
                  const tier = MAP_TIERS[tierId];
                  const isSelected = mapFilter === tierId;
                  return (
                    <button
                      key={tierId}
                      type="button"
                      onClick={() => setMapFilter(tierId)}
                      className={`px-3 py-1.5 min-h-[34px] rounded-lg text-[11px] font-extrabold shrink-0 whitespace-nowrap cursor-pointer border transition-colors ${
                        isSelected
                          ? 'bg-[#15325B] text-white border-[#15325B]'
                          : 'bg-[#F1F5F9] text-[#15325B] border-[#1E3A5F]/12 hover:bg-[#E2E8F0]'
                      }`}
                    >
                      {tier.label}
                    </button>
                  );
                })}
              </div>
            </>
          ) : (
            <>
              <div className="mt-2.5 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
                <p className="text-[11px] sm:text-[11.5px] font-extrabold text-[#166534] truncate">
                  Map #{currentMapCfg.stageNumber} {currentMapCfg.label} · Best Match:{' '}
                  {recommended.label}
                </p>
                <div
                  role="tablist"
                  aria-label="Bird Sections"
                  className="grid grid-cols-3 gap-1 p-1 rounded-xl bg-[#F1F5F9] border border-[#1E3A5F]/10 shrink-0"
                >
                  {(
                    [
                      { id: 'all', label: 'All Birds' },
                      { id: 'shop', label: 'Elite Shop' },
                      { id: 'garage', label: 'Fleet' },
                    ] as const
                  ).map((tab) => {
                    const active = birdsSection === tab.id;
                    return (
                      <button
                        key={tab.id}
                        type="button"
                        role="tab"
                        aria-selected={active}
                        onClick={() => setBirdsSection(tab.id)}
                        className={`px-3 py-1.5 min-h-[34px] rounded-lg text-[11.5px] font-extrabold whitespace-nowrap cursor-pointer transition-colors ${
                          active
                            ? 'bg-[#15325B] text-white shadow-sm'
                            : 'text-[#15325B] hover:bg-white/75'
                        }`}
                      >
                        {tab.label}
                      </button>
                    );
                  })}
                </div>
              </div>

              <div className="mt-2 flex items-center gap-1.5 overflow-x-auto no-scrollbar pb-0.5">
                <button
                  type="button"
                  onClick={() => setRarityFilter('all')}
                  className={`px-3 py-1.5 min-h-[32px] rounded-lg text-[11px] font-extrabold shrink-0 whitespace-nowrap cursor-pointer border ${
                    rarityFilter === 'all'
                      ? 'bg-[#15325B] text-white border-[#15325B]'
                      : 'bg-[#F1F5F9] text-[#15325B] border-[#1E3A5F]/12'
                  }`}
                >
                  All Rarities
                </button>
                {BIRD_RARITY_ORDER.map((rKey) => {
                  const r = BIRD_RARITIES[rKey];
                  const isSelected = rarityFilter === rKey;
                  return (
                    <button
                      key={rKey}
                      type="button"
                      onClick={() => setRarityFilter(rKey)}
                      className="px-3 py-1.5 min-h-[32px] rounded-lg text-[11px] font-extrabold shrink-0 whitespace-nowrap cursor-pointer border transition-colors"
                      style={{
                        backgroundColor: isSelected ? r.color : r.bgColor,
                        color: isSelected ? '#FFFFFF' : r.color,
                        borderColor: isSelected ? r.color : r.borderColor,
                      }}
                    >
                      {r.label}
                    </button>
                  );
                })}
              </div>
            </>
          )}
        </div>
      </div>

      {feedbackMsg && (
        <div className="max-w-5xl mx-auto w-full px-3.5 sm:px-4 pt-2.5 shrink-0">
          <div
            className={`px-3 py-2 rounded-xl text-white text-xs font-extrabold text-center ${
              feedbackMsg.isError ? 'bg-[#15325B]' : 'bg-[#0284C7]'
            }`}
          >
            {feedbackMsg.text}
          </div>
        </div>
      )}

      {/* Store Scroll Area */}
      <div className="flex-1 overflow-y-auto p-3.5 sm:p-4">
        {storeTab === 'maps' ? (
          <div className="max-w-5xl mx-auto grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3.5 sm:gap-4">
            {visibleMaps.map((mapKey) => {
              const map = getMapConfig(mapKey);
              const unlocked = isMapUnlocked(mapKey, unlockedMaps);
              const active = unlocked && selectedMap === mapKey;
              const birdMatches = map.recommendedBird === selectedBird;
              const recBird = BIRD_SKINS[map.recommendedBird];
              const price = map.diamondPrice;
              const canAfford = diamonds >= price;
              const deficit = Math.max(0, price - diamonds);
              const pct =
                price <= 0
                  ? 100
                  : Math.min(100, Math.round((diamonds / price) * 100));

              return (
                <div
                  key={mapKey}
                  className={`text-left rounded-[18px] bg-white overflow-hidden shadow-[0_4px_14px_rgba(15,39,68,0.08)] flex flex-col justify-between transition-all ${
                    justUnlockedId === mapKey ? 'animate-unlock-pop ' : ''
                  }${
                    active
                      ? 'border-2 border-[#0EA5E9]'
                      : 'border border-[#1E3A5F]/15'
                  }`}
                >
                  <div>
                    <div
                      className="relative h-28 w-full overflow-hidden"
                      style={{
                        background: `linear-gradient(180deg, ${map.skyColors[0]}, ${map.skyColors[1]}, ${map.skyColors[2]}, ${map.skyColors[3]})`,
                      }}
                    >
                      <MiniMapPreviewSvg map={map} />

                      <span className="absolute top-2 left-2 px-2 py-0.5 rounded-lg bg-[#15325B]/85 text-white text-[10px] font-black tabular-nums">
                        Stage #{map.stageNumber}
                      </span>

                      <span className="absolute bottom-2 left-2 px-2 py-0.5 rounded-md bg-black/55 text-white text-[9.5px] font-extrabold backdrop-blur-[2px]">
                        {map.traitLabel}
                      </span>

                      {!unlocked && (
                        <div className="absolute inset-0 bg-[#15325B]/45 flex items-center justify-center">
                          <span className="inline-flex items-center gap-1 px-3 py-1.5 rounded-xl bg-[#15325B]/92 border border-white/40 text-white text-xs font-black tabular-nums">
                            <span>🔒 {price.toLocaleString()}</span>
                            <DiamondIcon size={13} />
                          </span>
                        </div>
                      )}

                      {active && (
                        <span className="absolute top-2 right-2 px-2 py-0.5 rounded-lg bg-[#0EA5E9] text-white text-[10px] font-black">
                          SELECTED
                        </span>
                      )}
                    </div>

                    <div className="p-3 pb-0">
                      <div className="flex items-center justify-between gap-2">
                        <span className="text-[14.5px] font-black text-[#15325B] truncate">
                          {map.label}
                        </span>
                        <span
                          className={`inline-flex items-center gap-1 text-xs font-black shrink-0 tabular-nums ${
                            unlocked
                              ? 'text-[#10B981]'
                              : canAfford
                                ? 'text-[#0284C7]'
                                : 'text-[#64748B]'
                          }`}
                        >
                          {price === 0 ? (
                            'Starter'
                          ) : unlocked ? (
                            'Unlocked'
                          ) : (
                            <>
                              <span>{price.toLocaleString()}</span>
                              <DiamondIcon size={12} />
                            </>
                          )}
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
                    </div>
                  </div>

                  <div className="p-3 pt-2">
                    {!unlocked ? (
                      <div className="space-y-2">
                        <div className="h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                          <div
                            className="h-full rounded-full bg-[#0284C7]"
                            style={{ width: `${pct}%` }}
                          />
                        </div>
                        <button
                          type="button"
                          onClick={() => handleMapAction(mapKey)}
                          className={`w-full min-h-[38px] flex items-center justify-center gap-1 rounded-xl text-xs font-black tabular-nums transition-transform active:scale-[0.98] cursor-pointer ${
                            canAfford
                              ? 'bg-[#0284C7] hover:bg-[#0369A1] text-white'
                              : 'bg-[#F1F5F9] text-[#64748B] border border-[#1E3A5F]/15'
                          }`}
                        >
                          {canAfford ? (
                            <>
                              <span>Unlock · {price.toLocaleString()}</span>
                              <DiamondIcon size={13} />
                            </>
                          ) : (
                            <>
                              <span>Need {deficit.toLocaleString()} more</span>
                              <DiamondIcon size={12} />
                            </>
                          )}
                        </button>
                      </div>
                    ) : (
                      <button
                        type="button"
                        onClick={() => handleMapAction(mapKey)}
                        className={`w-full min-h-[38px] flex items-center justify-center rounded-xl text-xs font-black text-white cursor-pointer transition-transform active:scale-[0.98] ${
                          active ? 'bg-[#15325B]' : 'bg-[#0EA5E9] hover:bg-[#0284C7]'
                        }`}
                      >
                        {active ? 'Selected · Play' : 'Select Map'}
                      </button>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        ) : (
          <div className="max-w-5xl mx-auto space-y-5">
            {(birdsSection === 'all' || birdsSection === 'shop') && (
              <BirdShop
                diamonds={diamonds}
                purchasedBirds={purchasedBirds}
                selectedPremiumSkin={selectedPremiumSkin}
                shopFeedback={
                  feedbackMsg && !feedbackMsg.isError ? feedbackMsg.text : null
                }
                justUnlockedSkin={justUnlockedId as PremiumBirdSkin | null}
                rarityFilter={rarityFilter}
                birdUpgrades={birdUpgrades}
                onPurchasePremiumSkin={handleBuyPremium}
                onUpgradePremiumSkin={(skin) =>
                  handleUpgrade(skin, PREMIUM_BIRD_SKINS[skin].label)
                }
                onSelectPremiumSkin={(skin) => {
                  setFeedbackMsg(null);
                  onSelectPremiumSkin(skin);
                }}
                onInspectSkin={(skin) =>
                  openInspectModal({ kind: 'elite', skin })
                }
              />
            )}

            {(birdsSection === 'all' || birdsSection === 'garage') &&
              visibleGarageBirds.length > 0 && (
                <section aria-label="Biome Birds Fleet" className="space-y-3">
                  <div className="flex items-baseline justify-between gap-2 px-0.5">
                    <h3 className="text-[15px] sm:text-base font-black tracking-wide text-[#15325B]">
                      BIOME FLEET
                    </h3>
                    <span className="inline-flex items-center gap-1 text-[11px] font-bold text-[#64748B] tabular-nums">
                      <span>Unlock permanently with</span>
                      <DiamondIcon size={12} />
                      <span>Diamonds</span>
                    </span>
                  </div>

                  <div className="grid grid-cols-1 md:grid-cols-2 gap-3.5 sm:gap-4">
                    {visibleGarageBirds.map((skinKey) => {
                      const skin = BIRD_SKINS[skinKey];
                      const rarity = BIRD_RARITIES[skin.rarity];
                      const unlocked = isBirdUnlocked(skinKey, purchasedBirds);
                      const upgradeLevel = getBirdUpgradeLevel(
                        skinKey,
                        birdUpgrades
                      );
                      const resolved = resolveActiveBirdCapabilities(
                        skinKey,
                        null,
                        upgradeLevel
                      );
                      const upgradeCost = getBirdUpgradeCost(upgradeLevel);
                      const isMaxUpgrade =
                        upgradeLevel >= MAX_BIRD_UPGRADE_LEVEL;
                      const canUpgrade =
                        unlocked && !isMaxUpgrade && diamonds >= upgradeCost;

                      const active =
                        unlocked &&
                        selectedPremiumSkin === null &&
                        selectedBird === skinKey;
                      const isMapBest =
                        currentMapCfg.recommendedBird === skinKey;
                      const price = skin.diamondPrice;
                      const canAfford = diamonds >= price;
                      const deficit = Math.max(0, price - diamonds);
                      const pct =
                        price <= 0
                          ? 100
                          : Math.min(100, Math.round((diamonds / price) * 100));

                      const glidePct = Math.round(
                        Math.max(
                          0.25,
                          Math.min(1, (1.15 - resolved.gravityScale) / 0.45)
                        ) * 100
                      );
                      const speedPct = Math.round(
                        Math.max(
                          0.25,
                          Math.min(1, (resolved.speedScale - 0.85) / 0.4)
                        ) * 100
                      );
                      const agilityPct = Math.round(
                        Math.max(
                          0.25,
                          Math.min(1, (1.05 - resolved.hitRadiusScale) / 0.32)
                        ) * 100
                      );
                      const magnetPct = Math.round(
                        Math.max(
                          0.25,
                          Math.min(1, (resolved.coinMagnetScale - 0.85) / 1.3)
                        ) * 100
                      );

                      return (
                        <div
                          key={skinKey}
                          className={`text-left rounded-[18px] bg-white p-3.5 shadow-[0_4px_14px_rgba(15,39,68,0.08)] flex flex-col justify-between transition-all ${
                            justUnlockedId === skinKey ? 'animate-unlock-pop ' : ''
                          }${
                            active
                              ? 'border-2 border-[#0EA5E9]'
                              : isMapBest
                                ? 'border-2 border-[#22C55E]'
                                : 'border border-[#1E3A5F]/15'
                          }`}
                        >
                          <div>
                            <div className="flex items-center gap-3">
                              <button
                                type="button"
                                onClick={() =>
                                  openInspectModal({
                                    kind: 'fleet',
                                    bird: skinKey,
                                  })
                                }
                                title={`Inspect ${skin.label} in 3D`}
                                aria-label={`Inspect ${skin.label} in 3D`}
                                className="relative rounded-xl border flex items-center justify-center shrink-0 cursor-pointer transition-transform hover:scale-105 active:scale-95"
                                style={{
                                  backgroundColor: `${skin.accentGlow}22`,
                                  borderColor: `${skin.primaryMid}44`,
                                }}
                              >
                                <BirdThumbCanvas bird={skinKey} />
                                <span className="absolute bottom-0.5 right-0.5 px-1 rounded bg-[#15325B]/80 text-white text-[8px] font-black leading-tight">
                                  3D
                                </span>
                              </button>
                              <div className="min-w-0 flex-1">
                                <div className="flex items-center justify-between gap-2">
                                  <span className="text-[15px] font-black text-[#15325B] truncate">
                                    {skin.label}
                                  </span>
                                  <span
                                    className="px-1.5 py-0.5 rounded text-[10px] font-black shrink-0 border"
                                    style={{
                                      backgroundColor: rarity.bgColor,
                                      color: rarity.color,
                                      borderColor: rarity.borderColor,
                                    }}
                                  >
                                    {rarity.label}
                                  </span>
                                </div>
                                <div className="mt-0.5 flex items-center justify-between gap-2">
                                  <p className="text-[11px] font-bold text-[#475569] truncate">
                                    {skin.role} · {skin.homeBiomeName}
                                  </p>
                                  <span
                                    className={`inline-flex items-center gap-1 text-xs font-black shrink-0 tabular-nums ${
                                      unlocked
                                        ? 'text-[#10B981]'
                                        : canAfford
                                          ? 'text-[#0284C7]'
                                          : 'text-[#64748B]'
                                    }`}
                                  >
                                    {price === 0 ? (
                                      upgradeLevel > 0 ? (
                                        `Starter · Lv${upgradeLevel}`
                                      ) : (
                                        'Starter'
                                      )
                                    ) : unlocked ? (
                                      upgradeLevel > 0 ? (
                                        `Unlocked · Lv${upgradeLevel}`
                                      ) : (
                                        'Unlocked'
                                      )
                                    ) : (
                                      <>
                                        <span>{price.toLocaleString()}</span>
                                        <DiamondIcon size={12} />
                                      </>
                                    )}
                                  </span>
                                </div>
                                {isMapBest && (
                                  <p className="mt-0.5 text-[10.5px] font-black text-[#15803D] truncate">
                                    ★ Best Match for {currentMapCfg.label}
                                  </p>
                                )}
                              </div>
                            </div>

                            <p className="mt-2.5 text-[11.5px] font-bold text-[#334155] truncate">
                              {skin.capabilitySummary}
                            </p>

                            <div className="mt-2 grid grid-cols-2 gap-x-3 gap-y-1.5 text-[10px] font-extrabold text-[#475569]">
                              <div className="flex items-center gap-1.5">
                                <span className="w-10">Glide</span>
                                <div className="flex-1 h-1.5 rounded bg-[#E2E8F0] overflow-hidden">
                                  <div
                                    className="h-full bg-[#0EA5E9]"
                                    style={{ width: `${glidePct}%` }}
                                  />
                                </div>
                              </div>
                              <div className="flex items-center gap-1.5">
                                <span className="w-10">Speed</span>
                                <div className="flex-1 h-1.5 rounded bg-[#E2E8F0] overflow-hidden">
                                  <div
                                    className="h-full bg-[#F59E0B]"
                                    style={{ width: `${speedPct}%` }}
                                  />
                                </div>
                              </div>
                              <div className="flex items-center gap-1.5">
                                <span className="w-10">Agility</span>
                                <div className="flex-1 h-1.5 rounded bg-[#E2E8F0] overflow-hidden">
                                  <div
                                    className="h-full bg-[#10B981]"
                                    style={{ width: `${agilityPct}%` }}
                                  />
                                </div>
                              </div>
                              <div className="flex items-center gap-1.5">
                                <span className="w-10">Magnet</span>
                                <div className="flex-1 h-1.5 rounded bg-[#E2E8F0] overflow-hidden">
                                  <div
                                    className="h-full bg-[#D97706]"
                                    style={{ width: `${magnetPct}%` }}
                                  />
                                </div>
                              </div>
                            </div>

                            <p className="mt-2 text-[10.5px] font-bold text-[#64748B] tabular-nums">
                              {resolved.coinMagnetScale.toFixed(2)}x Coin Magnet ·{' '}
                              {resolved.gravityScale.toFixed(2)}x Glide ·{' '}
                              {resolved.speedScale.toFixed(2)}x Speed
                              {upgradeLevel > 0 ? ` · Up Lv${upgradeLevel}/5` : ''}
                            </p>
                          </div>

                          {!unlocked ? (
                            <div className="mt-2.5 space-y-2">
                              <div className="h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                                <div
                                  className="h-full rounded-full bg-[#0284C7]"
                                  style={{ width: `${pct}%` }}
                                />
                              </div>
                              <button
                                type="button"
                                onClick={() => handleBuyGarageBird(skinKey)}
                                className={`w-full min-h-[44px] rounded-xl text-xs font-black whitespace-nowrap flex items-center justify-center gap-1 transition-transform active:scale-[0.98] cursor-pointer ${
                                  canAfford
                                    ? 'bg-[#0284C7] hover:bg-[#0369A1] text-white'
                                    : 'bg-[#F1F5F9] text-[#64748B] border border-[#1E3A5F]/15'
                                }`}
                              >
                                {canAfford ? (
                                  <>
                                    <span>Unlock · {price.toLocaleString()}</span>
                                    <DiamondIcon size={13} />
                                  </>
                                ) : (
                                  <>
                                    <span>Need {deficit.toLocaleString()}</span>
                                    <DiamondIcon size={12} />
                                    <span>
                                      ({diamonds}/{price})
                                    </span>
                                  </>
                                )}
                              </button>
                            </div>
                          ) : (
                            <div className="mt-2.5 flex items-center gap-2">
                              <button
                                type="button"
                                onClick={() => {
                                  setFeedbackMsg(null);
                                  onSelectBird(skinKey);
                                }}
                                className={`flex-1 min-h-[44px] flex items-center justify-center rounded-xl text-xs font-black text-white whitespace-nowrap active:scale-[0.98] transition-transform cursor-pointer ${
                                  active
                                    ? 'bg-[#15325B]'
                                    : 'bg-[#0EA5E9] hover:bg-[#0284C7]'
                                }`}
                              >
                                {active ? 'Equipped · Fly' : 'Select Bird'}
                              </button>
                              <button
                                type="button"
                                disabled={isMaxUpgrade}
                                onClick={() => handleUpgrade(skinKey, skin.label)}
                                className={`px-3 min-h-[44px] rounded-xl text-[11.5px] font-black whitespace-nowrap flex items-center justify-center gap-1 cursor-pointer shrink-0 ${
                                  isMaxUpgrade
                                    ? 'bg-[#ECFDF5] text-[#15803D] border border-[#10B981] cursor-default'
                                    : canUpgrade
                                      ? 'bg-[#0284C7] hover:bg-[#0369A1] text-white'
                                      : 'bg-[#F1F5F9] text-[#64748B] border border-[#1E3A5F]/15'
                                }`}
                              >
                                {isMaxUpgrade ? (
                                  'MAX Lv5'
                                ) : (
                                  <>
                                    <span>Up +1 · {upgradeCost}</span>
                                    <DiamondIcon size={12} />
                                  </>
                                )}
                              </button>
                            </div>
                          )}
                        </div>
                      );
                    })}
                  </div>
                </section>
              )}
          </div>
        )}
      </div>

      {/* Interactive 3D Bird Rotation Inspection Modal */}
      {inspectTarget && (() => {
        const isElite = inspectTarget.kind === 'elite';
        const birdId = isElite ? inspectTarget.skin : inspectTarget.bird;
        const cfg = isElite
          ? PREMIUM_BIRD_SKINS[inspectTarget.skin]
          : BIRD_SKINS[inspectTarget.bird];
        const rarity = BIRD_RARITIES[cfg.rarity];
        const unlocked = isElite
          ? isPremiumSkinUnlocked(inspectTarget.skin, purchasedBirds)
          : isBirdUnlocked(inspectTarget.bird, purchasedBirds);
        const equipped = isElite
          ? selectedPremiumSkin === inspectTarget.skin
          : selectedPremiumSkin === null && selectedBird === inspectTarget.bird;
        const upgradeLevel = getBirdUpgradeLevel(birdId, birdUpgrades);
        const resolved = resolveActiveBirdCapabilities(
          isElite ? 'skyCap' : inspectTarget.bird,
          isElite ? inspectTarget.skin : null,
          upgradeLevel
        );
        const upgradeCost = getBirdUpgradeCost(upgradeLevel);
        const isMaxUpgrade = upgradeLevel >= MAX_BIRD_UPGRADE_LEVEL;

        const glidePct = Math.round(
          Math.max(0.25, Math.min(1, (1.15 - resolved.gravityScale) / 0.45)) * 100
        );
        const speedPct = Math.round(
          Math.max(0.25, Math.min(1, (resolved.speedScale - 0.85) / 0.4)) * 100
        );
        const agilityPct = Math.round(
          Math.max(0.25, Math.min(1, (1.05 - resolved.hitRadiusScale) / 0.32)) * 100
        );
        const magnetPct = Math.round(
          Math.max(0.25, Math.min(1, (resolved.coinMagnetScale - 0.85) / 1.3)) * 100
        );

        return (
          <div
            className="fixed inset-0 z-50 bg-[#0F2744]/55 backdrop-blur-sm flex items-center justify-center p-4 animate-modal-in"
            onClick={() => setInspectTarget(null)}
          >
            <div
              className="w-full max-w-md rounded-2xl bg-white border border-[#1E3A5F]/15 shadow-[0_24px_60px_rgba(15,39,68,0.36)] p-4 sm:p-5 max-h-[92dvh] overflow-y-auto"
              onClick={(e) => e.stopPropagation()}
            >
              <div className="flex items-start justify-between gap-2">
                <div className="min-w-0">
                  <div className="flex items-center gap-2">
                    <span
                      className="px-2 py-0.5 rounded text-[10px] font-black border"
                      style={{
                        backgroundColor: rarity.bgColor,
                        color: rarity.color,
                        borderColor: rarity.borderColor,
                      }}
                    >
                      {rarity.label}
                    </span>
                    <span className="text-[11px] font-extrabold text-[#64748B] truncate">
                      {isElite
                        ? (cfg as (typeof PREMIUM_BIRD_SKINS)[PremiumBirdSkin]).role
                        : `${(cfg as (typeof BIRD_SKINS)[BirdSkin]).role} · ${(cfg as (typeof BIRD_SKINS)[BirdSkin]).homeBiomeName}`}
                    </span>
                  </div>
                  <h3 className="mt-1 text-xl font-black text-[#15325B] truncate">
                    {cfg.label}
                    {upgradeLevel > 0 ? ` +${upgradeLevel}` : ''}
                  </h3>
                </div>
                <button
                  type="button"
                  onClick={() => setInspectTarget(null)}
                  className="w-9 h-9 rounded-xl bg-slate-100 hover:bg-slate-200 text-[#15325B] font-black flex items-center justify-center cursor-pointer shrink-0"
                  aria-label="Close 3D Bird Inspector"
                >
                  ✕
                </button>
              </div>

              <div
                onPointerDown={(e) => {
                  dragStateRef.current = {
                    active: true,
                    lastX: e.clientX,
                    lastY: e.clientY,
                  };
                  e.currentTarget.setPointerCapture(e.pointerId);
                }}
                onPointerMove={(e) => {
                  if (!dragStateRef.current.active) return;
                  const dx = e.clientX - dragStateRef.current.lastX;
                  const dy = e.clientY - dragStateRef.current.lastY;
                  dragStateRef.current.lastX = e.clientX;
                  dragStateRef.current.lastY = e.clientY;
                  setInspectYaw((prev) =>
                    Math.max(-0.95, Math.min(0.95, prev + dx * 0.012))
                  );
                  setInspectPitch((prev) =>
                    Math.max(-0.65, Math.min(0.65, prev + dy * 0.01))
                  );
                }}
                onPointerUp={(e) => {
                  dragStateRef.current.active = false;
                  if (e.currentTarget.hasPointerCapture(e.pointerId)) {
                    e.currentTarget.releasePointerCapture(e.pointerId);
                  }
                }}
                onPointerCancel={() => {
                  dragStateRef.current.active = false;
                }}
                className="mt-3 relative rounded-2xl border border-[#1E3A5F]/15 bg-gradient-to-b from-[#E0F2FE] via-[#F0F9FF] to-[#FFFFFF] py-2 touch-none cursor-grab active:cursor-grabbing select-none"
              >
                <InteractiveBirdInspectCanvas
                  target={inspectTarget}
                  yaw={inspectYaw}
                  pitch={inspectPitch}
                />
                <div className="flex items-center justify-between px-3 pb-1 text-[10.5px] font-bold text-[#475569]">
                  <span>Drag to rotate &amp; tilt 3D bird</span>
                  <button
                    type="button"
                    onClick={() => {
                      setInspectYaw(0.24);
                      setInspectPitch(0.06);
                    }}
                    className="px-2 py-0.5 rounded-md bg-white border border-[#1E3A5F]/15 text-[#15325B] font-extrabold cursor-pointer hover:bg-slate-50"
                  >
                    Reset View
                  </button>
                </div>
              </div>

              <p className="mt-3 text-xs font-bold text-[#334155]">
                {cfg.capabilitySummary}
              </p>

              <div className="mt-2.5 grid grid-cols-2 gap-x-4 gap-y-2 text-[11px] font-extrabold text-[#475569]">
                <div>
                  <div className="flex justify-between mb-1">
                    <span>Glide</span>
                    <span className="tabular-nums">{glidePct}%</span>
                  </div>
                  <div className="h-2 rounded bg-[#E2E8F0] overflow-hidden">
                    <div className="h-full bg-[#0EA5E9]" style={{ width: `${glidePct}%` }} />
                  </div>
                </div>
                <div>
                  <div className="flex justify-between mb-1">
                    <span>Speed</span>
                    <span className="tabular-nums">{speedPct}%</span>
                  </div>
                  <div className="h-2 rounded bg-[#E2E8F0] overflow-hidden">
                    <div className="h-full bg-[#F59E0B]" style={{ width: `${speedPct}%` }} />
                  </div>
                </div>
                <div>
                  <div className="flex justify-between mb-1">
                    <span>Agility</span>
                    <span className="tabular-nums">{agilityPct}%</span>
                  </div>
                  <div className="h-2 rounded bg-[#E2E8F0] overflow-hidden">
                    <div className="h-full bg-[#10B981]" style={{ width: `${agilityPct}%` }} />
                  </div>
                </div>
                <div>
                  <div className="flex justify-between mb-1">
                    <span>Magnet</span>
                    <span className="tabular-nums">{magnetPct}%</span>
                  </div>
                  <div className="h-2 rounded bg-[#E2E8F0] overflow-hidden">
                    <div className="h-full bg-[#D97706]" style={{ width: `${magnetPct}%` }} />
                  </div>
                </div>
              </div>

              <div className="mt-4 flex items-center gap-2">
                {!unlocked ? (
                  <button
                    type="button"
                    onClick={() => {
                      setInspectTarget(null);
                      if (isElite) {
                        handleBuyPremium(inspectTarget.skin);
                      } else {
                        handleBuyGarageBird(inspectTarget.bird);
                      }
                    }}
                    className={`flex-1 min-h-[44px] rounded-xl text-xs font-black flex items-center justify-center gap-1.5 cursor-pointer ${
                      diamonds >= cfg.diamondPrice
                        ? 'bg-[#0284C7] hover:bg-[#0369A1] text-white'
                        : 'bg-[#F1F5F9] text-[#64748B] border border-[#1E3A5F]/15'
                    }`}
                  >
                    <span>Unlock · {cfg.diamondPrice.toLocaleString()}</span>
                    <DiamondIcon size={13} />
                  </button>
                ) : (
                  <>
                    <button
                      type="button"
                      onClick={() => {
                        setInspectTarget(null);
                        if (isElite) {
                          setFeedbackMsg(null);
                          onSelectPremiumSkin(inspectTarget.skin);
                        } else {
                          setFeedbackMsg(null);
                          onSelectBird(inspectTarget.bird);
                        }
                      }}
                      className={`flex-1 min-h-[44px] rounded-xl text-xs font-black text-white cursor-pointer ${
                        equipped ? 'bg-[#15325B]' : 'bg-[#0EA5E9] hover:bg-[#0284C7]'
                      }`}
                    >
                      {equipped ? 'Equipped · Fly' : 'Equip Bird'}
                    </button>
                    <button
                      type="button"
                      disabled={isMaxUpgrade}
                      onClick={() => {
                        setInspectTarget(null);
                        handleUpgrade(birdId, cfg.label);
                      }}
                      className={`px-3.5 min-h-[44px] rounded-xl text-xs font-black flex items-center justify-center gap-1 cursor-pointer shrink-0 ${
                        isMaxUpgrade
                          ? 'bg-[#ECFDF5] text-[#15803D] border border-[#10B981] cursor-default'
                          : diamonds >= upgradeCost
                            ? 'bg-[#0284C7] hover:bg-[#0369A1] text-white'
                            : 'bg-[#F1F5F9] text-[#64748B] border border-[#1E3A5F]/15'
                      }`}
                    >
                      {isMaxUpgrade ? (
                        'MAX Lv5'
                      ) : (
                        <>
                          <span>Up +1 · {upgradeCost}</span>
                          <DiamondIcon size={12} />
                        </>
                      )}
                    </button>
                  </>
                )}
              </div>
            </div>
          </div>
        );
      })()}

      {/* Explicit Diamond Purchase Confirmation Modal */}
      {pendingPurchase && (
        <div
          className="fixed inset-0 z-50 bg-[#0F2744]/55 backdrop-blur-sm flex items-center justify-center p-4 animate-modal-in"
          onClick={() => setPendingPurchase(null)}
        >
          <div
            className="w-full max-w-sm rounded-2xl bg-white border border-[#1E3A5F]/15 shadow-[0_24px_60px_rgba(15,39,68,0.34)] p-5"
            onClick={(e) => e.stopPropagation()}
          >
            <p className="text-[11px] font-black tracking-widest uppercase text-[#0284C7]">
              {pendingPurchase.kind === 'upgrade'
                ? 'Confirm Upgrade'
                : 'Confirm Unlock'}
            </p>
            <h3 className="mt-1 text-lg font-black text-[#15325B]">
              {pendingPurchase.label}
            </h3>
            <p className="text-xs font-bold text-[#64748B]">
              {pendingPurchase.category}
            </p>

            <div className="mt-4 rounded-xl bg-[#F8FAFC] border border-[#1E3A5F]/12 p-3 space-y-2 text-xs font-bold">
              <div className="flex items-center justify-between">
                <span className="text-[#64748B]">Cost</span>
                <span className="inline-flex items-center gap-1 font-black text-[#0284C7] tabular-nums">
                  <span>{pendingPurchase.cost.toLocaleString()}</span>
                  <DiamondIcon size={13} />
                </span>
              </div>
              <div className="flex items-center justify-between">
                <span className="text-[#64748B]">Current Balance</span>
                <span className="inline-flex items-center gap-1 font-black text-[#15325B] tabular-nums">
                  <span>{diamonds.toLocaleString()}</span>
                  <DiamondIcon size={13} />
                </span>
              </div>
              <div className="pt-2 border-t border-[#1E3A5F]/10 flex items-center justify-between">
                <span className="text-[#64748B]">Remaining After</span>
                <span className="inline-flex items-center gap-1 font-black text-[#15803D] tabular-nums">
                  <span>
                    {Math.max(0, diamonds - pendingPurchase.cost).toLocaleString()}
                  </span>
                  <DiamondIcon size={13} />
                </span>
              </div>
            </div>

            <div className="mt-4 grid grid-cols-2 gap-2.5">
              <button
                type="button"
                onClick={() => setPendingPurchase(null)}
                className="min-h-[44px] rounded-xl bg-[#F1F5F9] hover:bg-[#E2E8F0] text-[#15325B] text-xs font-black cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={executeConfirmedPurchase}
                className="min-h-[44px] rounded-xl bg-[#0284C7] hover:bg-[#0369A1] text-white text-xs font-black shadow-[0_3px_0_#075985] active:translate-y-0.5 cursor-pointer"
              >
                {pendingPurchase.kind === 'upgrade'
                  ? 'Confirm Upgrade'
                  : 'Confirm Unlock'}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
