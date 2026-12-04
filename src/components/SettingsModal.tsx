import { DIFFICULTIES, DIFFICULTY_ORDER, DifficultyLevel } from '../game/types';

interface SettingsModalProps {
  sfxEnabled: boolean;
  muted: boolean;
  difficulty: DifficultyLevel;
  onToggleSfx: () => void;
  onToggleMuted: () => void;
  onSelectDifficulty: (diff: DifficultyLevel) => void;
  onClose: () => void;
}

export function SettingsModal({
  sfxEnabled,
  muted,
  difficulty,
  onToggleSfx,
  onToggleMuted,
  onSelectDifficulty,
  onClose,
}: SettingsModalProps) {
  return (
    <div
      className="fixed inset-0 z-50 bg-[#15325B]/45 backdrop-blur-[2px] flex items-center justify-center p-4"
      onClick={onClose}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="settings-title"
        onClick={(e) => e.stopPropagation()}
        className="animate-modal-in w-full max-w-[360px] rounded-[22px] bg-[#FCFDFF] border border-[#1E3A5F]/15 shadow-[0_14px_32px_rgba(15,39,68,0.24)] p-5 text-[#15325B]"
      >
        <div className="flex items-center justify-between gap-3">
          <div>
            <p className="text-[10.5px] font-extrabold tracking-widest text-[#0284C7] uppercase">
              Preferences
            </p>
            <h2 id="settings-title" className="text-xl font-black leading-tight">
              Game Settings
            </h2>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="Close Settings"
            className="w-10 h-10 rounded-xl bg-[#F1F5F9] hover:bg-[#E2E8F0] text-[#15325B] font-black text-sm flex items-center justify-center cursor-pointer shrink-0"
          >
            ✕
          </button>
        </div>

        <div className="mt-4 space-y-3">
          {/* Sound Effects Toggle */}
          <div className="flex items-center justify-between gap-3 p-3 rounded-2xl bg-[#F8FAFC] border border-[#1E3A5F]/12">
            <div className="min-w-0">
              <div className="text-sm font-black text-[#15325B]">
                Sound Effects
              </div>
              <div className="text-[11px] font-semibold text-[#64748B]">
                Flaps, scores, purchases &amp; milestones
              </div>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={sfxEnabled}
              aria-label="Sound Effects"
              onClick={onToggleSfx}
              className={`relative w-12 h-7 rounded-full transition-colors cursor-pointer shrink-0 ${
                sfxEnabled ? 'bg-[#0284C7]' : 'bg-[#CBD5E1]'
              }`}
            >
              <span
                className={`absolute top-1 left-1 w-5 h-5 rounded-full bg-white shadow transition-transform ${
                  sfxEnabled ? 'translate-x-5' : 'translate-x-0'
                }`}
              />
            </button>
          </div>

          {/* Master Audio / Music Toggle */}
          <div className="flex items-center justify-between gap-3 p-3 rounded-2xl bg-[#F8FAFC] border border-[#1E3A5F]/12">
            <div className="min-w-0">
              <div className="text-sm font-black text-[#15325B]">
                Master Audio &amp; Music
              </div>
              <div className="text-[11px] font-semibold text-[#64748B]">
                Background music &amp; overall volume
              </div>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={!muted}
              aria-label="Master Audio"
              onClick={onToggleMuted}
              className={`relative w-12 h-7 rounded-full transition-colors cursor-pointer shrink-0 ${
                !muted ? 'bg-[#10B981]' : 'bg-[#CBD5E1]'
              }`}
            >
              <span
                className={`absolute top-1 left-1 w-5 h-5 rounded-full bg-white shadow transition-transform ${
                  !muted ? 'translate-x-5' : 'translate-x-0'
                }`}
              />
            </button>
          </div>

          {/* Difficulty Selector */}
          <div className="p-3 rounded-2xl bg-[#F8FAFC] border border-[#1E3A5F]/12">
            <div className="text-xs font-black text-[#15325B] mb-2">
              Arcade Difficulty
            </div>
            <div className="grid grid-cols-3 gap-1.5 p-1 rounded-xl bg-[#E2E8F0]/70">
              {DIFFICULTY_ORDER.map((diffKey) => {
                const cfg = DIFFICULTIES[diffKey];
                const active = difficulty === diffKey;
                return (
                  <button
                    key={diffKey}
                    type="button"
                    onClick={() => onSelectDifficulty(diffKey)}
                    style={
                      active ? { backgroundColor: cfg.accentColor } : undefined
                    }
                    className={`min-h-[38px] rounded-lg text-xs font-extrabold whitespace-nowrap cursor-pointer transition-colors ${
                      active
                        ? 'text-white shadow-sm'
                        : 'text-[#15325B] hover:bg-white/70'
                    }`}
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
          className="mt-4 w-full min-h-[46px] rounded-xl bg-[#15325B] hover:bg-[#1E3A5F] text-white text-sm font-black tracking-wide cursor-pointer"
        >
          Done
        </button>
      </div>
    </div>
  );
}
