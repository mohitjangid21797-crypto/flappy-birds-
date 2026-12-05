import { useEffect, useRef, useState } from 'react';
import {
  DailyChallengeStorage,
  getDailyDateKey,
  loadDailyStorage,
} from '../game/daily';
import { PlayerProgressSnapshot } from '../game/progressStorage';
import {
  loadPlayerProgressSnapshot,
  soundEngine,
} from '../game/sfx';

export interface SplashInitResult {
  snapshot: PlayerProgressSnapshot;
  dailyDateKey: string;
  dailyStorage: DailyChallengeStorage;
}

interface SplashScreenProps {
  onComplete: (result: SplashInitResult) => void;
}

interface OrbitParticle {
  angle: number;
  speed: number;
  radiusX: number;
  radiusY: number;
  tilt: number;
  size: number;
  color: string;
  isDiamond: boolean;
}

interface DepthStar {
  x: number;
  y: number;
  z: number;
  size: number;
  twinkleOffset: number;
}

interface DriftCloud {
  x: number;
  yFrac: number;
  scale: number;
  speed: number;
  alpha: number;
}

function easeOutCubic(t: number): number {
  const c = Math.max(0, Math.min(1, t));
  return 1 - Math.pow(1 - c, 3);
}

function preloadLogoImage(src: string, timeoutMs = 1200): Promise<boolean> {
  return new Promise((resolve) => {
    let settled = false;
    const finish = (ok: boolean) => {
      if (settled) return;
      settled = true;
      resolve(ok);
    };
    const timer = window.setTimeout(() => finish(false), timeoutMs);
    const img = new Image();
    img.onload = () => {
      window.clearTimeout(timer);
      finish(true);
    };
    img.onerror = () => {
      window.clearTimeout(timer);
      finish(false);
    };
    img.src = src;
  });
}

function waitFontsSafe(timeoutMs = 750): Promise<void> {
  if (typeof document === 'undefined' || !('fonts' in document)) {
    return Promise.resolve();
  }
  return Promise.race([
    document.fonts.ready.then(() => undefined).catch(() => undefined),
    new Promise<void>((resolve) => window.setTimeout(resolve, timeoutMs)),
  ]);
}

export function SplashScreen({ onComplete }: SplashScreenProps) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const logoStageRef = useRef<HTMLDivElement | null>(null);
  const shadowRef = useRef<HTMLDivElement | null>(null);
  const onCompleteRef = useRef(onComplete);
  onCompleteRef.current = onComplete;

  const [progress, setProgress] = useState(0);
  const [statusLabel, setStatusLabel] = useState('Initializing engine...');
  const [exiting, setExiting] = useState(false);
  const [logoFailed, setLogoFailed] = useState(false);

  const reducedMotionRef = useRef(false);
  if (typeof window !== 'undefined' && reducedMotionRef.current === false) {
    reducedMotionRef.current =
      window.matchMedia?.('(prefers-reduced-motion: reduce)')?.matches ?? false;
  }

  const qualityScaleRef = useRef(1);
  if (typeof window !== 'undefined') {
    const q = loadPlayerProgressSnapshot().graphicsQuality;
    qualityScaleRef.current = q === 'low' ? 0.35 : q === 'medium' ? 0.68 : 1;
  }

  // Real background resource initialization & player progress restoration
  useEffect(() => {
    let cancelled = false;
    let targetProgress = 12;
    let displayProgress = 0;
    let initDone = false;
    let initResult: SplashInitResult | null = null;
    let finishedCalled = false;
    const mountedAt = performance.now();
    const minCinematicMs = reducedMotionRef.current ? 700 : 1450;

    const progressTimer = window.setInterval(() => {
      if (cancelled) return;
      if (displayProgress < targetProgress) {
        const delta = Math.max(0.8, (targetProgress - displayProgress) * 0.24);
        displayProgress = Math.min(targetProgress, displayProgress + delta);
        setProgress(Math.round(displayProgress));
      }

      const elapsed = performance.now() - mountedAt;
      if (
        initDone &&
        initResult &&
        displayProgress >= 99.2 &&
        elapsed >= minCinematicMs &&
        !finishedCalled
      ) {
        finishedCalled = true;
        setProgress(100);
        setExiting(true);
        const payload = initResult;
        window.setTimeout(() => {
          if (!cancelled) {
            onCompleteRef.current(payload);
          }
        }, 360);
      }
    }, 32);

    const runInit = async () => {
      // Stage 1: Load saved player progress & daily state
      const dailyDateKey = getDailyDateKey();
      let snapshot: PlayerProgressSnapshot;
      let dailyStorage: DailyChallengeStorage;
      try {
        snapshot = loadPlayerProgressSnapshot();
        dailyStorage = loadDailyStorage(dailyDateKey);
      } catch {
        snapshot = loadPlayerProgressSnapshot();
        dailyStorage = loadDailyStorage(dailyDateKey);
      }

      if (cancelled) return;
      soundEngine.muted = snapshot.muted;
      soundEngine.sfxEnabled = snapshot.sfxEnabled;
      soundEngine.bgmEnabled = snapshot.bgmEnabled;
      qualityScaleRef.current =
        snapshot.graphicsQuality === 'low'
          ? 0.35
          : snapshot.graphicsQuality === 'medium'
            ? 0.68
            : 1;
      targetProgress = 42;
      setStatusLabel('Loading audio & 3D assets...');

      // Stage 2: Initialize audio engine & synchronize subtle startup chime once
      try {
        await soundEngine.preload();
      } catch {
        // Non-fatal on restricted audio environments
      }
      if (!cancelled) {
        window.setTimeout(() => {
          if (!cancelled) {
            soundEngine.playStartupOnce();
          }
        }, 140);
      }

      // Stage 3: Preload official logo image & display fonts cleanly
      await Promise.all([
        preloadLogoImage('/app-logo.png', 1100),
        waitFontsSafe(650),
      ]);
      if (cancelled) return;

      targetProgress = 78;
      setStatusLabel(
        snapshot.bestScore > 0 || snapshot.highestLevel > 1
          ? `Restoring Lv ${snapshot.highestLevel} progress...`
          : 'Preparing flight deck...'
      );

      // Brief yield so UI paints progress smoothly before transition threshold
      await new Promise<void>((resolve) => window.setTimeout(resolve, 260));
      if (cancelled) return;

      initResult = { snapshot, dailyDateKey, dailyStorage };
      initDone = true;
      targetProgress = 100;
      setStatusLabel('Ready for takeoff');
    };

    runInit().catch(() => {
      if (cancelled) return;
      const dailyDateKey = getDailyDateKey();
      initResult = {
        snapshot: loadPlayerProgressSnapshot(),
        dailyDateKey,
        dailyStorage: loadDailyStorage(dailyDateKey),
      };
      initDone = true;
      targetProgress = 100;
      setStatusLabel('Ready for takeoff');
    });

    return () => {
      cancelled = true;
      window.clearInterval(progressTimer);
    };
  }, []);

  // Lightweight 60fps 3D atmospheric sky, volumetric rays, clouds & depth particles
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    let rafId = 0;
    const startMs = performance.now();

    const stars: DepthStar[] = Array.from({ length: 34 }, (_, i) => ({
      x: ((i * 73) % 100) / 100 - 0.5,
      y: ((i * 41) % 100) / 100 - 0.5,
      z: 0.25 + ((i * 19) % 100) / 100,
      size: 1.4 + (i % 3) * 0.75,
      twinkleOffset: i * 0.85,
    }));

    const clouds: DriftCloud[] = [
      { x: 0.14, yFrac: 0.22, scale: 1.05, speed: 0.012, alpha: 0.22 },
      { x: 0.68, yFrac: 0.17, scale: 0.85, speed: 0.009, alpha: 0.18 },
      { x: 0.38, yFrac: 0.76, scale: 1.25, speed: 0.016, alpha: 0.2 },
      { x: 0.85, yFrac: 0.68, scale: 0.95, speed: 0.011, alpha: 0.16 },
    ];

    const orbitParticles: OrbitParticle[] = Array.from(
      { length: 14 },
      (_, i) => ({
        angle: (i / 14) * Math.PI * 2,
        speed: 0.65 + (i % 4) * 0.14,
        radiusX: 112 + (i % 3) * 26,
        radiusY: 42 + (i % 3) * 10,
        tilt: -0.22 + (i % 2) * 0.44,
        size: 3.0 + (i % 3) * 1.4,
        color:
          i % 3 === 0
            ? '#38BDF8'
            : i % 3 === 1
              ? '#FDE047'
              : '#FFFFFF',
        isDiamond: i % 2 === 0,
      })
    );

    const resize = () => {
      const parent = canvas.parentElement;
      if (!parent) return;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      const w = Math.max(320, parent.clientWidth);
      const h = Math.max(400, parent.clientHeight);
      if (canvas.width !== Math.floor(w * dpr) || canvas.height !== Math.floor(h * dpr)) {
        canvas.width = Math.floor(w * dpr);
        canvas.height = Math.floor(h * dpr);
      }
    };
    resize();
    window.addEventListener('resize', resize);

    const drawDiamondFacet = (
      x: number,
      y: number,
      r: number,
      color: string,
      alpha: number
    ) => {
      ctx.save();
      ctx.globalAlpha = alpha;
      ctx.translate(x, y);
      ctx.beginPath();
      ctx.moveTo(0, -r);
      ctx.lineTo(r * 0.82, 0);
      ctx.lineTo(0, r);
      ctx.lineTo(-r * 0.82, 0);
      ctx.closePath();
      ctx.fillStyle = color;
      ctx.fill();
      ctx.restore();
    };

    const drawSoftCloud = (
      cx: number,
      cy: number,
      scale: number,
      alpha: number
    ) => {
      ctx.save();
      ctx.translate(cx, cy);
      ctx.scale(scale, scale);
      ctx.globalAlpha = alpha;
      const grad = ctx.createLinearGradient(0, -28, 0, 22);
      grad.addColorStop(0, '#FFFFFF');
      grad.addColorStop(1, '#BAE6FD');
      ctx.fillStyle = grad;
      ctx.beginPath();
      ctx.arc(-34, 6, 22, 0, Math.PI * 2);
      ctx.arc(-8, -8, 30, 0, Math.PI * 2);
      ctx.arc(24, -2, 25, 0, Math.PI * 2);
      ctx.arc(46, 8, 18, 0, Math.PI * 2);
      ctx.fill();
      ctx.restore();
    };

    const render = (now: number) => {
      const elapsed = (now - startMs) / 1000;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      const width = canvas.width / dpr;
      const height = canvas.height / dpr;
      const reduceMotion = reducedMotionRef.current;

      ctx.save();
      ctx.scale(dpr, dpr);

      // 1. Deep sapphire-to-daylight sky gradient matching game universe
      const skyGrad = ctx.createLinearGradient(0, 0, 0, height);
      skyGrad.addColorStop(0, '#0B2545');
      skyGrad.addColorStop(0.38, '#154C84');
      skyGrad.addColorStop(0.76, '#2D8FD5');
      skyGrad.addColorStop(1, '#7CD4FD');
      ctx.fillStyle = skyGrad;
      ctx.fillRect(0, 0, width, height);

      const centerX = width * 0.5;
      const centerY = height * 0.41;

      // 2. Radial sunlit studio halo & volumetric sunbeams behind emblem
      const glowRadius = Math.min(width, height) * 0.52;
      const haloGrad = ctx.createRadialGradient(
        centerX,
        centerY,
        10,
        centerX,
        centerY,
        glowRadius
      );
      haloGrad.addColorStop(0, 'rgba(186, 230, 253, 0.44)');
      haloGrad.addColorStop(0.45, 'rgba(56, 189, 248, 0.16)');
      haloGrad.addColorStop(1, 'rgba(11, 37, 69, 0)');
      ctx.fillStyle = haloGrad;
      ctx.fillRect(0, 0, width, height);

      const qScale = qualityScaleRef.current;

      if (!reduceMotion) {
        ctx.save();
        ctx.translate(centerX, centerY);
        ctx.rotate(elapsed * 0.08);
        const rayCount = Math.max(3, Math.round(8 * qScale));
        for (let i = 0; i < rayCount; i++) {
          ctx.rotate((Math.PI * 2) / rayCount);
          const rayGrad = ctx.createLinearGradient(0, 0, glowRadius * 1.1, 0);
          rayGrad.addColorStop(0, 'rgba(255, 255, 255, 0.075)');
          rayGrad.addColorStop(1, 'rgba(255, 255, 255, 0)');
          ctx.fillStyle = rayGrad;
          ctx.beginPath();
          ctx.moveTo(0, 0);
          ctx.lineTo(glowRadius * 1.15, -24);
          ctx.lineTo(glowRadius * 1.15, 24);
          ctx.closePath();
          ctx.fill();
        }
        ctx.restore();
      }

      // 3. Perspective 3D starfield gliding toward viewer
      const starLimit = Math.max(10, Math.round(stars.length * qScale));
      for (let i = 0; i < starLimit; i++) {
        const star = stars[i];
        const depth = reduceMotion
          ? star.z
          : ((star.z - elapsed * 0.065) % 1 + 1) % 1;
        const clampedZ = Math.max(0.08, depth);
        const px = centerX + (star.x * width * 0.72) / clampedZ;
        const py = centerY + (star.y * height * 0.72) / clampedZ;
        if (px < -10 || px > width + 10 || py < -10 || py > height + 10) {
          continue;
        }
        const twinkle =
          0.45 + 0.55 * Math.sin(elapsed * 2.4 + star.twinkleOffset);
        const radius = star.size * (1.25 - clampedZ * 0.75);
        ctx.globalAlpha = Math.max(0.08, (1 - clampedZ) * 0.65 * twinkle);
        ctx.fillStyle = '#E0F2FE';
        ctx.beginPath();
        ctx.arc(px, py, Math.max(0.8, radius), 0, Math.PI * 2);
        ctx.fill();
      }
      ctx.globalAlpha = 1;

      // 4. Layered volumetric drifting clouds
      for (const cloud of clouds) {
        const xFrac = reduceMotion
          ? cloud.x
          : (cloud.x + elapsed * cloud.speed) % 1.24 - 0.12;
        drawSoftCloud(
          xFrac * width,
          cloud.yFrac * height,
          cloud.scale,
          cloud.alpha
        );
      }

      // 5. Perspective 3D orbiting diamond & starlight particles
      const ringScale = Math.min(1.0, width / 420);
      const orbitLimit = Math.max(5, Math.round(orbitParticles.length * qScale));
      for (let oi = 0; oi < orbitLimit; oi++) {
        const p = orbitParticles[oi];
        const a = p.angle + (reduceMotion ? 0 : elapsed * p.speed);
        const ox = Math.cos(a) * p.radiusX * ringScale;
        const oz = Math.sin(a);
        const oy =
          oz * p.radiusY * ringScale + ox * Math.sin(p.tilt) * 0.25;
        const depthAlpha = 0.28 + 0.58 * ((oz + 1) * 0.5);
        const depthScale = 0.7 + 0.45 * ((oz + 1) * 0.5);
        if (p.isDiamond) {
          drawDiamondFacet(
            centerX + ox,
            centerY + oy,
            p.size * depthScale,
            p.color,
            depthAlpha
          );
        } else {
          ctx.save();
          ctx.globalAlpha = depthAlpha;
          ctx.fillStyle = p.color;
          ctx.beginPath();
          ctx.arc(
            centerX + ox,
            centerY + oy,
            p.size * 0.55 * depthScale,
            0,
            Math.PI * 2
          );
          ctx.fill();
          ctx.restore();
        }
      }

      // 6. Subtle pastel horizon silhouette at bottom matching game maps
      const hillBase = height * 0.9;
      ctx.fillStyle = 'rgba(22, 101, 52, 0.26)';
      ctx.beginPath();
      ctx.moveTo(0, height);
      for (let x = 0; x <= width + 24; x += 24) {
        const y =
          hillBase +
          Math.sin(x * 0.008 + (reduceMotion ? 0 : elapsed * 0.35)) * 16;
        ctx.lineTo(x, y);
      }
      ctx.lineTo(width, height);
      ctx.closePath();
      ctx.fill();

      ctx.restore();

      // Update CSS 3D transform on logo medallion & grounded ambient shadow at 60fps
      const stage = logoStageRef.current;
      const shadow = shadowRef.current;
      const reveal = reduceMotion ? 1 : easeOutCubic(elapsed / 0.85);
      const floatY = reduceMotion ? 0 : Math.sin(elapsed * 2.2) * 6.5 * reveal;
      const rotY = reduceMotion
        ? 0
        : (1 - reveal) * -32 + Math.sin(elapsed * 1.45) * 8.5 * reveal;
      const rotX = reduceMotion
        ? 0
        : (1 - reveal) * 16 + Math.cos(elapsed * 1.7) * 5.0 * reveal;
      const scale = reduceMotion ? 1 : 0.72 + 0.28 * reveal;

      if (stage) {
        stage.style.opacity = String(Math.min(1, reveal * 1.25));
        stage.style.transform = `translate3d(0, ${floatY.toFixed(2)}px, 0) scale(${scale.toFixed(4)}) rotateY(${rotY.toFixed(2)}deg) rotateX(${rotX.toFixed(2)}deg)`;
      }
      if (shadow) {
        const shadowScale = 0.92 - (floatY / 6.5) * 0.09;
        const shadowAlpha = 0.34 - (floatY / 6.5) * 0.08;
        shadow.style.opacity = String(
          Math.max(0.15, shadowAlpha * Math.min(1, reveal * 1.2))
        );
        shadow.style.transform = `scale(${shadowScale.toFixed(3)})`;
      }

      rafId = window.requestAnimationFrame(render);
    };

    rafId = window.requestAnimationFrame(render);

    return () => {
      window.cancelAnimationFrame(rafId);
      window.removeEventListener('resize', resize);
    };
  }, []);

  return (
    <div
      role="status"
      aria-label="Loading Tap Flying Bird"
      className={`fixed inset-0 z-50 overflow-hidden select-none bg-[#0B2545] transition-all duration-300 ease-out ${
        exiting ? 'opacity-0 scale-[1.05]' : 'opacity-100 scale-100'
      }`}
    >
      {/* 3D Animated Sky & Particle Canvas */}
      <canvas
        ref={canvasRef}
        className="absolute inset-0 w-full h-full pointer-events-none block"
      />

      {/* Safe-Area Foreground Layout */}
      <div className="relative z-10 w-full h-full flex flex-col items-center justify-between pt-[max(2rem,env(safe-area-inset-top))] pb-[max(2.25rem,env(safe-area-inset-bottom))] px-6">
        <div className="h-4" />

        {/* Centerpiece 3D Logo Crest + Title */}
        <div
          className="flex flex-col items-center text-center"
          style={{ perspective: '960px' }}
        >
          {/* Ambient radial aura behind 3D medallion */}
          <div className="relative flex items-center justify-center">
            <div className="pointer-events-none absolute w-52 h-52 sm:w-64 sm:h-64 rounded-full bg-[#38BDF8]/30 blur-2xl" />

            {/* 3D Extruded Rotating Logo Stage */}
            <div
              ref={logoStageRef}
              style={{
                transformStyle: 'preserve-3d',
                willChange: 'transform, opacity',
              }}
              className="relative w-32 h-32 sm:w-40 sm:h-40 flex items-center justify-center"
            >
              {/* Back extrusion bevel for true 3D thickness */}
              <div
                aria-hidden="true"
                style={{ transform: 'translateZ(-10px)' }}
                className="absolute inset-0 rounded-[34px] bg-gradient-to-br from-[#F59E0B] via-[#D97706] to-[#0369A1] shadow-[0_18px_36px_rgba(7,20,40,0.45)]"
              />

              {/* Outer orbital glow rim */}
              <div
                aria-hidden="true"
                style={{ transform: 'translateZ(-2px)' }}
                className="absolute -inset-1.5 rounded-[38px] border-2 border-[#BAE6FD]/70 shadow-[0_0_24px_rgba(56,189,248,0.45)]"
              />

              {/* Front Logo Medallion */}
              <div
                style={{ transform: 'translateZ(8px)' }}
                className="relative w-full h-full rounded-[32px] p-1.5 bg-gradient-to-b from-[#FEF08A] via-[#F59E0B] to-[#B45309] shadow-[0_12px_28px_rgba(11,37,69,0.5)] overflow-hidden"
              >
                <div className="relative w-full h-full rounded-[26px] overflow-hidden bg-[#1D6FA5] border-2 border-white/85 flex items-center justify-center">
                  {!logoFailed ? (
                    <img
                      src="/app-logo.png"
                      alt="Tap Flying Bird"
                      referrerPolicy="no-referrer"
                      onError={() => setLogoFailed(true)}
                      className="w-full h-full object-cover"
                    />
                  ) : (
                    <span className="font-display text-3xl font-black text-white">
                      TFB
                    </span>
                  )}

                  {/* Animated diagonal specular gloss sweep */}
                  <div
                    aria-hidden="true"
                    className="pointer-events-none absolute inset-y-0 w-1/2 bg-gradient-to-r from-transparent via-white/45 to-transparent animate-splash-sheen"
                  />
                </div>
              </div>
            </div>
          </div>

          {/* Grounded ambient shadow reacting to 3D float */}
          <div
            ref={shadowRef}
            aria-hidden="true"
            className="mt-4 w-28 sm:w-36 h-3.5 rounded-full bg-[#061529]/55 blur-[4px]"
          />

          {/* Official Game Title */}
          <h1 className="mt-5 font-display arcade-stroke text-[30px] sm:text-[44px] font-black leading-none tracking-wide text-[#E53E3E] text-balance">
            TAP FLYING BIRD
          </h1>
        </div>

        {/* Sleek Bottom Loading Progress Indicator */}
        <div className="w-full max-w-[280px] sm:max-w-[320px] flex flex-col items-center gap-2">
          <div className="w-full flex items-center justify-between text-xs font-extrabold text-[#E0F2FE]/95 px-0.5">
            <span className="truncate">{statusLabel}</span>
            <span className="tabular-nums shrink-0 text-[#FDE047]">
              {progress}%
            </span>
          </div>

          <div
            role="progressbar"
            aria-valuemin={0}
            aria-valuemax={100}
            aria-valuenow={progress}
            className="w-full h-2.5 rounded-full bg-[#061529]/55 border border-white/25 p-0.5 overflow-hidden shadow-[inset_0_1px_3px_rgba(0,0,0,0.45)]"
          >
            <div
              className="h-full rounded-full bg-gradient-to-r from-[#38BDF8] via-[#BAE6FD] to-[#FACC15] transition-[width] duration-75 ease-out shadow-[0_0_10px_rgba(56,189,248,0.65)]"
              style={{ width: `${progress}%` }}
            />
          </div>
        </div>
      </div>
    </div>
  );
}
