import { animate, motion, useMotionValue, useTransform } from 'framer-motion'
import { useEffect, useMemo } from 'react'
import { Button } from '../components/Button'
import { IconCheck, IconFlame, IconGrid, IconRepeat, IconTrophy, IconX } from '../components/Icons'
import { GROUPS } from '../data/groups'
import type { RunResult } from '../lib/types'

function CountUp({ to, delay = 0, suffix = '' }: { to: number; delay?: number; suffix?: string }) {
  const mv = useMotionValue(0)
  const txt = useTransform(mv, (v) => `${Math.round(v)}${suffix}`)
  useEffect(() => {
    const c = animate(mv, to, { duration: 1.3, delay, ease: [0.22, 1, 0.36, 1] })
    return () => c.stop()
  }, [mv, to, delay])
  return <motion.span className="tabular-nums">{txt}</motion.span>
}

// Deterministic pseudo-random so render stays pure.
const rnd = (i: number, k: number) => { const x = Math.sin(i * 12.9898 + k * 78.233) * 43758.5453; return x - Math.floor(x) }

// A restrained burst of brand-coloured shards behind the score.
function Burst({ strong }: { strong: boolean }) {
  const parts = useMemo(
    () =>
      Array.from({ length: strong ? 28 : 14 }, (_, i) => {
        const a = (i / (strong ? 28 : 14)) * Math.PI * 2 + rnd(i, 1) * 0.3
        const d = 110 + rnd(i, 2) * 90
        return { x: Math.cos(a) * d, y: Math.sin(a) * d, r: rnd(i, 3) * 180, c: ['#4f86ff', '#8b6cff', '#8db0ff', '#2fd08a'][i % 4], s: 5 + rnd(i, 4) * 5, t: rnd(i, 5) * 0.15 }
      }),
    [strong],
  )
  return (
    <div aria-hidden className="pointer-events-none absolute left-1/2 top-1/2">
      {parts.map((p, i) => (
        <motion.span key={i} className="absolute block rounded-[2px]"
          style={{ width: p.s, height: p.s * 0.45, background: p.c }}
          initial={{ x: 0, y: 0, opacity: 0, rotate: 0 }}
          animate={{ x: p.x, y: p.y, opacity: [0, 1, 0], rotate: p.r }}
          transition={{ delay: 0.5 + p.t, duration: 1.4, ease: [0.16, 1, 0.3, 1] }} />
      ))}
    </div>
  )
}

function message(pct: number) {
  if (pct === 100) return 'Керемет! Барлық жауап дұрыс.'
  if (pct >= 80) return 'Өте жақсы нәтиже!'
  if (pct >= 60) return 'Жақсы! Әлі де жетілдіруге болады.'
  if (pct >= 40) return 'Жаман емес. Шығарманы тағы бір шолып шығыңыз.'
  return 'Әңгімені қайта оқып, тағы бір рет көріңіз!'
}

export function Results({ result, isBest, onReplay, onGroups }: { result: RunResult; isBest: boolean; onReplay: () => void; onGroups: () => void }) {
  const group = GROUPS.find((g) => g.id === result.groupId)!
  const pct = Math.round((result.correct / result.total) * 100)
  const R = 78
  const C = 2 * Math.PI * R
  const stats = [
    { label: 'Дұрыс жауап', value: result.correct, icon: <IconCheck width={18} height={18} />, tone: 'text-good bg-good/12' },
    { label: 'Қате жауап', value: result.wrong, icon: <IconX width={18} height={18} />, tone: 'text-bad bg-bad/12' },
    { label: 'Ең ұзақ серия', value: result.bestStreak, icon: <IconFlame width={18} height={18} />, tone: 'text-warn bg-warn/12' },
  ]
  return (
    <div className="safe-px safe-pt safe-pb mx-auto flex min-h-full w-full max-w-2xl flex-col items-center justify-center py-8 text-center">
      <motion.p initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} className="text-[12px] font-semibold uppercase tracking-[0.24em] text-blue-soft">
        {group.name} · Ойын аяқталды
      </motion.p>
      <motion.h1 initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.08 }} className="mt-2 font-display text-3xl font-bold sm:text-4xl">
        {message(pct)}
      </motion.h1>

      <div className="relative mt-8 grid place-items-center">
        <Burst strong={pct >= 80} />
        <motion.svg width="200" height="200" viewBox="0 0 200 200" className="-rotate-90"
          initial={{ scale: 0.85, opacity: 0 }} animate={{ scale: 1, opacity: 1 }} transition={{ duration: 0.6, ease: [0.22, 1, 0.36, 1] }}>
          <defs>
            <linearGradient id="res-ring" x1="0" y1="0" x2="1" y2="1">
              <stop offset="0" stopColor="#4f86ff" /><stop offset="1" stopColor="#8b6cff" />
            </linearGradient>
          </defs>
          <circle cx="100" cy="100" r={R} stroke="rgb(148 163 214 / 0.14)" strokeWidth="12" fill="none" />
          <motion.circle cx="100" cy="100" r={R} stroke="url(#res-ring)" strokeWidth="12" fill="none" strokeLinecap="round"
            strokeDasharray={C} initial={{ strokeDashoffset: C }} animate={{ strokeDashoffset: C * (1 - pct / 100) }}
            transition={{ duration: 1.4, delay: 0.2, ease: [0.22, 1, 0.36, 1] }} />
        </motion.svg>
        <div className="absolute flex flex-col items-center">
          <span className="font-display text-[46px] font-extrabold leading-none"><CountUp to={pct} delay={0.2} suffix="%" /></span>
          <span className="mt-1 text-[13px] text-slate-400">дұрыс жауап</span>
        </div>
      </div>

      <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.5 }} className="card mt-7 w-full rounded-3xl p-5">
        <div className="flex items-center justify-center gap-2 text-[14px] text-slate-400">
          <IconTrophy width={18} height={18} className="text-warn" /> Жалпы ұпай
          {isBest && (
            <motion.span initial={{ scale: 0 }} animate={{ scale: 1 }} transition={{ delay: 1.6, type: 'spring', stiffness: 500, damping: 15 }}
              className="ml-1 rounded-full bg-violet/20 px-2.5 py-0.5 text-[12px] font-semibold text-violet">Жаңа рекорд</motion.span>
          )}
        </div>
        <div className="mt-1 font-display text-[52px] font-extrabold leading-none tracking-tight text-white"><CountUp to={result.score} delay={0.6} /></div>
        <div className="mt-4 flex justify-center gap-1.5" aria-label="Жауаптар">
          {result.outcomes.map((o, i) => (
            <motion.span key={i} initial={{ scale: 0 }} animate={{ scale: 1 }} transition={{ delay: 0.9 + i * 0.08, type: 'spring', stiffness: 500, damping: 20 }}
              className={`grid h-8 w-8 place-items-center rounded-lg text-[12px] font-bold ${o === 'correct' ? 'bg-good/15 text-good' : 'bg-bad/15 text-bad'}`}
              title={`${i + 1}-сұрақ`}>
              {o === 'correct' ? <IconCheck width={16} height={16} strokeWidth={2.6} /> : <IconX width={16} height={16} strokeWidth={2.6} />}
            </motion.span>
          ))}
        </div>
      </motion.div>

      <div className="mt-3 grid w-full grid-cols-3 gap-3">
        {stats.map((s, i) => (
          <motion.div key={s.label} initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.65 + i * 0.07 }} className="card rounded-2xl p-3.5">
            <div className={`mx-auto grid h-9 w-9 place-items-center rounded-xl ${s.tone}`}>{s.icon}</div>
            <div className="mt-2 font-display text-2xl font-bold">{s.value}</div>
            <div className="text-[12px] leading-tight text-slate-400">{s.label}</div>
          </motion.div>
        ))}
      </div>

      <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.9 }} className="mt-7 grid w-full gap-3 sm:grid-cols-2">
        <Button size="lg" onClick={onReplay} icon={<IconRepeat width={18} height={18} />} autoFocus>Қайта ойнау</Button>
        <Button size="lg" variant="ghost" onClick={onGroups} icon={<IconGrid width={18} height={18} />}>Топтарға оралу</Button>
      </motion.div>
    </div>
  )
}
