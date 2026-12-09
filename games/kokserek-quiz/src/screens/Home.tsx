import { motion } from 'framer-motion'
import { Button } from '../components/Button'
import { IconArrowRight } from '../components/Icons'
import { WolfMark } from '../components/WolfMark'
import { GROUPS } from '../data/groups'

const total = GROUPS.reduce((n, g) => n + g.questions.length, 0)

const rules = [
  { k: '+100', v: 'әр дұрыс жауап' },
  { k: '+50', v: 'жылдамдық бонусы' },
  { k: '+25', v: 'серия бонусы' },
]

export function Home({ onStart }: { onStart: () => void }) {
  const item = (d: number) => ({ initial: { opacity: 0, y: 14 }, animate: { opacity: 1, y: 0 }, transition: { delay: d, duration: 0.6, ease: [0.22, 1, 0.36, 1] as const } })
  return (
    <div className="safe-px safe-pt safe-pb mx-auto flex min-h-full w-full max-w-3xl flex-col items-center justify-center py-10 text-center">
      <motion.div
        initial={{ opacity: 0, scale: 0.92 }} animate={{ opacity: 1, scale: 1 }} transition={{ duration: 0.9, ease: [0.22, 1, 0.36, 1] }}
        className="relative"
      >
        <div className="absolute inset-6 rounded-full bg-blue/20 blur-3xl" aria-hidden />
        <div className="relative aspect-square w-[150px] sm:w-[210px]"><WolfMark /></div>
      </motion.div>

      <motion.p {...item(0.5)} className="mt-6 text-[13px] font-semibold uppercase tracking-[0.28em] text-blue-soft">
        Мұхтар Әуезов · «Көксерек»
      </motion.p>
      <motion.h1 {...item(0.62)} className="mt-3 font-display text-[44px] font-extrabold leading-[0.95] tracking-tight sm:text-7xl">
        KÓKSEREK
        <span className="block bg-gradient-to-r from-blue-soft via-blue to-violet bg-clip-text text-transparent">QUIZ</span>
      </motion.h1>
      <motion.p {...item(0.76)} className="mt-5 max-w-md text-[16px] leading-relaxed text-slate-300 sm:text-lg">
        Әңгімені қаншалықты жақсы білесіз? Төрт топ, әр топқа бес сұрақ. Дұрыс әрі жылдам жауап беріп, көп ұпай жинаңыз.
      </motion.p>

      <motion.div {...item(0.9)} className="mt-7 grid w-full max-w-md grid-cols-3 gap-2.5">
        {rules.map((r) => (
          <div key={r.k} className="card rounded-2xl px-2 py-3">
            <div className="font-display text-lg font-bold text-white">{r.k}</div>
            <div className="mt-0.5 text-[12px] leading-tight text-slate-400">{r.v}</div>
          </div>
        ))}
      </motion.div>

      <motion.div {...item(1.05)} className="mt-8 w-full max-w-md">
        <Button size="lg" className="w-full" onClick={onStart} icon={<IconArrowRight />}>
          Ойынды бастау
        </Button>
        <p className="mt-4 text-[13px] text-slate-500">{GROUPS.length} топ · {total} сұрақ · 3 жауап нұсқасы</p>
      </motion.div>
    </div>
  )
}
