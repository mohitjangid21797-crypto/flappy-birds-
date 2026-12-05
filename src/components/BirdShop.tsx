import { useEffect, useRef } from 'react';
import { drawCool3DBird } from '../game/renderer3d';
import {
  BIRD_RARITIES,
  BirdRarity,
  getBirdUpgradeCost,
  getBirdUpgradeLevel,
  isPremiumSkinUnlocked,
  MAX_BIRD_UPGRADE_LEVEL,
  PREMIUM_BIRD_SKIN_ORDER,
  PREMIUM_BIRD_SKINS,
  PremiumBirdSkin,
  resolveActiveBirdCapabilities,
} from '../game/types';
import { DiamondIcon } from './DiamondIcon';

export interface BirdShopProps {
  diamonds: number;
  purchasedBirds: string[];
  selectedPremiumSkin: PremiumBirdSkin | null;
  shopFeedback: string | null;
  justUnlockedSkin?: PremiumBirdSkin | null;
  rarityFilter?: BirdRarity | 'all';
  birdUpgrades?: Record<string, number>;
  onPurchasePremiumSkin: (skin: PremiumBirdSkin) => void;
  onSelectPremiumSkin: (skin: PremiumBirdSkin) => void;
  onUpgradePremiumSkin?: (skin: PremiumBirdSkin) => void;
  onInspectSkin?: (skin: PremiumBirdSkin) => void;
}

function PremiumBirdThumbCanvas({ skin }: { skin: PremiumBirdSkin }) {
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
        wingPhase: shouldAnimate ? t * 7.2 : 0.65,
        flapSquash: 0,
        hatBounce: shouldAnimate ? Math.max(0, Math.sin(t * 3.1) * 0.25) : 0,
        elapsedTime: t + 1.0,
        skin: PREMIUM_BIRD_SKINS[skin],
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
  }, [skin]);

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

export function BirdShop({
  diamonds,
  purchasedBirds,
  selectedPremiumSkin,
  shopFeedback,
  justUnlockedSkin = null,
  rarityFilter = 'all',
  birdUpgrades = {},
  onPurchasePremiumSkin,
  onSelectPremiumSkin,
  onUpgradePremiumSkin,
  onInspectSkin,
}: BirdShopProps) {
  const ownedCount = PREMIUM_BIRD_SKIN_ORDER.filter((id) =>
    isPremiumSkinUnlocked(id, purchasedBirds)
  ).length;

  const visibleSkins = PREMIUM_BIRD_SKIN_ORDER.filter(
    (id) => rarityFilter === 'all' || PREMIUM_BIRD_SKINS[id].rarity === rarityFilter
  );

  if (visibleSkins.length === 0) {
    return null;
  }

  return (
    <section aria-label="Elite Bird Shop" className="space-y-3">
      <div className="rounded-[18px] bg-white border border-[#1E3A5F]/15 shadow-[0_4px_14px_rgba(15,39,68,0.06)] p-3.5">
        <div className="flex flex-wrap items-center justify-between gap-2.5">
          <div className="min-w-0">
            <h3 className="text-[15px] sm:text-base font-black tracking-wide text-[#15325B]">
              ELITE BIRD SHOP
            </h3>
            <p className="text-[11px] font-bold text-[#475569] tabular-nums">
              {ownedCount}/{PREMIUM_BIRD_SKIN_ORDER.length} Elite Skins · Unlock permanently with Diamonds
            </p>
          </div>

          <div className="px-3 py-1.5 rounded-xl bg-[#E0F2FE] border border-[#0284C7]/30 shrink-0 tabular-nums flex items-center gap-1.5">
            <DiamondIcon size={15} />
            <span className="text-sm font-black text-[#0369A1]">
              {diamonds.toLocaleString()}
            </span>
          </div>
        </div>

        {shopFeedback && (
          <p className="mt-2 pt-2 border-t border-[#1E3A5F]/10 text-xs font-extrabold text-[#15803D]">
            {shopFeedback}
          </p>
        )}
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-3.5 sm:gap-4">
        {visibleSkins.map((skinKey) => {
          const skin = PREMIUM_BIRD_SKINS[skinKey];
          const rarity = BIRD_RARITIES[skin.rarity];
          const upgradeLevel = getBirdUpgradeLevel(skinKey, birdUpgrades);
          const resolved = resolveActiveBirdCapabilities(
            'skyCap',
            skinKey,
            upgradeLevel
          );
          const owned = isPremiumSkinUnlocked(skinKey, purchasedBirds);
          const equipped = owned && selectedPremiumSkin === skinKey;
          const canAfford = diamonds >= skin.diamondPrice;
          const deficit = Math.max(0, skin.diamondPrice - diamonds);
          const pct = Math.min(
            100,
            Math.round((diamonds / skin.diamondPrice) * 100)
          );
          const upgradeCost = getBirdUpgradeCost(upgradeLevel);
          const isMaxUpgrade = upgradeLevel >= MAX_BIRD_UPGRADE_LEVEL;
          const canUpgrade =
            owned && !isMaxUpgrade && diamonds >= upgradeCost;

          const glidePct = Math.round(
            Math.max(0.25, Math.min(1, (1.15 - resolved.gravityScale) / 0.45)) *
              100
          );
          const speedPct = Math.round(
            Math.max(0.25, Math.min(1, (resolved.speedScale - 0.85) / 0.4)) *
              100
          );
          const agilityPct = Math.round(
            Math.max(0.25, Math.min(1, (1.05 - resolved.hitRadiusScale) / 0.32)) *
              100
          );
          const magnetPct = Math.round(
            Math.max(0.25, Math.min(1, (resolved.coinMagnetScale - 0.85) / 1.3)) *
              100
          );

          return (
            <div
              key={skinKey}
              className={`rounded-[18px] bg-white p-3.5 shadow-[0_4px_14px_rgba(15,39,68,0.08)] flex flex-col justify-between transition-all ${
                justUnlockedSkin === skinKey ? 'animate-unlock-pop ' : ''
              }${
                equipped
                  ? 'border-2 border-[#0EA5E9]'
                  : owned
                    ? 'border border-[#10B981]/60'
                    : 'border border-[#1E3A5F]/15'
              }`}
            >
              <div>
                <div className="flex items-center gap-3">
                  <button
                    type="button"
                    onClick={() => onInspectSkin?.(skinKey)}
                    disabled={!onInspectSkin}
                    title={`Inspect ${skin.label} in 3D`}
                    aria-label={`Inspect ${skin.label} in 3D`}
                    className={`relative rounded-xl border flex items-center justify-center shrink-0 transition-transform ${
                      onInspectSkin ? 'cursor-pointer hover:scale-105 active:scale-95' : 'cursor-default'
                    }`}
                    style={{
                      backgroundColor: `${skin.accentGlow}22`,
                      borderColor: `${skin.primaryMid}44`,
                    }}
                  >
                    <PremiumBirdThumbCanvas skin={skinKey} />
                    {onInspectSkin && (
                      <span className="absolute bottom-0.5 right-0.5 px-1 rounded bg-[#15325B]/80 text-white text-[8px] font-black leading-tight">
                        3D
                      </span>
                    )}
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
                        {skin.role}
                      </p>
                      <span
                        className={`inline-flex items-center gap-1 text-xs font-black shrink-0 tabular-nums ${
                          owned
                            ? 'text-[#10B981]'
                            : canAfford
                              ? 'text-[#0284C7]'
                              : 'text-[#64748B]'
                        }`}
                      >
                        {owned ? (
                          upgradeLevel > 0 ? (
                            `Owned · Lv${upgradeLevel}`
                          ) : (
                            'Owned'
                          )
                        ) : (
                          <>
                            <span>{skin.diamondPrice.toLocaleString()}</span>
                            <DiamondIcon size={12} />
                          </>
                        )}
                      </span>
                    </div>
                    <p className="mt-0.5 text-[10.5px] font-extrabold text-[#0369A1] truncate tabular-nums">
                      {skin.modifierBadges.join(' · ')}
                    </p>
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

              {!owned ? (
                <div className="mt-2.5 space-y-2">
                  <div className="h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                    <div
                      className="h-full rounded-full bg-[#0284C7]"
                      style={{ width: `${pct}%` }}
                    />
                  </div>
                  <button
                    type="button"
                    onClick={() => onPurchasePremiumSkin(skinKey)}
                    className={`w-full min-h-[44px] rounded-xl text-xs font-black whitespace-nowrap flex items-center justify-center gap-1 transition-transform active:scale-[0.98] cursor-pointer ${
                      canAfford
                        ? 'bg-[#0284C7] hover:bg-[#0369A1] text-white shadow-[0_3px_0_#075985]'
                        : 'bg-[#F1F5F9] text-[#64748B] border border-[#1E3A5F]/15'
                    }`}
                  >
                    {canAfford ? (
                      <>
                        <span>Unlock · {skin.diamondPrice.toLocaleString()}</span>
                        <DiamondIcon size={13} />
                      </>
                    ) : (
                      <>
                        <span>Need {deficit.toLocaleString()}</span>
                        <DiamondIcon size={12} />
                        <span>
                          ({diamonds}/{skin.diamondPrice})
                        </span>
                      </>
                    )}
                  </button>
                </div>
              ) : (
                <div className="mt-2.5 flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => onSelectPremiumSkin(skinKey)}
                    className={`flex-1 min-h-[44px] rounded-xl text-xs font-black text-white whitespace-nowrap transition-transform active:scale-[0.98] cursor-pointer ${
                      equipped
                        ? 'bg-[#15325B]'
                        : 'bg-[#0EA5E9] hover:bg-[#0284C7]'
                    }`}
                  >
                    {equipped ? 'Equipped · Fly' : 'Equip Bird'}
                  </button>
                  {onUpgradePremiumSkin && (
                    <button
                      type="button"
                      disabled={isMaxUpgrade}
                      onClick={() => onUpgradePremiumSkin(skinKey)}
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
                  )}
                </div>
              )}
            </div>
          );
        })}
      </div>
    </section>
  );
}
