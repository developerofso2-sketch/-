import { AnimatePresence, animate, motion, useMotionValue, useTransform } from 'framer-motion'
import { useCallback, useEffect, useRef, useState } from 'react'
import { IconButton } from '../components/Button'
import { IconArrowRight, IconCheck, IconFlame, IconMute, IconSound, IconX } from '../components/Icons'
import { ConfirmModal } from '../components/Modal'
import { TimerRing } from '../components/TimerRing'
import { GROUPS, LETTERS } from '../data/groups'
import { scoreAnswer, type AnswerScore } from '../lib/scoring'
import { sfx } from '../lib/sound'
import type { Outcome, RunResult } from '../lib/types'

interface Props {
  groupId: number
  timerLimit: number // 0 = off
  sound: boolean
  onSound: (v: boolean) => void
  onExit: () => void
  onFinish: (r: RunResult) => void
}

interface Answered {
  choice: number | null // null = timed out
  outcome: Outcome
  points: AnswerScore
}

function AnimatedNumber({ value }: { value: number }) {
  const mv = useMotionValue(value)
  const rounded = useTransform(mv, (v) => Math.round(v).toString())
  useEffect(() => {
    const c = animate(mv, value, { duration: 0.6, ease: [0.22, 1, 0.36, 1] })
    return () => c.stop()
  }, [mv, value])
  return <motion.span className="tabular-nums">{rounded}</motion.span>
}

export function Game({ groupId, timerLimit, sound, onSound, onExit, onFinish }: Props) {
  const group = GROUPS.find((g) => g.id === groupId)!
  const qs = group.questions
  const [index, setIndex] = useState(0)
  const [score, setScore] = useState(0)
  const [streak, setStreak] = useState(0)
  const [bestStreak, setBestStreak] = useState(0)
  const [outcomes, setOutcomes] = useState<Outcome[]>([])
  const [answered, setAnswered] = useState<Answered | null>(null)
  const [remaining, setRemaining] = useState(timerLimit)
  const [confirmExit, setConfirmExit] = useState(false)
  const deadline = useRef(0)
  const lastTick = useRef(-1)
  const nextRef = useRef<HTMLButtonElement>(null)

  const q = qs[index]
  const isLast = index === qs.length - 1
  const timerOn = timerLimit > 0

  const resolve = useCallback(
    (choice: number | null) => {
      if (answered) return
      const left = timerOn ? Math.max(0, (deadline.current - performance.now()) / 1000) : null
      const correct = choice === q.correct
      const newStreak = correct ? streak + 1 : 0
      const points = scoreAnswer(correct, newStreak, left, timerLimit)
      const outcome: Outcome = choice === null ? 'timeout' : correct ? 'correct' : 'wrong'
      setAnswered({ choice, outcome, points })
      setScore((s) => s + points.total)
      setStreak(newStreak)
      setBestStreak((b) => Math.max(b, newStreak))
      setOutcomes((o) => [...o, outcome])
      if (outcome === 'correct') sfx.correct()
      else if (outcome === 'timeout') sfx.timeout()
      else sfx.wrong()
    },
    [answered, q, streak, timerLimit, timerOn],
  )

  // Per-question timer, driven by a wall-clock deadline (no drift, robust to tab throttling).
  useEffect(() => {
    if (!timerOn) return
    deadline.current = performance.now() + timerLimit * 1000
    lastTick.current = -1
  }, [index, timerLimit, timerOn])

  // Pause the clock while the exit dialog is open.
  const pausedLeft = useRef<number | null>(null)
  useEffect(() => {
    if (!timerOn || answered) return
    if (confirmExit) pausedLeft.current = deadline.current - performance.now()
    else if (pausedLeft.current !== null) {
      deadline.current = performance.now() + pausedLeft.current
      pausedLeft.current = null
    }
  }, [confirmExit, timerOn, answered])

  useEffect(() => {
    if (!timerOn || answered || confirmExit) return
    const id = window.setInterval(() => {
      const left = Math.max(0, (deadline.current - performance.now()) / 1000)
      setRemaining(left)
      const s = Math.ceil(left)
      if (s <= 5 && s > 0 && s !== lastTick.current) {
        lastTick.current = s
        sfx.tick()
      }
      if (left <= 0) resolve(null)
    }, 100)
    return () => window.clearInterval(id)
  }, [timerOn, answered, confirmExit, resolve])

  const next = useCallback(() => {
    if (!answered) return
    sfx.tap()
    if (isLast) {
      const correct = outcomes.filter((o) => o === 'correct').length
      onFinish({ groupId, score, correct, wrong: qs.length - correct, total: qs.length, outcomes, bestStreak })
      return
    }
    setAnswered(null)
    setRemaining(timerLimit)
    setIndex((i) => i + 1)
  }, [answered, isLast, outcomes, onFinish, groupId, score, qs.length, bestStreak, timerLimit])

  useEffect(() => {
    if (answered) nextRef.current?.focus({ preventScroll: true })
  }, [answered])

  // Keyboard: 1/2/3 choose, Enter/→ next (handy on a projector with a wireless keyboard).
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (confirmExit) return
      if (!answered && ['1', '2', '3'].includes(e.key)) resolve(Number(e.key) - 1)
      else if (answered && (e.key === 'Enter' || e.key === 'ArrowRight')) { e.preventDefault(); next() }
      else if (e.key === 'Escape') setConfirmExit(true)
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [answered, resolve, next, confirmExit])

  const optionState = (i: number) => {
    if (!answered) return 'idle'
    if (i === q.correct) return 'correct'
    if (i === answered.choice) return 'wrong'
    return 'dim'
  }

  return (
    <div className="safe-px safe-pt safe-pb mx-auto flex min-h-full w-full max-w-3xl flex-col py-4 sm:py-8 xl:max-w-5xl">
      {/* HUD */}
      <header className="flex items-center gap-2 sm:gap-2.5">
        <IconButton label="Ойыннан шығу" onClick={() => setConfirmExit(true)}><IconX /></IconButton>
        <div className="min-w-0 flex-1">
          <div className="text-[12px] font-semibold uppercase tracking-[0.2em] text-blue-soft">{group.name}</div>
          <div className="whitespace-nowrap font-display text-[15px] font-bold text-slate-200 xl:text-[18px]">Сұрақ {index + 1} / {qs.length}</div>
        </div>
        <AnimatePresence>
          {streak >= 2 && (
            <motion.div initial={{ opacity: 0, scale: 0.7 }} animate={{ opacity: 1, scale: 1 }} exit={{ opacity: 0, scale: 0.7 }}
              className="flex h-11 items-center gap-1 rounded-xl bg-warn/12 px-2.5 sm:px-3 text-[14px] font-bold text-warn" title="Қатарынан дұрыс жауаптар">
              <IconFlame width={17} height={17} /> ×{streak}
            </motion.div>
          )}
        </AnimatePresence>
        <div className="card flex h-11 items-center gap-2 rounded-xl px-3 sm:px-3.5">
          <span className="hidden text-[12px] text-slate-400 min-[400px]:inline">Ұпай</span>
          <span className="font-display text-[18px] font-extrabold text-white"><AnimatedNumber value={score} /></span>
        </div>
        <IconButton label={sound ? 'Дыбысты өшіру' : 'Дыбысты қосу'} onClick={() => onSound(!sound)} active={sound}>
          {sound ? <IconSound /> : <IconMute />}
        </IconButton>
      </header>

      {/* Progress */}
      <div className="mt-4 flex gap-1.5" aria-label={`Прогресс: ${index + 1} / ${qs.length}`}>
        {qs.map((_, i) => {
          const o = outcomes[i]
          const color = o === 'correct' ? 'bg-good' : o ? 'bg-bad' : i === index ? 'bg-blue' : 'bg-white/10'
          return (
            <div key={i} className="h-1.5 flex-1 overflow-hidden rounded-full bg-white/10">
              <motion.div className={`h-full rounded-full ${color}`} initial={false}
                animate={{ width: o || i === index ? '100%' : '0%' }} transition={{ duration: 0.5, ease: [0.22, 1, 0.36, 1] }} />
            </div>
          )
        })}
      </div>

      <AnimatePresence mode="wait">
        <motion.section
          key={index}
          initial={{ opacity: 0, x: 40 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: -40 }}
          transition={{ duration: 0.38, ease: [0.22, 1, 0.36, 1] }}
          className="mt-5 flex flex-1 flex-col"
        >
          {/* Question card */}
          <div className="card relative overflow-hidden rounded-3xl p-5 sm:p-7 xl:p-9">
            <div aria-hidden className="absolute inset-x-0 top-0 h-px bg-gradient-to-r from-transparent via-blue/70 to-transparent" />
            <div className="flex items-start justify-between gap-4">
              <span className="rounded-full bg-blue/12 px-3 py-1 text-[12px] font-semibold tracking-wide text-blue-soft">
                {index + 1}-сұрақ
              </span>
              {timerOn ? <TimerRing remaining={remaining} limit={timerLimit} /> : (
                <span className="rounded-full bg-white/5 px-3 py-1 text-[12px] font-medium text-slate-400">Таймерсіз</span>
              )}
            </div>
            <h2 className={`mt-3 font-display font-bold leading-snug text-white ${q.text.length > 90 ? 'text-[19px] sm:text-[24px] xl:text-[32px]' : 'text-[22px] sm:text-[28px] xl:text-[38px]'}`}>
              {q.text}
            </h2>
          </div>

          {/* Options */}
          <div className="mt-4 grid gap-3" role="group" aria-label="Жауап нұсқалары">
            {q.options.map((opt, i) => {
              const st = optionState(i)
              const styles = {
                idle: 'border-line hover:border-blue/60 hover:bg-blue/[0.07]',
                correct: 'border-good/70 bg-good/[0.12]',
                wrong: 'border-bad/70 bg-bad/[0.12]',
                dim: 'border-line opacity-45',
              }[st]
              const badge = { idle: 'bg-white/[0.06] text-slate-200', correct: 'bg-good text-ink-900', wrong: 'bg-bad text-white', dim: 'bg-white/[0.06] text-slate-400' }[st]
              return (
                <motion.button
                  key={i}
                  disabled={!!answered}
                  onClick={() => resolve(i)}
                  initial={{ opacity: 0, y: 12 }}
                  animate={st === 'wrong' ? { opacity: 1, y: 0, x: [0, -7, 7, -4, 4, 0] } : st === 'correct' ? { opacity: 1, y: 0, scale: [1, 1.025, 1] } : { opacity: 1, y: 0 }}
                  transition={st === 'idle' ? { delay: 0.08 + i * 0.06, duration: 0.35 } : { duration: 0.45 }}
                  whileTap={answered ? undefined : { scale: 0.985 }}
                  aria-label={`${LETTERS[i]}) ${opt}`}
                  className={`card flex min-h-[64px] w-full items-center gap-4 rounded-2xl border px-4 py-3.5 text-left transition-colors duration-200 sm:px-5 xl:min-h-[84px] xl:px-6 ${styles}`}
                >
                  <span className={`grid h-10 w-10 shrink-0 place-items-center rounded-xl font-display text-[17px] xl:h-12 xl:w-12 xl:text-[20px] font-bold transition-colors ${badge}`}>
                    {st === 'correct' ? <IconCheck width={20} height={20} strokeWidth={2.6} /> : st === 'wrong' ? <IconX width={20} height={20} strokeWidth={2.6} /> : LETTERS[i]}
                  </span>
                  <span className="flex-1 text-[16px] font-medium leading-snug text-slate-100 sm:text-[17px] xl:text-[22px]">{opt}</span>
                </motion.button>
              )
            })}
          </div>

          {/* Feedback + next */}
          <div className="mt-auto pt-5">
            <AnimatePresence>
              {answered && (
                <motion.div
                  initial={{ opacity: 0, y: 16 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0 }}
                  transition={{ type: 'spring', stiffness: 380, damping: 30 }}
                  className="card flex flex-col gap-4 rounded-3xl p-4 sm:flex-row sm:items-center sm:p-5"
                  aria-live="polite"
                >
                  <div className="flex flex-1 items-center gap-3.5">
                    <motion.div
                      initial={{ scale: 0.4, rotate: -20 }} animate={{ scale: 1, rotate: 0 }} transition={{ type: 'spring', stiffness: 500, damping: 18 }}
                      className={`grid h-12 w-12 shrink-0 place-items-center rounded-2xl ${answered.outcome === 'correct' ? 'bg-good text-ink-900' : 'bg-bad text-white'}`}
                    >
                      {answered.outcome === 'correct' ? <IconCheck width={26} height={26} strokeWidth={2.8} /> : <IconX width={26} height={26} strokeWidth={2.8} />}
                    </motion.div>
                    <div className="min-w-0">
                      <div className="font-display text-[18px] font-bold xl:text-[22px]">
                        {answered.outcome === 'correct' ? 'Дұрыс!' : answered.outcome === 'timeout' ? 'Уақыт бітті!' : 'Қате жауап'}
                      </div>
                      {answered.outcome === 'correct' ? (
                        <div className="mt-0.5 flex flex-wrap gap-x-3 text-[13px] text-slate-300">
                          <span className="font-semibold text-good">+{answered.points.total} ұпай</span>
                          {answered.points.speed > 0 && <span>жылдамдық +{answered.points.speed}</span>}
                          {answered.points.streak > 0 && <span>серия +{answered.points.streak}</span>}
                        </div>
                      ) : (
                        <div className="mt-0.5 text-[13px] leading-snug text-slate-300">
                          Дұрыс жауап: <b className="text-good">{LETTERS[q.correct]}) {q.options[q.correct]}</b>
                        </div>
                      )}
                    </div>
                  </div>
                  <motion.button
                    ref={nextRef}
                    whileTap={{ scale: 0.97 }}
                    onClick={next}
                    className="btn-primary inline-flex h-12 items-center justify-center gap-2 rounded-2xl px-6 text-[15px] font-semibold text-white"
                  >
                    {isLast ? 'Нәтижені көру' : 'Келесі сұрақ'} <IconArrowRight width={18} height={18} />
                  </motion.button>
                </motion.div>
              )}
            </AnimatePresence>
          </div>
        </motion.section>
      </AnimatePresence>

      <ConfirmModal
        open={confirmExit}
        title="Ойыннан шығасыз ба?"
        text="Бұл ойынның нәтижесі сақталмайды."
        confirmLabel="Шығу"
        cancelLabel="Жалғастыру"
        onConfirm={onExit}
        onCancel={() => setConfirmExit(false)}
      />
    </div>
  )
}
