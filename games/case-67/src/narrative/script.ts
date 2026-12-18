// Script/cutscene runner. Scripts are data (Step[]) built from reusable commands:
// camera shots, actor moves, lines, fades, cards, sound — so scenes are assembled, not hand-coded.
import type { Dir, Step } from '../content/types'
import { TILE } from '../art/tiles'
import { camera } from '../render/camera'
import { apply, check, state } from './state'
import { t } from '../i18n/i18n'
import { ui } from '../ui/ui'
import { sfx, type SfxName } from '../audio/sfx'
import { music } from '../audio/music'
import { ambience } from '../audio/ambience'
import { bus } from '../core/events'
import { chapters } from '../content/registry'

/** Named special scenes (title sequence, mirror, endings...) registered by src/cinematics */
export const scenes: Record<string, () => Promise<void>> = {}
type GameApi = typeof import('../game').game
let G: GameApi
export function bindGame(g: GameApi) { G = g }

const wait = (ms: number) => new Promise<void>((r) => setTimeout(r, ms))

export async function runSteps(steps: Step[]): Promise<void> {
  for (const s of steps) await runStep(s)
}

async function runStep(s: Step): Promise<void> {
  switch (s[0]) {
    case 'note': await ui.note(t(s[1])); break
    case 'say': await ui.say(s[1], t(s[2]), { seen: !!state.seen[s[2]] }); state.seen[s[2]] = true; break
    case 'dialogue': { const { runDialogue } = await import('../dialogue/runner'); await runDialogue(s[1]); break }
    case 'give': apply([`give:${s[1]}`]); await wait(250); break
    case 'effects': apply(s.slice(1) as string[]); G.refreshRoom(); break
    case 'wait': await wait(s[1]); break
    case 'fade': await ui.fade(s[1] === 'out', s[2] ?? 500); break
    case 'go': {
      await ui.fade(true, 400)
      G.enterRoom(s[1], s[2])
      await ui.fade(false, 400)
      break
    }
    case 'move': {
      const a = G.actor(s[1])
      if (a) { a.hidden = false; await a.walkTo(s[2] * TILE + 8, s[3] * TILE + 12, s[4] ?? a.speed) }
      break
    }
    case 'face': {
      const a = G.actor(s[1])
      const dirs = s.slice(2) as Dir[]
      if (a) for (let i = 0; i < dirs.length; i++) { a.dir = dirs[i]; if (i < dirs.length - 1) await wait(450) }
      break
    }
    case 'anim': { const a = G.actor(s[1]); if (a) a.forced = s[2] === 'none' ? null : (s[2] as never); break }
    case 'cam': {
      if (s[1] === 'pan') await camera.pan(s[2] * TILE, s[3] * TILE, s[4])
      else if (s[1] === 'zoom') await camera.pan(camera.x, camera.y, s[3], s[2])
      else if (s[1] === 'follow') { await camera.pan(G.player.x, G.player.y - 10, 600, 1); camera.release() }
      break
    }
    case 'letterbox': ui.letterbox(s[1]); await wait(400); break
    case 'sfx': (sfx[s[1] as SfxName] as () => void)?.call(sfx); break
    case 'music': music.play(s[1]); break
    case 'ambience': ambience.set(s[1]); break
    case 'title': await ui.chapterTitle(Number(s[1])); break
    case 'card': await ui.card(t(s[1])); break
    case 'doc': await ui.openEvidence(s[1]); break
    case 'if': await runSteps(check(s[1]) ? s[2] : s[3] ?? []); break
    case 'objective': apply([`obj:${s[1] ?? 'none'}`]); break
    case 'chapterEnd': await endChapter(s[1]); break
    case 'npc': { const a = G.actor(s[1]); apply([`${s[2] === 'hide' ? 'hide' : 'show'}:${s[1]}`]); if (a) a.hidden = s[2] === 'hide'; G.refreshRoom(); break }
    case 'light': state.lightsOff[s[1]] = !s[2]; G.refreshRoom(); break
    case 'scene': { const fn = scenes[s[1]]; if (fn) await fn(); else console.warn('[script] no scene', s[1]); break }
    case 'ending': { const fn = scenes[`ending_${s[1]}`]; state.ending = s[1]; if (fn) await fn(); break }
    case 'credits': await ui.credits(); break
    case 'autosave': ui.autosaveSoon(true); break
    case 'toast': bus.emit('toast', { text: t(s[1]), kind: 'note' }); break
    case 'choose': {
      const opts = s.slice(2) as [string, Step[]][]
      const i = await ui.choose(opts.map(([k]) => ({ text: t(k), kind: 'say', seen: false })), t(s[1]))
      await runSteps(opts[i][1])
      break
    }
  }
}

export async function startChapter(n: number) {
  const ch = chapters[n]
  if (!ch) throw new Error(`chapter ${n} missing`)
  state.chapter = n
  bus.emit('chapter:started', { n })
  G.busy++
  try {
    await ui.fade(true, 10)
    G.enterRoom(ch.room, ch.spawn)
    await ui.chapterTitle(n)
    await ui.fade(false, 700)
    await runSteps(ch.intro)
    ui.autosaveSoon(true)
  } finally { G.busy-- }
}

async function endChapter(n: number) {
  bus.emit('chapter:completed', { n })
  await ui.chapterComplete(n)
  if (chapters[n + 1]) await startChapter(n + 1)
}
