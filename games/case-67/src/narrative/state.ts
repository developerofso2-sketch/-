// The single source of truth for progress. Everything saved lives here as plain data.
import { bus } from '../core/events'
import type { Cond, Dir, Effect } from '../content/types'

export const STATE_VERSION = 3

export interface EvidenceState { order: number; studied: boolean; pinned: boolean; x: number; y: number; fresh: boolean }
export interface GameState {
  version: number
  chapter: number
  room: string
  pos: { x: number; y: number; dir: Dir }
  flags: Record<string, true>
  vars: Record<string, number>
  decisions: Record<string, string>
  evidence: Record<string, EvidenceState>
  evCounter: number
  board: { links: [string, string][]; deductions: string[]; refuted: string[]; view: { x: number; y: number; z: number } }
  seen: Record<string, true>
  used: Record<string, true>
  objective: string | null
  eggs: string[]
  hidden: Record<string, boolean>
  lightsOff: Record<string, boolean>
  playtime: number
  ending: string | null
  startedAt: number
}

export function newState(): GameState {
  return {
    version: STATE_VERSION, chapter: 1, room: 'hotel_room', pos: { x: 0, y: 0, dir: 'down' },
    flags: {}, vars: {}, decisions: {}, evidence: {}, evCounter: 0,
    board: { links: [], deductions: [], refuted: [], view: { x: 0, y: 0, z: 1 } },
    seen: {}, used: {}, objective: null, eggs: [], hidden: {}, lightsOff: {}, playtime: 0, ending: null, startedAt: Date.now(),
  }
}

export let state: GameState = newState()
export function setState(s: GameState) { state = s }

const linkKey = (a: string, b: string) => (a < b ? `${a}|${b}` : `${b}|${a}`)
export function hasLink(a: string, b: string) {
  const k = linkKey(a, b)
  return state.board.links.some(([x, y]) => linkKey(x, y) === k)
}

function cmp(a: number, op: string, b: number) {
  switch (op) {
    case '>=': return a >= b
    case '<=': return a <= b
    case '>': return a > b
    case '<': return a < b
    case '!=': return a !== b
    default: return a === b
  }
}

export function check(cond: Cond | undefined): boolean {
  if (cond === undefined) return true
  if (Array.isArray(cond)) return cond.every(check)
  const c = cond.trim()
  if (!c) return true
  if (c.startsWith('any(') && c.endsWith(')')) return c.slice(4, -1).split('|').some((x) => check(x))
  if (c.startsWith('!')) return !check(c.slice(1))
  const i = c.indexOf(':')
  const kind = i < 0 ? c.replace(/[<>=!].*$/, '') : c.slice(0, i)
  const arg = i < 0 ? '' : c.slice(i + 1)
  switch (kind) {
    case 'flag': return !!state.flags[arg]
    case 'ev': return !!state.evidence[arg]
    case 'studied': return !!state.evidence[arg]?.studied
    case 'ded': return state.board.deductions.includes(arg)
    case 'link': { const [a, b] = arg.split(','); return hasLink(a, b) }
    case 'seen': return !!state.seen[arg]
    case 'used': return !!state.used[arg]
    case 'room': return state.room === arg
    case 'egg': return state.eggs.includes(arg)
    case 'dec': { const [k, v] = arg.split('='); return state.decisions[k] === v }
    case 'var': case 'trust': {
      const m = arg.match(/^([\w.]+)\s*(>=|<=|!=|>|<|=)\s*(-?\d+)$/)
      if (!m) return false
      const name = kind === 'trust' ? `trust_${m[1]}` : m[1]
      return cmp(state.vars[name] ?? 0, m[2], Number(m[3]))
    }
    case 'ch': {
      const m = c.match(/^ch\s*(>=|<=|!=|>|<|=)\s*(\d+)$/)
      return !!m && cmp(state.chapter, m[1], Number(m[2]))
    }
    default:
      console.warn('[cond] unknown', c)
      return false
  }
}

/** Evidence granting is delegated so the investigation module can show toasts etc. */
let giveHook: (id: string) => void = () => {}
export function setGiveHook(fn: (id: string) => void) { giveHook = fn }

export function apply(effects: Effect[] | undefined) {
  if (!effects) return
  for (const e of effects) {
    const i = e.indexOf(':')
    const kind = e.slice(0, i), arg = e.slice(i + 1)
    switch (kind) {
      case 'flag': state.flags[arg] = true; bus.emit('flag:set', { name: arg, value: true }); break
      case 'unflag': delete state.flags[arg]; bus.emit('flag:set', { name: arg, value: false }); break
      case 'give': giveHook(arg); break
      case 'obj': state.objective = arg === 'none' ? null : arg; bus.emit('objective:changed', { id: state.objective }); break
      case 'egg':
        if (!state.eggs.includes(arg)) { state.eggs.push(arg); bus.emit('egg:found', { id: arg }) }
        break
      case 'dec': { const [k, v] = arg.split('='); state.decisions[k] = v; break }
      case 'hide': state.hidden[arg] = true; break
      case 'show': state.hidden[arg] = false; break
      case 'var': case 'trust': {
        const m = arg.match(/^([\w.]+)\s*(\+=|-=|=)\s*(-?\d+)$/)
        if (!m) { console.warn('[effect] bad', e); break }
        const name = kind === 'trust' ? `trust_${m[1]}` : m[1]
        const cur = state.vars[name] ?? 0, n = Number(m[3])
        state.vars[name] = m[2] === '+=' ? cur + n : m[2] === '-=' ? cur - n : n
        break
      }
      default: console.warn('[effect] unknown', e)
    }
  }
}
