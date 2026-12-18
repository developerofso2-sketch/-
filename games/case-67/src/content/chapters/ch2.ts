// Chapter 2 — "Other People's Memories": three witnesses, one minute, three places. Nora Vey, the market square, the polaroid.
import '../../art/props_ch23'
import { P } from '../../art/palette'
import { extendRoom, register } from '../registry'
import type { RoomDef, Step } from '../types'

const W = (n: number) => '#'.repeat(n)
const row = (l: string, fill: string, n: number, r = l) => l + fill.repeat(n - 2) + r

const THREE = ['ev:e_t_nora', 'ev:e_t_martha', 'ev:e_t_victor']
const DECIDED = 'any(dec:nora=honest|dec:nora=promise)'

export const marketSq: RoomDef = {
  id: 'market_sq', floor: 'cobble', floor2: 'sidewalk', wall: 'brick', wallColor: '#4b3a31', outdoor: true,
  tiles: [W(32), W(32), W(32), W(32), ','.repeat(32), ','.repeat(32), '.'.repeat(32), '.'.repeat(32), '.'.repeat(32), '.'.repeat(32), '.'.repeat(32), '.'.repeat(32), ','.repeat(32), W(32)],
  dark: 0.5, tint: '#0b1118', weather: 'drizzle', ambience: 'drizzle_street', music: 'investigation',
  props: [
    // facades
    { kind: 'window_dark', x: 2.4, y: 2.15 },
    { kind: 'window_dark', x: 5.1, y: 2.15, interact: { id: 'ms_shopwin', verb: 'examine' } },
    { kind: 'ch23_shopsign', x: 6.4, y: 1.3 },
    { kind: 'door_glass', x: 7.2, y: 2.25, interact: { id: 'ms_shop', verb: 'open' } },
    { kind: 'window_dark', x: 8.6, y: 2.15 },
    { kind: 'door', x: 11, y: 2.25, tint: P.grn2, interact: { id: 'ms_nora', verb: 'enter', steps: [['sfx', 'door'], ['go', 'nora_apt', 'door']] } },
    { kind: 'window_lit', x: 13.4, y: 2.15 },
    { kind: 'poster', x: 15.8, y: 2.3, tint: P.plum2, interact: { id: 'ms_poster', verb: 'read' } },
    { kind: 'window_dark', x: 17.3, y: 2.15 },
    { kind: 'sign', x: 19.8, y: 1.35, tint: P.amb3 },
    { kind: 'window_lit', x: 19.6, y: 2.15 },
    { kind: 'door_glass', x: 21.6, y: 2.25, interact: { id: 'ms_cafe', verb: 'open' } },
    { kind: 'window_lit', x: 23.2, y: 2.15 },
    { kind: 'clock', x: 25.8, y: 1.55, interact: { id: 'ms_clock', verb: 'examine' } },
    { kind: 'window_broken', x: 27.6, y: 2.15 }, { kind: 'window_dark', x: 30, y: 2.15 },
    // square
    { kind: 'streetlamp', x: 4.4, y: 5 }, { kind: 'streetlamp', x: 18.4, y: 5 }, { kind: 'streetlamp', x: 29.2, y: 11.6 },
    { kind: 'trashcan', x: 3, y: 4.3 }, { kind: 'mailbox', x: 12.6, y: 4.4, interact: { id: 'ms_mailbox', verb: 'examine' } },
    { kind: 'ch23_stall', x: 4.6, y: 8, tint: P.red2, interact: { id: 'ms_stall_fruit', verb: 'examine' } },
    { kind: 'crate', x: 3.4, y: 8.3 }, { kind: 'crate', x: 8, y: 8.4 },
    { kind: 'ch23_stall', x: 11.4, y: 8.6, tint: P.blu3, interact: { id: 'ms_stall_coats', verb: 'examine' } },
    { kind: 'ch23_stall', x: 18, y: 8, tint: P.grn3, interact: { id: 'ms_stall_records', verb: 'examine' } },
    { kind: 'barrel', x: 21.2, y: 8.4 },
    { kind: 'ch23_van', x: 24.4, y: 9 },
    { kind: 'ch23_bundles', x: 28.6, y: 10.1, interact: { id: 'ms_bundles', verb: 'read', steps: [['if', 'ev:e_ledger2', [['sfx', 'paper'], ['doc', 'e_ledger2'], ['if', 'egg:pigeon', [['note', 'int.ms_bundles3']], [['note', 'int.ms_pigeon_ad'], ['effects', 'egg:pigeon']]]], [['note', 'int.ms_bundles']]]] } },
    { kind: 'ch23_pigeons', x: 14.6, y: 6.6, interact: { id: 'ms_pigeons', verb: 'examine' } },
    { kind: 'bench', x: 7.6, y: 11.6, interact: { id: 'ms_bench', verb: 'examine' } },
    { kind: 'ch23_cat', x: 10.1, y: 11.7, interact: { id: 'ms_cat', verb: 'examine', steps: [['effects', 'var:cat+=1'], ['if', 'var:cat>=2', [['note', 'int.ms_cat2']], [['note', 'int.ms_cat']]]] } },
    { kind: 'chalk_ring', x: 15, y: 10.4, interact: { id: 'ms_chalk', verb: 'examine', steps: [['if', 'ev:e_pavement_rings', [['note', 'int.ms_chalk2']], [['note', 'int.ms_chalk'], ['give', 'e_pavement_rings']]]] } },
    { kind: 'puddle', x: 9, y: 6.4 }, { kind: 'puddle', x: 22, y: 11.2, interact: { id: 'ms_puddle', verb: 'examine' } }, { kind: 'puddle', x: 26, y: 6.6 }, { kind: 'puddle', x: 1.6, y: 10.2 },
    { kind: 'hydrant', x: 17, y: 12.1 }, { kind: 'tree_bare', x: 30.3, y: 6.4 },
  ],
  lights: [{ x: 13.9, y: 3.2, r: 40, color: '#f2c27a', intensity: 0.45 }, { x: 21.5, y: 3.4, r: 60, color: '#f2b07a', intensity: 0.5 }, { x: 16, y: 9, r: 150, color: '#9fb2c4', intensity: 0.35 }],
  npcs: [{ id: 'owen', x: 23, y: 10.1, dir: 'right', dialogue: 'd_owen', idle: 'smoke', cond: 'ch=2' }],
  exits: [{ x: 0, y: 4, w: 1, h: 9, to: 'kettle_st', spawn: 'alley' }],
  onEnter: [['if', '!flag:ch2_market', [['note', 'int.ms_first'], ['effects', 'flag:ch2_market']]]],
  spawns: { kettle: [1.5, 6, 'right'], nora: [11, 4, 'down'] },
}

export const noraApt: RoomDef = {
  id: 'nora_apt', floor: 'wood', floor2: 'linoleum', wall: 'wallpaper', wallColor: '#3e3a4a',
  tiles: [W(20), W(20), W(20), '#.............,,,,,#', '#.............,,,,,#', ...Array(5).fill(row('#', '.', 20)), '#########,,#########', 'xxxxxxxxx,,xxxxxxxxx'],
  dark: 0.68, tint: '#07060c', ambience: 'room_rain', music: 'melancholy', dust: true,
  props: [
    { kind: 'calendar', x: 3.8, y: 1.5, interact: { id: 'na_calendar', verb: 'read' } },
    { kind: 'window', x: 6, y: 1.3, interact: { id: 'na_window', verb: 'examine' } },
    { kind: 'portrait_frame', x: 9, y: 1.6, interact: { id: 'na_photo', verb: 'examine' } },
    { kind: 'window', x: 11.4, y: 1.3 },
    { kind: 'clock', x: 13.4, y: 1.45, interact: { id: 'na_clock', verb: 'examine' } },
    { kind: 'piano', x: 1.2, y: 3.2, tint: P.wood1, interact: { id: 'na_piano', verb: 'use', steps: [['sfx', 'note'], ['note', 'int.na_piano']] } },
    { kind: 'ch23_metronome', x: 2.6, y: 3.3, interact: { id: 'na_metronome', verb: 'use', steps: [['sfx', 'click'], ['note', 'int.na_metronome']] } },
    { kind: 'ch23_music_stand', x: 4.3, y: 4.8, interact: { id: 'na_stand', verb: 'read' } },
    { kind: 'radiator', x: 6.1, y: 3 },
    { kind: 'chair_back', x: 12.5, y: 3.3, interact: { id: 'na_chair', verb: 'examine' } },
    { kind: 'stove', x: 14.3, y: 3, interact: { id: 'na_stove', verb: 'examine' } }, { kind: 'sink', x: 15.6, y: 3 }, { kind: 'fridge', x: 16.8, y: 3 },
    { kind: 'rug', x: 6.6, y: 5.8, tint: P.plum1 },
    { kind: 'chair', x: 9.15, y: 4.9 },
    { kind: 'table_round', x: 9, y: 5.6, interact: { id: 'na_table', verb: 'examine' } },
    { kind: 'item_paper', x: 9.3, y: 5.8, interact: { id: 'na_flyer', verb: 'read', once: true, steps: [['sfx', 'paper'], ['note', 'int.na_flyer'], ['give', 'e_concert_flyer']] } },
    { kind: 'item_flowers', x: 10, y: 5.8 },
    { kind: 'lamp_floor', x: 1.3, y: 6.2 },
    { kind: 'armchair', x: 2.1, y: 7.2, tint: P.grn3 },
    { kind: 'sofa', x: 12.8, y: 7.7, tint: P.plum2, interact: { id: 'na_sofa', verb: 'examine' } },
    { kind: 'bookshelf', x: 16.8, y: 7.5, interact: { id: 'na_books', verb: 'examine' } },
    { kind: 'coatrack', x: 7.4, y: 8.7, interact: { id: 'na_coat', verb: 'examine' } },
    { kind: 'cabinet', x: 4.4, y: 8.8 }, { kind: 'item_letter', x: 4.6, y: 8.55 }, { kind: 'plant', x: 1.3, y: 9.2 }, { kind: 'boxes', x: 16.6, y: 9.1, interact: { id: 'na_boxes', verb: 'examine' } },
  ],
  lights: [{ x: 6.6, y: 2.7, r: 44, color: '#8aa4bf', intensity: 0.45 }, { x: 12, y: 2.7, r: 44, color: '#8aa4bf', intensity: 0.4 }, { x: 9.5, y: 6, r: 56, color: '#f2c27a', intensity: 0.35 }],
  npcs: [{ id: 'nora', x: 6.4, y: 3.7, dir: 'down', dialogue: 'd_nora', idle: 'still', cond: 'ch<=6' }],
  exits: [{ x: 9, y: 11, w: 2, h: 1, to: 'market_sq', spawn: 'nora' }],
  spawns: { door: [9.5, 8.6, 'up'] },
}

// ---- hooks into chapter-1 rooms ----
extendRoom('kettle_st', {
  spawns: { alley: [17.5, 4, 'down'] },
  triggers: [{ id: 'ch2_three', x: 0, y: 4, w: 32, h: 9, cond: ['ch=2', ...THREE, '!flag:ch2_three'], steps: [['note', 'ch2.three'], ['effects', 'flag:ch2_three'], ['objective', 'ch2_o3']] }],
})
extendRoom('hotel_lobby', {
  triggers: [{ id: 'ch2_three', x: 1, y: 3, w: 16, h: 8, cond: ['ch=2', ...THREE, '!flag:ch2_three'], steps: [['note', 'ch2.three'], ['effects', 'flag:ch2_three'], ['objective', 'ch2_o3']] }],
})
const photoCond = ['ch=2', ...THREE, '!ev:e_photo']
const ending: Step[] = [
  ['if', '!ev:e_photo', [['note', 'ch2.end_photo'], ['give', 'e_photo']]], ['letterbox', true], ['note', 'ch2.end_sit'], ['fade', 'out', 1400], ['music', 'none'], ['wait', 700], ['sfx', 'thunder'],
  ['card', 'ch2.end_dark'], ['sfx', 'drip'], ['wait', 500], ['fade', 'in', 1200], ['music', 'melancholy'],
  ['note', 'ch2.end_wake'], ['effects', 'flag:ch2_wetcoat', 'flag:ch2_wetcoat_seen'], ['note', 'ch2.end_pocket'],
  ['dialogue', 'd_ch2_knock'], ['note', 'ch2.end_last'], ['letterbox', false], ['autosave'], ['chapterEnd', 2],
]
extendRoom('hotel_room', {
  props: [{ kind: 'item_photo', x: 4.25, y: 3.35, cond: photoCond, interact: { id: 'hr_polaroid', verb: 'take', once: true, steps: [['sfx', 'paper'], ['note', 'int.hr_polaroid'], ['give', 'e_photo'], ['doc', 'e_photo'], ['note', 'int.hr_polaroid2'], ['objective', 'ch2_o4']] } }],
  triggers: [
    { id: 'ch2_photo', x: 1, y: 3, w: 14, h: 7, cond: photoCond, steps: [['note', 'ch2.photo_seen']] },
    { id: 'ch2_end', x: 1, y: 3, w: 14, h: 7, cond: ['ch=2', DECIDED, '!flag:ch2_wetcoat'], steps: ending },
  ],
})

register({
  rooms: [marketSq, noraApt],
  evidence: [
    { id: 'e_t_nora', category: 'testimony', chapter: 2, source: 'nora_apt', characters: ['nora'], locations: ['foundry_ln'], events: ['oct21'], importance: 'key', view: 'testimony' },
    { id: 'e_t_martha', category: 'testimony', chapter: 2, source: 'kettle_st', characters: ['martha'], locations: ['kettle_st'], events: ['oct21'], importance: 'key', view: 'testimony' },
    { id: 'e_t_victor', category: 'testimony', chapter: 2, source: 'hotel_lobby', characters: ['victor'], locations: ['hotel_lobby'], events: ['oct21'], importance: 'key', view: 'testimony' },
    { id: 'e_nora_letter', category: 'personal', chapter: 2, source: 'nora_apt', characters: ['nora', 'vey', 'hale'], locations: ['foundry_ln'], importance: 'support', view: 'note', pages: 1 },
    { id: 'e_ledger2', category: 'document', chapter: 2, source: 'market_sq', characters: ['owen'], locations: ['market_sq'], importance: 'support', view: 'newspaper', pages: 2 },
    { id: 'e_photo', category: 'photo', chapter: 2, source: 'hotel_room', characters: [], locations: ['hotel_room', 'vey_apt'], events: ['oct21'], importance: 'key', view: 'photo', art: 'polaroid_back',
      hotspots: [{ id: 'hand', x: 36, y: 74, r: 9, effects: ['flag:lefty_noticed'] }, { id: 'tag', x: 80, y: 72, r: 8 }, { id: 'glass', x: 112, y: 21, r: 13 }, { id: 'date', x: 142, y: 106, r: 12 }],
      reinterpretedBy: 'flag:mirror_seen' },
    { id: 'e_concert_flyer', category: 'document', chapter: 2, source: 'nora_apt', characters: ['nora'], locations: ['market_sq'], events: ['oct21'], importance: 'optional', view: 'note', pages: 1 },
    { id: 'e_pavement_rings', category: 'photo', chapter: 2, source: 'market_sq', characters: [], locations: ['market_sq'], importance: 'optional', view: 'photo', art: 'ch23_pavement',
      hotspots: [{ id: 'size', x: 70, y: 62, r: 18 }, { id: 'hop', x: 48, y: 104, r: 14 }, { id: 'chalk', x: 122, y: 90, r: 8 }] },
  ],
  questions: [{ id: 'q_man', chapter: 2, required: true }, { id: 'q_photo', chapter: 2, required: false }],
  deductions: [
    { id: 'd_three_places', chapter: 2, question: 'q_man', links: [['e_t_nora', 'e_t_martha'], ['e_t_martha', 'e_t_victor']], refutes: ['d_wrong_martha'], effects: ['obj:ch2_o5'] },
    { id: 'd_wrong_martha', chapter: 2, question: 'q_man', links: [['e_t_martha', 'e_ledger1']], wrong: true },
    { id: 'd_room67', chapter: 2, question: 'q_photo', links: [['e_photo', 'e_matchbook']] },
  ],
  comparisons: [
    { a: 'e_nora_letter', b: 'e_register', key: 'c_two_hales', effects: [] },
    { a: 'e_photo', b: 'e_t_martha', key: 'c_left_hand', effects: ['flag:lefty_noticed'] },
    { a: 'e_concert_flyer', b: 'e_t_nora', key: 'c_concert', effects: [] },
  ],
  dialogues: [
    { id: 'd_nora',
      start: [{ cond: '!seen:dlg.d_nora.hello', node: 'hello' }, { cond: ['ded:d_three_places', '!dec:nora=honest', '!dec:nora=promise'], node: 'decide' }, { cond: DECIDED, node: 'after' }, { node: 'again' }],
      asks: { e_photo: 'a_photo', e_chalk: 'a_chalk', e_logo: 'a_logo', e_vey_calendar: 'a_calendar', e_t_martha: 'a_martha', e_t_victor: 'a_victor', e_ledger2: 'a_ledger', e_twocups: 'a_cups', e_matchbook: 'a_match' }, askDefault: 'a_def',
      nodes: {
        hello: { who: ['nora', 'hale', 'nora', 'nora', 'hale', 'nora'], effects: ['obj:ch2_o2'], next: 'menu' },
        menu: { who: [], choices: [
          { next: 'oct21', kind: 'ask', once: true, effects: ['give:e_t_nora'] },
          { next: 'harold', kind: 'ask' },
          { next: 'fire', kind: 'ask', cond: 'seen:dlg.d_nora.harold' },
          { next: 'detective', kind: 'ask', cond: 'seen:dlg.d_nora.oct21', once: true, effects: ['give:e_nora_letter'] },
          { next: 'concert', kind: 'ask', cond: 'ev:e_concert_flyer', once: true },
          { next: null, kind: 'leave' },
        ] },
        oct21: { who: ['nora', 'nora', 'hale', 'nora', 'nora'], next: 'menu' },
        harold: { who: ['nora', 'nora', 'hale', 'nora'], next: 'menu' },
        fire: { who: ['nora', 'nora', 'nora'], next: 'menu' },
        detective: { who: ['nora', 'hale', 'nora', 'nora', 'hale', 'nora'], next: 'menu' },
        concert: { who: ['nora', 'nora'], next: 'menu' },
        again: { who: ['nora'], next: 'menu' },
        decide: { who: ['nora', 'hale', 'nora', 'nora'], next: 'choice' },
        choice: { who: [], choices: [
          { next: 'honest', kind: 'say', effects: ['dec:nora=honest', 'trust:nora+=1', 'obj:ch2_o6'] },
          { next: 'promise', kind: 'say', effects: ['dec:nora=promise', 'obj:ch2_o6'] },
        ] },
        honest: { who: ['hale', 'nora', 'nora', 'nora'] },
        promise: { who: ['hale', 'nora', 'nora'] },
        after: { who: ['nora'], next: 'menu' },
        a_photo: { who: ['nora', 'nora'] }, a_chalk: { who: ['nora'] }, a_logo: { who: ['nora', 'nora'] }, a_calendar: { who: ['nora', 'nora'] },
        a_martha: { who: ['nora'] }, a_victor: { who: ['nora'] }, a_ledger: { who: ['nora'] }, a_cups: { who: ['nora', 'nora'] }, a_match: { who: ['nora'] }, a_def: { who: ['nora'] },
      } },
    { id: 'd_owen',
      start: [{ cond: '!seen:dlg.d_owen.hello', node: 'hello' }, { node: 'again' }],
      asks: { e_ledger1: 'a_ledger1', e_ledger2: 'a_ledger2', e_photo: 'a_photo', e_casefile: 'a_casefile', e_t_victor: 'a_victor', e_t_nora: 'a_nora', e_pavement_rings: 'a_rings' }, askDefault: 'a_def',
      nodes: {
        hello: { who: ['owen', 'hale', 'owen', 'owen'], effects: ['flag:ch2_owen'], next: 'menu' },
        menu: { who: [], choices: [
          { next: 'interview', kind: 'ask', once: true },
          { next: 'grey', kind: 'ask' },
          { next: 'whitlow', kind: 'ask' },
          { next: 'draft', kind: 'ask', cond: ['seen:dlg.d_owen.interview', '!ev:e_ledger2'], effects: ['give:e_ledger2'] },
          { next: 'ads', kind: 'ask', cond: 'ev:e_ledger2', once: true },
          { next: null, kind: 'leave' },
        ] },
        interview: { who: ['owen', 'owen'], next: 'iv' },
        iv: { who: [], choices: [{ next: 'iv_no', kind: 'say', effects: ['trust:owen-=1'] }, { next: 'iv_some', kind: 'say', effects: ['trust:owen+=1'] }] },
        iv_no: { who: ['hale', 'owen', 'owen'], next: 'menu' },
        iv_some: { who: ['hale', 'owen', 'owen'], next: 'menu' },
        grey: { who: ['owen', 'owen', 'hale', 'owen'], next: 'menu' },
        whitlow: { who: ['owen', 'owen', 'owen'], next: 'menu' },
        draft: { who: ['owen', 'owen'], next: 'menu' },
        ads: { who: ['hale', 'owen', 'owen'], next: 'menu' },
        again: { who: ['owen'], next: 'menu' },
        a_ledger1: { who: ['owen'] }, a_ledger2: { who: ['owen', 'owen'] }, a_photo: { who: ['owen', 'hale', 'owen'] }, a_casefile: { who: ['owen'] },
        a_victor: { who: ['owen'] }, a_nora: { who: ['owen', 'owen'] }, a_rings: { who: ['owen'] }, a_def: { who: ['owen'] },
      } },
    { id: 'd_ch2_knock', start: [{ node: 'knock' }], nodes: { knock: { who: ['victor', 'hale', 'victor', 'victor'] } } },
  ],
  chapter: {
    n: 2, room: 'hotel_room', spawn: 'start',
    intro: [['card', 'ch2.card'], ['note', 'ch2.wake'], ['sfx', 'paper'], ['note', 'ch2.brandt_note'], ['objective', 'ch2_o1']],
    objectives: [
      { id: 'ch2_o1', doneWhen: 'seen:dlg.d_nora.hello' },
      { id: 'ch2_o2', doneWhen: THREE },
      { id: 'ch2_o3', doneWhen: 'ev:e_photo' },
      { id: 'ch2_o4', doneWhen: 'ded:d_three_places' },
      { id: 'ch2_o5', doneWhen: DECIDED },
      { id: 'ch2_o6', doneWhen: 'flag:ch2_wetcoat' },
    ],
  },
})
