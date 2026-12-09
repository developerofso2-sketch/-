import { motion } from 'framer-motion'
import type { TimerSetting } from '../lib/storage'
import { IconClock, IconMute, IconSound } from './Icons'

const OPTIONS: { v: TimerSetting; label: string }[] = [
  { v: 0, label: 'Өшірулі' },
  { v: 20, label: '20 с' },
  { v: 30, label: '30 с' },
  { v: 45, label: '45 с' },
]

interface Props {
  timer: TimerSetting
  sound: boolean
  onTimer: (v: TimerSetting) => void
  onSound: (v: boolean) => void
}

export function SettingsBar({ timer, sound, onTimer, onSound }: Props) {
  return (
    <div className="card flex flex-col gap-3 rounded-2xl p-3 sm:flex-row sm:items-center sm:justify-between">
      <div className="flex items-center gap-2 sm:gap-3">
        <span className="flex shrink-0 items-center gap-2 pl-1 text-[14px] font-medium text-slate-300">
          <IconClock width={18} height={18} /> Таймер
        </span>
        <div role="radiogroup" aria-label="Таймер" className="relative flex flex-1 rounded-xl bg-ink-950/60 p-1 sm:flex-none">
          {OPTIONS.map((o) => {
            const on = o.v === timer
            return (
              <button key={o.v} role="radio" aria-checked={on} onClick={() => onTimer(o.v)}
                className={`relative z-10 h-9 flex-1 whitespace-nowrap rounded-lg px-2 text-[13px] sm:px-3 font-semibold transition-colors sm:flex-none ${on ? 'text-white' : 'text-slate-400 hover:text-slate-200'}`}>
                {on && <motion.span layoutId="timer-pill" className="absolute inset-0 -z-10 rounded-lg bg-blue/90" transition={{ type: 'spring', stiffness: 500, damping: 36 }} />}
                {o.label}
              </button>
            )
          })}
        </div>
      </div>
      <button onClick={() => onSound(!sound)} aria-pressed={sound}
        className="btn-ghost flex h-11 items-center justify-center gap-2 rounded-xl px-4 text-[14px] font-medium text-slate-200">
        {sound ? <IconSound width={18} height={18} /> : <IconMute width={18} height={18} />}
        Дыбыс: {sound ? 'қосулы' : 'өшірулі'}
      </button>
    </div>
  )
}
