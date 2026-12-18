import { motion } from 'framer-motion'

// Low-poly line-art wolf head (Көксерек). Lines draw in on mount.
const OUTLINE = 'M100 64 L70 50 L52 18 L44 78 L30 108 L56 132 L78 170 L100 186 L122 170 L144 132 L170 108 L156 78 L148 18 L130 50 Z'
const FACETS = [
  'M44 78 L72 96 L100 90 L128 96 L156 78',
  'M30 108 L72 96 L86 112 L56 132',
  'M170 108 L128 96 L114 112 L144 132',
  'M100 64 L100 158',
  'M56 34 L64 68 L70 50',
  'M144 34 L136 68 L130 50',
  'M78 170 L88 148 L100 160 L112 148 L122 170',
  'M86 112 L88 148 M114 112 L112 148',
]

export function WolfMark({ size, animate = true }: { size?: number; animate?: boolean }) {
  const draw = (delay: number, dur = 1.4) =>
    animate
      ? { initial: { pathLength: 0, opacity: 0 }, animate: { pathLength: 1, opacity: 1 }, transition: { delay, duration: dur, ease: [0.65, 0, 0.35, 1] as const } }
      : {}
  return (
    <svg width={size ?? '100%'} height={size ?? '100%'} viewBox="0 0 200 200" fill="none" aria-hidden>
      <defs>
        <linearGradient id="wolf-stroke" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stopColor="#8db0ff" />
          <stop offset="1" stopColor="#8b6cff" />
        </linearGradient>
      </defs>
      <motion.path d={OUTLINE} stroke="url(#wolf-stroke)" strokeWidth={3} strokeLinejoin="round" {...draw(0.1)} />
      {FACETS.map((d, i) => (
        <motion.path key={i} d={d} stroke="#8db0ff" strokeOpacity={0.35} strokeWidth={1.4} strokeLinejoin="round" {...draw(0.5 + i * 0.07, 1.1)} />
      ))}
      <motion.path d="M66 104 L86 112" stroke="#c9d7ff" strokeWidth={3.5} strokeLinecap="round" {...draw(1.3, 0.5)} />
      <motion.path d="M134 104 L114 112" stroke="#c9d7ff" strokeWidth={3.5} strokeLinecap="round" {...draw(1.3, 0.5)} />
    </svg>
  )
}
