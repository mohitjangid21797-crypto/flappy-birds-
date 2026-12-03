import { useEffect, useRef, useState } from 'react';
import { drawCool3DBird } from '../game/renderer3d';
import {
  BIRD_SKIN_ORDER,
  BIRD_SKINS,
  BirdSkin,
  GameMap,
  getAvailableHearts,
  getMapConfig,
  isBirdUnlocked,
  PREMIUM_BIRD_SKIN_ORDER,
  PREMIUM_BIRD_SKINS,
  PremiumBirdSkin,
} from '../game/types';
import { BirdShop } from './BirdShop';

type BirdsTab = 'all' | 'shop' | 'garage';

interface BirdsScreenProps {
  selectedBird: BirdSkin;
  selectedPremiumSkin: PremiumBirdSkin | null;
  selectedMap: GameMap;
  totalHearts: number;
  spentHearts: number;
  purchasedBirds: string[];
  onSelectBird: (bird: BirdSkin) => void;
  onSelectPremiumSkin: (skin: PremiumBirdSkin) => void;
  onPurchaseBird: (bird: BirdSkin, price: number) => boolean;
  onPurchasePremiumSkin: (skin: PremiumBirdSkin, price: number) => boolean;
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
  totalHearts,
  spentHearts,
  purchasedBirds,
  onSelectBird,
  onSelectPremiumSkin,
  onPurchaseBird,
  onPurchasePremiumSkin,
  onBack,
}: BirdsScreenProps) {
  const [activeTab, setActiveTab] = useState<BirdsTab>('all');
  const [lockedHint, setLockedHint] = useState<string | null>(null);
  const [shopFeedback, setShopFeedback] = useState<string | null>(null);

  const mapCfg = getMapConfig(selectedMap);
  const recommended = BIRD_SKINS[mapCfg.recommendedBird];
  const availableHearts = getAvailableHearts(totalHearts, spentHearts);
  const unlockedCount = BIRD_SKIN_ORDER.filter((b) =>
    isBirdUnlocked(b, totalHearts, purchasedBirds)
  ).length;

  const handleBuyPremium = (skin: PremiumBirdSkin, price: number) => {
    const cfg = PREMIUM_BIRD_SKINS[skin];
    if (availableHearts < price) {
      const deficit = price - availableHearts;
      setLockedHint(
        `Need ${deficit} more ♥ in your wallet (${availableHearts}/${price} ♥) to unlock ${cfg.label}.`
      );
      return;
    }
    const ok = onPurchasePremiumSkin(skin, price);
    if (ok) {
      setLockedHint(null);
      setShopFeedback(
        `Unlocked & Equipped ${cfg.label} for ${price} ♥!`
      );
    }
  };

  const handleBuyGarageBird = (birdKey: BirdSkin, price: number) => {
    const cfg = BIRD_SKINS[birdKey];
    if (availableHearts < price) {
      const deficit = price - availableHearts;
      setLockedHint(
        `Need ${deficit} more ♥ to buy ${cfg.label} early (${availableHearts}/${price} ♥) or earn ${Math.max(0, cfg.unlockHearts - totalHearts)} more lifetime ♥.`
      );
      return;
    }
    const ok = onPurchaseBird(birdKey, price);
    if (ok) {
      setLockedHint(null);
      setShopFeedback(`Bought & Equipped ${cfg.label} for ${price} ♥!`);
    }
  };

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
                  BIRD GARAGE
                </h2>
                <p className="text-[11px] sm:text-[11.5px] font-bold text-[#475569] truncate tabular-nums">
                  {unlockedCount}/{BIRD_SKIN_ORDER.length} Garage ·{' '}
                  {PREMIUM_BIRD_SKIN_ORDER.length} Shop Skins · Spend ♥ without
                  losing Level
                </p>
              </div>
            </div>

            <div className="text-right shrink-0 tabular-nums">
              <div className="text-sm font-black text-[#E5253A]">
                ♥ {availableHearts}
              </div>
              <div className="text-[10px] font-bold text-[#64748B]">
                Total {totalHearts} ♥
              </div>
            </div>
          </div>

          <div className="mt-2.5 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
            <p className="text-[11px] sm:text-[11.5px] font-extrabold text-[#166534] truncate">
              Map #{mapCfg.stageNumber} {mapCfg.label} ({mapCfg.biomeName}) ·
              Best Match: {recommended.label}
            </p>

            {/* Filter Tabs */}
            <div
              role="tablist"
              aria-label="Bird Sections"
              className="grid grid-cols-3 gap-1 p-1 rounded-xl bg-[#F1F5F9] border border-[#1E3A5F]/10 shrink-0"
            >
              {(
                [
                  { id: 'all', label: 'All' },
                  { id: 'shop', label: 'Bird Shop' },
                  { id: 'garage', label: 'Garage' },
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
        </div>
      </div>

      {lockedHint && (
        <div className="max-w-5xl mx-auto w-full px-3.5 sm:px-4 pt-2.5 shrink-0">
          <div className="px-3 py-2 rounded-xl bg-[#15325B] text-white text-xs font-extrabold text-center">
            {lockedHint}
          </div>
        </div>
      )}

      {/* Main Scroll Area */}
      <div className="flex-1 overflow-y-auto p-3.5 sm:p-4">
        <div className="max-w-5xl mx-auto space-y-5">
          {(activeTab === 'all' || activeTab === 'shop') && (
            <BirdShop
              totalHearts={totalHearts}
              spentHearts={spentHearts}
              purchasedBirds={purchasedBirds}
              selectedPremiumSkin={selectedPremiumSkin}
              shopFeedback={shopFeedback}
              onPurchasePremiumSkin={handleBuyPremium}
              onSelectPremiumSkin={(skin) => {
                setLockedHint(null);
                onSelectPremiumSkin(skin);
              }}
            />
          )}

          {(activeTab === 'all' || activeTab === 'garage') && (
            <section aria-label="Biome Birds Garage" className="space-y-3">
              <div className="flex items-baseline justify-between gap-2 px-0.5">
                <h3 className="text-[15px] sm:text-base font-black tracking-wide text-[#15325B]">
                  BIOME FLEET
                </h3>
                <span className="text-[11px] font-bold text-[#64748B] tabular-nums">
                  Earn lifetime ♥ or buy early with wallet ♥
                </span>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-3.5 sm:gap-4">
                {BIRD_SKIN_ORDER.map((skinKey) => {
                  const skin = BIRD_SKINS[skinKey];
                  const unlocked = isBirdUnlocked(
                    skinKey,
                    totalHearts,
                    purchasedBirds
                  );
                  const active =
                    unlocked &&
                    selectedPremiumSkin === null &&
                    selectedBird === skinKey;
                  const isMapBest = mapCfg.recommendedBird === skinKey;
                  const req = skin.unlockHearts;
                  const remaining = Math.max(0, req - totalHearts);
                  const canBuyEarly =
                    !unlocked &&
                    skin.shopPrice > 0 &&
                    availableHearts >= skin.shopPrice;
                  const pct =
                    req <= 0
                      ? 100
                      : Math.min(100, Math.round((totalHearts / req) * 100));

                  const glidePct = Math.round(
                    Math.max(
                      0.25,
                      Math.min(1, (1.15 - skin.gravityScale) / 0.4)
                    ) * 100
                  );
                  const speedPct = Math.round(
                    Math.max(0.25, Math.min(1, (skin.speedScale - 0.85) / 0.3)) *
                      100
                  );
                  const agilityPct = Math.round(
                    Math.max(
                      0.25,
                      Math.min(1, (1.05 - skin.hitRadiusScale) / 0.24)
                    ) * 100
                  );
                  const magnetPct = Math.round(
                    Math.max(
                      0.25,
                      Math.min(1, (skin.heartMagnetScale - 0.85) / 0.75)
                    ) * 100
                  );

                  return (
                    <div
                      key={skinKey}
                      className={`text-left rounded-[18px] bg-white p-3.5 shadow-[0_4px_14px_rgba(15,39,68,0.08)] flex flex-col justify-between ${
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
                                className={`text-xs font-black shrink-0 tabular-nums ${
                                  unlocked ? 'text-[#10B981]' : 'text-[#E5253A]'
                                }`}
                              >
                                {req === 0
                                  ? 'Starter'
                                  : unlocked
                                    ? 'Unlocked'
                                    : `${req} ♥`}
                              </span>
                            </div>
                            <p className="text-[11px] font-bold text-[#475569] truncate">
                              {skin.role} · Home: {skin.homeBiomeName}
                            </p>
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
                          Start {skin.startingHearts}♥ · Max {skin.maxHearts}♥ ·{' '}
                          {skin.invulnDuration.toFixed(1)}s Shield
                        </p>
                      </div>

                      {!unlocked ? (
                        <div className="mt-2.5 space-y-2">
                          <div className="h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                            <div
                              className="h-full rounded-full bg-[#E5253A]"
                              style={{ width: `${pct}%` }}
                            />
                          </div>
                          <div className="flex items-center justify-between gap-2">
                            <span className="text-[10.5px] font-extrabold text-[#475569] tabular-nums truncate">
                              {totalHearts}/{req} ♥ · {remaining} more ♥
                            </span>
                            {skin.shopPrice > 0 && (
                              <button
                                type="button"
                                onClick={() =>
                                  handleBuyGarageBird(skinKey, skin.shopPrice)
                                }
                                className={`px-3 min-h-[36px] rounded-xl text-[11px] font-black whitespace-nowrap cursor-pointer shrink-0 ${
                                  canBuyEarly
                                    ? 'bg-[#E5253A] text-white hover:bg-[#DC2626]'
                                    : 'bg-[#F1F5F9] text-[#64748B] border border-[#1E3A5F]/15'
                                }`}
                              >
                                Buy Early · {skin.shopPrice} ♥
                              </button>
                            )}
                          </div>
                        </div>
                      ) : (
                        <button
                          type="button"
                          onClick={() => {
                            setLockedHint(null);
                            onSelectBird(skinKey);
                          }}
                          className={`mt-2.5 w-full min-h-[44px] flex items-center justify-center rounded-xl text-xs font-black text-white whitespace-nowrap active:scale-[0.98] transition-transform cursor-pointer ${
                            active
                              ? 'bg-[#15325B]'
                              : 'bg-[#0EA5E9] hover:bg-[#0284C7]'
                          }`}
                        >
                          {active ? 'Equipped · Fly' : 'Select Bird'}
                        </button>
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
