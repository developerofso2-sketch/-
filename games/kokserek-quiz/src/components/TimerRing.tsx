import { motion } from 'framer-motion'

export function TimerRing({ remaining, limit }: { remaining: number; limit: number }) {
  const r = 22
  const c = 2 * Math.PI * r
  const frac = Math.max(0, Math.min(1, remaining / limit))
  const secs = Math.ceil(remaining)
  const danger = secs <= 5
  const color = danger ? 'var(--color-bad)' : secs <= 10 ? 'var(--color-warn)' : 'var(--color-blue)'
  return (
    <div className="relative grid h-14 w-14 shrink-0 place-items-center" role="timer" aria-label={`Қалған уақыт: ${secs} секунд`}>
      <svg width="56" height="56" viewBox="0 0 56 56" className="-rotate-90">
        <circle cx="28" cy="28" r={r} stroke="rgb(148 163 214 / 0.16)" strokeWidth="4" fill="none" />
        <circle cx="28" cy="28" r={r} stroke={color} strokeWidth="4" fill="none" strokeLinecap="round"
          strokeDasharray={c} strokeDashoffset={c * (1 - frac)} style={{ transition: 'stroke 0.3s' }} />
      </svg>
      <motion.span
        key={danger ? secs : 'n'}
        initial={danger ? { scale: 1.35 } : false}
        animate={{ scale: 1 }}
        className="absolute font-display text-[17px] font-bold tabular-nums"
        style={{ color: danger ? 'var(--color-bad)' : '#e8ecf8' }}
      >
        {secs}
      </motion.span>
    </div>
  )
}
