// Evidence, comparisons and the investigation board model (links → deductions, refutations).
import { bus } from '../core/events'
import { comparisons, deductions, evidence } from '../content/registry'
import { apply, hasLink, setGiveHook, state } from '../narrative/state'
import { sfx } from '../audio/sfx'

export function give(id: string) {
  if (!evidence[id]) { console.warn('[evidence] unknown', id); return }
  if (state.evidence[id]) return
  const n = ++state.evCounter
  // new cards land in the tray area of the board, staggered
  state.evidence[id] = { order: n, studied: false, pinned: false, x: 0, y: 0, fresh: true }
  sfx.evidence()
  bus.emit('evidence:added', { id })
  bus.emit('toast', { text: id, kind: 'evidence' })
}
setGiveHook(give)

export function markStudied(id: string) {
  const e = state.evidence[id]
  if (!e) return
  e.fresh = false
  if (!e.studied) { e.studied = true; bus.emit('evidence:updated', { id }) }
}
export function owned(): string[] {
  return Object.entries(state.evidence).sort((a, b) => a[1].order - b[1].order).map(([k]) => k)
}

/** Compare two pieces of evidence; returns the comparison text key if they relate */
export function compare(a: string, b: string): string | null {
  const c = comparisons.find((x) => (x.a === a && x.b === b) || (x.a === b && x.b === a))
  if (!c) return null
  const firstTime = !state.seen[`cmp.${c.key}`]
  state.seen[`cmp.${c.key}`] = true
  if (firstTime) apply(c.effects)
  return c.key
}

export function pin(id: string, x: number, y: number) {
  const e = state.evidence[id]
  if (!e) return
  e.pinned = true; e.x = x; e.y = y; e.fresh = false
  sfx.pin()
  bus.emit('board:changed')
}
export function unpin(id: string) {
  const e = state.evidence[id]
  if (!e) return
  e.pinned = false
  state.board.links = state.board.links.filter(([a, b]) => a !== id && b !== id)
  bus.emit('board:changed')
}
/** Toggle a thread between two cards. Returns deductions newly made. */
export function toggleLink(a: string, b: string): string[] {
  if (a === b) return []
  if (hasLink(a, b)) {
    state.board.links = state.board.links.filter(([x, y]) => !((x === a && y === b) || (x === b && y === a)))
    bus.emit('board:changed')
    return []
  }
  state.board.links.push([a, b])
  sfx.thread()
  const made = evaluate()
  bus.emit('board:changed')
  return made
}
export function evaluate(): string[] {
  const made: string[] = []
  for (const d of Object.values(deductions)) {
    if (state.board.deductions.includes(d.id) || d.chapter > state.chapter) continue
    if (!d.links.every(([a, b]) => hasLink(a, b))) continue
    state.board.deductions.push(d.id)
    for (const r of d.refutes ?? []) if (state.board.deductions.includes(r) && !state.board.refuted.includes(r)) { state.board.refuted.push(r); sfx.refute() }
    apply(d.effects)
    made.push(d.id)
    bus.emit('deduction:made', { id: d.id })
  }
  if (made.length) sfx.deduction()
  return made
}
/** Refutations that become possible later through new evidence (checked on every evidence gain) */
bus.on('evidence:added', () => { evaluate() })
