import { describe, expect, it, beforeEach } from 'vitest'
import './setup'
import { apply, check, newState, setState, state } from '../../src/narrative/state'

describe('conditions and effects', () => {
  beforeEach(() => setState(newState()))
  it('flags, negation, arrays (AND) and any() (OR)', () => {
    expect(check('flag:a')).toBe(false)
    apply(['flag:a'])
    expect(check('flag:a')).toBe(true)
    expect(check('!flag:a')).toBe(false)
    expect(check(['flag:a', '!flag:b'])).toBe(true)
    expect(check('any(flag:b|flag:a)')).toBe(true)
    apply(['unflag:a'])
    expect(check('flag:a')).toBe(false)
  })
  it('vars, trust and comparisons', () => {
    apply(['var:radio+=1', 'var:radio+=1', 'trust:nora+=2', 'trust:nora-=1'])
    expect(state.vars.radio).toBe(2)
    expect(check('var:radio>=2')).toBe(true)
    expect(check('var:radio>2')).toBe(false)
    expect(check('trust:nora=1')).toBe(true)
  })
  it('chapter, decisions, eggs, seen', () => {
    state.chapter = 3
    expect(check('ch>=3')).toBe(true)
    expect(check('ch=2')).toBe(false)
    apply(['dec:nora=honest', 'egg:duck', 'egg:duck'])
    expect(check('dec:nora=honest')).toBe(true)
    expect(check('dec:nora=promise')).toBe(false)
    expect(state.eggs).toEqual(['duck'])
    state.seen['dlg.d.x'] = true
    expect(check('seen:dlg.d.x')).toBe(true)
  })
  it('objective effect sets and clears', () => {
    apply(['obj:ch1_o1'])
    expect(state.objective).toBe('ch1_o1')
    apply(['obj:none'])
    expect(state.objective).toBe(null)
  })
  it('unknown condition kinds fail closed', () => {
    expect(check('nonsense:1')).toBe(false)
  })
})
