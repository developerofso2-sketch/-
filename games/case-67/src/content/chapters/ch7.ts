// Chapter 7 — "The Other Face": Fenn's empty house, the Ledger newsroom, the hidden office in the burnt mill.
import '../../art/props_ch67'
import { P } from '../../art/palette'
import { extendRoom, register } from '../registry'
import type { PropPlacement as PP, RoomDef, Step } from '../types'

const W = (n: number) => '#'.repeat(n)

const router7: Step = ['if', '!ev:e_fenn_letter', [['objective', 'ch7_o1']],
  [['if', '!ev:e_owen_photo', [['objective', 'ch7_o2']],
    [['if', '!ev:e_letters', [['objective', 'ch7_o3']],
      [['if', 'any(ded:d_left_by_choice|ded:d_hale_took)', [['objective', 'ch7_o5']], [['objective', 'ch7_o4']]]]]]]]]

// ---------- Dr Fenn's house ----------
export const fennHouse: RoomDef = {
  id: 'fenn_house', floor: 'wood', floor2: 'tile', wall: 'wallpaper', wallColor: '#3e4638',
  tiles: [W(20), W(20), W(20),
    '#........#,,,,,,,,,#', '#........#,,,,,,,,,#', '#........#,,,,,,,,,#',
    '#.........,,,,,,,,,#', '#.........,,,,,,,,,#', '#.........,,,,,,,,,#', '#.........,,,,,,,,,#', '#.........,,,,,,,,,#',
    W(20)],
  dark: 0.74, tint: '#05070b', ambience: 'room_rain', music: 'tension', dust: true,
  props: [
    { kind: 'window', x: 1.2, y: 1.3, interact: { id: 'fh_window', verb: 'examine' } },
    { kind: 'key_rack', x: 2.6, y: 1.6, interact: { id: 'fh_keys', verb: 'examine', steps: [['note', 'int.fh_keys'], ['effects', 'flag:ch7_hook']] } },
    { kind: 'door_chalk67', x: 4, y: 1.25, interact: { id: 'fh_door', verb: 'open', steps: [['choose', 'int.fh_door_q', ['int.fh_door_look', [['note', 'int.fh_door']]], ['int.fh_door_out', [['sfx', 'door'], ['go', 'foundry_ln', 'fenn']]]]] } },
    { kind: 'portrait_frame', x: 5.4, y: 1.55, interact: { id: 'fh_diplomas', verb: 'examine' } },
    { kind: 'xray', x: 6.6, y: 1.4, interact: { id: 'fh_xray', verb: 'examine' } },
    { kind: 'window', x: 11, y: 1.3 },
    { kind: 'clock', x: 13, y: 1.45, interact: { id: 'fh_clock', verb: 'examine' } },
    { kind: 'coatrack', x: 3.1, y: 3.4, interact: { id: 'fh_coat', verb: 'examine' } },
    { kind: 'item_paper', x: 5.3, y: 4.3, interact: { id: 'fh_owen_note', verb: 'read', steps: [['note', 'int.fh_owen_note'], ['effects', 'flag:ch7_owen_lead']] } },
    { kind: 'bookshelf', x: 6.8, y: 3, interact: { id: 'fh_books', verb: 'examine' } },
    { kind: 'lamp_floor', x: 1.3, y: 5.4, interact: { id: 'fh_lamp', verb: 'examine' } },
    { kind: 'armchair', x: 2.2, y: 6.2, tint: P.grn3 },
    { kind: 'rug', x: 4, y: 6.6, tint: P.red1 },
    { kind: 'desk_small', x: 1.4, y: 8.6 },
    { kind: 'item_phone', x: 1.7, y: 8.75, interact: { id: 'fh_phone', verb: 'examine' } },
    { kind: 'paper_scatter', x: 5.6, y: 9, interact: { id: 'fh_cards', verb: 'examine' } },
    // kitchen
    { kind: 'cabinet', x: 10.2, y: 3, interact: { id: 'fh_cabinet', verb: 'open' } },
    { kind: 'stove', x: 14.2, y: 3, interact: { id: 'fh_stove', verb: 'examine' } },
    { kind: 'sink', x: 15.4, y: 3.2 },
    { kind: 'fridge', x: 16.8, y: 3 },
    { kind: 'chair', x: 13.15, y: 5.6 },
    { kind: 'item_letter', x: 13.25, y: 5.5, interact: { id: 'fh_letter', verb: 'read', steps: [['if', 'ev:e_fenn_letter', [['doc', 'e_fenn_letter']], [['sfx', 'paper'], ['note', 'int.fh_letter'], ['give', 'e_fenn_letter'], ['doc', 'e_fenn_letter'], router7]]] } },
    { kind: 'table_round', x: 13, y: 6.3 },
    { kind: 'item_cups', x: 13.25, y: 6.5, interact: { id: 'fh_cups', verb: 'examine' } },
    { kind: 'chair_back', x: 13.15, y: 7.3, interact: { id: 'fh_chairs', verb: 'examine' } },
    { kind: 'trashcan', x: 17.6, y: 9.4, interact: { id: 'fh_trash', verb: 'examine' } },
    { kind: 'radiator', x: 11, y: 10.6 },
  ],
  lights: [{ x: 1.8, y: 2.7, r: 40, color: '#7393b0', intensity: 0.35 }, { x: 13.6, y: 5.6, r: 58, color: '#f2c27a', intensity: 0.55, flicker: 0.04 }, { x: 11.6, y: 2.7, r: 34, color: '#7393b0', intensity: 0.3 }],
  triggers: [{ id: 'enter', x: 2, y: 3, w: 5, h: 2, cond: 'ch=7', steps: [['note', 'int.fh_enter']] }],
  spawns: { street: [4, 3, 'down'] },
}

// ---------- The Ledger newsroom ----------
export const ledgerOffice: RoomDef = {
  id: 'ledger_office', floor: 'linoleum', floor2: 'carpet', wall: 'panel', wallColor: '#3b3a30',
  tiles: [W(24), W(24), W(24),
    '#................#,,,,,#', '#................#,,,,,#', '#................#,,,,,#', '#................#,,,,,#',
    '#................##,,###',
    '#......................#', '#......................#', '#......................#',
    '##########,,,,##########', 'xxxxxxxxxx,,,,xxxxxxxxxx'],
  dark: 0.66, tint: '#07080a', ambience: 'office', music: 'investigation',
  props: [
    { kind: 'window', x: 1.5, y: 1.3, interact: { id: 'lo_window', verb: 'examine' } }, { kind: 'window', x: 4.2, y: 1.3 },
    { kind: 'corkboard', x: 6.5, y: 1.3, interact: { id: 'lo_board', verb: 'examine' } },
    { kind: 'clock', x: 10, y: 1.4 },
    { kind: 'poster', x: 11.4, y: 1.5, tint: P.pap2, interact: { id: 'lo_frontpage', verb: 'read' } },
    { kind: 'calendar', x: 13, y: 1.5 },
    { kind: 'painting', x: 19.4, y: 1.45, tint: P.plum2, interact: { id: 'lo_portrait', verb: 'examine' } },
    { kind: 'window_dark', x: 21, y: 1.3 },
    { kind: 'typewriter_desk', x: 2, y: 4 },
    { kind: 'desk', x: 6.5, y: 4 }, { kind: 'item_paper', x: 6.8, y: 4.2, interact: { id: 'lo_classifieds', verb: 'read', steps: [['if', 'egg:pigeon', [['note', 'int.lo_classifieds_egg']], [['note', 'int.lo_classifieds']]]] } },
    { kind: 'item_phone', x: 7.9, y: 4.15, interact: { id: 'lo_phone', verb: 'examine' } }, { kind: 'chair_back', x: 7.1, y: 5.1 },
    { kind: 'filing', x: 10, y: 3 }, { kind: 'filing', x: 10.9, y: 3, interact: { id: 'lo_files', verb: 'open' } },
    { kind: 'boxes', x: 12.1, y: 3.4, interact: { id: 'lo_bundles', verb: 'examine' } },
    { kind: 'water_cooler', x: 14.3, y: 3.2, interact: { id: 'lo_cooler', verb: 'use' } },
    { kind: 'coatrack', x: 15.8, y: 3.6 },
    { kind: 'paper_scatter', x: 10.4, y: 6 },
    { kind: 'desk', x: 2, y: 8 }, { kind: 'item_typewriter', x: 2.4, y: 8.15, interact: { id: 'lo_typewriter', verb: 'use', steps: [['sfx', 'type'], ['sfx', 'type'], ['sfx', 'typeBell'], ['note', 'int.lo_typewriter']] } }, { kind: 'chair_back', x: 2.6, y: 9.1 },
    { kind: 'desk', x: 6.5, y: 8 }, { kind: 'item_folder', x: 6.9, y: 8.2 }, { kind: 'item_ashtray', x: 7.8, y: 8.2 }, { kind: 'chair_back', x: 7.1, y: 9.1 },
    { kind: 'machine', x: 11, y: 8.2, interact: { id: 'lo_press', verb: 'examine' } },
    { kind: 'lamp_floor', x: 15.8, y: 8.2 },
    { kind: 'sofa', x: 17.5, y: 9.2, tint: P.wood3, interact: { id: 'lo_sofa', verb: 'examine' } },
    { kind: 'plant', x: 22, y: 9.2 },
    // Agnes Whitlow's glass office
    { kind: 'desk', x: 18.6, y: 4 },
    { kind: 'item_lamp', x: 18.8, y: 4.15, light: { r: 36, color: '#f2c27a', intensity: 0.6 } },
    { kind: 'item_book', x: 19.7, y: 4.2, interact: { id: 'lo_whitlow', verb: 'read', steps: [['if', 'ev:e_whitlow_note', [['doc', 'e_whitlow_note']], [['sfx', 'page'], ['note', 'int.lo_whitlow'], ['give', 'e_whitlow_note'], ['effects', 'flag:ch7_office_known']]]] } },
    { kind: 'chair_back', x: 19.2, y: 5.1 },
    { kind: 'cabinet', x: 21.3, y: 3 },
  ],
  lights: [{ x: 4, y: 5.4, r: 72, color: '#dfe8e0', intensity: 0.6, flicker: 0.03 }, { x: 11.5, y: 7, r: 80, color: '#dfe8e0', intensity: 0.5 }],
  npcs: [{ id: 'owen', x: 2.6, y: 5, dir: 'up', dialogue: 'd_owen7', idle: 'work', cond: 'ch>=7' }],
  exits: [{ x: 10, y: 12, w: 4, h: 1, to: 'kettle_st', spawn: 'ledger' }],
  onEnter: [['if', 'ch=7', [router7]]],
  spawns: { street: [11.5, 10, 'up'] },
}

// ---------- hidden office in the burnt mill ----------
const circle: PP[] = Array.from({ length: 9 }, (_, i): PP => {
  const a = (i / 9) * Math.PI * 2
  const x = 8.5 + Math.cos(a) * 3.2, y = 6 + Math.sin(a) * 2.2
  return { kind: y > 6.3 ? 'chair_back' : 'chair', x: Math.round(x * 100) / 100, y: Math.round(y * 100) / 100 }
})
circle[0].interact = { id: 'mo_chair', verb: 'examine' }
export const millOffice: RoomDef = {
  id: 'mill_office', floor: 'wood', floor2: 'concrete', floor3: 'dirt', wall: 'brick', wallColor: '#2e2522',
  tiles: [W(18), W(18), W(18),
    '#::..............#', '#:..............:#', '#...............:#', '#................#', '#................#', '#::..............#', '#:::...........::#',
    '#######,,,########', 'xxxxxxx,,,xxxxxxxx'],
  dark: 0.88, tint: '#040406', ambience: 'wind', music: 'tension', dust: true,
  props: [
    { kind: 'window_broken', x: 2.5, y: 1.3, interact: { id: 'mo_window', verb: 'examine' } },
    { kind: 'logo_rings', x: 7.6, y: 1.5, tint: P.grey2, interact: { id: 'mo_logo', verb: 'examine' } },
    { kind: 'blackboard', x: 11.4, y: 1.4, interact: { id: 'mo_board', verb: 'examine' } },
    { kind: 'window_broken', x: 15, y: 1.3 },
    { kind: 'desk_small', x: 1.3, y: 3.4 },
    { kind: 'item_letter', x: 1.9, y: 3.6 },
    { kind: 'item_letter', x: 1.5, y: 3.55, interact: { id: 'mo_letters', verb: 'take', steps: [['if', 'ev:e_letters', [['note', 'int.mo_letters2']], [['sfx', 'paper'], ['note', 'int.mo_letters'], ['give', 'e_letters'], router7]]] } },
    { kind: 'filing', x: 15.3, y: 3, interact: { id: 'mo_filing', verb: 'open' } },
    { kind: 'chalk_ring', x: 7.6, y: 5.5 },
    ...circle,
    { kind: 'candles67', x: 7.9, y: 5.9, interact: { id: 'mo_circle', verb: 'examine', steps: [['if', 'ev:e_nine_chairs', [['note', 'int.mo_circle2']], [['note', 'int.mo_circle'], ['give', 'e_nine_chairs']]]] } },
    { kind: 'barrel', x: 1.3, y: 6 },
    { kind: 'burnt_beam', x: 1.2, y: 8.4, interact: { id: 'mo_beam', verb: 'examine' } },
    { kind: 'rubble', x: 13.8, y: 8.4, interact: { id: 'mo_rubble', verb: 'examine' } },
    { kind: 'crate', x: 15.4, y: 6.4 },
  ],
  lights: [{ x: 3.1, y: 2.9, r: 40, color: '#7393b0', intensity: 0.35 }, { x: 15.6, y: 2.9, r: 40, color: '#7393b0', intensity: 0.3 }],
  exits: [{ x: 7, y: 11, w: 3, h: 1, to: 'foundry_ln', spawn: 'mill' }],
  triggers: [{ id: 'enter', x: 6, y: 8, w: 5, h: 2, cond: 'ch>=7', steps: [['note', 'int.mo_enter']] }],
  onEnter: [['if', 'ch=7', [router7]]],
  spawns: { yard: [8, 9, 'up'] },
}

// ---------- hooks in chapter-1 rooms ----------
extendRoom('kettle_st', { spawns: { ledger: [14, 4, 'down'] } })

extendRoom('foundry_ln', {
  props: [
    { kind: 'door', x: 10.6, y: 2.25, id: 'fl_fenn', tint: P.grn2, interact: { id: 'fl_fenn', verb: 'enter', steps: [['if', 'ch>=7', [['sfx', 'door'], ['go', 'fenn_house', 'street']], [['note', 'int.fl_fenn_closed']]]] } },
  ],
  npcs: [{ id: 'nora', x: 6.4, y: 4.6, dir: 'left', dialogue: 'd_nora7', cond: ['ch=7', 'any(dec:nora=honest|dec:nora=promise)'] }],
  spawns: { fenn: [10.6, 4, 'down'] },
})

extendRoom('precinct', {
  triggers: [
    { id: 'ch7_end', x: 1, y: 3, w: 20, h: 8, cond: ['ch=7', 'ev:e_letters', 'any(ded:d_left_by_choice|ded:d_hale_took)'],
      steps: [['letterbox', true], ['face', 'brandt', 'down'], ['dialogue', 'd_ch7_end'], ['effects', 'flag:ch8_basement'], ['letterbox', false], ['sfx', 'drone'], ['card', 'ch7.end_card'], ['autosave'], ['chapterEnd', 7]] },
  ],
})

register({
  rooms: [fennHouse, ledgerOffice, millOffice],
  evidence: [
    { id: 'e_fenn_letter', category: 'document', chapter: 7, source: 'fenn_house', characters: ['fenn', 'hale'], locations: ['fenn_house'], importance: 'key', view: 'note', pages: 1 },
    { id: 'e_owen_photo', category: 'photo', chapter: 7, source: 'ledger_office', characters: ['owen', 'fenn'], locations: ['fenn_house', 'foundry_ln'], importance: 'key', view: 'photo', art: 'fenn_flash',
      hotspots: [{ id: 'hand', x: 32, y: 78, r: 9, effects: ['flag:lefty_noticed'] }, { id: 'date', x: 153, y: 6, r: 6 }, { id: 'door', x: 110, y: 40, r: 13 }] },
    { id: 'e_whitlow_note', category: 'archive', chapter: 7, source: 'ledger_office', characters: ['owen'], locations: ['ledger_office', 'mill_office'], importance: 'support', view: 'document', pages: 2 },
    { id: 'e_letters', category: 'physical', chapter: 7, source: 'mill_office', characters: ['vey', 'hale'], locations: ['mill_office'], importance: 'key', view: 'object', art: 'letters' },
    { id: 'e_nine_chairs', category: 'photo', chapter: 7, source: 'mill_office', characters: [], locations: ['mill_office'], importance: 'key', view: 'photo', art: 'nine_chairs',
      hotspots: [{ id: 'candles', x: 79, y: 63, r: 8 }, { id: 'chair', x: 132, y: 64, r: 10 }, { id: 'dust', x: 60, y: 104, r: 10 }] },
    { id: 'e_vey_last', category: 'personal', chapter: 7, source: 'foundry_ln', characters: ['nora', 'vey'], locations: ['foundry_ln', 'vey_apt'], importance: 'optional', view: 'note', pages: 1 },
  ],
  questions: [{ id: 'q_where', chapter: 7, required: true }, { id: 'q_who', chapter: 7, required: false }],
  deductions: [
    { id: 'd_left_by_choice', chapter: 7, question: 'q_where', links: [['e_fenn_letter', 'e_letters']], effects: ['obj:ch7_o5'] },
    { id: 'd_hale_took', chapter: 7, question: 'q_where', links: [['e_owen_photo', 'e_fenn_letter']] },
    { id: 'd_ring_bearer', chapter: 7, question: 'q_who', links: [['e_scar', 'e_chalk']] },
    { id: 'd_ring_lefty', chapter: 7, question: 'q_who', links: [['e_t_gus', 'e_photo']] },
  ],
  comparisons: [
    { a: 'e_whitlow_note', b: 'e_nine_chairs', key: 'c_whitlow_chairs', effects: [] },
    { a: 'e_vey_last', b: 'e_t_edith', key: 'c_vey_edith', effects: [] },
    { a: 'e_owen_photo', b: 'e_photo', key: 'c_two_backs', effects: [] },
  ],
  dialogues: [
    { id: 'd_owen7', start: [{ cond: '!seen:dlg.d_owen7.hello', node: 'hello' }, { cond: 'dec:owen=story', node: 'again_story' }, { cond: 'dec:owen=silent', node: 'again_silent' }, { node: 'again' }],
      asks: { e_owen_photo: 'a_photo', e_fenn_letter: 'a_letter', e_letters: 'a_letters', e_ledger2: 'a_ledger2', e_tape71: 'a_tape', e_photo: 'a_polaroid', e_t_portellis: 'a_portellis', e_whitlow_note: 'a_whitlow' }, askDefault: 'a_def',
      nodes: {
        hello: { who: ['owen', 'owen', 'hale', 'owen'], next: 'photo' },
        photo: { who: ['owen', 'owen'], effects: ['give:e_owen_photo'], steps: [router7], next: 'deal' },
        deal: { who: ['owen', 'owen'], choices: [
          { next: 'story', kind: 'say', effects: ['dec:owen=story'] },
          { next: 'silent', kind: 'say', effects: ['dec:owen=silent'] },
        ] },
        story: { who: ['hale', 'owen', 'owen'], next: 'menu' },
        silent: { who: ['owen', 'owen'], next: 'menu' },
        menu: { who: [], choices: [
          { next: 'whitlow', kind: 'ask' },
          { next: 'town', kind: 'ask' },
          { next: 'why', kind: 'ask', once: true },
          { next: null, kind: 'leave' },
        ] },
        whitlow: { who: ['owen', 'owen'], next: 'menu' },
        town: { who: ['owen'], steps: [
          ['if', 'dec:gus=report', [['say', 'owen', 'dlg.d_owen7.town_gus_r']], [['if', 'dec:gus=spare', [['say', 'owen', 'dlg.d_owen7.town_gus_s']]]]],
          ['if', 'dec:file=taken', [['say', 'owen', 'dlg.d_owen7.town_file_t']], [['if', 'dec:file=logged', [['say', 'owen', 'dlg.d_owen7.town_file_l']]]]],
          ['say', 'owen', 'dlg.d_owen7.town_end'],
        ], next: 'menu' },
        why: { who: ['hale', 'owen', 'owen'], next: 'menu' },
        again: { who: ['owen'], next: 'menu' },
        again_story: { who: ['owen'], next: 'menu' },
        again_silent: { who: ['owen'], next: 'menu' },
        a_photo: { who: ['owen', 'owen'] }, a_letter: { who: ['owen'] }, a_letters: { who: ['owen'] }, a_ledger2: { who: ['owen'] },
        a_tape: { who: ['owen'] }, a_polaroid: { who: ['owen'] }, a_portellis: { who: ['owen', 'owen'] }, a_whitlow: { who: ['owen'] }, a_def: { who: ['owen'] },
      } },
    { id: 'd_nora7', start: [{ cond: ['dec:nora=honest', '!seen:dlg.d_nora7.honest'], node: 'honest' }, { cond: 'dec:nora=honest', node: 'again_h' }, { cond: '!seen:dlg.d_nora7.cold', node: 'cold' }, { node: 'again_c' }],
      asks: { e_vey_last: 'a_last', e_vey_calendar: 'a_cal', e_twocups: 'a_cups' }, askDefault: 'a_def',
      nodes: {
        honest: { who: ['nora', 'hale', 'nora', 'nora', 'nora'], effects: ['give:e_vey_last', 'trust:nora+=1'] },
        cold: { who: ['nora', 'hale', 'nora'] },
        again_h: { who: ['nora'] },
        again_c: { who: ['nora'] },
        a_last: { who: ['nora'] }, a_cal: { who: ['nora'] }, a_cups: { who: ['nora'] }, a_def: { who: ['nora'] },
      } },
    { id: 'd_ch7_end', start: [{ node: 'light' }],
      nodes: {
        light: { who: ['brandt', 'hale', 'brandt', 'brandt'], steps: [
          ['if', 'dec:scar=told', [['say', 'brandt', 'dlg.d_ch7_end.scar_t']], [['if', 'dec:scar=hidden', [['say', 'brandt', 'dlg.d_ch7_end.scar_h']]]]],
          ['if', 'dec:owen=story', [['say', 'brandt', 'dlg.d_ch7_end.owen_s']]],
        ], next: 'key' },
        key: { who: ['brandt', 'hale', 'brandt'] },
      } },
  ],
  chapter: {
    n: 7, room: 'kettle_st', spawn: 'precinct',
    intro: [['card', 'ch7.card'], ['note', 'ch7.start'], router7],
    objectives: [
      { id: 'ch7_o1', doneWhen: 'ev:e_fenn_letter' },
      { id: 'ch7_o2', doneWhen: 'ev:e_owen_photo' },
      { id: 'ch7_o3', doneWhen: 'ev:e_letters' },
      { id: 'ch7_o4', doneWhen: 'any(ded:d_left_by_choice|ded:d_hale_took)' },
      { id: 'ch7_o5', doneWhen: 'flag:ch8_basement' },
    ],
  },
})
