import { motion } from 'framer-motion'
import { useState } from 'react'
import { IconButton } from '../components/Button'
import { IconArrowLeft, IconArrowRight, IconCheck, IconPlay, IconRepeat, IconTrash, IconTrophy } from '../components/Icons'
import { ConfirmModal } from '../components/Modal'
import { SettingsBar } from '../components/SettingsBar'
import { GROUPS } from '../data/groups'
import type { SaveData, TimerSetting } from '../lib/storage'

interface Props {
  save: SaveData
  onBack: () => void
  onPlay: (groupId: number) => void
  onTimer: (v: TimerSetting) => void
  onSound: (v: boolean) => void
  onReset: () => void
}

export function Groups({ save, onBack, onPlay, onTimer, onSound, onReset }: Props) {
  const [confirm, setConfirm] = useState(false)
  const anyPlayed = Object.keys(save.groups).length > 0
  return (
    <div className="safe-px safe-pt safe-pb mx-auto w-full max-w-4xl py-6 sm:py-10">
      <header className="flex items-center gap-3">
        <IconButton label="Басты бетке" onClick={onBack}><IconArrowLeft /></IconButton>
        <div>
          <p className="text-[12px] font-semibold uppercase tracking-[0.22em] text-blue-soft">KÓKSEREK QUIZ</p>
          <h1 className="font-display text-2xl font-bold sm:text-3xl">Топты таңдаңыз</h1>
        </div>
      </header>

      <div className="mt-6">
        <SettingsBar timer={save.settings.timer} sound={save.settings.sound} onTimer={onTimer} onSound={onSound} />
        {save.settings.timer === 0 && (
          <p className="mt-2 pl-1 text-[13px] text-slate-400">Таймер өшірулі: мұғалім викторинаны өз қарқынымен жүргізе алады.</p>
        )}
      </div>

      <div className="mt-6 grid gap-4 sm:grid-cols-2">
        {GROUPS.map((g, i) => {
          const rec = save.groups[g.id]
          const done = !!rec
          return (
            <motion.article
              key={g.id}
              initial={{ opacity: 0, y: 18 }} animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.06 * i, duration: 0.5, ease: [0.22, 1, 0.36, 1] }}
              whileHover={{ y: -3 }}
              className="card group relative overflow-hidden rounded-3xl p-5"
            >
              <div aria-hidden className="absolute -right-10 -top-10 h-36 w-36 rounded-full bg-gradient-to-br from-blue/25 to-violet/20 blur-2xl transition-opacity group-hover:opacity-100 sm:opacity-60" />
              <div className="relative flex items-start justify-between gap-3">
                <div>
                  <div className="font-display text-[40px] font-extrabold leading-none tracking-tight">
                    {g.id}<span className="text-slate-400">-топ</span>
                  </div>
                  <div className="mt-2 text-[14px] text-slate-400">{g.questions.length} сұрақ · 3 жауап нұсқасы</div>
                </div>
                <span className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-[12px] font-semibold ${done ? 'bg-good/15 text-good' : 'bg-white/5 text-slate-400'}`}>
                  {done ? <><IconCheck width={14} height={14} /> Өтті</> : 'Әлі ойналмаған'}
                </span>
              </div>

              <div className="relative mt-5 flex items-end justify-between gap-3">
                <div className="min-h-[44px] text-[13px] text-slate-400">
                  {done ? (
                    <>
                      <div className="flex items-center gap-1.5 text-slate-200">
                        <IconTrophy width={16} height={16} className="text-warn" />
                        Үздік: <b className="font-display text-white">{rec.best.score}</b> ұпай
                      </div>
                      <div className="mt-1">Соңғы: {rec.last.correct}/{rec.last.total} дұрыс · {rec.plays} рет ойналды</div>
                    </>
                  ) : (
                    <div className="pt-6">Нәтиже жоқ</div>
                  )}
                </div>
                <motion.button
                  whileTap={{ scale: 0.95 }}
                  onClick={() => onPlay(g.id)}
                  className={`inline-flex h-12 shrink-0 items-center gap-2 rounded-2xl px-5 text-[15px] font-semibold ${done ? 'btn-ghost' : 'btn-primary text-white'}`}
                >
                  {done ? <><IconRepeat width={18} height={18} /> Қайта</> : <><IconPlay width={18} height={18} /> Бастау</>}
                  {!done && <IconArrowRight width={18} height={18} className="-mr-1 hidden sm:block" />}
                </motion.button>
              </div>
            </motion.article>
          )
        })}
      </div>

      {anyPlayed && (
        <div className="mt-8 flex justify-center">
          <button onClick={() => setConfirm(true)} className="inline-flex items-center gap-2 rounded-xl px-4 py-2 text-[14px] text-slate-400 hover:text-bad">
            <IconTrash width={16} height={16} /> Нәтижелерді тазарту
          </button>
        </div>
      )}

      <ConfirmModal
        open={confirm}
        title="Нәтижелерді тазарту"
        text="Барлық топтың сақталған нәтижелері өшіріледі. Жалғастырасыз ба?"
        confirmLabel="Тазарту"
        cancelLabel="Болдырмау"
        onConfirm={() => { onReset(); setConfirm(false) }}
        onCancel={() => setConfirm(false)}
      />
    </div>
  )
}
