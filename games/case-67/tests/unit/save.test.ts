import { describe, expect, it, beforeEach } from 'vitest'
import { memoryStore } from './setup'
import { newState, setState, state, STATE_VERSION } from '../../src/narrative/state'
import { deleteSave, latestSlot, loadSave, migrate, readMeta, writeSave, _test } from '../../src/save/save'

describe('save system', () => {
  beforeEach(() => { memoryStore.clear(); setState(newState()) })
  it('round-trips state through a slot', () => {
    state.chapter = 4; state.room = 'archive_hall'; state.flags.x = true; state.evidence.e_tape71 = { order: 1, studied: true, pinned: false, x: 0, y: 0, fresh: false }
    expect(writeSave('s1')).toBe(true)
    setState(newState())
    expect(loadSave('s1')).toBe(true)
    expect(state.chapter).toBe(4)
    expect(state.flags.x).toBe(true)
    expect(state.evidence.e_tape71.studied).toBe(true)
  })
  it('detects corruption and falls back to the backup copy', () => {
    state.chapter = 2; writeSave('auto')
    state.chapter = 3; writeSave('auto') // previous valid copy goes to .bak
    const k = _test.key('auto')
    memoryStore.set(k, memoryStore.get(k)!.replaceAll('"chapter":3', '"chapter":7')) // tamper → checksum fails
    const meta = readMeta('auto')!
    expect(meta.fromBackup).toBe(true)
    expect(loadSave('auto')).toBe(true)
    expect(state.chapter).toBe(2)
  })
  it('reports unreadable slots as corrupted, never throws', () => {
    memoryStore.set(_test.key('s2'), '{not json')
    expect(readMeta('s2')?.corrupted).toBe(true)
    expect(loadSave('s2')).toBe(false)
  })
  it('migrates old state versions step by step', () => {
    const old = { version: 1, chapter: 2, room: 'kettle_st', flags: { a: true }, board: { links: [], deductions: [] } }
    const s = migrate(old as unknown as Record<string, unknown>)
    expect(s.version).toBe(STATE_VERSION)
    expect(s.eggs).toEqual([])
    expect(s.board.refuted).toEqual([])
    expect(s.lightsOff).toEqual({})
    expect(s.flags.a).toBe(true)
  })
  it('refuses saves from a newer version', () => {
    expect(() => migrate({ version: STATE_VERSION + 1 })).toThrow()
  })
  it('latestSlot picks the most recent valid save; delete removes it', async () => {
    writeSave('s1')
    await new Promise((r) => setTimeout(r, 5))
    writeSave('s3')
    expect(latestSlot()).toBe('s3')
    deleteSave('s3')
    expect(latestSlot()).toBe('s1')
  })
})
