// Chapter 8 — "The Last Case": the empty precinct at night, the sealed basement, Office 67, the second detective, the report.
import { P } from '../../art/palette'
import { extendRoom, register } from '../registry'
import type { RoomDef, Step } from '../types'

const W = (n: number) => '#'.repeat(n)
const row = (l: string, fill: string, n: number) => l + fill.repeat(n - 2) + l

// Precinct at night: Brandt has gone home, the lights are dying.
extendRoom('precinct', {
  props: [
    { kind: 'item_letter', x: 8.6, y: 4.2, cond: 'ch=8', interact: { id: 'pr8_note', verb: 'read' } },
    { kind: 'item_key', x: 4.6, y: 4.3, cond: ['ch=8', '!used:pr8_key'], interact: { id: 'pr8_key', verb: 'take', once: true, steps: [['note', 'int.pr8_key'], ['effects', 'flag:ch8_key']] } },
  ],
  triggers: [{ id: 'ch8_lights', x: 1, y: 3, w: 20, h: 8, cond: ['ch=8', 'flag:ch8_key'], steps: [['sfx', 'switch'], ['light', 'pr_main', false], ['note', 'ch8.lights_out'], ['objective', 'ch8_o2']] }],
})

export const office67Hall: RoomDef = {
  id: 'office67_hall', floor: 'concrete', wall: 'concrete', flashlight: true,
  tiles: [W(26), W(26), W(26), row('#', '.', 26), row('#', '.', 26), row('#', '.', 26), '#.......................~#', W(26)],
  dark: 0.94, tint: '#020305', ambience: 'basement', music: 'tension', dust: true,
  props: [
    { kind: 'door_metal', x: 2, y: 1.25, interact: { id: 'oh_back', verb: 'open', steps: [['sfx', 'doorMetal'], ['go', 'precinct', 'basement']] } },
    { kind: 'pipes', x: 5, y: 1.2 }, { kind: 'pipes', x: 13, y: 1.2 },
    { kind: 'shelf_archive', x: 7, y: 3 }, { kind: 'boxes', x: 10, y: 3.4 }, { kind: 'boxes', x: 16, y: 5.4 },
    { kind: 'item_paper', x: 12, y: 5.5, interact: { id: 'oh_paper', verb: 'read' } },
    { kind: 'cell_bars', x: 18, y: 2.6 }, { kind: 'cell_bars', x: 19, y: 2.6 },
    { kind: 'item_cigarette', x: 20.5, y: 6.2, interact: { id: 'oh_cig', verb: 'examine' } },
    { kind: 'door', x: 22.5, y: 1.25, tint: P.wood1, interact: { id: 'oh_67', verb: 'open', steps: [['note', 'int.oh_67_door'], ['sfx', 'door'], ['go', 'office67', 'door']] } },
    { kind: 'calendar', x: 21, y: 1.45, interact: { id: 'oh_calendar', verb: 'read' } },
  ],
  lights: [{ x: 23, y: 2.6, r: 26, color: '#f2c27a', intensity: 0.7, flicker: 0.1 }],
  triggers: [{ id: 'steps', x: 9, y: 3, w: 2, h: 4, steps: [['sfx', 'step'], ['wait', 300], ['note', 'ch8.steps']] }],
  spawns: { stairs: [2.5, 3, 'down'] },
}

export const office67: RoomDef = {
  id: 'office67', floor: 'wood', wall: 'panel', wallColor: '#2e261e',
  tiles: [W(14), W(14), W(14), ...Array(6).fill(row('#', '.', 14)), W(14)],
  dark: 0.9, tint: '#030305', ambience: 'void', music: 'daniel', dust: true,
  props: [
    { kind: 'corkboard', x: 1.4, y: 1.3, interact: { id: 'o67_board', verb: 'examine' } },
    { kind: 'window_dark', x: 7, y: 1.3 }, { kind: 'clock', x: 10.5, y: 1.4, interact: { id: 'o67_clock', verb: 'examine' } },
    { kind: 'filing', x: 11.3, y: 3 }, { kind: 'filing', x: 12.2, y: 3 },
    { kind: 'coatrack', x: 4.3, y: 3.4 },
    { kind: 'desk', x: 5.5, y: 4.4 },
    { kind: 'item_typewriter', x: 5.8, y: 4.55, interact: { id: 'o67_typewriter', verb: 'examine' } },
    { kind: 'item_lamp', x: 7.4, y: 4.5, light: { r: 30, color: '#f2c27a', intensity: 0.55, flicker: 0.06 } },
    { kind: 'item_cups', x: 6.6, y: 4.9, interact: { id: 'o67_cups', verb: 'use', steps: [['if', 'seen:dlg.d_daniel.open', [['note', 'int.o67_cups2'], ['effects', 'egg:two_cups_ending']], [['note', 'int.o67_cups']]]] } },
    { kind: 'chair_back', x: 6.1, y: 5.6 },
    { kind: 'item_folder', x: 9, y: 4.6, interact: { id: 'o67_folder', verb: 'read', steps: [['note', 'int.o67_folder']] } },
    { kind: 'boxes', x: 1.3, y: 6.5 },
  ],
  npcs: [{ id: 'daniel', x: 6.6, y: 3.4, dir: 'down', idle: 'smoke', dialogue: 'd_daniel', cond: '!flag:daniel_gone' }],
  triggers: [{ id: 'meet', x: 4, y: 5, w: 6, h: 3, steps: [['letterbox', true], ['cam', 'pan', 7, 4.5, 1400], ['sfx', 'lighter'], ['wait', 900], ['dialogue', 'd_daniel']] }],
  spawns: { door: [6.5, 7.6, 'up'] },
}

const epilogue: Step[] = [
  ['if', 'dec:nora=honest', [['card', 'epi.nora.honest']], [['card', 'epi.nora.promise']]],
  ['if', 'dec:gus=report', [['card', 'epi.gus.report']], [['card', 'epi.gus.spare']]],
  ['if', 'dec:file=taken', [['card', 'epi.file.taken']], [['card', 'epi.file.logged']]],
  ['if', 'dec:owen=story', [['card', 'epi.owen.story']], [['card', 'epi.owen.silent']]],
  ['effects', 'flag:game_complete'], ['autosave'], ['music', 'ending'], ['credits'], ['scene', 'to_title'],
]
const endDaniel: Step[] = [['ending', 'daniel'], ['effects', 'dec:report=daniel'], ['card', 'ch8.endA.1'], ['sfx', 'switch'], ['effects', 'flag:daniel_gone'], ['npc', 'daniel', 'hide'], ['letterbox', false], ['note', 'ch8.endA.2'], ['card', 'ch8.endA.3'], ['card', 'ch8.endA.4'], ...epilogue]
const endThomas: Step[] = [['ending', 'thomas'], ['effects', 'dec:report=thomas'], ['say', 'daniel', 'ch8.endB.1'], ['card', 'ch8.endB.2'], ['effects', 'flag:daniel_gone'], ['npc', 'daniel', 'hide'], ['letterbox', false], ['card', 'ch8.endB.3'], ['card', 'ch8.endB.4'], ...epilogue]
const endUnsolved: Step[] = [['ending', 'unsolved'], ['effects', 'dec:report=unsolved'], ['say', 'daniel', 'ch8.endC.1'], ['letterbox', false], ['card', 'ch8.endC.2'], ['card', 'ch8.endC.3'], ['sfx', 'phoneRing'], ['card', 'ch8.endC.4'], ...epilogue]
const endNames: Step[] = [['ending', 'names'], ['effects', 'dec:report=names'], ['card', 'ch8.endD.1'], ['say', 'daniel', 'ch8.endD.2'], ['say', 'hale', 'ch8.endD.3'], ['say', 'daniel', 'ch8.endD.4'], ['effects', 'flag:daniel_gone'], ['npc', 'daniel', 'hide'], ['letterbox', false], ['music', 'calm'], ['card', 'ch8.endD.5'], ['card', 'ch8.endD.6'], ...epilogue]
const report: Step[] = [
  ['music', 'ending'],
  ['if', ['ded:d_left_by_choice', 'ded:d_one_or_two'],
    [['choose', 'ch8.report.q', ['ch8.report.daniel', endDaniel], ['ch8.report.thomas', endThomas], ['ch8.report.unsolved', endUnsolved], ['ch8.report.names', endNames]]],
    [['choose', 'ch8.report.q', ['ch8.report.daniel', endDaniel], ['ch8.report.thomas', endThomas], ['ch8.report.unsolved', endUnsolved]]]],
]

register({
  rooms: [office67Hall, office67],
  questions: [{ id: 'q_final', chapter: 8, required: false }],
  evidence: [
    { id: 'e_board71', category: 'archive', chapter: 8, source: 'office67', characters: ['daniel', 'hale'], locations: ['office67'], importance: 'support', view: 'document', pages: 2 },
  ],
  deductions: [
    { id: 'd_same_board', chapter: 8, question: 'q_final', links: [['e_board71', 'e_casefile']] },
  ],
  comparisons: [{ a: 'e_board71', b: 'e_register', key: 'c_board_reg', effects: [] }],
  dialogues: [{
    id: 'd_daniel',
    start: [{ cond: '!seen:dlg.d_daniel.open', node: 'open' }, { node: 'back' }],
    asks: { e_scar: 'a_scar', e_photo: 'a_photo', e_tape71: 'a_tape', e_call: 'a_call', e_register: 'a_reg', e_letters: 'a_letters', e_orphan_photo: 'a_orphan', e_matchbook: 'a_match', e_death_cert: 'a_cert', e_t_edith: 'a_edith' },
    askDefault: 'a_def',
    nodes: {
      open: { who: ['daniel', 'hale', 'daniel', 'daniel'], effects: ['obj:ch8_o4'], next: 'menu', steps: [['give', 'e_board71']] },
      back: { who: ['daniel'], next: 'menu' },
      menu: { who: [], choices: [
        { next: 'visits', kind: 'ask' }, { next: 'twins', kind: 'ask' }, { next: 'confused', kind: 'ask' }, { next: 'memory', kind: 'ask' },
        { next: 'border', kind: 'ask', cond: 'seen:dlg.d_daniel.twins' },
        { next: 'guilt', kind: 'ask', cond: 'seen:dlg.d_daniel.visits' },
        { next: 'why67', kind: 'ask', cond: 'seen:dlg.d_daniel.memory' },
        { next: 'report', kind: 'accuse', cond: ['seen:dlg.d_daniel.twins', 'seen:dlg.d_daniel.visits'] },
        { next: 'later', kind: 'leave' },
      ] },
      later: { who: ['daniel'] },
      visits: { who: ['daniel', 'daniel', 'hale', 'daniel'], next: 'menu' },
      twins: { who: ['daniel', 'hale', 'daniel', 'daniel'], next: 'menu' },
      confused: { who: ['daniel', 'daniel', 'hale', 'daniel'], next: 'menu' },
      memory: { who: ['daniel', 'daniel', 'hale', 'daniel'], next: 'menu' },
      border: { who: ['daniel', 'hale', 'daniel', 'daniel'], next: 'menu' },
      guilt: { who: ['daniel', 'daniel', 'hale', 'daniel'], next: 'menu' },
      why67: { who: ['daniel', 'daniel'], next: 'menu' },
      report: { who: ['daniel', 'daniel'], steps: report },
      a_scar: { who: ['daniel', 'daniel'] }, a_photo: { who: ['daniel'] }, a_tape: { who: ['daniel', 'daniel'] }, a_call: { who: ['daniel'] },
      a_reg: { who: ['daniel'] }, a_letters: { who: ['daniel', 'daniel'] }, a_orphan: { who: ['daniel', 'daniel'] }, a_match: { who: ['daniel'] },
      a_cert: { who: ['daniel'] }, a_edith: { who: ['daniel'] }, a_def: { who: ['daniel'] },
    },
  }],
  chapter: {
    n: 8, room: 'precinct', spawn: 'street',
    intro: [['card', 'ch8.card'], ['note', 'ch8.start'], ['objective', 'ch8_o1']],
    objectives: [
      { id: 'ch8_o1', doneWhen: 'flag:ch8_key' }, { id: 'ch8_o2', doneWhen: 'room:office67' },
      { id: 'ch8_o4', doneWhen: 'any(dec:report=daniel|dec:report=thomas|dec:report=unsolved|dec:report=names)' },
    ],
  },
})
