import { useEffect, useRef, useState } from 'react';
import { drawCool3DBird } from '../game/renderer3d';
import {
  BIRD_RARITIES,
  BIRD_RARITY_ORDER,
  BIRD_SKIN_ORDER,
  BIRD_SKINS,
  BirdRarity,
  BirdSkin,
  GameMap,
  getBirdUpgradeCost,
  getBirdUpgradeLevel,
  getHeartMasteryTier,
  getMapConfig,
  getNextHeartMasteryThreshold,
  isBirdUnlocked,
  isPremiumSkinUnlocked,
  MAX_BIRD_UPGRADE_LEVEL,
  PREMIUM_BIRD_SKIN_ORDER,
  PREMIUM_BIRD_SKINS,
  PremiumBirdSkin,
  resolveActiveBirdCapabilities,
} from '../game/types';
import { BirdShop } from './BirdShop';
import { DiamondIcon } from './DiamondIcon';

type BirdsTab = 'all' | 'shop' | 'garage';

interface BirdsScreenProps {
  selectedBird: BirdSkin;
  selectedPremiumSkin: PremiumBirdSkin | null;
  selectedMap: GameMap;
  diamonds: number;
  totalHearts: number;
  purchasedBirds: string[];
  birdUpgrades: Record<string, number>;
  onSelectBird: (bird: BirdSkin) => void;
  onSelectPremiumSkin: (skin: PremiumBirdSkin) => void;
  onPurchaseBird: (bird: BirdSkin) => boolean;
  onPurchasePremiumSkin: (skin: PremiumBirdSkin) => boolean;
  onUpgradeBird: (birdId: string, label: string) => boolean;
  onBack: () => void;
}

function BirdThumbCanvas({ bird }: { bird: BirdSkin }) {
  const ref = useRef<HTMLCanvasElement | null>(null);
  useEffect(() => {
    const canvas = ref.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    drawCool3DBird(ctx, {
      x: canvas.width * 0.46,
      y: canvas.height * 0.56,
      angle: -0.08,
      wingPhase: 0.6,
      flapSquash: 0,
      hatBounce: 0,
      elapsedTime: 1.0,
      skin: BIRD_SKINS[bird],
      scale: 0.72,
    });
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

export function BirdsScreen({
  selectedBird,
  selectedPremiumSkin,
  selectedMap,
  diamonds,
  totalHearts,
  purchasedBirds,
  birdUpgrades,
  onSelectBird,
  onSelectPremiumSkin,
  onPurchaseBird,
  onPurchasePremiumSkin,
  onUpgradeBird,
  onBack,
}: BirdsScreenProps) {
  const [activeTab, setActiveTab] = useState<BirdsTab>('all');
  const [rarityFilter, setRarityFilter] = useState<BirdRarity | 'all'>('all');
  const [lockedHint, setLockedHint] = useState<string | null>(null);
  const [shopFeedback, setShopFeedback] = useState<string | null>(null);
  const [justUnlockedId, setJustUnlockedId] = useState<string | null>(null);
  const unlockingRef = useRef(false);
  const unlockAnimTimerRef = useRef<number | null>(null);

  useEffect(() => {
    return () => {
      if (unlockAnimTimerRef.current !== null) {
        window.clearTimeout(unlockAnimTimerRef.current);
      }
    };
  }, []);

  const triggerUnlockAnimation = (id: string) => {
    setJustUnlockedId(id);
    if (unlockAnimTimerRef.current !== null) {
      window.clearTimeout(unlockAnimTimerRef.current);
    }
    unlockAnimTimerRef.current = window.setTimeout(() => {
      setJustUnlockedId(null);
      unlockAnimTimerRef.current = null;
    }, 700);
  };

  const mapCfg = getMapConfig(selectedMap);
  const recommended = BIRD_SKINS[mapCfg.recommendedBird];
  const unlockedGarageCount = BIRD_SKIN_ORDER.filter((b) =>
    isBirdUnlocked(b, purchasedBirds)
  ).length;
  const unlockedShopCount = PREMIUM_BIRD_SKIN_ORDER.filter((s) =>
    isPremiumSkinUnlocked(s, purchasedBirds)
  ).length;

  const masteryTier = getHeartMasteryTier(totalHearts);
  const nextMasteryThreshold = getNextHeartMasteryThreshold(totalHearts);
  const masteryPct =
    nextMasteryThreshold === null
      ? 100
      : Math.min(100, Math.round((totalHearts / nextMasteryThreshold) * 100));

  const visibleGarageBirds = BIRD_SKIN_ORDER.filter(
    (b) => rarityFilter === 'all' || BIRD_SKINS[b].rarity === rarityFilter
  );

  const handleBuyPremium = (skin: PremiumBirdSkin) => {
    if (unlockingRef.current) return;
    const cfg = PREMIUM_BIRD_SKINS[skin];
    if (isPremiumSkinUnlocked(skin, purchasedBirds)) {
      onSelectPremiumSkin(skin);
      return;
    }
    if (diamonds < cfg.diamondPrice) {
      const deficit = cfg.diamondPrice - diamonds;
      setLockedHint(
        `Need ${deficit.toLocaleString()} more Diamonds (${diamonds.toLocaleString()}/${cfg.diamondPrice.toLocaleString()}) to unlock ${cfg.label}.`
      );
      return;
    }
    unlockingRef.current = true;
    try {
      const ok = onPurchasePremiumSkin(skin);
      if (ok) {
        setLockedHint(null);
        triggerUnlockAnimation(skin);
        setShopFeedback(
          `Bird Unlocked! ${cfg.label} (${BIRD_RARITIES[cfg.rarity].label}) equipped.`
        );
      }
    } finally {
      window.setTimeout(() => {
        unlockingRef.current = false;
      }, 220);
    }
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
      setLockedHint(
        `Need ${deficit.toLocaleString()} more Diamonds (${diamonds.toLocaleString()}/${cfg.diamondPrice.toLocaleString()}) to unlock ${cfg.label}.`
      );
      return;
    }
    unlockingRef.current = true;
    try {
      const ok = onPurchaseBird(birdKey);
      if (ok) {
        setLockedHint(null);
        triggerUnlockAnimation(birdKey);
        setShopFeedback(
          `Bird Unlocked! ${cfg.label} (${BIRD_RARITIES[cfg.rarity].label}) equipped.`
        );
      }
    } finally {
      window.setTimeout(() => {
        unlockingRef.current = false;
      }, 220);
    }
  };

  const handleUpgrade = (birdId: string, label: string) => {
    if (unlockingRef.current) return;
    const currentLv = getBirdUpgradeLevel(birdId, birdUpgrades);
    if (currentLv >= MAX_BIRD_UPGRADE_LEVEL) return;
    const cost = getBirdUpgradeCost(currentLv);
    if (diamonds < cost) {
      const deficit = cost - diamonds;
      setLockedHint(
        `Need ${deficit.toLocaleString()} more Diamonds to upgrade ${label} to Lv ${currentLv + 1} (${diamonds.toLocaleString()}/${cost.toLocaleString()}).`
      );
      return;
    }
    unlockingRef.current = true;
    try {
      const ok = onUpgradeBird(birdId, label);
      if (ok) {
        setLockedHint(null);
        triggerUnlockAnimation(birdId);
        setShopFeedback(
          `Upgraded ${label} to Lv ${currentLv + 1} for ${cost} Diamonds! Capability boosted.`
        );
      }
    } finally {
      window.setTimeout(() => {
        unlockingRef.current = false;
      }, 220);
    }
  };

  return (
    <div className="animate-screen-in absolute inset-0 z-[35] flex flex-col bg-[#EEF7FF] text-[#15325B] overflow-hidden pt-[env(safe-area-inset-top)] pb-[env(safe-area-inset-bottom)]">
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
                  BIRD UNLOCKING &amp; GARAGE
                </h2>
                <p className="text-[11px] sm:text-[11.5px] font-bold text-[#475569] truncate tabular-nums">
                  {unlockedGarageCount + unlockedShopCount}/
                  {BIRD_SKIN_ORDER.length + PREMIUM_BIRD_SKIN_ORDER.length}{' '}
                  Unlocked · Common · Rare · Epic · Legendary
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

          <div className="mt-2.5 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
            <p className="text-[11px] sm:text-[11.5px] font-extrabold text-[#166534] truncate">
              Map #{mapCfg.stageNumber} {mapCfg.label} · Best Match:{' '}
              {recommended.label}
            </p>

            {/* Section Tabs */}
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
                const active = activeTab === tab.id;
                return (
                  <button
                    key={tab.id}
                    type="button"
                    role="tab"
                    aria-selected={active}
                    onClick={() => setActiveTab(tab.id)}
                    className={`px-3 py-1.5 min-h-[36px] rounded-lg text-[11.5px] font-extrabold whitespace-nowrap cursor-pointer transition-colors ${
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

          {/* Rarity Filter Chips */}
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
        </div>
      </div>

      {(lockedHint || (shopFeedback && activeTab === 'garage')) && (
        <div className="max-w-5xl mx-auto w-full px-3.5 sm:px-4 pt-2.5 shrink-0">
          <div
            className={`px-3 py-2 rounded-xl text-white text-xs font-extrabold text-center ${
              lockedHint ? 'bg-[#15325B]' : 'bg-[#0284C7]'
            }`}
          >
            {lockedHint ?? shopFeedback}
          </div>
        </div>
      )}

      {/* Main Scroll Area */}
      <div className="flex-1 overflow-y-auto p-3.5 sm:p-4">
        <div className="max-w-5xl mx-auto space-y-5">
          {/* Passive Lifeline Milestone Bonus (Hearts are lifelines only, never spent) */}
          <div className="rounded-[18px] bg-white border border-[#E5253A]/25 shadow-[0_4px_14px_rgba(15,39,68,0.06)] p-3.5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="px-2 py-0.5 rounded-lg bg-[#E5253A] text-white text-[10.5px] font-black tracking-wide">
                LIFELINE MASTERY TIER {masteryTier}/5
              </span>
              <span className="text-[11px] font-extrabold text-[#475569] tabular-nums">
                {nextMasteryThreshold !== null
                  ? `Next Milestone at ${nextMasteryThreshold} ♥ (${totalHearts}/${nextMasteryThreshold} ♥)`
                  : `Max Lifeline Mastery Active (${totalHearts} ♥)`}
              </span>
            </div>
            <p className="mt-1.5 text-[11px] font-bold text-[#15325B]">
              {masteryTier === 0
                ? 'Hearts are lifelines only (never spent). Earn lifeline ♥ milestones for passive Glide & Shield boosts, and spend rare Diamonds below to unlock or upgrade birds!'
                : `Passive Lifeline Bonus: +${(masteryTier * 0.08).toFixed(2)}s Shield · +${masteryTier * 5}% Magnet · -${(masteryTier * 1.5).toFixed(1)}% Hitbox${masteryTier >= 3 ? ' · +1 Max ♥' : ''}${masteryTier >= 4 ? ' · +1 Start ♥' : ''}`}
            </p>
            <div className="mt-2 h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
              <div
                className="h-full rounded-full bg-[#E5253A] transition-all duration-300"
                style={{ width: `${masteryPct}%` }}
              />
            </div>
          </div>

          {(activeTab === 'all' || activeTab === 'shop') && (
            <BirdShop
              diamonds={diamonds}
              totalHearts={totalHearts}
              purchasedBirds={purchasedBirds}
              selectedPremiumSkin={selectedPremiumSkin}
              shopFeedback={shopFeedback}
              justUnlockedSkin={justUnlockedId as PremiumBirdSkin | null}
              rarityFilter={rarityFilter}
              birdUpgrades={birdUpgrades}
              onPurchasePremiumSkin={handleBuyPremium}
              onUpgradePremiumSkin={(skin) =>
                handleUpgrade(skin, PREMIUM_BIRD_SKINS[skin].label)
              }
              onSelectPremiumSkin={(skin) => {
                setLockedHint(null);
                onSelectPremiumSkin(skin);
              }}
            />
          )}

          {(activeTab === 'all' || activeTab === 'garage') &&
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
                      totalHearts,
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
                    const isMapBest = mapCfg.recommendedBird === skinKey;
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
                        Math.min(1, (resolved.heartMagnetScale - 0.85) / 1.1)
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
                            <div
                              className="rounded-xl border flex items-center justify-center shrink-0"
                              style={{
                                backgroundColor: `${skin.accentGlow}22`,
                                borderColor: `${skin.primaryMid}44`,
                              }}
                            >
                              <BirdThumbCanvas bird={skinKey} />
                            </div>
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
                                  ★ Best Match for {mapCfg.label}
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
                                  className="h-full bg-[#E5253A]"
                                  style={{ width: `${magnetPct}%` }}
                                />
                              </div>
                            </div>
                          </div>

                          <p className="mt-2 text-[10.5px] font-bold text-[#64748B] tabular-nums">
                            Start {resolved.startingHearts}♥ · Max{' '}
                            {resolved.maxHearts}♥ ·{' '}
                            {resolved.invulnDuration.toFixed(2)}s Shield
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
                                setLockedHint(null);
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
      </div>
    </div>
  );
}
