// Save system: 3 manual slots + autosave. JSON with format version, state version, checksum and a backup copy.
// Load: verify checksum → fall back to backup → migrate old state versions step by step.
import { bus } from '../core/events'
import { newState, setState, state, STATE_VERSION, type GameState } from '../narrative/state'
import { platform } from '../platform'

export type Slot = 'auto' | 's1' | 's2' | 's3'
export const SLOTS: Slot[] = ['auto', 's1', 's2', 's3']
const FORMAT = 1
const key = (s: Slot) => `case67.save.${s}`

export interface SaveMeta { slot: Slot; savedAt: number; chapter: number; room: string; playtime: number; corrupted?: boolean; fromBackup?: boolean }
interface SaveFile { format: number; stateVersion: number; savedAt: number; chapter: number; room: string; playtime: number; sum: string; data: GameState }

function checksum(s: string) {
  let h1 = 0xdeadbeef, h2 = 0x41c6ce57
  for (let i = 0; i < s.length; i++) { const c = s.charCodeAt(i); h1 = Math.imul(h1 ^ c, 2654435761); h2 = Math.imul(h2 ^ c, 1597334677) }
  return ((h2 >>> 0).toString(16) + (h1 >>> 0).toString(16)).padStart(16, '0')
}

/** Migrations: index = from-version. Each returns the next version's shape. */
const MIGRATIONS: Record<number, (s: Record<string, unknown>) => Record<string, unknown>> = {
  1: (s) => ({ ...s, eggs: s.eggs ?? [], hidden: s.hidden ?? {}, version: 2 }),
  2: (s) => ({ ...s, lightsOff: s.lightsOff ?? {}, ending: s.ending ?? null, board: { view: { x: 0, y: 0, z: 1 }, refuted: [], ...(s.board as object) }, version: 3 }),
}
export function migrate(data: Record<string, unknown>): GameState {
  let v = Number(data.version ?? 1)
  if (v > STATE_VERSION) throw new Error('save from a newer version')
  while (v < STATE_VERSION) {
    const m = MIGRATIONS[v]
    if (!m) throw new Error(`no migration from ${v}`)
    data = m(data); v = Number(data.version)
  }
  // fill any field a future build added with defaults
  return { ...newState(), ...(data as unknown as GameState) }
}

function parse(raw: string | null): SaveFile | null {
  if (!raw) return null
  try {
    const f = JSON.parse(raw) as SaveFile
    if (f.format !== FORMAT || !f.data) return null
    if (checksum(JSON.stringify(f.data)) !== f.sum) return null
    return f
  } catch { return null }
}

export function writeSave(slot: Slot): boolean {
  const data = JSON.parse(JSON.stringify(state)) as GameState
  const body = JSON.stringify(data)
  const file: SaveFile = { format: FORMAT, stateVersion: STATE_VERSION, savedAt: Date.now(), chapter: state.chapter, room: state.room, playtime: Math.round(state.playtime), sum: checksum(body), data }
  const text = JSON.stringify(file)
  try {
    const prev = platform.storage.get(key(slot))
    if (prev && parse(prev)) platform.storage.set(key(slot) + '.bak', prev)
    platform.storage.set(key(slot), text)
    if (parse(platform.storage.get(key(slot))) === null) throw new Error('verify failed')
    if (slot === 'auto') platform.cloudSave?.(text)
    bus.emit('save:done', { slot })
    return true
  } catch (e) {
    console.warn('[save] failed', e)
    return false
  }
}

export function readMeta(slot: Slot): SaveMeta | null {
  const raw = platform.storage.get(key(slot))
  const f = parse(raw)
  if (f) return { slot, savedAt: f.savedAt, chapter: f.chapter, room: f.room, playtime: f.playtime }
  const b = parse(platform.storage.get(key(slot) + '.bak'))
  if (b) return { slot, savedAt: b.savedAt, chapter: b.chapter, room: b.room, playtime: b.playtime, fromBackup: true }
  return raw ? { slot, savedAt: 0, chapter: 0, room: '', playtime: 0, corrupted: true } : null
}

export function loadSave(slot: Slot): boolean {
  const f = parse(platform.storage.get(key(slot))) ?? parse(platform.storage.get(key(slot) + '.bak'))
  if (!f) return false
  try { setState(migrate(f.data as unknown as Record<string, unknown>)); return true }
  catch (e) { console.warn('[save] migrate failed', e); return false }
}
export function deleteSave(slot: Slot) { platform.storage.remove(key(slot)); platform.storage.remove(key(slot) + '.bak') }
export function latestSlot(): Slot | null {
  let best: SaveMeta | null = null
  for (const s of SLOTS) { const m = readMeta(s); if (m && !m.corrupted && (!best || m.savedAt > best.savedAt)) best = m }
  return best?.slot ?? null
}
/** Import a cloud copy (Yandex) if it is newer than the local autosave */
export function adoptCloud(text: string | null) {
  const f = parse(text)
  if (!f) return
  const local = readMeta('auto')
  if (!local || local.corrupted || f.savedAt > local.savedAt) platform.storage.set(key('auto'), text!)
}
export const _test = { checksum, parse, key }
