import { AnimatePresence, MotionConfig, motion } from 'framer-motion'
import { useCallback, useEffect, useState } from 'react'
import { Background } from './components/Background'
import { Game } from './screens/Game'
import { Groups } from './screens/Groups'
import { Home } from './screens/Home'
import { Results } from './screens/Results'
import { setSoundEnabled, sfx } from './lib/sound'
import { defaultSave, loadSave, recordResult, writeSave, type SaveData, type TimerSetting } from './lib/storage'
import type { RunResult } from './lib/types'

type Screen =
  | { name: 'home' }
  | { name: 'groups' }
  | { name: 'game'; groupId: number; run: number }
  | { name: 'results'; result: RunResult; isBest: boolean }

export default function App() {
  const [save, setSave] = useState<SaveData>(loadSave)
  const [screen, setScreen] = useState<Screen>({ name: 'home' })

  useEffect(() => { setSoundEnabled(save.settings.sound) }, [save.settings.sound])

  const update = useCallback((fn: (s: SaveData) => SaveData) => {
    setSave((s) => { const n = fn(s); writeSave(n); return n })
  }, [])

  const setTimer = (timer: TimerSetting) => { sfx.tap(); update((s) => ({ ...s, settings: { ...s.settings, timer } })) }
  const setSound = (sound: boolean) => {
    setSoundEnabled(sound)
    if (sound) sfx.tap()
    update((s) => ({ ...s, settings: { ...s.settings, sound } }))
  }
  const go = (s: Screen) => { sfx.tap(); setScreen(s); window.scrollTo({ top: 0 }) }

  const finish = (result: RunResult) => {
    const r = { score: result.score, correct: result.correct, total: result.total, date: new Date().toISOString() }
    const { save: next, isBest } = recordResult(save, result.groupId, r)
    setSave(next)
    writeSave(next)
    sfx.finish()
    setScreen({ name: 'results', result, isBest })
    window.scrollTo({ top: 0 })
  }

  const key = screen.name === 'game' ? `game-${screen.groupId}-${screen.run}` : screen.name

  return (
    <MotionConfig reducedMotion="user">
      <Background />
      <AnimatePresence mode="wait">
        <motion.main key={key} className="min-h-full"
          initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -10 }}
          transition={{ duration: 0.3, ease: [0.22, 1, 0.36, 1] }}>
          {screen.name === 'home' && <Home onStart={() => go({ name: 'groups' })} />}
          {screen.name === 'groups' && (
            <Groups save={save} onBack={() => go({ name: 'home' })} onPlay={(groupId) => go({ name: 'game', groupId, run: Date.now() })}
              onTimer={setTimer} onSound={setSound}
              onReset={() => update((s) => ({ ...defaultSave(), settings: s.settings }))} />
          )}
          {screen.name === 'game' && (
            <Game groupId={screen.groupId} timerLimit={save.settings.timer} sound={save.settings.sound} onSound={setSound}
              onExit={() => go({ name: 'groups' })} onFinish={finish} />
          )}
          {screen.name === 'results' && (
            <Results result={screen.result} isBest={screen.isBest}
              onReplay={() => go({ name: 'game', groupId: screen.result.groupId, run: Date.now() })}
              onGroups={() => go({ name: 'groups' })} />
          )}
        </motion.main>
      </AnimatePresence>
    </MotionConfig>
  )
}
