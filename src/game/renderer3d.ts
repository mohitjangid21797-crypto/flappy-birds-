import {
  BirdSkin,
  CoinPickup,
  DiamondPickup,
  FlapParticle,
  FloatingFeedback,
  GameMap,
  getMapConfig,
  getPipeBoundsAt,
  GraphicsQuality,
  MapConfig,
  ObstacleKind,
  PHYSICS,
  PipePair,
  PremiumBirdSkin,
  PremiumBirdSkinConfig,
  resolveActiveBirdCapabilities,
  SkinPalette,
  SkyCloud,
} from './types';
import { Starfield } from './starfield';

const skyStarfield = new Starfield();

export interface SceneRenderState {
  width: number;
  height: number;
  elapsedTime: number;
  worldScroll: number;
  birdX: number;
  birdY: number;
  birdAngle: number;
  wingPhase: number;
  flapSquash: number;
  hatBounce: number;
  birdSkin: BirdSkin;
  premiumSkin?: PremiumBirdSkin | null;
  gameMap?: GameMap;
  pipes: PipePair[];
  coins: CoinPickup[];
  diamonds?: DiamondPickup[];
  clouds: SkyCloud[];
  particles: FlapParticle[];
  feedbacks: FloatingFeedback[];
  flashAlpha: number;
  shakeX: number;
  shakeY: number;
  bokehAlpha?: number;
  sessionDuration?: number;
  graphicsQuality?: GraphicsQuality;
  invulnTimer?: number;
}

export function renderFlappyScene(
  ctx: CanvasRenderingContext2D,
  s: SceneRenderState
): void {
  ctx.save();
  if (s.shakeX !== 0 || s.shakeY !== 0) {
    ctx.translate(s.shakeX, s.shakeY);
  }

  const qualityScale =
    s.graphicsQuality === 'low'
      ? 0.35
      : s.graphicsQuality === 'medium'
        ? 0.68
        : 1.0;

  const groundTop = s.height - PHYSICS.groundHeight;
  const mapCfg = getMapConfig(s.gameMap ?? 'skyPastel');
  const mapKey = mapCfg.id;
  const nightProgress =
    mapKey === 'skyPastel'
      ? computeNightProgress(s.sessionDuration ?? s.elapsedTime)
      : 0;
  const starIntensity =
    mapKey === 'skyPastel'
      ? 0.22 + 0.78 * nightProgress
      : mapCfg.baseStarIntensity;

  drawMapSkyAndCelestials(
    ctx,
    s.width,
    groundTop,
    s.elapsedTime,
    nightProgress,
    mapCfg,
    qualityScale
  );
  skyStarfield.render(
    ctx,
    s.width,
    groundTop,
    s.elapsedTime,
    s.worldScroll,
    starIntensity
  );
  if (mapCfg.hasAurora) {
    drawAuroraRibbons(ctx, s.width, groundTop, s.elapsedTime);
  }
  if (mapCfg.hasRainbow) {
    drawRainbowArch(ctx, s.width, groundTop);
  }
  if (mapCfg.hasRingedPlanet && mapCfg.celestialTheme !== 'cosmicNebula') {
    drawCompanionRingedPlanet(ctx, s.width, groundTop, mapCfg);
  }
  drawClouds(ctx, s.clouds, nightProgress, mapCfg);
  drawGroupSkyBrand(ctx, s.width, groundTop, s.elapsedTime, s.worldScroll);
  drawSkyBokehAndSparkles(
    ctx,
    s.width,
    groundTop,
    s.elapsedTime,
    s.worldScroll,
    s.bokehAlpha ?? 0,
    qualityScale
  );
  drawMapAtmosphere(
    ctx,
    s.width,
    groundTop,
    s.elapsedTime,
    s.worldScroll,
    mapCfg,
    qualityScale
  );
  drawPastelHills(ctx, s.width, groundTop, s.worldScroll, nightProgress, mapCfg);
  drawPipes3D(ctx, s.pipes, groundTop, s.elapsedTime, mapCfg);
  drawCoins3D(ctx, s.coins, s.elapsedTime);
  if (s.diamonds && s.diamonds.length > 0) {
    drawDiamonds3D(ctx, s.diamonds, s.elapsedTime);
  }
  drawGroundTiles(ctx, s.width, groundTop, s.worldScroll, mapCfg);
  drawParticles(ctx, s.particles);

  const activeBirdCfg = resolveActiveBirdCapabilities(
    s.birdSkin,
    s.premiumSkin ?? null
  );
  const invuln = s.invulnTimer ?? 0;
  if (invuln > 0) {
    ctx.save();
    const blink = Math.sin(s.elapsedTime * 28) > 0;
    ctx.globalAlpha = blink ? 0.45 : 0.92;
    const shieldPulse = 1 + 0.08 * Math.sin(s.elapsedTime * 16);
    const shieldGrad = ctx.createRadialGradient(
      s.birdX,
      s.birdY,
      10,
      s.birdX,
      s.birdY,
      30 * shieldPulse
    );
    shieldGrad.addColorStop(0, 'rgba(255, 255, 255, 0)');
    shieldGrad.addColorStop(0.7, 'rgba(244, 63, 94, 0.16)');
    shieldGrad.addColorStop(1, 'rgba(56, 189, 248, 0.42)');
    ctx.fillStyle = shieldGrad;
    ctx.beginPath();
    ctx.arc(s.birdX, s.birdY, 30 * shieldPulse, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = blink
      ? 'rgba(255, 255, 255, 0.8)'
      : 'rgba(244, 63, 94, 0.72)';
    ctx.lineWidth = 2;
    ctx.stroke();
  }
  drawCool3DBird(ctx, {
    x: s.birdX,
    y: s.birdY,
    angle: s.birdAngle,
    wingPhase: s.wingPhase,
    flapSquash: s.flapSquash,
    hatBounce: s.hatBounce,
    elapsedTime: s.elapsedTime,
    skin: activeBirdCfg,
    scale: 1,
  });
  if (invuln > 0) {
    ctx.restore();
  }

  drawFloatingFeedbacks(ctx, s.feedbacks);

  if (s.flashAlpha > 0.001) {
    ctx.fillStyle = `rgba(255, 255, 255, ${Math.min(0.8, s.flashAlpha)})`;
    ctx.fillRect(0, 0, s.width, s.height);
  }

  ctx.restore();
}

function lerpHexColor(hexA: string, hexB: string, t: number): string {
  const k = Math.max(0, Math.min(1, t));
  const a = parseInt(hexA.slice(1), 16);
  const b = parseInt(hexB.slice(1), 16);
  const ar = (a >> 16) & 0xff;
  const ag = (a >> 8) & 0xff;
  const ab = a & 0xff;
  const br = (b >> 16) & 0xff;
  const bg = (b >> 8) & 0xff;
  const bb = b & 0xff;
  const r = Math.round(ar + (br - ar) * k);
  const g = Math.round(ag + (bg - ag) * k);
  const bl = Math.round(ab + (bb - ab) * k);
  return `rgb(${r}, ${g}, ${bl})`;
}

function lerpThreeStageColor(
  dayHex: string,
  duskHex: string,
  nightHex: string,
  t: number
): string {
  if (t <= 0.45) {
    return lerpHexColor(dayHex, duskHex, t / 0.45);
  }
  return lerpHexColor(duskHex, nightHex, (t - 0.45) / 0.55);
}

function computeNightProgress(sessionDuration: number): number {
  const raw = Math.max(0, Math.min(1, sessionDuration / 60));
  return raw * raw * (3 - 2 * raw);
}

function drawMapSkyAndCelestials(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  elapsedTime: number,
  nightProgress: number,
  mapCfg: MapConfig,
  qualityScale = 1
): void {
  const skyGrad = ctx.createLinearGradient(0, 0, 0, groundTop);
  if (mapCfg.id === 'skyPastel') {
    skyGrad.addColorStop(
      0,
      lerpThreeStageColor('#56C8FA', '#304C9E', '#0D1137', nightProgress)
    );
    skyGrad.addColorStop(
      0.38,
      lerpThreeStageColor('#86DAFC', '#4C4B9E', '#1E1B4B', nightProgress)
    );
    skyGrad.addColorStop(
      0.72,
      lerpThreeStageColor('#BCEDFF', '#7A4FA3', '#331859', nightProgress)
    );
    skyGrad.addColorStop(
      1,
      lerpThreeStageColor('#E5F8FF', '#B97FC9', '#4C1D6E', nightProgress)
    );
  } else {
    skyGrad.addColorStop(0, mapCfg.skyColors[0]);
    skyGrad.addColorStop(0.38, mapCfg.skyColors[1]);
    skyGrad.addColorStop(0.72, mapCfg.skyColors[2]);
    skyGrad.addColorStop(1, mapCfg.skyColors[3]);
  }
  ctx.fillStyle = skyGrad;
  ctx.fillRect(0, 0, width, groundTop);

  ctx.save();
  ctx.beginPath();
  ctx.rect(0, 0, width, groundTop);
  ctx.clip();

  const cx = width * mapCfg.celestialX;
  const cy = Math.max(66, groundTop * mapCfg.celestialY);
  const cScale = mapCfg.celestialScale;

  const withCelestialTransform = (fn: (tx: number, ty: number) => void) => {
    ctx.save();
    ctx.translate(cx, cy);
    ctx.scale(cScale, cScale);
    fn(0, 0);
    ctx.restore();
  };

  if (mapCfg.celestialTheme === 'dayNightCycle') {
    if (mapCfg.id === 'skyPastel') {
      const sunAlpha = Math.max(0, Math.min(1, 1 - nightProgress / 0.52));
      if (sunAlpha > 0.01) {
        drawSunOrb(
          ctx,
          width * 0.14,
          78 + (1 - sunAlpha) * 150,
          sunAlpha,
          elapsedTime,
          '#FFF8BA',
          '#FFE761',
          qualityScale
        );
      }
      const moonT = Math.max(0, Math.min(1, (nightProgress - 0.34) / 0.44));
      const moonRise = moonT * moonT * (3 - 2 * moonT);
      if (moonRise > 0.01) {
        drawCrescentMoon(
          ctx,
          width * 0.14,
          78 + (1 - moonRise) * 140,
          moonRise,
          elapsedTime
        );
      }
    } else {
      withCelestialTransform((tx, ty) =>
        drawSunOrb(ctx, tx, ty, 0.96, elapsedTime, '#FFF8BA', mapCfg.swatchSecondary, qualityScale)
      );
    }
  } else if (mapCfg.celestialTheme === 'goldenSunset') {
    withCelestialTransform((tx, ty) =>
      drawSunOrb(ctx, tx, ty, 0.96, elapsedTime, '#FFF3B0', '#FB923C', qualityScale)
    );
  } else if (mapCfg.celestialTheme === 'mintDaylight') {
    withCelestialTransform((tx, ty) =>
      drawSunOrb(ctx, tx, ty, 1, elapsedTime, '#ECFDF5', '#6EE7B7', qualityScale)
    );
  } else if (mapCfg.celestialTheme === 'auroraNight') {
    withCelestialTransform((tx, ty) =>
      drawCrescentMoon(ctx, tx, ty, 1, elapsedTime)
    );
  } else if (mapCfg.celestialTheme === 'volcanicEclipse') {
    withCelestialTransform((tx, ty) =>
      drawVolcanicEclipse(ctx, tx, ty, elapsedTime)
    );
  } else if (mapCfg.celestialTheme === 'glacierSun') {
    withCelestialTransform((tx, ty) =>
      drawGlacierSun(ctx, tx, ty, elapsedTime)
    );
  } else if (mapCfg.celestialTheme === 'desertMirage') {
    withCelestialTransform((tx, ty) =>
      drawSunOrb(ctx, tx, ty, 0.95, elapsedTime, '#FEF08A', '#F59E0B', qualityScale)
    );
  } else if (mapCfg.celestialTheme === 'abyssGlow') {
    drawAbyssGlow(ctx, width, groundTop, elapsedTime);
  } else if (mapCfg.celestialTheme === 'neonGridMoon') {
    drawNeonSynthMoon(ctx, cx, cy, width, groundTop);
  } else if (mapCfg.celestialTheme === 'cosmicNebula') {
    drawCosmicNebula(ctx, width, groundTop);
  }

  ctx.restore();
}

function drawRainbowArch(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number
): void {
  if (groundTop <= 120) return;
  const cx = width * 0.54;
  const cy = groundTop + 20;
  const baseR = Math.min(width * 0.56, groundTop * 0.92);
  const bands = [
    'rgba(244, 63, 94, 0.16)',
    'rgba(251, 146, 60, 0.15)',
    'rgba(250, 204, 21, 0.15)',
    'rgba(52, 211, 153, 0.14)',
    'rgba(56, 189, 248, 0.15)',
    'rgba(168, 85, 247, 0.14)',
  ];
  ctx.save();
  for (let i = 0; i < bands.length; i++) {
    ctx.strokeStyle = bands[i];
    ctx.lineWidth = 6.5;
    ctx.beginPath();
    ctx.arc(cx, cy, baseR - i * 6.5, Math.PI * 1.08, Math.PI * 1.92);
    ctx.stroke();
  }
  ctx.restore();
}

function drawCompanionRingedPlanet(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  mapCfg: MapConfig
): void {
  const px = width * (mapCfg.celestialX > 0.5 ? 0.22 : 0.78);
  const py = Math.max(68, groundTop * 0.22);
  const r = 15 * mapCfg.celestialScale;
  ctx.save();
  ctx.globalAlpha = 0.76;
  const planet = ctx.createRadialGradient(px - 4, py - 4, 2, px, py, r);
  planet.addColorStop(0, '#FFFFFF');
  planet.addColorStop(0.55, mapCfg.swatchSecondary);
  planet.addColorStop(1, mapCfg.hillFront);
  ctx.fillStyle = planet;
  ctx.beginPath();
  ctx.arc(px, py, r, 0, Math.PI * 2);
  ctx.fill();

  ctx.translate(px, py);
  ctx.rotate(-0.34);
  ctx.strokeStyle = 'rgba(255, 255, 255, 0.58)';
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.ellipse(0, 0, r * 1.75, r * 0.34, 0, 0, Math.PI * 2);
  ctx.stroke();
  ctx.restore();
}

function drawSunOrb(
  ctx: CanvasRenderingContext2D,
  sunX: number,
  sunY: number,
  sunAlpha: number,
  elapsedTime: number,
  coreColor: string,
  glowColor: string,
  qualityScale = 1
): void {
  ctx.save();
  ctx.globalAlpha = sunAlpha;

  const rayCount = Math.max(3, Math.round(8 * qualityScale));
  ctx.save();
  ctx.translate(sunX, sunY);
  ctx.rotate(elapsedTime * 0.14);
  ctx.globalAlpha = sunAlpha * 0.18;
  ctx.fillStyle = glowColor;
  for (let i = 0; i < rayCount; i++) {
    ctx.save();
    ctx.rotate(((Math.PI * 2) / rayCount) * i);
    ctx.beginPath();
    ctx.moveTo(-10, 0);
    ctx.lineTo(-24, -145);
    ctx.lineTo(24, -145);
    ctx.lineTo(10, 0);
    ctx.closePath();
    ctx.fill();
    ctx.restore();
  }
  ctx.restore();

  const pulse = 1 + 0.06 * Math.sin(elapsedTime * 2.2);
  ctx.save();
  ctx.globalAlpha = sunAlpha * 0.3;
  ctx.fillStyle = glowColor;
  ctx.beginPath();
  ctx.arc(sunX, sunY, 48 * pulse, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();

  const sunCore = ctx.createRadialGradient(
    sunX - 8,
    sunY - 8,
    2,
    sunX,
    sunY,
    28
  );
  sunCore.addColorStop(0, '#FFFFFF');
  sunCore.addColorStop(0.5, coreColor);
  sunCore.addColorStop(1, glowColor);
  ctx.fillStyle = sunCore;
  ctx.beginPath();
  ctx.arc(sunX, sunY, 28, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();
}

function drawCrescentMoon(
  ctx: CanvasRenderingContext2D,
  moonX: number,
  moonY: number,
  moonRise: number,
  elapsedTime: number
): void {
  const R = 28;
  const dx = 11;
  const dy = -6;
  const r = 23.5;

  ctx.save();
  ctx.globalAlpha = moonRise;

  const moonPulse = 1 + 0.05 * Math.sin(elapsedTime * 1.8);
  const outerGlow = ctx.createRadialGradient(
    moonX,
    moonY,
    R * 0.4,
    moonX,
    moonY,
    58 * moonPulse
  );
  outerGlow.addColorStop(0, 'rgba(224, 231, 255, 0.34)');
  outerGlow.addColorStop(0.55, 'rgba(167, 139, 250, 0.14)');
  outerGlow.addColorStop(1, 'rgba(167, 139, 250, 0)');
  ctx.fillStyle = outerGlow;
  ctx.beginPath();
  ctx.arc(moonX, moonY, 58 * moonPulse, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = 'rgba(49, 46, 129, 0.34)';
  ctx.beginPath();
  ctx.arc(moonX, moonY, R - 0.5, 0, Math.PI * 2);
  ctx.fill();

  const d = Math.hypot(dx, dy);
  const theta = Math.atan2(dy, dx);
  const a1 = Math.acos((R * R + d * d - r * r) / (2 * R * d));
  const ang1 = theta + a1;
  const ang2 = theta - a1;
  const b1 = Math.atan2(R * Math.sin(ang1) - dy, R * Math.cos(ang1) - dx);
  const b2 = Math.atan2(R * Math.sin(ang2) - dy, R * Math.cos(ang2) - dx);

  const crescentPath = new Path2D();
  crescentPath.arc(moonX, moonY, R, ang1, ang2, false);
  crescentPath.arc(moonX + dx, moonY + dy, r, b2, b1, true);
  crescentPath.closePath();

  const moonGrad = ctx.createRadialGradient(
    moonX - 10,
    moonY - 8,
    2,
    moonX - 4,
    moonY,
    R * 1.15
  );
  moonGrad.addColorStop(0, '#FFFFFF');
  moonGrad.addColorStop(0.6, '#EEF2FF');
  moonGrad.addColorStop(1, '#C7D2FE');
  ctx.fillStyle = moonGrad;
  ctx.fill(crescentPath);

  ctx.save();
  ctx.clip(crescentPath);
  ctx.fillStyle = 'rgba(129, 140, 248, 0.24)';
  const craters: Array<[number, number, number]> = [
    [-16, -4, 4.2],
    [-11, 12, 3.0],
    [-21, 8, 2.1],
  ];
  for (const [cx, cy, cr] of craters) {
    ctx.beginPath();
    ctx.arc(moonX + cx, moonY + cy, cr, 0, Math.PI * 2);
    ctx.fill();
  }
  ctx.restore();

  ctx.restore();
}

function drawVolcanicEclipse(
  ctx: CanvasRenderingContext2D,
  cx: number,
  cy: number,
  elapsedTime: number
): void {
  const pulse = 1 + 0.08 * Math.sin(elapsedTime * 2.5);
  const glow = ctx.createRadialGradient(cx, cy, 12, cx, cy, 54 * pulse);
  glow.addColorStop(0.25, 'rgba(251, 146, 60, 0.55)');
  glow.addColorStop(0.62, 'rgba(239, 68, 68, 0.26)');
  glow.addColorStop(1, 'rgba(239, 68, 68, 0)');
  ctx.fillStyle = glow;
  ctx.beginPath();
  ctx.arc(cx, cy, 54 * pulse, 0, Math.PI * 2);
  ctx.fill();

  ctx.strokeStyle = '#FDBA74';
  ctx.lineWidth = 3.5;
  ctx.beginPath();
  ctx.arc(cx, cy, 27, 0, Math.PI * 2);
  ctx.stroke();

  ctx.fillStyle = '#1C0A12';
  ctx.beginPath();
  ctx.arc(cx, cy, 24.5, 0, Math.PI * 2);
  ctx.fill();
}

function drawGlacierSun(
  ctx: CanvasRenderingContext2D,
  cx: number,
  cy: number,
  elapsedTime: number
): void {
  drawSunOrb(ctx, cx, cy, 0.92, elapsedTime, '#F0F9FF', '#38BDF8');
  const pulse = 1 + 0.04 * Math.sin(elapsedTime * 2);
  ctx.strokeStyle = 'rgba(186, 230, 253, 0.4)';
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.arc(cx, cy, 44 * pulse, 0, Math.PI * 2);
  ctx.stroke();
}

function drawAbyssGlow(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  elapsedTime: number
): void {
  for (let i = 0; i < 6; i++) {
    const fx = width * (0.12 + i * 0.16);
    const drift = Math.sin(elapsedTime * 1.1 + i * 1.7) * 18;
    const fy = groundTop * (0.28 + (i % 3) * 0.18) + drift;
    const r = 24 + (i % 3) * 10;
    const grad = ctx.createRadialGradient(fx, fy, 1, fx, fy, r);
    grad.addColorStop(0, 'rgba(94, 234, 212, 0.4)');
    grad.addColorStop(0.55, 'rgba(45, 212, 191, 0.14)');
    grad.addColorStop(1, 'rgba(45, 212, 191, 0)');
    ctx.fillStyle = grad;
    ctx.beginPath();
    ctx.arc(fx, fy, r, 0, Math.PI * 2);
    ctx.fill();
  }
}

function drawNeonSynthMoon(
  ctx: CanvasRenderingContext2D,
  cx: number,
  cy: number,
  width: number,
  groundTop: number
): void {
  const r = 34;
  const glow = ctx.createRadialGradient(cx, cy, 8, cx, cy, 54);
  glow.addColorStop(0, 'rgba(244, 114, 182, 0.34)');
  glow.addColorStop(0.6, 'rgba(34, 211, 238, 0.14)');
  glow.addColorStop(1, 'rgba(34, 211, 238, 0)');
  ctx.fillStyle = glow;
  ctx.beginPath();
  ctx.arc(cx, cy, 54, 0, Math.PI * 2);
  ctx.fill();

  ctx.save();
  ctx.beginPath();
  ctx.arc(cx, cy, r, 0, Math.PI * 2);
  ctx.clip();

  const sunGrad = ctx.createLinearGradient(0, cy - r, 0, cy + r);
  sunGrad.addColorStop(0, '#FDE047');
  sunGrad.addColorStop(0.5, '#F43F5E');
  sunGrad.addColorStop(1, '#A855F7');
  ctx.fillStyle = sunGrad;
  ctx.fillRect(cx - r, cy - r, r * 2, r * 2);

  ctx.fillStyle = '#1E1B4B';
  for (let s = 0; s < 4; s++) {
    const sy = cy + 4 + s * 7;
    ctx.fillRect(cx - r, sy, r * 2, 2.2 + s * 0.5);
  }
  ctx.restore();

  ctx.strokeStyle = 'rgba(34, 211, 238, 0.54)';
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.moveTo(0, groundTop - 2);
  ctx.lineTo(width, groundTop - 2);
  ctx.stroke();
}

function drawCosmicNebula(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number
): void {
  const p1x = width * 0.25;
  const p1y = Math.max(90, groundTop * 0.3);
  const neb = ctx.createRadialGradient(p1x, p1y, 4, p1x, p1y, 86);
  neb.addColorStop(0, 'rgba(192, 132, 252, 0.28)');
  neb.addColorStop(0.55, 'rgba(244, 114, 182, 0.1)');
  neb.addColorStop(1, 'rgba(0, 0, 0, 0)');
  ctx.fillStyle = neb;
  ctx.beginPath();
  ctx.arc(p1x, p1y, 86, 0, Math.PI * 2);
  ctx.fill();

  const p2x = width * 0.78;
  const p2y = Math.max(82, groundTop * 0.25);
  const planet = ctx.createRadialGradient(p2x - 6, p2y - 6, 2, p2x, p2y, 22);
  planet.addColorStop(0, '#FEF08A');
  planet.addColorStop(0.55, '#A855F7');
  planet.addColorStop(1, '#3B0764');
  ctx.fillStyle = planet;
  ctx.beginPath();
  ctx.arc(p2x, p2y, 22, 0, Math.PI * 2);
  ctx.fill();

  ctx.save();
  ctx.translate(p2x, p2y);
  ctx.rotate(-0.35);
  ctx.strokeStyle = 'rgba(253, 224, 71, 0.68)';
  ctx.lineWidth = 2.4;
  ctx.beginPath();
  ctx.ellipse(0, 0, 36, 7, 0, 0, Math.PI * 2);
  ctx.stroke();
  ctx.restore();
}

function drawAuroraRibbons(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  elapsedTime: number
): void {
  if (groundTop <= 100) return;
  ctx.save();
  ctx.beginPath();
  ctx.rect(0, 0, width, groundTop);
  ctx.clip();

  for (let band = 0; band < 2; band++) {
    const baseY = groundTop * (band === 0 ? 0.24 : 0.34);
    ctx.beginPath();
    ctx.moveTo(-20, baseY);
    for (let x = -20; x <= width + 20; x += 24) {
      const wave =
        Math.sin(x * 0.012 + elapsedTime * 0.8 + band * 1.9) * (18 + band * 8);
      ctx.lineTo(x, baseY + wave);
    }
    for (let x = width + 20; x >= -20; x -= 24) {
      const wave =
        Math.sin(x * 0.012 + elapsedTime * 0.8 + band * 1.9) * (18 + band * 8);
      ctx.lineTo(x, baseY + wave + 38);
    }
    ctx.closePath();
    ctx.fillStyle =
      band === 0 ? 'rgba(45, 212, 191, 0.22)' : 'rgba(167, 139, 250, 0.18)';
    ctx.fill();
  }
  ctx.restore();
}

function drawClouds(
  ctx: CanvasRenderingContext2D,
  clouds: SkyCloud[],
  nightProgress: number,
  mapCfg: MapConfig
): void {
  const haloColor =
    mapCfg.id === 'skyPastel'
      ? lerpThreeStageColor('#B8E6FA', '#796EB8', '#3B3478', nightProgress)
      : mapCfg.cloudHalo;
  const fillColor =
    mapCfg.id === 'skyPastel'
      ? lerpThreeStageColor('#FFFFFF', '#E5E0FA', '#C9C8F0', nightProgress)
      : mapCfg.cloudFill;

  for (const c of clouds) {
    ctx.save();
    ctx.translate(c.x, c.y);
    ctx.scale(c.scale, c.scale);

    const puffs = [
      [-62, 16, 20],
      [-32, 4, 28],
      [8, -10, 38],
      [48, 2, 26],
      [76, 16, 18],
    ];

    ctx.fillStyle = haloColor;
    for (const [px, py, pr] of puffs) {
      ctx.beginPath();
      ctx.arc(px, py, pr + 8, 0, Math.PI * 2);
      ctx.fill();
    }
    drawRoundedRect(ctx, -88, 12, 190, 26, 13);
    ctx.fill();

    ctx.fillStyle = fillColor;
    for (const [px, py, pr] of puffs) {
      ctx.beginPath();
      ctx.arc(px, py, pr, 0, Math.PI * 2);
      ctx.fill();
    }
    drawRoundedRect(ctx, -82, 16, 178, 18, 9);
    ctx.fill();

    ctx.restore();
  }
}

function drawGroupSkyBrand(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  elapsedTime: number,
  worldScroll: number
): void {
  const fontSize = Math.max(15.5, Math.min(28, width * 0.044));
  const prefixText = "Let's Play with ";
  const brandText = '2130 Group';

  const prefixFont = `700 ${fontSize.toFixed(1)}px "Plus Jakarta Sans", "Outfit", system-ui, sans-serif`;
  const brandFont = `900 ${(fontSize * 1.06).toFixed(1)}px "Outfit", "Plus Jakarta Sans", system-ui, sans-serif`;

  ctx.save();
  ctx.textAlign = 'left';
  ctx.textBaseline = 'middle';

  ctx.font = prefixFont;
  const prefixWidth = ctx.measureText(prefixText).width;

  ctx.font = brandFont;
  const brandWidth = ctx.measureText(brandText).width;

  const totalTextWidth = prefixWidth + brandWidth;
  const blockWidth = totalTextWidth + 32;

  const span = width + blockWidth + 120;
  const progress =
    (elapsedTime * 24 + worldScroll * 0.035 + span * 0.5) % span;
  const driftX = width + blockWidth * 0.5 + 60 - progress;

  const baseSkyY = Math.max(122, Math.min(groundTop * 0.36, groundTop - 185));
  const floatY = Math.sin(elapsedTime * 1.2) * 7.5;
  const breathScale = 1 + 0.014 * Math.sin(elapsedTime * 1.5);

  const edgePad = 70;
  const leftFade = Math.max(
    0,
    Math.min(1, (driftX + totalTextWidth * 0.4) / edgePad)
  );
  const rightFade = Math.max(
    0,
    Math.min(1, (width - driftX + totalTextWidth * 0.4) / edgePad)
  );
  const fadeAlpha =
    (0.78 + 0.1 * Math.sin(elapsedTime * 1.4)) * Math.min(leftFade, rightFade);
  if (fadeAlpha <= 0.01) {
    ctx.restore();
    return;
  }

  ctx.translate(driftX, baseSkyY + floatY);
  ctx.scale(breathScale, breathScale);
  ctx.globalAlpha = fadeAlpha;

  const startX = -totalTextWidth * 0.5;
  const brandStartX = startX + prefixWidth;
  const textY = 0;
  const ruleY = fontSize * 0.78;

  // Soft drop shadow + crisp white halo for the full continuous line
  ctx.save();
  ctx.shadowColor = 'rgba(15, 39, 68, 0.18)';
  ctx.shadowBlur = 9;
  ctx.shadowOffsetY = 2.5;
  ctx.lineWidth = 3.2;
  ctx.lineJoin = 'round';
  ctx.strokeStyle = 'rgba(255, 255, 255, 0.82)';

  ctx.font = prefixFont;
  ctx.strokeText(prefixText, startX, textY);
  ctx.font = brandFont;
  ctx.strokeText(brandText, brandStartX, textY);
  ctx.restore();

  // Prefix fill: cool deep ocean slate-blue
  ctx.font = prefixFont;
  ctx.fillStyle = '#0F3A66';
  ctx.fillText(prefixText, startX, textY);

  // Brand fill: animated sapphire -> cyan -> teal -> gold gradient
  ctx.font = brandFont;
  const sweep = (Math.sin(elapsedTime * 1.25) * 0.5 + 0.5) * 0.5;
  const grad = ctx.createLinearGradient(
    brandStartX,
    textY - fontSize * 0.45,
    brandStartX + brandWidth,
    textY + fontSize * 0.45
  );
  grad.addColorStop(0, '#1E3A8A');
  grad.addColorStop(Math.max(0.08, 0.25 + sweep * 0.35), '#0284C7');
  grad.addColorStop(Math.min(0.86, 0.52 + sweep * 0.42), '#0D9488');
  grad.addColorStop(Math.min(0.96, 0.76 + sweep * 0.3), '#F59E0B');
  grad.addColorStop(1, '#1D4ED8');
  ctx.fillStyle = grad;
  ctx.fillText(brandText, brandStartX, textY);

  // Travelling specular light band gliding smoothly across the continuous line
  const glintCenter = ((elapsedTime * 0.42) % 1.8) - 0.4;
  if (glintCenter >= -0.2 && glintCenter <= 1.2) {
    const sheenGrad = ctx.createLinearGradient(
      startX,
      0,
      startX + totalTextWidth,
      0
    );
    const s0 = Math.max(0, Math.min(1, glintCenter - 0.14));
    const s1 = Math.max(0, Math.min(1, glintCenter));
    const s2 = Math.max(0, Math.min(1, glintCenter + 0.14));
    sheenGrad.addColorStop(s0, 'rgba(255, 255, 255, 0)');
    sheenGrad.addColorStop(s1, 'rgba(255, 255, 255, 0.52)');
    sheenGrad.addColorStop(s2, 'rgba(255, 255, 255, 0)');
    ctx.fillStyle = sheenGrad;
    ctx.font = prefixFont;
    ctx.fillText(prefixText, startX, textY);
    ctx.font = brandFont;
    ctx.fillText(brandText, brandStartX, textY);
  }

  // Sleek animated horizontal accent rule underneath the continuous line
  const lineHalf = Math.min(width * 0.36, totalTextWidth * 0.52);
  const lineGrad = ctx.createLinearGradient(-lineHalf, ruleY, lineHalf, ruleY);
  lineGrad.addColorStop(0, 'rgba(2, 132, 199, 0)');
  lineGrad.addColorStop(0.28, 'rgba(2, 132, 199, 0.55)');
  lineGrad.addColorStop(0.5, 'rgba(245, 158, 11, 0.78)');
  lineGrad.addColorStop(0.72, 'rgba(13, 148, 136, 0.55)');
  lineGrad.addColorStop(1, 'rgba(2, 132, 199, 0)');

  ctx.strokeStyle = lineGrad;
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.moveTo(-lineHalf, ruleY);
  ctx.lineTo(lineHalf, ruleY);
  ctx.stroke();

  const orbX = Math.sin(elapsedTime * 1.45) * (lineHalf * 0.65);
  ctx.fillStyle = 'rgba(255, 255, 255, 0.92)';
  ctx.beginPath();
  ctx.arc(orbX, ruleY, 2.5, 0, Math.PI * 2);
  ctx.fill();

  ctx.restore();
}

const BOKEH_MOTE_COUNT = 12;
const SPARKLE_MOTE_COUNT = 10;

function drawSkyBokehAndSparkles(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  elapsedTime: number,
  worldScroll: number,
  intensity: number,
  qualityScale = 1
): void {
  if (intensity <= 0.005 || groundTop <= 60) return;

  ctx.save();
  ctx.beginPath();
  ctx.rect(0, 0, width, groundTop);
  ctx.clip();

  const span = width + 110;
  const usableHeight = Math.max(80, groundTop - 36);
  const bokehCount = Math.max(3, Math.round(BOKEH_MOTE_COUNT * qualityScale));
  const sparkleCount = Math.max(3, Math.round(SPARKLE_MOTE_COUNT * qualityScale));

  // Soft sunlit bokeh discs drifting slowly in the upper-mid sky
  for (let i = 0; i < bokehCount; i++) {
    const seedA = (i * 0.6180339887) % 1;
    const seedB = ((i * 0.3819660113) + 0.17) % 1;
    const radius = 10 + (i % 4) * 5.2 + seedB * 3.0;
    const driftSpeed = 6.5 + (i % 5) * 2.1;
    const rawX = seedA * span - (elapsedTime * driftSpeed + worldScroll * 0.048);
    const x = (((rawX % span) + span) % span) - 55;
    const baseY = 26 + seedB * (usableHeight * 0.82);
    const y = baseY + Math.sin(elapsedTime * (0.38 + (i % 3) * 0.12) + i * 1.37) * 14;
    const breathe = 0.68 + 0.32 * Math.sin(elapsedTime * 1.15 + i * 2.1);
    const alpha = intensity * breathe * (i % 3 === 0 ? 0.22 : 0.16);

    const grad = ctx.createRadialGradient(x, y, 0, x, y, radius);
    if (i % 3 === 0) {
      grad.addColorStop(0, `rgba(255, 250, 214, ${(alpha * 1.15).toFixed(3)})`);
      grad.addColorStop(0.65, `rgba(255, 244, 178, ${(alpha * 0.55).toFixed(3)})`);
      grad.addColorStop(1, 'rgba(255, 244, 178, 0)');
    } else {
      grad.addColorStop(0, `rgba(255, 255, 255, ${(alpha * 1.2).toFixed(3)})`);
      grad.addColorStop(0.68, `rgba(224, 247, 255, ${(alpha * 0.52).toFixed(3)})`);
      grad.addColorStop(1, 'rgba(224, 247, 255, 0)');
    }

    ctx.fillStyle = grad;
    ctx.beginPath();
    ctx.arc(x, y, radius, 0, Math.PI * 2);
    ctx.fill();

    if (radius >= 16) {
      ctx.strokeStyle = `rgba(255, 255, 255, ${(alpha * 0.42).toFixed(3)})`;
      ctx.lineWidth = 1;
      ctx.beginPath();
      ctx.arc(x, y, radius * 0.86, 0, Math.PI * 2);
      ctx.stroke();
    }
  }

  // Delicate 4-point sky sparkles with soft twinkle pulse
  for (let i = 0; i < sparkleCount; i++) {
    const seedA = ((i * 0.7548776662) + 0.31) % 1;
    const seedB = ((i * 0.569840291) + 0.09) % 1;
    const driftSpeed = 9.0 + (i % 4) * 2.6;
    const rawX = seedA * span - (elapsedTime * driftSpeed + worldScroll * 0.072);
    const x = (((rawX % span) + span) % span) - 55;
    const baseY = 22 + seedB * (usableHeight * 0.78);
    const y = baseY + Math.cos(elapsedTime * (0.55 + (i % 3) * 0.14) + i * 1.9) * 10;

    const pulseRaw = 0.5 + 0.5 * Math.sin(elapsedTime * (1.8 + (i % 3) * 0.5) + i * 2.4);
    const twinkle = pulseRaw * pulseRaw;
    const alpha = intensity * (0.12 + twinkle * 0.42);
    const arm = (3.4 + (i % 3) * 1.45) * (0.78 + twinkle * 0.34);

    // Subtle soft glow behind sparkle
    const glow = ctx.createRadialGradient(x, y, 0, x, y, arm * 1.9);
    glow.addColorStop(0, `rgba(255, 255, 255, ${(alpha * 0.55).toFixed(3)})`);
    glow.addColorStop(1, 'rgba(255, 255, 255, 0)');
    ctx.fillStyle = glow;
    ctx.beginPath();
    ctx.arc(x, y, arm * 1.9, 0, Math.PI * 2);
    ctx.fill();

    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(elapsedTime * 0.25 + i * 0.4);
    ctx.fillStyle =
      i % 2 === 0
        ? `rgba(255, 255, 255, ${alpha.toFixed(3)})`
        : `rgba(255, 246, 189, ${alpha.toFixed(3)})`;

    const inner = arm * 0.26;
    ctx.beginPath();
    ctx.moveTo(0, -arm);
    ctx.quadraticCurveTo(inner * 0.65, -inner * 0.65, arm, 0);
    ctx.quadraticCurveTo(inner * 0.65, inner * 0.65, 0, arm);
    ctx.quadraticCurveTo(-inner * 0.65, inner * 0.65, -arm, 0);
    ctx.quadraticCurveTo(-inner * 0.65, -inner * 0.65, 0, -arm);
    ctx.closePath();
    ctx.fill();
    ctx.restore();
  }

  ctx.restore();
}

function drawMapAtmosphere(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  elapsedTime: number,
  worldScroll: number,
  mapCfg: MapConfig,
  qualityScale = 1
): void {
  if (groundTop <= 70) return;
  const kind = mapCfg.atmosphereKind;
  if (kind === 'sunlitSparkles') return;

  ctx.save();
  ctx.beginPath();
  ctx.rect(0, 0, width, groundTop);
  ctx.clip();

  const span = width + 120;
  const baseCount = kind === 'rainShowers' || kind === 'neonDataRain' ? 24 : 18;
  const count = Math.max(5, Math.round(baseCount * qualityScale));

  for (let i = 0; i < count; i++) {
    const seedA = ((i * 0.6180339887) + mapCfg.stageNumber * 0.031) % 1;
    const seedB = ((i * 0.3819660113) + 0.13) % 1;

    if (kind === 'rainShowers') {
      const rx = (((seedA * span - elapsedTime * 190 - worldScroll * 0.35) % span) + span) % span - 40;
      const ry = ((seedB * groundTop + elapsedTime * 460) % groundTop);
      ctx.strokeStyle = 'rgba(224, 242, 254, 0.38)';
      ctx.lineWidth = 1.4;
      ctx.beginPath();
      ctx.moveTo(rx, ry);
      ctx.lineTo(rx - 6, ry + 16);
      ctx.stroke();
    } else if (kind === 'snowfall') {
      const sx = (((seedA * span - worldScroll * 0.14 + Math.sin(elapsedTime * 1.4 + i) * 22) % span) + span) % span - 30;
      const sy = ((seedB * groundTop + elapsedTime * (42 + (i % 4) * 14)) % groundTop);
      ctx.fillStyle = `rgba(255, 255, 255, ${(0.5 + (i % 3) * 0.16).toFixed(2)})`;
      ctx.beginPath();
      ctx.arc(sx, sy, 2 + (i % 3) * 1.2, 0, Math.PI * 2);
      ctx.fill();
    } else if (kind === 'driftingPetals') {
      const px = (((seedA * span - elapsedTime * (48 + (i % 4) * 12) - worldScroll * 0.18) % span) + span) % span - 30;
      const py = ((seedB * groundTop + elapsedTime * (34 + (i % 3) * 10)) % groundTop);
      ctx.save();
      ctx.translate(px, py);
      ctx.rotate(elapsedTime * 1.8 + i);
      ctx.fillStyle = i % 2 === 0 ? 'rgba(251, 207, 232, 0.8)' : 'rgba(255, 241, 242, 0.78)';
      ctx.beginPath();
      ctx.ellipse(0, 0, 5.2, 2.5, 0, 0, Math.PI * 2);
      ctx.fill();
      ctx.restore();
    } else if (kind === 'volcanicEmbers') {
      const ex = (((seedA * span - worldScroll * 0.22 + Math.sin(elapsedTime * 2.2 + i) * 18) % span) + span) % span - 30;
      const rawY = seedB * groundTop - elapsedTime * (68 + (i % 4) * 18);
      const ey = ((rawY % groundTop) + groundTop) % groundTop;
      const flicker = 0.55 + 0.45 * Math.sin(elapsedTime * 8 + i);
      ctx.fillStyle = i % 2 === 0
        ? `rgba(251, 146, 60, ${(0.82 * flicker).toFixed(2)})`
        : `rgba(254, 240, 138, ${(0.75 * flicker).toFixed(2)})`;
      ctx.beginPath();
      ctx.arc(ex, ey, 1.8 + (i % 3) * 1.1, 0, Math.PI * 2);
      ctx.fill();
    } else if (kind === 'fireflies') {
      const fx = (((seedA * span - worldScroll * 0.12 + Math.sin(elapsedTime * 1.1 + i * 2) * 28) % span) + span) % span - 20;
      const fy = groundTop * 0.42 + seedB * (groundTop * 0.52) + Math.cos(elapsedTime * 1.3 + i) * 14;
      const glow = 0.35 + 0.65 * Math.max(0, Math.sin(elapsedTime * 2.6 + i * 1.7));
      ctx.fillStyle = `rgba(253, 224, 71, ${(0.24 * glow).toFixed(2)})`;
      ctx.beginPath();
      ctx.arc(fx, fy, 8, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = `rgba(254, 249, 195, ${(0.92 * glow).toFixed(2)})`;
      ctx.beginPath();
      ctx.arc(fx, fy, 2.3, 0, Math.PI * 2);
      ctx.fill();
    } else if (kind === 'abyssBubbles') {
      const bx = (((seedA * span - worldScroll * 0.16 + Math.sin(elapsedTime * 1.9 + i) * 10) % span) + span) % span - 20;
      const rawY = seedB * groundTop - elapsedTime * (42 + (i % 4) * 12);
      const by = ((rawY % groundTop) + groundTop) % groundTop;
      const br = 3 + (i % 4) * 1.8;
      ctx.strokeStyle = 'rgba(207, 250, 254, 0.58)';
      ctx.lineWidth = 1.3;
      ctx.beginPath();
      ctx.arc(bx, by, br, 0, Math.PI * 2);
      ctx.stroke();
      ctx.fillStyle = 'rgba(255, 255, 255, 0.55)';
      ctx.beginPath();
      ctx.arc(bx - br * 0.32, by - br * 0.32, Math.max(1, br * 0.25), 0, Math.PI * 2);
      ctx.fill();
    } else if (kind === 'sandHaze') {
      const dx = (((seedA * span - elapsedTime * 220 - worldScroll * 0.4) % span) + span) % span - 40;
      const dy = groundTop * (0.28 + seedB * 0.68);
      ctx.strokeStyle = 'rgba(254, 243, 199, 0.26)';
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(dx, dy);
      ctx.lineTo(dx + 32 + (i % 3) * 14, dy + 2);
      ctx.stroke();
    } else if (kind === 'neonDataRain') {
      const nx = (((seedA * width * 1.1 - worldScroll * 0.2) % width) + width) % width;
      const ny = ((seedB * groundTop + elapsedTime * (150 + (i % 5) * 35)) % groundTop);
      ctx.strokeStyle = i % 2 === 0 ? 'rgba(34, 211, 238, 0.48)' : 'rgba(232, 121, 249, 0.42)';
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(nx, ny);
      ctx.lineTo(nx, ny + 15);
      ctx.stroke();
    } else if (kind === 'meteorShower') {
      const cycle = (elapsedTime * 0.45 + seedA * 4.5) % 4.5;
      if (cycle < 1.1) {
        const mx = width * (0.2 + seedB * 0.85) - cycle * 260;
        const my = 20 + seedA * (groundTop * 0.35) + cycle * 115;
        ctx.strokeStyle = `rgba(255, 255, 255, ${(0.75 * (1 - cycle / 1.1)).toFixed(2)})`;
        ctx.lineWidth = 2.2;
        ctx.beginPath();
        ctx.moveTo(mx, my);
        ctx.lineTo(mx + 28, my - 12);
        ctx.stroke();
      }
    }
  }
  ctx.restore();
}

function drawPastelHills(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  worldScroll: number,
  nightProgress: number,
  mapCfg: MapConfig
): void {
  const backColor =
    mapCfg.id === 'skyPastel'
      ? lerpThreeStageColor('#FADDE6', '#8A639E', '#3B215C', nightProgress)
      : mapCfg.hillBack;
  const frontColor =
    mapCfg.id === 'skyPastel'
      ? lerpThreeStageColor('#F5C3D3', '#6B4387', '#291347', nightProgress)
      : mapCfg.hillFront;

  drawTerrainLayer(
    ctx,
    width,
    groundTop,
    152,
    52,
    480,
    worldScroll * 0.16,
    backColor,
    mapCfg.terrainStyle,
    true,
    mapCfg
  );
  drawTerrainLayer(
    ctx,
    width,
    groundTop,
    84,
    34,
    390,
    worldScroll * 0.28 + 140,
    frontColor,
    mapCfg.terrainStyle,
    false,
    mapCfg
  );
}

function drawTerrainLayer(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  baseHeight: number,
  amplitude: number,
  wavelength: number,
  scroll: number,
  color: string,
  style: MapConfig['terrainStyle'],
  isBack: boolean,
  mapCfg: MapConfig
): void {
  if (style === 'rollingHills') {
    drawHillWave(ctx, width, groundTop, baseHeight, amplitude, wavelength, scroll, color);
    return;
  }

  if (style === 'floatingIslands') {
    const islandSpan = isBack ? 240 : 210;
    const offset = scroll % islandSpan;
    ctx.fillStyle = color;
    for (let x = -offset - islandSpan; x < width + islandSpan; x += islandSpan) {
      const iw = isBack ? 116 : 94;
      const ih = isBack ? 36 : 28;
      const iy =
        groundTop -
        (isBack ? 158 : 96) +
        Math.sin((x + scroll) * 0.014) * 18;
      ctx.beginPath();
      ctx.moveTo(x, iy);
      ctx.quadraticCurveTo(x + iw * 0.5, iy - 12, x + iw, iy);
      ctx.lineTo(x + iw * 0.72, iy + ih);
      ctx.lineTo(x + iw * 0.45, iy + ih + 10);
      ctx.lineTo(x + iw * 0.2, iy + ih * 0.85);
      ctx.closePath();
      ctx.fill();

      ctx.fillStyle = isBack ? mapCfg.cloudFill : mapCfg.grassBright;
      ctx.globalAlpha = 0.55;
      ctx.fillRect(x + 8, iy - 4, iw - 16, 5);
      ctx.globalAlpha = 1;
      ctx.fillStyle = color;
    }
    drawHillWave(
      ctx,
      width,
      groundTop,
      isBack ? 56 : 34,
      16,
      360,
      scroll * 0.8,
      color
    );
    return;
  }

  ctx.beginPath();
  ctx.moveTo(-24, groundTop);

  if (style === 'alpinePeaks') {
    const step = isBack ? 92 : 76;
    const offset = scroll % step;
    for (let x = -offset - step; x <= width + step * 2; x += step) {
      const peakH = baseHeight + (((Math.abs(Math.round((x + scroll) / step)) * 37) % 5) / 4) * amplitude;
      ctx.lineTo(x, groundTop - baseHeight * 0.45);
      ctx.lineTo(x + step * 0.52, groundTop - peakH);
    }
  } else if (style === 'canyonMesas') {
    const step = isBack ? 140 : 112;
    const offset = scroll % step;
    for (let x = -offset - step; x <= width + step * 2; x += step) {
      const mesaH = baseHeight + (isBack ? 24 : 14);
      ctx.lineTo(x, groundTop - baseHeight * 0.52);
      ctx.lineTo(x + step * 0.14, groundTop - mesaH);
      ctx.lineTo(x + step * 0.62, groundTop - mesaH);
      ctx.lineTo(x + step * 0.78, groundTop - baseHeight * 0.52);
    }
  } else if (style === 'pineRidges') {
    const step = isBack ? 34 : 28;
    const offset = scroll % step;
    for (let x = -offset - step; x <= width + step * 2; x += step) {
      const hillY =
        groundTop -
        baseHeight * 0.8 -
        Math.sin(((x + scroll) / wavelength) * Math.PI * 2) * (amplitude * 0.55);
      ctx.lineTo(x, hillY);
      ctx.lineTo(x + step * 0.5, hillY - (isBack ? 26 : 32));
    }
  } else if (style === 'sandDunes') {
    const step = isBack ? 150 : 120;
    const offset = scroll % step;
    for (let x = -offset - step; x <= width + step * 2; x += step) {
      const peakY = groundTop - baseHeight - amplitude * 0.65;
      const valleyY = groundTop - baseHeight * 0.55;
      ctx.quadraticCurveTo(x + step * 0.45, peakY - 14, x + step * 0.68, peakY);
      ctx.quadraticCurveTo(x + step * 0.84, valleyY, x + step, valleyY);
    }
  } else if (style === 'volcanicCaldera') {
    const step = isBack ? 130 : 104;
    const offset = scroll % step;
    for (let x = -offset - step; x <= width + step * 2; x += step) {
      ctx.lineTo(x, groundTop - baseHeight * 0.55);
      ctx.lineTo(x + step * 0.25, groundTop - baseHeight - amplitude * 0.8);
      ctx.lineTo(x + step * 0.48, groundTop - baseHeight - amplitude * 0.35);
      ctx.lineTo(x + step * 0.72, groundTop - baseHeight - amplitude * 0.82);
    }
  } else if (style === 'coralArches') {
    const step = isBack ? 118 : 96;
    const offset = scroll % step;
    for (let x = -offset - step; x <= width + step * 2; x += step) {
      const h = baseHeight + amplitude * 0.45;
      ctx.quadraticCurveTo(x + step * 0.25, groundTop - h * 1.18, x + step * 0.5, groundTop - h * 0.72);
      ctx.quadraticCurveTo(x + step * 0.76, groundTop - h * 1.24, x + step, groundTop - baseHeight * 0.55);
    }
  } else if (style === 'cyberSkyline') {
    const step = isBack ? 76 : 62;
    const offset = scroll % step;
    for (let i = -2; i <= Math.ceil(width / step) + 2; i++) {
      const x = i * step - offset;
      const idx = Math.floor((x + scroll) / step);
      const hFactor = 0.55 + ((Math.abs(idx * 7 + (isBack ? 3 : 1)) % 5) / 4) * 0.85;
      const topY = groundTop - baseHeight * hFactor - 12;
      ctx.lineTo(x, topY);
      ctx.lineTo(x + step * 0.86, topY);
      ctx.lineTo(x + step * 0.86, groundTop - baseHeight * 0.35);
      ctx.lineTo(x + step, groundTop - baseHeight * 0.35);
    }
  } else if (style === 'pyramidMonoliths') {
    const step = isBack ? 136 : 108;
    const offset = scroll % step;
    for (let x = -offset - step; x <= width + step * 2; x += step) {
      ctx.lineTo(x, groundTop - baseHeight * 0.42);
      ctx.lineTo(x + step * 0.42, groundTop - baseHeight - amplitude * 0.85);
      ctx.lineTo(x + step * 0.84, groundTop - baseHeight * 0.42);
    }
  }

  ctx.lineTo(width + 24, groundTop);
  ctx.closePath();
  ctx.fillStyle = color;
  ctx.fill();

  if (style === 'cyberSkyline' && !isBack) {
    const step = 62;
    const offset = scroll % step;
    ctx.fillStyle = mapCfg.grassBright;
    ctx.globalAlpha = 0.34;
    for (let i = -2; i <= Math.ceil(width / step) + 2; i++) {
      const x = i * step - offset;
      const idx = Math.floor((x + scroll) / step);
      const hFactor = 0.55 + ((Math.abs(idx * 7 + 1) % 5) / 4) * 0.85;
      const topY = groundTop - baseHeight * hFactor - 12;
      for (let wy = topY + 8; wy < groundTop - 22; wy += 14) {
        ctx.fillRect(x + 8, wy, 8, 6);
        ctx.fillRect(x + 24, wy, 8, 6);
      }
    }
    ctx.globalAlpha = 1;
  }
}

function drawHillWave(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  baseHeight: number,
  amplitude: number,
  wavelength: number,
  scroll: number,
  color: string
): void {
  ctx.beginPath();
  ctx.moveTo(-20, groundTop);
  const phase = (scroll / wavelength) * Math.PI * 2;
  for (let x = -20; x <= width + 20; x += 16) {
    const y =
      groundTop -
      baseHeight -
      Math.sin((x / wavelength) * Math.PI * 2 + phase) * amplitude;
    ctx.lineTo(x, y);
  }
  ctx.lineTo(width + 20, groundTop);
  ctx.closePath();
  ctx.fillStyle = color;
  ctx.fill();
}

function drawPipes3D(
  ctx: CanvasRenderingContext2D,
  pipes: PipePair[],
  groundTop: number,
  elapsedTime: number,
  mapCfg: MapConfig
): void {
  for (const pipe of pipes) {
    const { topBottom, bottomTop, gapCenterY } = getPipeBoundsAt(
      pipe,
      elapsedTime
    );
    if (pipe.kind === 'skyDrone') {
      drawSkyDrone3D(
        ctx,
        pipe.x + PHYSICS.pipeWidth / 2,
        gapCenterY,
        elapsedTime,
        pipe.phase
      );
      continue;
    }

    if (topBottom > 0) {
      if (pipe.kind === 'crystalSpire') {
        drawCrystalSpire3D(
          ctx,
          pipe.x,
          -12,
          topBottom,
          true,
          pipe.phase,
          elapsedTime
        );
      } else {
        drawSingle3DObstacle(
          ctx,
          pipe.x,
          -12,
          topBottom,
          true,
          pipe.kind,
          pipe.phase,
          elapsedTime,
          mapCfg
        );
      }
    }
    if (bottomTop < groundTop) {
      if (pipe.kind === 'crystalSpire') {
        drawCrystalSpire3D(
          ctx,
          pipe.x,
          bottomTop,
          groundTop,
          false,
          pipe.phase,
          elapsedTime
        );
      } else {
        drawSingle3DObstacle(
          ctx,
          pipe.x,
          bottomTop,
          groundTop,
          false,
          pipe.kind,
          pipe.phase,
          elapsedTime,
          mapCfg
        );
      }
    }
  }
}

function drawSingle3DObstacle(
  ctx: CanvasRenderingContext2D,
  x: number,
  top: number,
  bottom: number,
  capAtBottom: boolean,
  kind: ObstacleKind,
  phase: number,
  elapsedTime: number,
  mapCfg: MapConfig
): void {
  const w = PHYSICS.pipeWidth;
  const overhang = PHYSICS.pipeCapOverhang;
  const capH = PHYSICS.pipeCapHeight;
  const depth = PHYSICS.obstacle3dDepth;
  const skewY = 6;

  let colors: string[];
  let sideShadow: string;
  let rimAccent: string;
  let borderColor: string;

  if (kind === 'emeraldCylinder') {
    colors = [...mapCfg.pillarGradient];
    sideShadow = mapCfg.pillarSideShadow;
    rimAccent = mapCfg.pillarRim;
    borderColor = mapCfg.pillarBorder;
  } else if (kind === 'hoverPropellerGate') {
    colors = ['#1D4ED8', '#3B82F6', '#93C5FD', '#3B82F6', '#1D4ED8'];
    sideShadow = '#172554';
    rimAccent = '#FBBF24';
    borderColor = '#0F172A';
  } else if (kind === 'teslaCoil') {
    colors = ['#1E293B', '#475569', '#94A3B8', '#475569', '#1E293B'];
    sideShadow = '#0F172A';
    rimAccent = '#38BDF8';
    borderColor = '#020617';
  } else {
    colors = ['#9F1239', '#E11D48', '#FDA4AF', '#E11D48', '#9F1239'];
    sideShadow = '#4C0519';
    rimAccent = '#FBBF24';
    borderColor = '#2D0612';
  }

  const sh = bottom - top;
  const capX = x - overhang;
  const capW = w + overhang * 2;
  const capY = capAtBottom ? bottom - capH : top;

  // Cast shadow
  ctx.fillStyle = 'rgba(15, 23, 42, 0.10)';
  ctx.fillRect(x + depth + 4, top + 2, w, sh);

  // 3D Extruded side face on shaft
  ctx.beginPath();
  ctx.moveTo(x + w, top);
  ctx.lineTo(x + w + depth, top - skewY);
  ctx.lineTo(x + w + depth, bottom - skewY);
  ctx.lineTo(x + w, bottom);
  ctx.closePath();
  ctx.fillStyle = sideShadow;
  ctx.fill();

  // Front cylindrical face on shaft
  paintCylinderRect(ctx, x, top, w, sh, colors);

  // Animated shine sweep
  ctx.save();
  ctx.beginPath();
  ctx.rect(x, top, w, sh);
  ctx.clip();
  const sweepPos = ((elapsedTime * 90 + phase * 60) % (sh + 120)) - 60;
  ctx.fillStyle = 'rgba(255, 255, 255, 0.22)';
  ctx.fillRect(x, top + sweepPos, w, 18);

  if (kind === 'beaconTower') {
    ctx.fillStyle = 'rgba(251, 191, 36, 0.75)';
    for (let ry = top + 38; ry < bottom - 38; ry += 56) {
      ctx.fillRect(x + 2, ry, w - 4, 5);
    }
  } else if (kind === 'teslaCoil') {
    const pulse = 0.55 + 0.45 * Math.sin(elapsedTime * 7.5 + phase);
    for (let ry = top + 30; ry < bottom - 30; ry += 38) {
      ctx.fillStyle = `rgba(56, 189, 248, ${(0.35 + 0.55 * pulse).toFixed(3)})`;
      ctx.fillRect(x + 2, ry, w - 4, 6);
      ctx.fillStyle = `rgba(255, 255, 255, ${(0.65 * pulse).toFixed(3)})`;
      ctx.fillRect(x + 2, ry + 1.5, w - 4, 2);
    }
  }
  ctx.restore();

  // 3D Extruded side face on cap
  ctx.beginPath();
  ctx.moveTo(capX + capW, capY);
  ctx.lineTo(capX + capW + depth, capY - skewY);
  ctx.lineTo(capX + capW + depth, capY + capH - skewY);
  ctx.lineTo(capX + capW, capY + capH);
  ctx.closePath();
  ctx.fillStyle = sideShadow;
  ctx.fill();

  paintCylinderRect(ctx, capX, capY, capW, capH, colors);

  // 3D Elliptical hollow rim at pipe mouth
  const mouthY = capAtBottom ? capY + capH : capY;
  const mouthCX = capX + capW / 2 + 2;
  const mouthRX = (capW - 4) / 2;
  const mouthRY = 5.5;

  ctx.fillStyle = rimAccent;
  ctx.beginPath();
  ctx.ellipse(mouthCX, mouthY, mouthRX, mouthRY, 0, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = '#0B1910';
  ctx.beginPath();
  ctx.ellipse(
    mouthCX,
    mouthY,
    Math.max(4, mouthRX - 3),
    Math.max(2, mouthRY - 2.5),
    0,
    0,
    Math.PI * 2
  );
  ctx.fill();

  ctx.strokeStyle = borderColor;
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.ellipse(mouthCX, mouthY, mouthRX, mouthRY, 0, 0, Math.PI * 2);
  ctx.stroke();

  // Borders
  ctx.strokeStyle = borderColor;
  ctx.lineWidth = 2.2;
  ctx.lineJoin = 'round';
  ctx.strokeRect(x, top, w, sh);
  ctx.beginPath();
  ctx.moveTo(x + w, top);
  ctx.lineTo(x + w + depth, top - skewY);
  ctx.lineTo(x + w + depth, bottom - skewY);
  ctx.lineTo(x + w, bottom);
  ctx.closePath();
  ctx.stroke();

  ctx.strokeRect(capX, capY, capW, capH);
  ctx.beginPath();
  ctx.moveTo(capX + capW, capY);
  ctx.lineTo(capX + capW + depth, capY - skewY);
  ctx.lineTo(capX + capW + depth, capY + capH - skewY);
  ctx.lineTo(capX + capW, capY + capH);
  ctx.closePath();
  ctx.stroke();

  if (kind === 'hoverPropellerGate') {
    const propY = capAtBottom ? capY + 8 : capY + capH - 8;
    drawSpinningPropeller3D(
      ctx,
      capX + capW / 2,
      propY,
      elapsedTime * 11 + phase
    );
  } else if (kind === 'beaconTower') {
    const orbY = capAtBottom ? capY + 10 : capY + capH - 10;
    const orbX = capX + capW / 2;
    const glow = 0.55 + 0.45 * Math.sin(elapsedTime * 6.5 + phase);
    ctx.fillStyle = `rgba(251, 191, 36, ${0.35 * glow})`;
    ctx.beginPath();
    ctx.arc(orbX, orbY, 11, 0, Math.PI * 2);
    ctx.fill();

    const orbGrad = ctx.createRadialGradient(
      orbX - 2,
      orbY - 2,
      1,
      orbX,
      orbY,
      6
    );
    orbGrad.addColorStop(0, '#FFFFFF');
    orbGrad.addColorStop(0.5, '#FBBF24');
    orbGrad.addColorStop(1, '#B45309');
    ctx.fillStyle = orbGrad;
    ctx.beginPath();
    ctx.arc(orbX, orbY, 6, 0, Math.PI * 2);
    ctx.fill();
  } else if (kind === 'teslaCoil') {
    drawTeslaEmitterArcs(
      ctx,
      capX,
      capY,
      capW,
      capH,
      capAtBottom,
      elapsedTime,
      phase
    );
  }
}

function drawCrystalSpire3D(
  ctx: CanvasRenderingContext2D,
  x: number,
  top: number,
  bottom: number,
  tipAtBottom: boolean,
  phase: number,
  elapsedTime: number
): void {
  const w = PHYSICS.pipeWidth;
  const depth = PHYSICS.obstacle3dDepth;
  const skewY = 6;
  const totalH = bottom - top;
  if (totalH <= 8) return;

  const tipH = Math.min(34, totalH * 0.45);
  const shaftTop = tipAtBottom ? top : top + tipH;
  const shaftBottom = tipAtBottom ? bottom - tipH : bottom;
  const shaftH = shaftBottom - shaftTop;

  // Soft shadow
  ctx.fillStyle = 'rgba(15, 23, 42, 0.09)';
  ctx.fillRect(x + depth + 4, top + 2, w, totalH);

  if (shaftH > 0) {
    // 3D extruded right side
    ctx.beginPath();
    ctx.moveTo(x + w, shaftTop);
    ctx.lineTo(x + w + depth, shaftTop - skewY);
    ctx.lineTo(x + w + depth, shaftBottom - skewY);
    ctx.lineTo(x + w, shaftBottom);
    ctx.closePath();
    ctx.fillStyle = '#2E1065';
    ctx.fill();

    // 3 faceted crystal planes
    ctx.fillStyle = 'rgba(34, 211, 238, 0.9)';
    ctx.fillRect(x, shaftTop, w * 0.28, shaftH);

    const centerGrad = ctx.createLinearGradient(0, shaftTop, 0, shaftBottom);
    centerGrad.addColorStop(0, '#C4B5FD');
    centerGrad.addColorStop(0.5, '#8B5CF6');
    centerGrad.addColorStop(1, '#C4B5FD');
    ctx.fillStyle = centerGrad;
    ctx.fillRect(x + w * 0.28, shaftTop, w * 0.42, shaftH);

    ctx.fillStyle = '#4C1D95';
    ctx.fillRect(x + w * 0.7, shaftTop, w * 0.3, shaftH);

    // Diagonal sheen
    ctx.save();
    ctx.beginPath();
    ctx.rect(x, shaftTop, w, shaftH);
    ctx.clip();
    const sweepY =
      shaftTop + (((elapsedTime * 78 + phase * 48) % (shaftH + 100)) - 50);
    ctx.beginPath();
    ctx.moveTo(x, sweepY);
    ctx.lineTo(x + w, sweepY - 22);
    ctx.lineTo(x + w, sweepY - 6);
    ctx.lineTo(x, sweepY + 16);
    ctx.closePath();
    ctx.fillStyle = 'rgba(255, 255, 255, 0.32)';
    ctx.fill();
    ctx.restore();

    ctx.strokeStyle = '#1E1B4B';
    ctx.lineWidth = 2;
    ctx.lineJoin = 'round';
    ctx.strokeRect(x, shaftTop, w, shaftH);
    ctx.beginPath();
    ctx.moveTo(x + w, shaftTop);
    ctx.lineTo(x + w + depth, shaftTop - skewY);
    ctx.lineTo(x + w + depth, shaftBottom - skewY);
    ctx.lineTo(x + w, shaftBottom);
    ctx.closePath();
    ctx.stroke();

    ctx.lineWidth = 1.4;
    ctx.beginPath();
    ctx.moveTo(x + w * 0.28, shaftTop);
    ctx.lineTo(x + w * 0.28, shaftBottom);
    ctx.moveTo(x + w * 0.7, shaftTop);
    ctx.lineTo(x + w * 0.7, shaftBottom);
    ctx.stroke();
  }

  // Pointed faceted crystal tip
  const collarY = tipAtBottom ? shaftBottom : shaftTop;
  const apexY = tipAtBottom ? bottom : top;
  const apexX = x + w * 0.5;
  const leftCollarX = x - 4;
  const rightCollarX = x + w + 4;
  const midLeftX = x + w * 0.28;
  const midRightX = x + w * 0.7;

  const drawTri = (
    x1: number,
    y1: number,
    x2: number,
    y2: number,
    x3: number,
    y3: number,
    fill: string
  ) => {
    ctx.beginPath();
    ctx.moveTo(x1, y1);
    ctx.lineTo(x2, y2);
    ctx.lineTo(x3, y3);
    ctx.closePath();
    ctx.fillStyle = fill;
    ctx.fill();
    ctx.strokeStyle = '#1E1B4B';
    ctx.lineWidth = 2.1;
    ctx.lineJoin = 'round';
    ctx.stroke();
  };

  drawTri(
    rightCollarX,
    collarY,
    rightCollarX + depth * 0.85,
    collarY - skewY,
    apexX,
    apexY,
    '#2E1065'
  );
  drawTri(leftCollarX, collarY, midLeftX, collarY, apexX, apexY, '#22D3EE');
  drawTri(midLeftX, collarY, midRightX, collarY, apexX, apexY, '#C4B5FD');
  drawTri(midRightX, collarY, rightCollarX, collarY, apexX, apexY, '#8B5CF6');

  const glint = 0.45 + 0.55 * Math.abs(Math.sin(elapsedTime * 5 + phase));
  ctx.fillStyle = `rgba(255, 255, 255, ${(0.75 * glint).toFixed(3)})`;
  ctx.beginPath();
  ctx.arc(
    x + w * 0.36,
    collarY + (apexY - collarY) * 0.45,
    4.5 * glint,
    0,
    Math.PI * 2
  );
  ctx.fill();
}

function drawTeslaEmitterArcs(
  ctx: CanvasRenderingContext2D,
  capX: number,
  capY: number,
  capW: number,
  capH: number,
  capAtBottom: boolean,
  elapsedTime: number,
  phase: number
): void {
  const mouthY = capAtBottom ? capY + capH : capY;
  const prongY = capAtBottom ? mouthY - 5 : mouthY + 5;
  const leftX = capX + 14;
  const rightX = capX + capW - 14;

  for (const px of [leftX, rightX]) {
    ctx.fillStyle = '#38BDF8';
    ctx.beginPath();
    ctx.arc(px, prongY, 4.2, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = '#FFFFFF';
    ctx.beginPath();
    ctx.arc(px, prongY, 2, 0, Math.PI * 2);
    ctx.fill();
  }

  const flicker = 0.55 + 0.45 * Math.sin(elapsedTime * 18 + phase);
  const drawArc = () => {
    ctx.beginPath();
    ctx.moveTo(leftX, prongY);
    const segments = 5;
    for (let i = 1; i < segments; i++) {
      const t = i / segments;
      const ax = leftX + (rightX - leftX) * t;
      const jitter = Math.sin(elapsedTime * 28 + i * 2.7 + phase) * 5.5;
      ctx.lineTo(ax, prongY + jitter);
    }
    ctx.lineTo(rightX, prongY);
  };

  ctx.save();
  ctx.lineCap = 'round';
  ctx.lineJoin = 'round';
  drawArc();
  ctx.strokeStyle = `rgba(56, 189, 248, ${(0.45 * flicker).toFixed(3)})`;
  ctx.lineWidth = 5;
  ctx.stroke();

  drawArc();
  ctx.strokeStyle = `rgba(255, 255, 255, ${(0.92 * flicker).toFixed(3)})`;
  ctx.lineWidth = 1.8;
  ctx.stroke();
  ctx.restore();
}

function drawSkyDrone3D(
  ctx: CanvasRenderingContext2D,
  cx: number,
  cy: number,
  elapsedTime: number,
  phase: number
): void {
  const pulse = 0.75 + 0.25 * Math.sin(elapsedTime * 7 + phase);
  const spin = elapsedTime * 3.8 + phase;

  // Cast shadow + danger aura
  ctx.fillStyle = 'rgba(15, 23, 42, 0.16)';
  ctx.beginPath();
  ctx.arc(cx + 5, cy + 6, 28, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = `rgba(251, 113, 133, ${(0.16 * pulse).toFixed(3)})`;
  ctx.beginPath();
  ctx.arc(cx, cy, 36, 0, Math.PI * 2);
  ctx.fill();

  // Rotating 4-blade armored spikes
  ctx.save();
  ctx.translate(cx, cy);
  ctx.rotate(spin);
  for (let i = 0; i < 4; i++) {
    ctx.save();
    ctx.rotate((Math.PI / 2) * i);
    ctx.beginPath();
    ctx.moveTo(-5, -16);
    ctx.lineTo(0, -33);
    ctx.lineTo(5, -16);
    ctx.closePath();
    ctx.fillStyle = '#475569';
    ctx.fill();
    ctx.strokeStyle = '#0F172A';
    ctx.lineWidth = 1.8;
    ctx.lineJoin = 'round';
    ctx.stroke();

    ctx.fillStyle = '#FB7185';
    ctx.beginPath();
    ctx.arc(0, -29, 2.6, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  }
  ctx.restore();

  // Volumetric 3D sphere hull
  const hullR = 21;
  const hullGrad = ctx.createRadialGradient(
    cx - 7,
    cy - 8,
    2,
    cx,
    cy,
    hullR
  );
  hullGrad.addColorStop(0, '#FFFFFF');
  hullGrad.addColorStop(0.2, '#A5B4FC');
  hullGrad.addColorStop(0.65, '#4338CA');
  hullGrad.addColorStop(1, '#312E81');
  ctx.fillStyle = hullGrad;
  ctx.beginPath();
  ctx.arc(cx, cy, hullR, 0, Math.PI * 2);
  ctx.fill();

  // Equatorial armor band
  ctx.fillStyle = '#1E1B4B';
  ctx.fillRect(cx - hullR * 0.95, cy - 3, hullR * 1.9, 6);

  ctx.strokeStyle = '#0F172A';
  ctx.lineWidth = 2.4;
  ctx.beginPath();
  ctx.arc(cx, cy, hullR, 0, Math.PI * 2);
  ctx.stroke();

  // Glowing scanner core
  ctx.fillStyle = '#0F172A';
  ctx.beginPath();
  ctx.arc(cx, cy, 8.5, 0, Math.PI * 2);
  ctx.fill();

  const coreGrad = ctx.createRadialGradient(cx - 2, cy - 2, 1, cx, cy, 6.5);
  coreGrad.addColorStop(0, '#FFFFFF');
  coreGrad.addColorStop(0.5, '#FB7185');
  coreGrad.addColorStop(1, '#BE123C');
  ctx.fillStyle = coreGrad;
  ctx.beginPath();
  ctx.arc(cx, cy, 6.5, 0, Math.PI * 2);
  ctx.fill();
}

function paintCylinderRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  colors: string[]
): void {
  const grad = ctx.createLinearGradient(x, 0, x + w, 0);
  grad.addColorStop(0, colors[0]);
  grad.addColorStop(0.2, colors[1]);
  grad.addColorStop(0.36, colors[2]);
  grad.addColorStop(0.68, colors[3]);
  grad.addColorStop(1, colors[4]);
  ctx.fillStyle = grad;
  ctx.fillRect(x, y, w, h);
}

function drawSpinningPropeller3D(
  ctx: CanvasRenderingContext2D,
  cx: number,
  cy: number,
  angle: number
): void {
  const bladeW = Math.abs(Math.cos(angle)) * 24 + 4;
  const grad = ctx.createLinearGradient(cx - bladeW, cy, cx + bladeW, cy);
  grad.addColorStop(0, '#B45309');
  grad.addColorStop(0.5, '#FBBF24');
  grad.addColorStop(1, '#FFFFFF');
  ctx.fillStyle = grad;

  ctx.beginPath();
  ctx.ellipse(cx - bladeW * 0.55, cy, bladeW / 2, 3.5, 0, 0, Math.PI * 2);
  ctx.fill();
  ctx.beginPath();
  ctx.ellipse(cx + bladeW * 0.55, cy, bladeW / 2, 3.5, 0, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = '#0F172A';
  ctx.beginPath();
  ctx.arc(cx, cy, 5, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = 'rgba(255,255,255,0.8)';
  ctx.beginPath();
  ctx.arc(cx - 1.2, cy - 1.2, 2, 0, Math.PI * 2);
  ctx.fill();
}

function drawCoins3D(
  ctx: CanvasRenderingContext2D,
  coins: CoinPickup[],
  elapsedTime: number
): void {
  for (const c of coins) {
    if (c.collected) continue;
    const amp = c.bobAmplitude ?? 6;
    const spd = c.bobSpeed ?? 4.2;
    const y = c.baseY + Math.sin(elapsedTime * spd + c.phase) * amp;
    const pulse = 1 + 0.06 * Math.sin(elapsedTime * 5.8 + c.phase);
    const spinCos = Math.cos(elapsedTime * 3.8 + c.phase);
    const spinX = Math.max(0.24, Math.abs(spinCos));
    const rimDepth = (1 - spinX) * 5.5;
    const rimShift = spinCos >= 0 ? -rimDepth : rimDepth;

    ctx.save();
    ctx.translate(c.x, y);

    // Outer radiant gold halo
    const glowPulse = 0.84 + 0.16 * Math.sin(elapsedTime * 7.2 + c.phase);
    ctx.fillStyle = 'rgba(251, 191, 36, 0.28)';
    ctx.beginPath();
    ctx.arc(0, 0, 26 * glowPulse, 0, Math.PI * 2);
    ctx.fill();

    ctx.strokeStyle = 'rgba(254, 240, 138, 0.72)';
    ctx.lineWidth = 1.4;
    ctx.beginPath();
    ctx.arc(0, 0, 21 * glowPulse, 0, Math.PI * 2);
    ctx.stroke();

    // Orbiting 4-point glints
    ctx.fillStyle = 'rgba(255, 255, 255, 0.94)';
    for (let i = 0; i < 4; i++) {
      const ang = elapsedTime * 2.2 + c.phase + (i * Math.PI) / 2;
      const gx = Math.cos(ang) * 20.5;
      const gy = Math.sin(ang) * 18.5;
      ctx.beginPath();
      ctx.moveTo(gx, gy - 3.6);
      ctx.lineTo(gx + 1.3, gy - 1.3);
      ctx.lineTo(gx + 3.6, gy);
      ctx.lineTo(gx + 1.3, gy + 1.3);
      ctx.lineTo(gx, gy + 3.6);
      ctx.lineTo(gx - 1.3, gy + 1.3);
      ctx.lineTo(gx - 3.6, gy);
      ctx.lineTo(gx - 1.3, gy - 1.3);
      ctx.closePath();
      ctx.fill();
    }

    const r = 15.5 * pulse;
    const rx = r * spinX;

    // 3D Coin metallic edge thickness when turned sideways
    if (rimDepth > 0.3) {
      ctx.fillStyle = '#B45309';
      ctx.beginPath();
      ctx.ellipse(rimShift, 0, rx, r, 0, 0, Math.PI * 2);
      ctx.fill();
      ctx.strokeStyle = '#78350F';
      ctx.lineWidth = 1.6;
      ctx.stroke();
    }

    // Coin face gradient
    const faceGrad = ctx.createRadialGradient(-rx * 0.35, -r * 0.38, 1, 0, 0, r * 1.05);
    faceGrad.addColorStop(0, '#FFFFFF');
    faceGrad.addColorStop(0.22, '#FEF08A');
    faceGrad.addColorStop(0.62, '#F59E0B');
    faceGrad.addColorStop(1, '#D97706');
    ctx.fillStyle = faceGrad;
    ctx.beginPath();
    ctx.ellipse(0, 0, rx, r, 0, 0, Math.PI * 2);
    ctx.fill();

    ctx.strokeStyle = '#78350F';
    ctx.lineWidth = 1.9;
    ctx.stroke();

    // Inner embossed coin rim
    ctx.strokeStyle = 'rgba(254, 249, 195, 0.85)';
    ctx.lineWidth = 1.3;
    ctx.beginPath();
    ctx.ellipse(0, 0, rx * 0.74, r * 0.74, 0, 0, Math.PI * 2);
    ctx.stroke();

    // Embossed center star emblem
    if (rx > 4.2) {
      ctx.fillStyle = '#92400E';
      ctx.beginPath();
      for (let s = 0; s < 8; s++) {
        const sr = s % 2 === 0 ? 6.2 : 2.6;
        const sa = -Math.PI / 2 + s * (Math.PI / 4);
        const sx = Math.cos(sa) * sr * spinX;
        const sy = Math.sin(sa) * sr;
        if (s === 0) ctx.moveTo(sx, sy);
        else ctx.lineTo(sx, sy);
      }
      ctx.closePath();
      ctx.fill();

      ctx.fillStyle = '#FEF9C3';
      ctx.beginPath();
      for (let s = 0; s < 8; s++) {
        const sr = s % 2 === 0 ? 4.4 : 1.9;
        const sa = -Math.PI / 2 + s * (Math.PI / 4);
        const sx = Math.cos(sa) * sr * spinX;
        const sy = Math.sin(sa) * sr;
        if (s === 0) ctx.moveTo(sx, sy);
        else ctx.lineTo(sx, sy);
      }
      ctx.closePath();
      ctx.fill();
    }

    ctx.restore();
  }
}

function drawDiamonds3D(
  ctx: CanvasRenderingContext2D,
  diamonds: DiamondPickup[],
  elapsedTime: number
): void {
  for (const d of diamonds) {
    if (d.collected) continue;
    const amp = d.bobAmplitude ?? 8;
    const spd = d.bobSpeed ?? 4.8;
    const y = d.baseY + Math.sin(elapsedTime * spd + d.phase) * amp;
    const pulse = 1 + 0.09 * Math.sin(elapsedTime * 6.5 + d.phase);
    const spinX = 0.72 + 0.28 * Math.cos(elapsedTime * 3.8 + d.phase);
    const isJackpot = d.value > 1;

    ctx.save();
    ctx.translate(d.x, y);

    // Outer crystalline aura ring
    const auraPulse = 0.85 + 0.15 * Math.sin(elapsedTime * 8 + d.phase);
    ctx.fillStyle = isJackpot
      ? 'rgba(56, 189, 248, 0.36)'
      : 'rgba(14, 165, 233, 0.26)';
    ctx.beginPath();
    ctx.arc(0, 0, (isJackpot ? 27 : 22) * auraPulse, 0, Math.PI * 2);
    ctx.fill();

    if (isJackpot) {
      ctx.strokeStyle = 'rgba(186, 230, 253, 0.82)';
      ctx.lineWidth = 1.5;
      ctx.beginPath();
      ctx.arc(0, 0, 21 * auraPulse, 0, Math.PI * 2);
      ctx.stroke();
    }

    // Orbiting sparkle twinkles around the floating crystal
    ctx.fillStyle = 'rgba(255, 255, 255, 0.94)';
    const twinkleCount = isJackpot ? 4 : 2;
    for (let i = 0; i < twinkleCount; i++) {
      const ang =
        elapsedTime * 2.8 + d.phase + (i * Math.PI * 2) / twinkleCount;
      const gx = Math.cos(ang) * 19;
      const gy = Math.sin(ang) * 16;
      ctx.beginPath();
      ctx.moveTo(gx, gy - 3.6);
      ctx.lineTo(gx + 1.2, gy - 1.2);
      ctx.lineTo(gx + 3.6, gy);
      ctx.lineTo(gx + 1.2, gy + 1.2);
      ctx.lineTo(gx, gy + 3.6);
      ctx.lineTo(gx - 1.2, gy + 1.2);
      ctx.lineTo(gx - 3.6, gy);
      ctx.lineTo(gx - 1.2, gy - 1.2);
      ctx.closePath();
      ctx.fill();
    }

    ctx.scale(pulse * spinX, pulse);

    const s = isJackpot ? 1.18 : 1.0;
    ctx.scale(s, s);

    // Brilliant faceted diamond geometry centered at (0, 0)
    // Crown left bevel
    ctx.beginPath();
    ctx.moveTo(-7.5, -11);
    ctx.lineTo(-4.5, -3);
    ctx.lineTo(-14, -3);
    ctx.closePath();
    ctx.fillStyle = '#BAE6FD';
    ctx.fill();

    // Crown center-left bright facet
    ctx.beginPath();
    ctx.moveTo(-7.5, -11);
    ctx.lineTo(0, -11);
    ctx.lineTo(-4.5, -3);
    ctx.closePath();
    ctx.fillStyle = '#FFFFFF';
    ctx.fill();

    // Crown table center
    ctx.beginPath();
    ctx.moveTo(0, -11);
    ctx.lineTo(7.5, -11);
    ctx.lineTo(4.5, -3);
    ctx.lineTo(-4.5, -3);
    ctx.closePath();
    const tableGrad = ctx.createLinearGradient(-5, -11, 7, -3);
    tableGrad.addColorStop(0, '#FFFFFF');
    tableGrad.addColorStop(0.55, '#BAE6FD');
    tableGrad.addColorStop(1, '#38BDF8');
    ctx.fillStyle = tableGrad;
    ctx.fill();

    // Crown right bevel
    ctx.beginPath();
    ctx.moveTo(7.5, -11);
    ctx.lineTo(14, -3);
    ctx.lineTo(4.5, -3);
    ctx.closePath();
    ctx.fillStyle = '#38BDF8';
    ctx.fill();

    // Pavilion left
    ctx.beginPath();
    ctx.moveTo(-14, -3);
    ctx.lineTo(-4.5, -3);
    ctx.lineTo(0, 14);
    ctx.closePath();
    const pavLeftGrad = ctx.createLinearGradient(-14, -3, 0, 14);
    pavLeftGrad.addColorStop(0, '#38BDF8');
    pavLeftGrad.addColorStop(1, '#0369A1');
    ctx.fillStyle = pavLeftGrad;
    ctx.fill();

    // Pavilion center facet
    ctx.beginPath();
    ctx.moveTo(-4.5, -3);
    ctx.lineTo(4.5, -3);
    ctx.lineTo(0, 14);
    ctx.closePath();
    const pavCenterGrad = ctx.createLinearGradient(0, -3, 0, 14);
    pavCenterGrad.addColorStop(0, '#7DD3FC');
    pavCenterGrad.addColorStop(0.55, '#0EA5E9');
    pavCenterGrad.addColorStop(1, '#075985');
    ctx.fillStyle = pavCenterGrad;
    ctx.fill();

    // Pavilion right shadow
    ctx.beginPath();
    ctx.moveTo(4.5, -3);
    ctx.lineTo(14, -3);
    ctx.lineTo(0, 14);
    ctx.closePath();
    const pavRightGrad = ctx.createLinearGradient(4, -3, 14, 14);
    pavRightGrad.addColorStop(0, '#0284C7');
    pavRightGrad.addColorStop(1, '#0C4A6E');
    ctx.fillStyle = pavRightGrad;
    ctx.fill();

    // Internal highlight facet seams
    ctx.strokeStyle = 'rgba(224, 242, 254, 0.78)';
    ctx.lineWidth = 1;
    ctx.lineJoin = 'round';
    ctx.beginPath();
    ctx.moveTo(-14, -3);
    ctx.lineTo(14, -3);
    ctx.moveTo(-7.5, -11);
    ctx.lineTo(-4.5, -3);
    ctx.lineTo(0, 14);
    ctx.lineTo(4.5, -3);
    ctx.lineTo(7.5, -11);
    ctx.moveTo(0, -11);
    ctx.lineTo(-4.5, -3);
    ctx.moveTo(0, -11);
    ctx.lineTo(4.5, -3);
    ctx.stroke();

    // Crisp outer rim
    ctx.beginPath();
    ctx.moveTo(-7.5, -11);
    ctx.lineTo(7.5, -11);
    ctx.lineTo(14, -3);
    ctx.lineTo(0, 14);
    ctx.lineTo(-14, -3);
    ctx.closePath();
    ctx.strokeStyle = '#0C4A6E';
    ctx.lineWidth = 1.8;
    ctx.stroke();

    ctx.restore();
  }
}

function drawGroundTiles(
  ctx: CanvasRenderingContext2D,
  width: number,
  groundTop: number,
  worldScroll: number,
  mapCfg: MapConfig
): void {
  const tileWidth = 64;
  const offset = worldScroll % tileWidth;
  const pat = mapCfg.groundPattern;

  ctx.fillStyle = mapCfg.soilTop;
  ctx.fillRect(0, groundTop + 18, width, 16);
  ctx.fillStyle = mapCfg.soilMid;
  ctx.fillRect(0, groundTop + 34, width, 24);
  ctx.fillStyle = mapCfg.soilBottom;
  ctx.fillRect(0, groundTop + 58, width, PHYSICS.groundHeight - 58);

  for (let x = -offset - tileWidth; x < width + tileWidth; x += tileWidth) {
    if (pat === 'canyonBricks' || pat === 'cyberCircuit' || pat === 'frostedIce') {
      ctx.fillStyle = 'rgba(0, 0, 0, 0.22)';
      ctx.fillRect(x, groundTop + 3, tileWidth, 18);
      ctx.fillStyle = mapCfg.grassBright;
      ctx.fillRect(x, groundTop, tileWidth, 18);
      ctx.fillStyle = mapCfg.grassShadow;
      ctx.fillRect(x + 2, groundTop + 12, tileWidth - 4, 6);
    } else if (pat === 'mossCobble' || pat === 'coralBed') {
      ctx.beginPath();
      ctx.moveTo(x, groundTop);
      ctx.lineTo(x + tileWidth, groundTop);
      ctx.lineTo(x + tileWidth, groundTop + 18);
      ctx.quadraticCurveTo(x + tileWidth * 0.75, groundTop + 26, x + tileWidth * 0.5, groundTop + 18);
      ctx.quadraticCurveTo(x + tileWidth * 0.25, groundTop + 26, x, groundTop + 18);
      ctx.closePath();
      ctx.fillStyle = mapCfg.grassBright;
      ctx.fill();
      ctx.fillStyle = mapCfg.grassShadow;
      ctx.fillRect(x + 2, groundTop + 2, tileWidth - 4, 4);
    } else if (pat === 'duneRipples') {
      ctx.beginPath();
      ctx.moveTo(x, groundTop);
      ctx.lineTo(x + tileWidth, groundTop);
      ctx.lineTo(x + tileWidth, groundTop + 16);
      ctx.quadraticCurveTo(x + tileWidth * 0.5, groundTop + 24, x, groundTop + 16);
      ctx.closePath();
      ctx.fillStyle = mapCfg.grassBright;
      ctx.fill();
      ctx.strokeStyle = mapCfg.grassShadow;
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(x + 6, groundTop + 42);
      ctx.quadraticCurveTo(x + tileWidth * 0.5, groundTop + 36, x + tileWidth - 6, groundTop + 42);
      ctx.stroke();
    } else {
      ctx.beginPath();
      ctx.moveTo(x, groundTop);
      ctx.lineTo(x + tileWidth, groundTop);
      ctx.lineTo(x + tileWidth, groundTop + 19);
      ctx.lineTo(x + tileWidth * 0.78, groundTop + 26);
      ctx.lineTo(x + tileWidth * 0.56, groundTop + 17);
      ctx.lineTo(x + tileWidth * 0.34, groundTop + 26);
      ctx.lineTo(x + tileWidth * 0.14, groundTop + 18);
      ctx.lineTo(x, groundTop + 22);
      ctx.closePath();

      ctx.save();
      ctx.translate(0, 3);
      ctx.fillStyle = 'rgba(0, 0, 0, 0.25)';
      ctx.fill();
      ctx.restore();

      ctx.fillStyle = mapCfg.grassBright;
      ctx.fill();

      ctx.fillStyle = mapCfg.grassShadow;
      ctx.fillRect(x + 2, groundTop + 2, tileWidth - 4, 4);
    }

    if (pat === 'cyberCircuit') {
      ctx.strokeStyle = mapCfg.grassBright;
      ctx.globalAlpha = 0.6;
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(x + 12, groundTop + 36);
      ctx.lineTo(x + 32, groundTop + 36);
      ctx.lineTo(x + 42, groundTop + 52);
      ctx.lineTo(x + 56, groundTop + 52);
      ctx.stroke();
      ctx.globalAlpha = 1;
      ctx.fillStyle = mapCfg.pillarRim;
      ctx.beginPath();
      ctx.arc(x + 56, groundTop + 52, 3, 0, Math.PI * 2);
      ctx.fill();
    } else if (pat === 'frostedIce') {
      ctx.strokeStyle = 'rgba(255, 255, 255, 0.45)';
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(x + 10, groundTop + 8);
      ctx.lineTo(x + 22, groundTop + 15);
      ctx.moveTo(x + 36, groundTop + 32);
      ctx.lineTo(x + 52, groundTop + 48);
      ctx.stroke();
    } else if (pat === 'canyonBricks') {
      ctx.strokeStyle = mapCfg.soilBottom;
      ctx.lineWidth = 2;
      ctx.strokeRect(x + 6, groundTop + 28, 24, 14);
      ctx.strokeRect(x + 34, groundTop + 28, 24, 14);
      ctx.strokeRect(x + 18, groundTop + 46, 28, 14);
    } else if (pat === 'basaltPlates') {
      ctx.strokeStyle = mapCfg.grassBright;
      ctx.lineWidth = 1.8;
      ctx.beginPath();
      ctx.moveTo(x + 14, groundTop + 26);
      ctx.lineTo(x + 26, groundTop + 42);
      ctx.lineTo(x + 20, groundTop + 58);
      ctx.stroke();
    } else {
      ctx.fillStyle = mapCfg.soilPebble;
      ctx.beginPath();
      ctx.arc(x + 16, groundTop + 67, 2.5, 0, Math.PI * 2);
      ctx.arc(x + 34, groundTop + 73, 2, 0, Math.PI * 2);
      ctx.arc(x + 50, groundTop + 65, 2.8, 0, Math.PI * 2);
      ctx.fill();
    }

    ctx.fillStyle = '#1A140E';
    ctx.fillRect(x, groundTop, 3.2, PHYSICS.groundHeight);
  }

  ctx.fillStyle = '#1A140E';
  ctx.fillRect(0, groundTop, width, 3);
}

function drawParticles(
  ctx: CanvasRenderingContext2D,
  particles: FlapParticle[]
): void {
  for (const pt of particles) {
    const progress = Math.max(0, Math.min(1, pt.life / pt.maxLife));
    const kind = pt.kind ?? 'burst';

    ctx.save();
    if (kind === 'trail') {
      const fade = Math.pow(progress, 1.35);
      const radius = pt.size * (0.28 + 0.55 * progress);

      ctx.globalAlpha = fade * 0.28;
      ctx.fillStyle = pt.color;
      ctx.beginPath();
      ctx.arc(pt.x, pt.y, radius * 1.85, 0, Math.PI * 2);
      ctx.fill();

      ctx.globalAlpha = fade * 0.9;
      ctx.beginPath();
      ctx.arc(pt.x, pt.y, radius, 0, Math.PI * 2);
      ctx.fill();
    } else if (kind === 'feather') {
      const fade = Math.pow(progress, 1.15);
      const radius = pt.size * (0.45 + 0.55 * progress);
      ctx.translate(pt.x, pt.y);
      ctx.rotate(pt.rotation ?? 0);
      ctx.globalAlpha = fade * 0.92;
      ctx.fillStyle = pt.color;
      ctx.beginPath();
      ctx.ellipse(0, 0, radius * 1.45, radius * 0.58, 0, 0, Math.PI * 2);
      ctx.fill();
    } else {
      ctx.globalAlpha = progress;
      ctx.fillStyle = pt.color;
      ctx.beginPath();
      ctx.arc(pt.x, pt.y, pt.size * (0.3 + 0.35 * progress), 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.restore();
  }
}


export function drawCool3DBird(
  ctx: CanvasRenderingContext2D,
  opts: {
    x: number;
    y: number;
    angle: number;
    wingPhase: number;
    flapSquash: number;
    hatBounce: number;
    elapsedTime: number;
    skin: SkinPalette | PremiumBirdSkinConfig;
    scale: number;
    yaw3d?: number;
    pitch3d?: number;
  }
): void {
  const {
    x,
    y,
    angle,
    wingPhase,
    flapSquash,
    hatBounce,
    elapsedTime,
    skin,
    scale,
    yaw3d = 0,
    pitch3d = 0,
  } = opts;

  ctx.save();
  ctx.translate(x, y);
  ctx.scale(scale, scale);
  ctx.rotate(angle + pitch3d * 0.25);

  const yawCos = Math.cos(yaw3d);
  const yawFlip = yawCos < 0 ? -1 : 1;
  const yawDepth = Math.max(0.32, Math.abs(yawCos));
  const yawShift = Math.sin(yaw3d) * 6.5;
  const pitchShift = Math.sin(pitch3d) * 5.0;

  const sx = (1 + flapSquash * 0.14) * yawFlip * (0.86 + 0.14 * yawDepth);
  const sy = 1 - flapSquash * 0.12 - Math.abs(pitch3d) * 0.06;
  ctx.scale(sx, sy);

  ctx.strokeStyle = '#141820';
  ctx.lineWidth = 2.2;
  ctx.lineJoin = 'round';

  // 1. 3D Fanned tail feathers
  const tailFlutter = Math.sin(wingPhase) * 2.5;
  ctx.save();
  ctx.translate(-yawShift * 0.55, pitchShift * 0.45);
  ctx.beginPath();
  ctx.moveTo(-16, 0);
  ctx.lineTo(-28, -7 + tailFlutter * 0.5);
  ctx.lineTo(-22, 1);
  ctx.lineTo(-29, 5 + tailFlutter);
  ctx.lineTo(-21, 8);
  ctx.lineTo(-25, 14 + tailFlutter * 0.4);
  ctx.lineTo(-14, 9);
  ctx.closePath();
  ctx.fillStyle = skin.primaryDark;
  ctx.fill();
  ctx.stroke();
  ctx.restore();

  // 2. Volumetric 3D body
  const lightX = -6 - yawShift * 0.65;
  const lightY = -8 - pitchShift * 0.6;
  const bodyGrad = ctx.createRadialGradient(lightX, lightY, 2, 0.5, 1.5, 20);
  bodyGrad.addColorStop(0, '#FFFFFF');
  bodyGrad.addColorStop(0.24, skin.primaryLight);
  bodyGrad.addColorStop(0.65, skin.primaryMid);
  bodyGrad.addColorStop(1, skin.primaryDark);
  ctx.fillStyle = bodyGrad;
  ctx.beginPath();
  ctx.ellipse(0.5, 1.5, 18.5, 15.5, 0, 0, Math.PI * 2);
  ctx.fill();

  // Rim-light arc + subtle specular sheen
  ctx.save();
  ctx.strokeStyle = 'rgba(255, 255, 255, 0.54)';
  ctx.lineWidth = 2.1;
  ctx.beginPath();
  ctx.ellipse(
    0.5,
    1.5,
    16,
    13,
    0,
    Math.PI * 1.05,
    Math.PI * 1.62,
    false
  );
  ctx.stroke();
  ctx.restore();

  ctx.strokeStyle = '#141820';
  ctx.lineWidth = 2.2;
  ctx.beginPath();
  ctx.ellipse(0.5, 1.5, 18.5, 15.5, 0, 0, Math.PI * 2);
  ctx.stroke();

  // 3. 3D Blinking Eye
  const isBlinking = elapsedTime % 3.4 > 3.27;
  if (isBlinking) {
    ctx.beginPath();
    ctx.moveTo(2, -3);
    ctx.lineTo(14.5, -3);
    ctx.stroke();
  } else {
    ctx.fillStyle = '#FFFFFF';
    ctx.beginPath();
    ctx.ellipse(8.25, -3.25, 6.25, 5.25, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.stroke();

    ctx.fillStyle = '#141820';
    ctx.beginPath();
    ctx.arc(9.2, -2.8, 2.6, 0, Math.PI * 2);
    ctx.fill();

    ctx.fillStyle = '#FFFFFF';
    ctx.beginPath();
    ctx.arc(10, -3.8, 1.0, 0, Math.PI * 2);
    ctx.fill();

    ctx.fillStyle = skin.primaryMid;
    ctx.fillRect(1, -9.5, 14, 4);
    ctx.beginPath();
    ctx.moveTo(1, -5.5);
    ctx.lineTo(15, -5.5);
    ctx.stroke();
  }

  // 4. 3D Shaded Orange Beak
  const beakGrad = ctx.createLinearGradient(13, -3, 13, 5);
  beakGrad.addColorStop(0, '#FFD873');
  beakGrad.addColorStop(1, '#FFB424');
  ctx.beginPath();
  ctx.moveTo(13, -1);
  ctx.quadraticCurveTo(28, -2.5, 27, 3.5);
  ctx.lineTo(13, 4.5);
  ctx.closePath();
  ctx.fillStyle = beakGrad;
  ctx.fill();
  ctx.stroke();

  ctx.beginPath();
  ctx.moveTo(13, 4.5);
  ctx.lineTo(26, 4.5);
  ctx.quadraticCurveTo(23.5, 10.5, 12, 8.8);
  ctx.closePath();
  ctx.fillStyle = '#E26800';
  ctx.fill();
  ctx.stroke();

  // 5. 3D Foreshortened Flapping Wing + cast shadow
  const wingWave = Math.sin(wingPhase);
  const wingScaleY = 0.55 + 0.45 * Math.abs(wingWave);
  const wingOffsetY = wingWave * 5;
  const wingTilt = wingWave * 0.45;

  ctx.fillStyle = 'rgba(0, 0, 0, 0.2)';
  ctx.beginPath();
  ctx.ellipse(-3, 6.5 + wingOffsetY * 0.25, 8.5, 4, 0, 0, Math.PI * 2);
  ctx.fill();

  ctx.save();
  ctx.translate(-4, 3.5 + wingOffsetY * 0.5);
  ctx.rotate(wingTilt);
  ctx.scale(1, wingScaleY);
  ctx.beginPath();
  ctx.moveTo(-10, -4);
  ctx.quadraticCurveTo(3, -7, 7, 2);
  ctx.quadraticCurveTo(2, 11, -9, 9);
  ctx.quadraticCurveTo(-14, 2, -10, -4);
  ctx.closePath();
  const wingGrad = ctx.createLinearGradient(-12, -6, 6, 10);
  wingGrad.addColorStop(0, '#FFFFFF');
  wingGrad.addColorStop(0.5, skin.primaryLight);
  wingGrad.addColorStop(1, skin.primaryMid);
  ctx.fillStyle = wingGrad;
  ctx.fill();
  ctx.stroke();
  ctx.restore();

  // 6. Signature Bird Headgear (6 distinct styles across the 10 bird species)
  if (skin.headgear === 'fedora') {
    ctx.fillStyle = 'rgba(0, 0, 0, 0.2)';
    ctx.beginPath();
    ctx.ellipse(2, -12, 11, 2.5, 0, 0, Math.PI * 2);
    ctx.fill();

    ctx.save();
    ctx.translate(2, -13.5 - hatBounce * 5.5);
    ctx.rotate(0.12 - hatBounce * 0.14);

    const hatGrad = ctx.createLinearGradient(-10.5, 0, 10.5, 0);
    hatGrad.addColorStop(0.4, skin.hatCrown);
    hatGrad.addColorStop(1, skin.hatShade);
    ctx.fillStyle = hatGrad;
    drawTopRoundedRect(ctx, -10.5, -12, 21, 12, 4.5);
    ctx.fill();

    ctx.strokeStyle = 'rgba(255, 255, 255, 0.35)';
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(-8, -10);
    ctx.lineTo(-8, -4.5);
    ctx.stroke();

    ctx.fillStyle = '#281B12';
    ctx.fillRect(-10.5, -4, 21, 4);

    ctx.strokeStyle = '#141820';
    ctx.lineWidth = 2.2;
    drawTopRoundedRect(ctx, -10.5, -12, 21, 12, 4.5);
    ctx.stroke();

    ctx.fillStyle = skin.hatShade;
    drawRoundedRect(ctx, -16, -2, 32, 5.2, 2.6);
    ctx.fill();
    ctx.stroke();
    ctx.restore();
  } else if (skin.headgear === 'goggles') {
    ctx.save();
    ctx.translate(2, -11.5 - hatBounce * 4.5);
    ctx.rotate(0.08 - hatBounce * 0.1);
    ctx.fillStyle = skin.hatShade;
    drawRoundedRect(ctx, -14, -3, 25, 5, 2.5);
    ctx.fill();

    for (const gx of [-1.5, 8.5]) {
      ctx.fillStyle = skin.hatCrown;
      ctx.beginPath();
      ctx.arc(gx, -1.5, 6, 0, Math.PI * 2);
      ctx.fill();

      ctx.fillStyle = skin.accentGlow;
      ctx.beginPath();
      ctx.arc(gx, -1.5, 4, 0, Math.PI * 2);
      ctx.fill();

      ctx.fillStyle = '#FFFFFF';
      ctx.beginPath();
      ctx.arc(gx - 1.3, -2.8, 1.4, 0, Math.PI * 2);
      ctx.fill();

      ctx.strokeStyle = '#141820';
      ctx.lineWidth = 2.1;
      ctx.beginPath();
      ctx.arc(gx, -1.5, 6, 0, Math.PI * 2);
      ctx.stroke();
    }
    ctx.restore();
  } else if (skin.headgear === 'flameCrest') {
    ctx.save();
    ctx.translate(0, -12.5 - hatBounce * 4.5);
    const flicker = Math.sin(elapsedTime * 10) * 1.8;
    ctx.beginPath();
    ctx.moveTo(-10, 0);
    ctx.lineTo(-14, -12 + flicker * 0.4);
    ctx.lineTo(-4, -7);
    ctx.lineTo(-1, -17 - flicker * 0.5);
    ctx.lineTo(5, -8);
    ctx.lineTo(12, -13 + flicker * 0.3);
    ctx.lineTo(9, 1);
    ctx.closePath();
    const crestGrad = ctx.createLinearGradient(0, 1, 0, -17);
    crestGrad.addColorStop(0, skin.hatShade);
    crestGrad.addColorStop(0.55, skin.hatCrown);
    crestGrad.addColorStop(1, '#FEF08A');
    ctx.fillStyle = crestGrad;
    ctx.fill();
    ctx.strokeStyle = '#141820';
    ctx.lineWidth = 2.1;
    ctx.stroke();
    ctx.restore();
  } else if (skin.headgear === 'beanie') {
    ctx.save();
    ctx.translate(1, -12.5 - hatBounce * 5);
    ctx.rotate(0.08 - hatBounce * 0.12);

    ctx.fillStyle = skin.hatCrown;
    drawTopRoundedRect(ctx, -12, -11, 23, 12, 11);
    ctx.fill();
    ctx.strokeStyle = '#141820';
    ctx.lineWidth = 2.1;
    ctx.stroke();

    ctx.fillStyle = '#FFFFFF';
    ctx.beginPath();
    ctx.arc(-0.5, -13.5, 4.2, 0, Math.PI * 2);
    ctx.fill();
    ctx.stroke();

    ctx.fillStyle = skin.hatShade;
    drawRoundedRect(ctx, -13.5, -2.5, 26, 5.5, 2.8);
    ctx.fill();
    ctx.stroke();
    ctx.restore();
  } else if (skin.headgear === 'cyberVisor') {
    ctx.save();
    ctx.translate(0, -hatBounce * 2);
    const visorGrad = ctx.createLinearGradient(-2, -9.5, 17, -1);
    visorGrad.addColorStop(0, skin.hatShade);
    visorGrad.addColorStop(0.6, skin.hatCrown);
    visorGrad.addColorStop(1, '#FFFFFF');
    ctx.fillStyle = visorGrad;
    drawRoundedRect(ctx, -2, -9.5, 19, 8.5, 3.5);
    ctx.fill();
    ctx.strokeStyle = '#141820';
    ctx.lineWidth = 2.1;
    ctx.stroke();

    ctx.beginPath();
    ctx.moveTo(-7, -12);
    ctx.lineTo(-14, -22);
    ctx.lineTo(-2, -14);
    ctx.closePath();
    ctx.fillStyle = skin.hatCrown;
    ctx.fill();
    ctx.stroke();
    ctx.restore();
  } else if (skin.headgear === 'cosmicHalo') {
    ctx.save();
    const hoverY = Math.sin(elapsedTime * 4.5) * 1.8 - hatBounce * 4.5;
    ctx.translate(1, -21 + hoverY);
    ctx.rotate(-0.08);
    ctx.save();
    ctx.globalAlpha = 0.35;
    ctx.strokeStyle = skin.accentGlow;
    ctx.lineWidth = 6;
    ctx.beginPath();
    ctx.ellipse(0, 0, 15, 4.5, 0, 0, Math.PI * 2);
    ctx.stroke();
    ctx.restore();

    ctx.strokeStyle = skin.hatCrown;
    ctx.lineWidth = 3.2;
    ctx.beginPath();
    ctx.ellipse(0, 0, 14, 4, 0, 0, Math.PI * 2);
    ctx.stroke();
    ctx.restore();
  } else if (skin.headgear === 'royalCrown') {
    ctx.save();
    ctx.translate(1, -13 - hatBounce * 5);
    ctx.rotate(0.08 - hatBounce * 0.12);
    ctx.beginPath();
    ctx.moveTo(-11, 1);
    ctx.lineTo(-12.5, -10.5);
    ctx.lineTo(-5.5, -5.5);
    ctx.lineTo(0, -14);
    ctx.lineTo(5.5, -5.5);
    ctx.lineTo(12.5, -10.5);
    ctx.lineTo(11, 1);
    ctx.closePath();
    const crownGrad = ctx.createLinearGradient(0, -14, 0, 1);
    crownGrad.addColorStop(0, '#FEF9C3');
    crownGrad.addColorStop(0.5, skin.hatCrown);
    crownGrad.addColorStop(1, skin.hatShade);
    ctx.fillStyle = crownGrad;
    ctx.fill();
    ctx.strokeStyle = '#141820';
    ctx.lineWidth = 2.1;
    ctx.stroke();
    ctx.fillStyle = '#E11D48';
    ctx.beginPath();
    ctx.arc(0, -4.5, 2.3, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = '#38BDF8';
    ctx.beginPath();
    ctx.arc(-6.5, -3.5, 1.7, 0, Math.PI * 2);
    ctx.arc(6.5, -3.5, 1.7, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  } else if (skin.headgear === 'phantomCowl') {
    ctx.save();
    ctx.translate(0, -hatBounce * 3);
    ctx.fillStyle = skin.hatShade;
    drawRoundedRect(ctx, -14, -15, 29, 9.5, 4.5);
    ctx.fill();
    ctx.strokeStyle = '#141820';
    ctx.lineWidth = 2;
    ctx.stroke();

    ctx.beginPath();
    ctx.moveTo(-11, -12);
    ctx.lineTo(-24, -18 + Math.sin(elapsedTime * 11) * 2);
    ctx.lineTo(-15, -7);
    ctx.closePath();
    ctx.fillStyle = skin.hatCrown;
    ctx.fill();
    ctx.stroke();

    ctx.fillStyle = skin.hatCrown;
    ctx.beginPath();
    ctx.ellipse(9.2, -5.2, 3.2, 1.8, -0.18, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  } else if (skin.headgear === 'seraphHalo') {
    ctx.save();
    const floatY = Math.sin(elapsedTime * 4.5) * 1.6 - hatBounce * 4.5;
    ctx.translate(1, -20 + floatY);
    ctx.rotate(-0.06);
    ctx.save();
    ctx.globalAlpha = 0.35;
    ctx.strokeStyle = skin.accentGlow;
    ctx.lineWidth = 6;
    ctx.beginPath();
    ctx.ellipse(0, 0, 15, 4.4, 0, 0, Math.PI * 2);
    ctx.stroke();
    ctx.restore();

    ctx.strokeStyle = skin.hatCrown;
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.ellipse(0, 0, 13.5, 3.8, 0, 0, Math.PI * 2);
    ctx.stroke();

    ctx.fillStyle = skin.hatShade;
    ctx.beginPath();
    ctx.moveTo(0, 3.5);
    ctx.bezierCurveTo(-5, 0, -5, -4, -2, -4);
    ctx.bezierCurveTo(-0.5, -4, 0, -2.5, 0, -2);
    ctx.bezierCurveTo(0, -2.5, 0.5, -4, 2, -4);
    ctx.bezierCurveTo(5, -4, 5, 0, 0, 3.5);
    ctx.fill();
    ctx.restore();
  } else if (skin.headgear === 'prismTiara') {
    ctx.save();
    ctx.translate(1, -13 - hatBounce * 4.5);
    ctx.rotate(0.06 - hatBounce * 0.1);
    const prismGrad = ctx.createLinearGradient(-10, -15, 10, 1);
    prismGrad.addColorStop(0, '#FFFFFF');
    prismGrad.addColorStop(0.5, skin.hatCrown);
    prismGrad.addColorStop(1, skin.hatShade);
    ctx.beginPath();
    ctx.moveTo(-10, 1);
    ctx.lineTo(-7, -9);
    ctx.lineTo(-3, -4);
    ctx.lineTo(0, -16);
    ctx.lineTo(4, -4);
    ctx.lineTo(9, -9);
    ctx.lineTo(10, 1);
    ctx.closePath();
    ctx.fillStyle = prismGrad;
    ctx.fill();
    ctx.strokeStyle = '#141820';
    ctx.lineWidth = 2;
    ctx.stroke();
    ctx.restore();
  }

  ctx.restore();
}

function drawFloatingFeedbacks(
  ctx: CanvasRenderingContext2D,
  feedbacks: FloatingFeedback[]
): void {
  for (const fb of feedbacks) {
    const alpha = Math.max(0, Math.min(1, fb.life / fb.maxLife));
    const isGoldOrRankPopup =
      fb.text.includes('COIN') ||
      fb.text.includes('RANK UP') ||
      fb.text.includes('LEVEL UP');
    ctx.save();
    ctx.globalAlpha = alpha;
    ctx.font = isGoldOrRankPopup
      ? '900 16px system-ui, -apple-system, sans-serif'
      : '900 18px system-ui, -apple-system, sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';

    if (isGoldOrRankPopup) {
      const tw = ctx.measureText(fb.text).width;
      const pw = tw + 18;
      const ph = 27;
      const px = fb.x - pw / 2;
      const py = fb.y - ph / 2;

      ctx.fillStyle = 'rgba(254, 243, 199, 0.96)';
      drawRoundedRect(ctx, px, py, pw, ph, 11);
      ctx.fill();

      ctx.strokeStyle = '#F59E0B';
      ctx.lineWidth = 1.8;
      ctx.stroke();
    } else {
      ctx.shadowColor = 'rgba(255, 255, 255, 0.9)';
      ctx.shadowBlur = 4;
    }

    ctx.fillStyle = fb.color;
    ctx.fillText(fb.text, fb.x, fb.y + 0.5);
    ctx.restore();
  }
}

function drawRoundedRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  r: number
): void {
  ctx.beginPath();
  ctx.roundRect(x, y, w, h, r);
}

function drawTopRoundedRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  r: number
): void {
  ctx.beginPath();
  ctx.roundRect(x, y, w, h, [r, r, 0, 0]);
}
