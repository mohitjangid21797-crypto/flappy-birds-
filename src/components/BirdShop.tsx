import { useEffect, useRef } from 'react';
import { drawCool3DBird } from '../game/renderer3d';
import {
  getAvailableHearts,
  getBirdUpgradeCost,
  getBirdUpgradeLevel,
  isPremiumSkinUnlocked,
  MAX_BIRD_UPGRADE_LEVEL,
  PREMIUM_BIRD_SKIN_ORDER,
  PREMIUM_BIRD_SKINS,
  PremiumBirdSkin,
  resolveActiveBirdCapabilities,
} from '../game/types';

export interface BirdShopProps {
  totalHearts: number;
  spentHearts: number;
  purchasedBirds: string[];
  selectedPremiumSkin: PremiumBirdSkin | null;
  shopFeedback: string | null;
  birdUpgrades?: Record<string, number>;
  onPurchasePremiumSkin: (skin: PremiumBirdSkin, price: number) => void;
  onSelectPremiumSkin: (skin: PremiumBirdSkin) => void;
  onUpgradePremiumSkin?: (skin: PremiumBirdSkin, cost: number) => void;
}

function PremiumBirdThumbCanvas({ skin }: { skin: PremiumBirdSkin }) {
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
      wingPhase: 0.65,
      flapSquash: 0,
      hatBounce: 0,
      elapsedTime: 1.0,
      skin: PREMIUM_BIRD_SKINS[skin],
      scale: 0.72,
    });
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
  totalHearts,
  spentHearts,
  purchasedBirds,
  selectedPremiumSkin,
  shopFeedback,
  birdUpgrades = {},
  onPurchasePremiumSkin,
  onSelectPremiumSkin,
  onUpgradePremiumSkin,
}: BirdShopProps) {
  const availableHearts = getAvailableHearts(totalHearts, spentHearts);
  const ownedCount = PREMIUM_BIRD_SKIN_ORDER.filter((id) =>
    isPremiumSkinUnlocked(id, purchasedBirds)
  ).length;

  return (
    <section aria-label="Bird Shop" className="space-y-3">
      {/* Shop Header & Spendable Heart Wallet */}
      <div className="rounded-[18px] bg-white border border-[#1E3A5F]/15 shadow-[0_4px_14px_rgba(15,39,68,0.06)] p-3.5">
        <div className="flex flex-wrap items-center justify-between gap-2.5">
          <div className="min-w-0">
            <h3 className="text-[15px] sm:text-base font-black tracking-wide text-[#15325B]">
              BIRD SHOP
            </h3>
            <p className="text-[11px] font-bold text-[#475569] tabular-nums">
              {ownedCount}/{PREMIUM_BIRD_SKIN_ORDER.length} Premium Skins · Spending
              hearts keeps your Level &amp; Maps unlocked
            </p>
          </div>

          <div className="text-right shrink-0 tabular-nums">
            <div className="text-sm font-black text-[#E5253A]">
              ♥ {availableHearts} Available
            </div>
            <div className="text-[10.5px] font-bold text-[#64748B]">
              {spentHearts} spent · {totalHearts} lifetime
            </div>
          </div>
        </div>

        {shopFeedback && (
          <p className="mt-2 pt-2 border-t border-[#1E3A5F]/10 text-xs font-extrabold text-[#15803D]">
            {shopFeedback}
          </p>
        )}
      </div>

      {/* Premium Skins Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-3.5 sm:gap-4">
        {PREMIUM_BIRD_SKIN_ORDER.map((skinKey) => {
          const skin = PREMIUM_BIRD_SKINS[skinKey];
          const upgradeLevel = getBirdUpgradeLevel(skinKey, birdUpgrades);
          const resolved = resolveActiveBirdCapabilities(
            'skyCap',
            skinKey,
            totalHearts,
            upgradeLevel
          );
          const owned = isPremiumSkinUnlocked(skinKey, purchasedBirds);
          const equipped = owned && selectedPremiumSkin === skinKey;
          const canAfford = availableHearts >= skin.shopPrice;
          const deficit = Math.max(0, skin.shopPrice - availableHearts);
          const pct = Math.min(
            100,
            Math.round((availableHearts / skin.shopPrice) * 100)
          );
          const upgradeCost = getBirdUpgradeCost(upgradeLevel);
          const isMaxUpgrade = upgradeLevel >= MAX_BIRD_UPGRADE_LEVEL;
          const canUpgrade =
            owned && !isMaxUpgrade && availableHearts >= upgradeCost;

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
            Math.max(0.25, Math.min(1, (resolved.heartMagnetScale - 0.85) / 1.1)) *
              100
          );

          return (
            <div
              key={skinKey}
              className={`rounded-[18px] bg-white p-3.5 shadow-[0_4px_14px_rgba(15,39,68,0.08)] flex flex-col justify-between ${
                equipped
                  ? 'border-2 border-[#0EA5E9]'
                  : owned
                    ? 'border border-[#10B981]/60'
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
                    <PremiumBirdThumbCanvas skin={skinKey} />
                  </div>

                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-[15px] font-black text-[#15325B] truncate">
                        {skin.label}
                      </span>
                      <span
                        className={`text-xs font-black shrink-0 tabular-nums ${
                          owned
                            ? 'text-[#10B981]'
                            : canAfford
                              ? 'text-[#E5253A]'
                              : 'text-[#64748B]'
                        }`}
                      >
                        {owned
                          ? upgradeLevel > 0
                            ? `Owned · Lv${upgradeLevel}`
                            : 'Owned'
                          : `${skin.shopPrice} ♥`}
                      </span>
                    </div>
                    <p className="text-[11px] font-bold text-[#475569] truncate">
                      {skin.role} · Premium Edition
                    </p>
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
                        className="h-full bg-[#E5253A]"
                        style={{ width: `${magnetPct}%` }}
                      />
                    </div>
                  </div>
                </div>

                <p className="mt-2 text-[10.5px] font-bold text-[#64748B] tabular-nums">
                  Start {resolved.startingHearts}♥ · Max {resolved.maxHearts}♥ ·{' '}
                  {resolved.invulnDuration.toFixed(2)}s Shield · Bonus ♥/
                  {resolved.heartChargeBonusEvery}p
                </p>
              </div>

              {!owned ? (
                <div className="mt-2.5 space-y-2">
                  <div className="h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                    <div
                      className="h-full rounded-full bg-[#E5253A]"
                      style={{ width: `${pct}%` }}
                    />
                  </div>
                  <button
                    type="button"
                    onClick={() =>
                      onPurchasePremiumSkin(skinKey, skin.shopPrice)
                    }
                    className={`w-full min-h-[44px] rounded-xl text-xs font-black whitespace-nowrap transition-transform active:scale-[0.98] cursor-pointer ${
                      canAfford
                        ? 'bg-[#E5253A] hover:bg-[#DC2626] text-white shadow-[0_3px_0_#9F1239]'
                        : 'bg-[#F1F5F9] text-[#64748B] border border-[#1E3A5F]/15'
                    }`}
                  >
                    {canAfford
                      ? `Unlock · ${skin.shopPrice} ♥`
                      : `Need ${deficit} more ♥ (${availableHearts}/${skin.shopPrice} ♥)`}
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
                    {equipped ? 'Equipped · Fly' : 'Equip Skin'}
                  </button>
                  {onUpgradePremiumSkin && (
                    <button
                      type="button"
                      disabled={isMaxUpgrade}
                      onClick={() => onUpgradePremiumSkin(skinKey, upgradeCost)}
                      className={`px-3 min-h-[44px] rounded-xl text-[11.5px] font-black whitespace-nowrap cursor-pointer shrink-0 ${
                        isMaxUpgrade
                          ? 'bg-[#ECFDF5] text-[#15803D] border border-[#10B981] cursor-default'
                          : canUpgrade
                            ? 'bg-[#E5253A] hover:bg-[#DC2626] text-white'
                            : 'bg-[#F1F5F9] text-[#64748B] border border-[#1E3A5F]/15'
                      }`}
                    >
                      {isMaxUpgrade ? 'MAX Lv5' : `Up +1 · ${upgradeCost} ♥`}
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
