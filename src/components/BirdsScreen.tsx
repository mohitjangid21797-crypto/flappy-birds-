import { useEffect, useRef, useState } from 'react';
import { drawCool3DBird } from '../game/renderer3d';
import {
  BIRD_SKIN_ORDER,
  BIRD_SKINS,
  BirdSkin,
  GameMap,
  getMapConfig,
  isBirdUnlocked,
} from '../game/types';

interface BirdsScreenProps {
  selectedBird: BirdSkin;
  selectedMap: GameMap;
  totalHearts: number;
  onSelectBird: (bird: BirdSkin) => void;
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
    />
  );
}

export function BirdsScreen({
  selectedBird,
  selectedMap,
  totalHearts,
  onSelectBird,
  onBack,
}: BirdsScreenProps) {
  const [lockedHint, setLockedHint] = useState<string | null>(null);
  const mapCfg = getMapConfig(selectedMap);
  const recommended = BIRD_SKINS[mapCfg.recommendedBird];
  const unlockedCount = BIRD_SKIN_ORDER.filter((b) =>
    isBirdUnlocked(b, totalHearts)
  ).length;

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
                  {unlockedCount}/{BIRD_SKIN_ORDER.length} Unlocked · Unique Flight
                  Capabilities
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

          <div className="mt-2.5 px-3 py-2 rounded-xl bg-[#F0FDF4] border border-[#22C55E]/35 text-[#166534] text-[11px] sm:text-[11.5px] font-extrabold truncate">
            Map #{mapCfg.stageNumber} {mapCfg.label} ({mapCfg.biomeName}) · Best
            Match: {recommended.label} (+Home Turf Bonus)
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

      {/* Bird Cards Grid */}
      <div className="flex-1 overflow-y-auto p-3.5 sm:p-4">
        <div className="max-w-5xl mx-auto grid grid-cols-1 md:grid-cols-2 gap-3.5 sm:gap-4">
          {BIRD_SKIN_ORDER.map((skinKey) => {
            const skin = BIRD_SKINS[skinKey];
            const unlocked = isBirdUnlocked(skinKey, totalHearts);
            const active = unlocked && selectedBird === skinKey;
            const isMapBest = mapCfg.recommendedBird === skinKey;
            const req = skin.unlockHearts;
            const remaining = Math.max(0, req - totalHearts);
            const pct =
              req <= 0
                ? 100
                : Math.min(100, Math.round((totalHearts / req) * 100));

            const glidePct = Math.round(
              Math.max(0.25, Math.min(1, (1.15 - skin.gravityScale) / 0.4)) *
                100
            );
            const speedPct = Math.round(
              Math.max(0.25, Math.min(1, (skin.speedScale - 0.85) / 0.3)) * 100
            );
            const agilityPct = Math.round(
              Math.max(0.25, Math.min(1, (1.05 - skin.hitRadiusScale) / 0.24)) *
                100
            );
            const magnetPct = Math.round(
              Math.max(
                0.25,
                Math.min(1, (skin.heartMagnetScale - 0.85) / 0.75)
              ) * 100
            );

            return (
              <button
                key={skinKey}
                type="button"
                onClick={() => {
                  if (!unlocked) {
                    setLockedHint(
                      `Need ${remaining} more ♥ (${totalHearts}/${req} ♥) to unlock ${skin.label}!`
                    );
                    return;
                  }
                  setLockedHint(null);
                  onSelectBird(skinKey);
                }}
                className={`text-left rounded-[18px] bg-white p-3.5 transition-transform active:scale-[0.99] cursor-pointer shadow-[0_4px_14px_rgba(15,39,68,0.08)] ${
                  active
                    ? 'border-2 border-[#0EA5E9]'
                    : isMapBest
                      ? 'border-2 border-[#22C55E]'
                      : 'border border-[#1E3A5F]/15'
                }`}
              >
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
                        {req === 0 ? 'Starter' : `${req} ♥`}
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

                {!unlocked ? (
                  <div className="mt-2">
                    <div className="h-1.5 w-full rounded-full bg-[#E2E8F0] overflow-hidden">
                      <div
                        className="h-full rounded-full bg-[#E5253A]"
                        style={{ width: `${pct}%` }}
                      />
                    </div>
                    <p className="mt-1 text-[10.5px] font-extrabold text-[#475569] tabular-nums">
                      🔒 {totalHearts}/{req} ♥ · Collect {remaining} more ♥
                    </p>
                  </div>
                ) : (
                  <div
                    className={`mt-2.5 w-full min-h-[36px] flex items-center justify-center rounded-xl text-xs font-black text-white ${
                      active ? 'bg-[#15325B]' : 'bg-[#0EA5E9]'
                    }`}
                  >
                    {active ? 'Equipped · Fly' : 'Select Bird'}
                  </div>
                )}
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
}
