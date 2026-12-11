import { describe, expect, it, beforeEach } from 'vitest'
import './setup'
import { register, deductions, evidence } from '../../src/content/registry'
import { newState, setState, state } from '../../src/narrative/state'
import { give, toggleLink, compare } from '../../src/investigation/investigation'

const ev = (id: string) => ({ id, category: 'document' as const, chapter: 1, source: 'r', characters: [], locations: [], importance: 'key' as const, view: 'document' as const })
if (!evidence.ta) register({
  evidence: [ev('ta'), ev('tb'), ev('tc')],
  questions: [{ id: 'tq', chapter: 1, required: true }],
  deductions: [
    { id: 'td_wrong', chapter: 1, question: 'tq', links: [['ta', 'tc']], wrong: true },
    { id: 'td_right', chapter: 1, question: 'tq', links: [['ta', 'tb'], ['tb', 'tc']], refutes: ['td_wrong'], effects: ['flag:solved'] },
  ],
  comparisons: [{ a: 'ta', b: 'tb', key: 'tk', effects: ['flag:compared'] }],
})

describe('investigation board', () => {
  beforeEach(() => { setState(newState()); for (const id of ['ta', 'tb', 'tc']) give(id) })
  it('gives evidence once, in order', () => {
    give('ta')
    expect(Object.keys(state.evidence)).toEqual(['ta', 'tb', 'tc'])
    expect(state.evidence.tc.order).toBe(3)
  })
  it('a wrong theory is accepted silently and refuted later', () => {
    expect(toggleLink('ta', 'tc')).toEqual(['td_wrong'])
    expect(state.board.deductions).toContain('td_wrong')
    toggleLink('ta', 'tb')
    const made = toggleLink('tc', 'tb') // reversed order still counts
    expect(made).toEqual(['td_right'])
    expect(state.board.refuted).toEqual(['td_wrong'])
    expect(state.flags.solved).toBe(true)
  })
  it('toggling an existing link removes it and does not undo made deductions', () => {
    toggleLink('ta', 'tc')
    toggleLink('ta', 'tc')
    expect(state.board.links).toHaveLength(0)
    expect(state.board.deductions).toContain('td_wrong')
  })
  it('deductions from later chapters are not made early', () => {
    deductions.td_right.chapter = 5
    toggleLink('ta', 'tb'); toggleLink('tb', 'tc')
    expect(state.board.deductions).not.toContain('td_right')
    deductions.td_right.chapter = 1
  })
  it('comparison applies effects once and returns its key', () => {
    expect(compare('tb', 'ta')).toBe('tk')
    expect(state.flags.compared).toBe(true)
    expect(compare('ta', 'tc')).toBe(null)
  })
})
