// Chapter 5 — "Reflection": St Mercy hospital at night (reception, the old ward, Dr Fenn's office), card 112,
// then back to room 67 and the mirror (scene 'mirror' is wired in hotel_room; this chapter owns d_after_mirror).
import '../../art/props_ch45'
import { P } from '../../art/palette'
import { extendRoom, register } from '../registry'
import type { RoomDef } from '../types'

const W = (n: number) => '#'.repeat(n)
const row = (l: string, fill: string, n: number, r = l) => l + fill.repeat(n - 2) + r

// Kettle Street: the hospital door (ks_hospital, ch1) needs a spawn to come back to.
extendRoom('kettle_st', {
  spawns: { hospital: [29.6, 4.6, 'down'] },
  triggers: [{ id: 'ch5_back', x: 1, y: 4, w: 28, h: 9, cond: ['ch=5', 'flag:ch5_mirror_ready', '!flag:mirror_seen'], steps: [['note', 'ch5.street_back']] }],
})
// Hotel lobby: Victor notices, quietly.
extendRoom('hotel_lobby', {
  triggers: [{ id: 'ch5_victor', x: 7, y: 7, w: 4, h: 3, cond: ['ch=5', 'flag:ch5_mirror_ready', '!flag:mirror_seen'], steps: [['note', 'ch5.lobby']] }],
})

// ---------------------------------------------------------------- reception
const hallRow = '#' + '.'.repeat(10) + ',,,,' + '.'.repeat(10) + '#'
export const hospitalHall: RoomDef = {
  id: 'hospital_hall', floor: 'tile', floor2: 'linoleum', wall: 'tileWall', wallColor: '#4c5a52',
  tiles: [W(26), W(26), W(26), ...Array(8).fill(hallRow), '###########,,,,###########', 'xxxxxxxxxxx,,,,xxxxxxxxxxx'],
  dark: 0.68, tint: '#05080a', ambience: 'hospital', music: 'melancholy',
  props: [
    { kind: 'door_glass', x: 3, y: 1.25, interact: { id: 'hh_ward', verb: 'enter', steps: [['sfx', 'door'], ['go', 'hospital_ward', 'hall']] } },
    { kind: 'window_dark', x: 5.8, y: 1.3, interact: { id: 'hh_window', verb: 'examine' } },
    { kind: 'clock', x: 9, y: 1.45, interact: { id: 'hh_clock', verb: 'examine' } },
    { kind: 'crucifix', x: 12.3, y: 1.6 },
    { kind: 'duty_board', x: 14.3, y: 1.6, interact: { id: 'hh_duty', verb: 'read' } },
    { kind: 'poster', x: 17.6, y: 1.5, tint: P.blu4, interact: { id: 'hh_poster', verb: 'read' } },
    { kind: 'door', x: 21.5, y: 1.25, tint: P.wood2, interact: { id: 'hh_fenn', verb: 'enter', steps: [['sfx', 'door'], ['go', 'fenn_office', 'door']] } },
    { kind: 'window_dark', x: 23.4, y: 1.3 },
    { kind: 'radiator', x: 5.8, y: 3.05 },
    { kind: 'water_cooler', x: 8, y: 3.2, interact: { id: 'hh_cooler', verb: 'use' } },
    // reception
    { kind: 'filing', x: 11.4, y: 3.1 },
    { kind: 'cabinet', x: 16.8, y: 3.1, interact: { id: 'hh_cabinet', verb: 'open', steps: [['if', 'ev:e_admission58', [['doc', 'e_admission58']], [['sfx', 'paper'], ['note', 'int.hh_cabinet'], ['give', 'e_admission58']]]] } },
    { kind: 'chair_back', x: 14.2, y: 3.6 },
    { kind: 'item_coat', x: 14.2, y: 3.9, interact: { id: 'hh_nurse_coat', verb: 'examine' } },
    { kind: 'counter', x: 12.5, y: 4.7, tint: P.grey1 },
    { kind: 'item_bell', x: 12.8, y: 4.85, interact: { id: 'hh_bell', verb: 'use', steps: [['sfx', 'typeBell'], ['effects', 'var:bell+=1'], ['if', 'var:bell>=2', [['note', 'int.hh_bell2']], [['note', 'int.hh_bell']]]] } },
    { kind: 'item_book', x: 13.8, y: 4.85, interact: { id: 'hh_visitors', verb: 'read', steps: [['if', 'ev:e_visitor_log', [['doc', 'e_visitor_log']], [['sfx', 'page'], ['note', 'int.hh_visitors'], ['give', 'e_visitor_log']]]] } },
    { kind: 'item_lamp', x: 14.9, y: 4.8, light: { r: 36, color: '#f2c27a', intensity: 0.7 } },
    { kind: 'item_cups', x: 13.2, y: 5.3, interact: { id: 'hh_cup', verb: 'examine' } },
    // waiting area
    { kind: 'chair_row', x: 1.4, y: 6.2 }, { kind: 'chair_row', x: 1.4, y: 8.6 },
    { kind: 'item_paper', x: 2.2, y: 6.3, interact: { id: 'hh_magazine', verb: 'read' } },
    { kind: 'plant', x: 5.4, y: 9.4 },
    { kind: 'trolley', x: 7, y: 7.4, interact: { id: 'hh_trolley', verb: 'examine' } },
    { kind: 'vending', x: 18.9, y: 3.2, interact: { id: 'hh_vending', verb: 'use' } },
    { kind: 'hospital_bed', x: 23.4, y: 5.4, interact: { id: 'hh_gurney', verb: 'examine' } },
    { kind: 'chair_row', x: 18.4, y: 9.4 },
    { kind: 'plant', x: 23.6, y: 9.4 },
    { kind: 'puddle', x: 11.6, y: 9.6 },
  ],
  lights: [
    { x: 13.5, y: 5.8, r: 80, color: '#dfe8e0', intensity: 0.65, flicker: 0.06 },
    { x: 4, y: 7.5, r: 60, color: '#cfe0ef', intensity: 0.45 },
    { x: 21, y: 7, r: 56, color: '#dfe8e0', intensity: 0.4, flicker: 0.18 },
  ],
  exits: [{ x: 11, y: 12, w: 4, h: 1, to: 'kettle_st', spawn: 'hospital' }],
  triggers: [{ id: 'enter', x: 10, y: 8, w: 6, h: 3, cond: 'ch=5', steps: [['note', 'int.hh_enter']] }],
  spawns: { street: [12.5, 9.6, 'up'], ward: [3.5, 3.3, 'down'], fenn: [22, 3.3, 'down'] },
}

// ---------------------------------------------------------------- the old ward
export const hospitalWard: RoomDef = {
  id: 'hospital_ward', floor: 'linoleum', floor2: 'tile', wall: 'plaster', wallColor: '#56605a',
  tiles: [W(24), W(24), W(24), ...Array(8).fill(row('#', '.', 24)), '##,,,###################', 'xx,,,xxxxxxxxxxxxxxxxxxx'],
  dark: 0.82, tint: '#04060a', ambience: 'hospital', music: 'melancholy', dust: true,
  props: [
    { kind: 'window', x: 4.2, y: 1.3, tint: P.blu2 },
    { kind: 'window', x: 10.4, y: 1.3, tint: P.blu2, interact: { id: 'hw_window', verb: 'examine' } },
    { kind: 'clock', x: 13.7, y: 1.45 },
    { kind: 'window', x: 16.4, y: 1.3, tint: P.blu2 },
    { kind: 'crucifix', x: 19.2, y: 1.6 },
    { kind: 'mirror', x: 21.5, y: 1.5, interact: { id: 'hw_mirror', verb: 'examine', steps: [['effects', 'var:wardmirror+=1'], ['if', 'var:wardmirror>=3', [['sfx', 'drone'], ['note', 'int.hw_mirror3'], ['effects', 'egg:late_reflection']], [['if', 'var:wardmirror>=2', [['note', 'int.hw_mirror2']], [['note', 'int.hw_mirror']]]]]] } },
    { kind: 'sink', x: 21.5, y: 3.3 },
    // top row: beds 1–5
    { kind: 'hospital_bed', x: 6, y: 3.1, interact: { id: 'hw_bed1', verb: 'examine' } },
    { kind: 'hospital_bed', x: 9, y: 3.1 },
    { kind: 'hospital_bed', x: 12, y: 3.1, interact: { id: 'hw_bed3', verb: 'examine' } },
    { kind: 'hospital_bed', x: 15, y: 3.1, interact: { id: 'hw_bed4', verb: 'examine' } },
    { kind: 'hospital_bed', x: 18, y: 3.1 },
    { kind: 'curtain', x: 17.6, y: 5.4, interact: { id: 'hw_curtain', verb: 'examine' } },
    // bottom row
    { kind: 'hospital_bed', x: 9, y: 7.3 }, { kind: 'hospital_bed', x: 12, y: 7.3, interact: { id: 'hw_bed7', verb: 'examine' } }, { kind: 'hospital_bed', x: 15, y: 7.3 },
    { kind: 'chair', x: 13.6, y: 8.2 },
    { kind: 'trolley', x: 1.6, y: 4.2, interact: { id: 'hw_trolley', verb: 'examine' } },
    { kind: 'cabinet', x: 1.3, y: 6.4 },
    { kind: 'screen_ward', x: 19.4, y: 8.8 },
    { kind: 'desk_small', x: 5.4, y: 9.2 },
    { kind: 'item_lamp', x: 5.6, y: 9.25, light: { r: 40, color: '#f2c27a', intensity: 0.6 } },
    { kind: 'item_book', x: 6.1, y: 9.35, interact: { id: 'hw_nightbook', verb: 'read' } },
    { kind: 'item_doll', x: 9.6, y: 7.6, interact: { id: 'hw_doll', verb: 'examine' } },
    { kind: 'radiator', x: 6.9, y: 3.05 },
  ],
  lights: [
    { x: 5.2, y: 3.2, r: 40, color: '#7393b0', intensity: 0.35 },
    { x: 11.4, y: 3.2, r: 40, color: '#7393b0', intensity: 0.35 },
    { x: 17.4, y: 3.2, r: 40, color: '#7393b0', intensity: 0.35 },
    { x: 22, y: 3.6, r: 30, color: '#cfe0ef', intensity: 0.35, flicker: 0.15 },
  ],
  exits: [{ x: 2, y: 12, w: 3, h: 1, to: 'hospital_hall', spawn: 'ward' }],
  triggers: [{ id: 'enter', x: 1, y: 8, w: 5, h: 3, steps: [['note', 'int.hw_enter']] }],
  spawns: { hall: [3, 9.8, 'up'] },
}

// ---------------------------------------------------------------- Dr Fenn's office
export const fennOffice: RoomDef = {
  id: 'fenn_office', floor: 'wood', floor2: 'linoleum', wall: 'panel', wallColor: '#3b3a30',
  tiles: [W(20), W(20), W(20), ...Array(7).fill(row('#', '.', 20)), '#########,,#########', 'xxxxxxxxx,,xxxxxxxxx'],
  dark: 0.76, tint: '#06060a', ambience: 'room_rain', music: 'melancholy', dust: true,
  props: [
    { kind: 'xray', x: 2.6, y: 1.5, interact: { id: 'fo_xray', verb: 'examine', steps: [['if', 'ev:e_xray', [['doc', 'e_xray']], [['sfx', 'switch'], ['note', 'int.fo_xray'], ['give', 'e_xray']]]] } },
    { kind: 'window', x: 8.4, y: 1.3, interact: { id: 'fo_window', verb: 'examine' } },
    { kind: 'portrait_frame', x: 12, y: 1.5, interact: { id: 'fo_diploma', verb: 'examine' } }, { kind: 'portrait_frame', x: 13.3, y: 1.55 },
    { kind: 'clock', x: 16.2, y: 1.45 },
    { kind: 'cabinet', x: 1.2, y: 3.1, interact: { id: 'fo_cabinet', verb: 'open' } },
    { kind: 'sink', x: 5.4, y: 3.3, interact: { id: 'fo_sink', verb: 'examine' } },
    { kind: 'radiator', x: 11.2, y: 3.05 },
    { kind: 'filing', x: 14, y: 3.1 }, { kind: 'filing', x: 14.95, y: 3.1, interact: { id: 'fo_filing', verb: 'open' } },
    { kind: 'bookshelf', x: 16.8, y: 3, interact: { id: 'fo_books', verb: 'examine' } },
    { kind: 'desk', x: 8, y: 4.7 },
    { kind: 'item_lamp', x: 8.2, y: 4.8, light: { r: 44, color: '#f2c27a', intensity: 0.85 } },
    { kind: 'item_paper', x: 9.2, y: 4.85 },
    { kind: 'item_bottle', x: 9.9, y: 4.6, interact: { id: 'fo_bottle', verb: 'examine' } },
    { kind: 'chair_back', x: 8.9, y: 5.8 },
    { kind: 'rug', x: 6.6, y: 6.2, tint: P.red1 },
    { kind: 'armchair', x: 15, y: 7, tint: P.grn3, interact: { id: 'fo_armchair', verb: 'examine' } },
    { kind: 'lamp_floor', x: 17.4, y: 6.8 },
    { kind: 'coatrack', x: 1.5, y: 7.6, interact: { id: 'fo_coat', verb: 'examine' } },
    { kind: 'boxes', x: 2.4, y: 8.4 },
  ],
  lights: [{ x: 3.2, y: 2.4, r: 34, color: '#cfe0ef', intensity: 0.45 }],
  npcs: [{ id: 'fenn', x: 9, y: 3.5, dir: 'down', idle: 'read', dialogue: 'd_fenn', cond: 'ch<=6' }],
  exits: [{ x: 9, y: 11, w: 2, h: 1, to: 'hospital_hall', spawn: 'fenn' }],
  spawns: { door: [9.5, 8.6, 'up'] },
}

register({
  rooms: [hospitalHall, hospitalWard, fennOffice],
  evidence: [
    { id: 'e_t_fenn', category: 'testimony', chapter: 5, source: 'fenn_office', characters: ['fenn'], locations: ['fenn_office'], events: ['fire1958'], importance: 'key', view: 'testimony' },
    { id: 'e_death_cert', category: 'document', chapter: 5, source: 'fenn_office', characters: ['fenn', 'daniel'], locations: ['fenn_office'], events: ['fire1958'], importance: 'key', view: 'document', pages: 1 },
    { id: 'e_burn_card', category: 'archive', chapter: 5, source: 'fenn_office', characters: ['fenn', 'hale'], locations: ['fenn_office', 'hospital_ward'], events: ['fire1958'], importance: 'key', view: 'document', pages: 2, reinterpretedBy: 'flag:mirror_seen' },
    { id: 'e_xray', category: 'photo', chapter: 5, source: 'fenn_office', characters: ['fenn'], locations: ['fenn_office'], importance: 'optional', view: 'photo', art: 'xray_shoulder', hotspots: [{ id: 'callus', x: 82, y: 39, r: 9 }, { id: 'label', x: 134, y: 108, r: 14 }] },
    { id: 'e_admission58', category: 'archive', chapter: 5, source: 'hospital_hall', characters: ['gus'], locations: ['hospital_hall'], events: ['fire1958'], importance: 'support', view: 'document', pages: 1 },
    { id: 'e_visitor_log', category: 'document', chapter: 5, source: 'hospital_hall', characters: ['fenn'], locations: ['hospital_hall'], importance: 'optional', view: 'document', pages: 1 },
    { id: 'e_scar', category: 'secret', chapter: 5, source: 'hotel_room', characters: ['hale'], locations: ['hotel_room'], importance: 'key', view: 'photo', art: 'scar_mirror', hotspots: [{ id: 'rings', x: 78, y: 84, r: 13 }, { id: 'steam', x: 80, y: 30, r: 16 }] },
  ],
  questions: [{ id: 'q_survivor', chapter: 5, required: true }],
  deductions: [
    { id: 'd_daniel_dead', chapter: 5, question: 'q_survivor', links: [['e_death_cert', 'e_orphan_record']], wrong: true },
    { id: 'd_cert_doubt', chapter: 5, question: 'q_survivor', links: [['e_burn_card', 'e_death_cert']], refutes: ['d_daniel_dead'] },
    { id: 'd_survivor_scar', chapter: 5, question: 'q_survivor', links: [['e_burn_card', 'e_scar']] },
  ],
  comparisons: [
    { a: 'e_visitor_log', b: 'e_signout', key: 'c_visitor', effects: [] },
    { a: 'e_admission58', b: 'e_fire_report', key: 'c_admission', effects: [] },
    { a: 'e_xray', b: 'e_burn_card', key: 'c_xray', effects: [] },
  ],
  dialogues: [
    { id: 'd_fenn',
      start: [{ cond: '!seen:dlg.d_fenn.hello', node: 'hello' }, { cond: 'flag:mirror_seen', node: 'after' }, { node: 'again' }],
      asks: { e_orphan_record: 'a_orphan', e_fire_report: 'a_report', e_tape71: 'a_tape', e_personnel71: 'a_personnel', e_visitor_log: 'a_visitor', e_admission58: 'a_admission', e_xray: 'a_xray', e_chalk: 'a_chalk', e_casefile: 'a_case' },
      askDefault: 'a_def',
      nodes: {
        hello: { who: ['fenn', 'hale', 'fenn', 'fenn'], effects: ['obj:ch5_o2'], next: 'menu' },
        menu: { who: [], choices: [
          { next: 'fire', kind: 'ask' },
          { next: 'cert', kind: 'ask', cond: 'seen:dlg.d_fenn.fire' },
          { next: 'card', kind: 'ask', cond: 'seen:dlg.d_fenn.cert' },
          { next: 'which', kind: 'ask', cond: 'seen:dlg.d_fenn.card' },
          { next: 'signed', kind: 'ask', cond: 'any(ded:d_signatories|ev:e_fire_report)' },
          { next: 'hands', kind: 'ask', once: true },
          { next: null, kind: 'leave' },
        ] },
        fire: { who: ['hale', 'fenn', 'hale', 'fenn', 'fenn'], effects: ['give:e_t_fenn'], next: 'menu' },
        cert: { who: ['hale', 'fenn', 'fenn'], effects: ['give:e_death_cert'], next: 'menu' },
        card: { who: ['fenn', 'fenn', 'fenn', 'hale', 'fenn'], effects: ['give:e_burn_card'], next: 'menu' },
        which: { who: ['hale', 'fenn', 'fenn', 'hale', 'fenn'], effects: ['flag:ch5_mirror_ready', 'obj:ch5_o3'], next: 'menu' },
        signed: { who: ['hale', 'fenn', 'hale', 'fenn'], next: 'menu' },
        hands: { who: ['hale', 'fenn'], next: 'menu' },
        again: { who: ['fenn'], next: 'menu' },
        after: { who: ['fenn', 'hale', 'fenn'], next: 'menu' },
        a_orphan: { who: ['fenn', 'fenn'] },
        a_report: { who: ['fenn'] },
        a_tape: { who: ['fenn', 'fenn'] },
        a_personnel: { who: ['fenn'] },
        a_visitor: { who: ['fenn', 'fenn'] },
        a_admission: { who: ['fenn', 'fenn'] },
        a_xray: { who: ['fenn'] },
        a_chalk: { who: ['fenn'] },
        a_case: { who: ['fenn'] },
        a_def: { who: ['fenn'] },
      } },
    { id: 'd_after_mirror', start: [{ node: 'alone' }],
      nodes: {
        alone: { who: ['narr', 'hale', 'hale', 'narr'], steps: [['sfx', 'phoneRing'], ['wait', 1100], ['sfx', 'phoneRing'], ['wait', 900], ['sfx', 'phonePick']], next: 'call' },
        call: { who: ['morrow', 'hale', 'morrow'], choices: [
          { next: 'told', kind: 'say', effects: ['dec:scar=told', 'trust:morrow+=1'] },
          { next: 'hidden', kind: 'say', effects: ['dec:scar=hidden'] },
        ] },
        told: { who: ['hale', 'morrow', 'hale', 'morrow'], next: 'end' },
        hidden: { who: ['hale', 'morrow', 'morrow'], next: 'end' },
        end: { who: ['narr', 'hale'], effects: ['give:e_scar'], steps: [['wait', 600], ['note', 'ch5.pin'], ['scene', 'board'], ['card', 'ch5.end_card'], ['chapterEnd', 5]] },
      } },
  ],
  chapter: {
    n: 5, room: 'kettle_st', spawn: 'hospital',
    intro: [['card', 'ch5.card'], ['note', 'ch5.wake'], ['objective', 'ch5_o1']],
    objectives: [
      { id: 'ch5_o1', doneWhen: 'seen:dlg.d_fenn.hello' },
      { id: 'ch5_o2', doneWhen: 'ev:e_burn_card' },
      { id: 'ch5_o3', doneWhen: 'flag:mirror_seen' },
    ],
  },
})
