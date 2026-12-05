import React from 'react';
import {
  DIFFICULTIES,
  Difficulty,
  GRAPHICS_QUALITIES,
  GraphicsQuality,
} from '../game/types';

interface SettingsModalProps {
  sfxEnabled: boolean;
  bgmEnabled: boolean;
  muted: boolean;
  graphicsQuality: GraphicsQuality;
  difficulty: Difficulty;
  onToggleSfx: () => void;
  onToggleBgm: () => void;
  onToggleMuted: () => void;
  onSelectGraphicsQuality: (quality: GraphicsQuality) => void;
  onSelectDifficulty: (diff: Difficulty) => void;
  onClose: () => void;
}

const QUALITY_LABELS: Record<GraphicsQuality, string> = {
  low: 'Low',
  medium: 'Medium',
  high: 'High',
};

const QUALITY_HINTS: Record<GraphicsQuality, string> = {
  low: 'Battery saver · minimal particles',
  medium: 'Balanced 3D glow & effects',
  high: 'Full 3D lighting, rays & trails',
};

export const SettingsModal: React.FC<SettingsModalProps> = ({
  sfxEnabled,
  bgmEnabled,
  muted,
  graphicsQuality,
  difficulty,
  onToggleSfx,
  onToggleBgm,
  onToggleMuted,
  onSelectGraphicsQuality,
  onSelectDifficulty,
  onClose,
}) => {
  return (
    <div
      className="fixed inset-0 z-50 bg-[#0F2744]/50 backdrop-blur-sm flex items-center justify-center p-4 animate-modal-in"
      onClick={onClose}
    >
      <div
        className="w-full max-w-md bg-white/95 rounded-2xl border border-[#1E3A5F]/15 shadow-[0_24px_60px_rgba(15,39,68,0.34)] p-5 max-h-[90vh] overflow-y-auto"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-center justify-between mb-4">
          <div>
            <p className="text-[11px] font-extrabold tracking-widest uppercase text-sky-600">
              Preferences
            </p>
            <h2 className="text-xl font-black text-[#15325B]">Game Settings</h2>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="w-9 h-9 rounded-xl bg-slate-100 hover:bg-slate-200 text-[#15325B] font-black text-base flex items-center justify-center transition-colors cursor-pointer"
            aria-label="Close Settings"
          >
            ✕
          </button>
        </div>

        <div className="space-y-3">
          {/* Sound Effects */}
          <div className="flex items-center justify-between rounded-xl border border-slate-200 bg-slate-50/90 px-3.5 py-3 shadow-xs">
            <div>
              <p className="text-sm font-black text-[#15325B]">Sound Effects</p>
              <p className="text-xs font-semibold text-slate-500">
                Flaps, scores, purchases & milestones
              </p>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={sfxEnabled}
              aria-label="Toggle Sound Effects"
              onClick={onToggleSfx}
              className={`w-12 h-7 rounded-full p-1 transition-colors cursor-pointer ${
                sfxEnabled ? 'bg-sky-500 shadow-inner' : 'bg-slate-300'
              }`}
            >
              <span
                className={`block w-5 h-5 rounded-full bg-white shadow transition-transform ${
                  sfxEnabled ? 'translate-x-5' : 'translate-x-0'
                }`}
              />
            </button>
          </div>

          {/* Background Music */}
          <div className="flex items-center justify-between rounded-xl border border-slate-200 bg-slate-50/90 px-3.5 py-3 shadow-xs">
            <div>
              <p className="text-sm font-black text-[#15325B]">Background Music</p>
              <p className="text-xs font-semibold text-slate-500">
                Melodic flight soundtrack
              </p>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={bgmEnabled}
              aria-label="Toggle Background Music"
              onClick={onToggleBgm}
              className={`w-12 h-7 rounded-full p-1 transition-colors cursor-pointer ${
                bgmEnabled ? 'bg-indigo-500 shadow-inner' : 'bg-slate-300'
              }`}
            >
              <span
                className={`block w-5 h-5 rounded-full bg-white shadow transition-transform ${
                  bgmEnabled ? 'translate-x-5' : 'translate-x-0'
                }`}
              />
            </button>
          </div>

          {/* Master Audio */}
          <div className="flex items-center justify-between rounded-xl border border-slate-200 bg-slate-50/90 px-3.5 py-3 shadow-xs">
            <div>
              <p className="text-sm font-black text-[#15325B]">Master Audio</p>
              <p className="text-xs font-semibold text-slate-500">
                Global volume output ({muted ? 'Muted' : 'Active'})
              </p>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={!muted}
              aria-label="Toggle Master Audio"
              onClick={onToggleMuted}
              className={`w-12 h-7 rounded-full p-1 transition-colors cursor-pointer ${
                !muted ? 'bg-emerald-500 shadow-inner' : 'bg-slate-300'
              }`}
            >
              <span
                className={`block w-5 h-5 rounded-full bg-white shadow transition-transform ${
                  !muted ? 'translate-x-5' : 'translate-x-0'
                }`}
              />
            </button>
          </div>

          {/* Graphics Quality */}
          <div className="rounded-xl border border-slate-200 bg-slate-50/90 p-3.5 shadow-xs">
            <div className="flex items-center justify-between mb-2">
              <p className="text-sm font-black text-[#15325B]">Graphics Quality</p>
              <span className="text-[11px] font-bold text-slate-500">
                {QUALITY_HINTS[graphicsQuality]}
              </span>
            </div>
            <div className="grid grid-cols-3 gap-1.5 rounded-xl bg-slate-200/75 p-1">
              {GRAPHICS_QUALITIES.map((q) => {
                const active = graphicsQuality === q;
                return (
                  <button
                    key={q}
                    type="button"
                    onClick={() => onSelectGraphicsQuality(q)}
                    className={`py-2 rounded-lg text-xs font-extrabold transition-all cursor-pointer ${
                      active
                        ? 'bg-[#15325B] text-white shadow-sm'
                        : 'text-[#15325B] hover:bg-white/60'
                    }`}
                  >
                    {QUALITY_LABELS[q]}
                  </button>
                );
              })}
            </div>
          </div>

          {/* Difficulty */}
          <div className="rounded-xl border border-slate-200 bg-slate-50/90 p-3.5 shadow-xs">
            <p className="text-sm font-black text-[#15325B] mb-2">Arcade Difficulty</p>
            <div className="grid grid-cols-3 gap-1.5 rounded-xl bg-slate-200/75 p-1">
              {(['easy', 'normal', 'hard'] as Difficulty[]).map((d) => {
                const cfg = DIFFICULTIES[d];
                const active = difficulty === d;
                return (
                  <button
                    key={d}
                    type="button"
                    onClick={() => onSelectDifficulty(d)}
                    className={`py-2 rounded-lg text-xs font-extrabold transition-all cursor-pointer ${
                      active
                        ? 'text-white shadow-sm'
                        : 'text-[#15325B] hover:bg-white/60'
                    }`}
                    style={active ? { backgroundColor: cfg.accentColor } : undefined}
                  >
                    {cfg.label}
                  </button>
                );
              })}
            </div>
          </div>
        </div>

        <button
          type="button"
          onClick={onClose}
          className="mt-5 w-full py-3 rounded-xl bg-[#15325B] hover:bg-[#1E447A] active:translate-y-0.5 text-white font-black text-sm shadow-[0_4px_0_#0A1930] transition-all cursor-pointer"
        >
          Done
        </button>
      </div>
    </div>
  );
};
