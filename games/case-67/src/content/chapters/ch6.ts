// Chapter 6 — "The Absent Man": Port Ellis on the phone, Morrow's confession, St Brigid's and Edith Marr.
import '../../art/props_ch67'
import { P } from '../../art/palette'
import { extendRoom, register } from '../registry'
import type { PropPlacement as PP, RoomDef, Step } from '../types'

const W = (n: number) => '#'.repeat(n)

/** Points the objective at the next unfinished step of the chapter. */
const router6: Step = ['if', '!ev:e_t_portellis', [['objective', 'ch6_o1']],
  [['if', '!ded:d_no_transfer', [['objective', 'ch6_o2']],
    [['if', '!flag:morrow_confessed', [['objective', 'ch6_o3']],
      [['if', '!ev:e_t_edith', [['objective', 'ch6_o4']], [['objective', 'ch6_o5']]]]]]]]]

// ---------- St Brigid's yard ----------
const yardProps: PP[] = [
  { kind: 'window_lit', x: 2.5, y: 2.15 }, { kind: 'window_dark', x: 5.5, y: 2.15 },
  { kind: 'window_lit', x: 14, y: 2.15, interact: { id: 'sy_window', verb: 'examine' } },
  { kind: 'window_dark', x: 17, y: 2.15 }, { kind: 'window_lit', x: 20.5, y: 2.15 },
  { kind: 'crucifix', x: 10.75, y: 1.35 },
  { kind: 'door', x: 10.5, y: 2.25, tint: P.wood1, interact: { id: 'sy_door', verb: 'enter', steps: [['sfx', 'door'], ['go', 'st_brigid', 'yard']] } },
  { kind: 'plaque67', x: 12.1, y: 2.55, interact: { id: 'sy_plaque', verb: 'read' } },
  { kind: 'mailbox', x: 12.8, y: 4.3, interact: { id: 'sy_mailbox', verb: 'examine' } },
  { kind: 'trashcan', x: 7.4, y: 4.3 },
  { kind: 'streetlamp', x: 8.6, y: 4.8 }, { kind: 'streetlamp', x: 18.6, y: 10.3 },
  { kind: 'tree_bare', x: 1.5, y: 7 }, { kind: 'tree_bare', x: 6.8, y: 10.6, interact: { id: 'sy_tree', verb: 'examine' } },
  { kind: 'tree_bare', x: 16.5, y: 6 }, { kind: 'tree_bare', x: 22, y: 6.3 },
  { kind: 'swing', x: 3.2, y: 8.4, interact: { id: 'sy_swing', verb: 'examine', steps: [['sfx', 'clank'], ['note', 'int.sy_swing']] } },
  { kind: 'bench', x: 13, y: 6.2, interact: { id: 'sy_bench', verb: 'examine' } },
  { kind: 'item_doll', x: 14.6, y: 6.25, interact: { id: 'sy_doll', verb: 'examine' } },
  { kind: 'puddle', x: 10.2, y: 7, interact: { id: 'sy_puddle', verb: 'examine' } }, { kind: 'puddle', x: 16.5, y: 9.2 }, { kind: 'puddle', x: 4.5, y: 10.6 },
  { kind: 'bus_stop', x: 22.2, y: 10, interact: { id: 'sy_bus', verb: 'use', steps: [['sfx', 'car'], ['card', 'int.sy_bus_ride'], ['go', 'kettle_st', 'bus']] } },
  ...Array.from({ length: 18 }, (_, i): PP => ({ kind: 'fence', x: i, y: 11.6 })),
]
export const stBrigidYard: RoomDef = {
  id: 'st_brigid_yard', floor: 'grass', floor2: 'gravel', wall: 'stone', wallColor: '#4a4640', outdoor: true,
  tiles: [W(24), W(24), W(24), W(24), ','.repeat(24),
    '..........,,............', '..........,,............', '..........,,............',
    '..........,,,,,,,,,,,,,,', '..........,,,,,,,,,,,,,,', '.'.repeat(24), '.'.repeat(24), W(24)],
  dark: 0.84, tint: '#04070c', weather: 'rain', ambience: 'rain_street', music: 'melancholy',
  props: yardProps,
  lights: [{ x: 11, y: 3.7, r: 44, color: '#f2c27a', intensity: 0.7, flicker: 0.03 }, { x: 4.4, y: 7.6, r: 54, color: '#7393b0', intensity: 0.4 }, { x: 14.2, y: 5.6, r: 36, color: '#f2c27a', intensity: 0.3 }],
  triggers: [{ id: 'arrive', x: 18, y: 7, w: 6, h: 5, cond: 'ch=6', steps: [['note', 'int.sy_arrive']] }],
  onEnter: [['if', 'ch=6', [router6]]],
  spawns: { bus: [21, 9, 'left'], yard: [10.5, 4, 'down'] },
}

// ---------- St Brigid's: day room, old dormitory, chapel corner ----------
export const stBrigid: RoomDef = {
  id: 'st_brigid', floor: 'wood', floor2: 'tile', wall: 'wallpaper', wallColor: '#4b4436',
  tiles: [W(26), W(26), W(26),
    '#.................#,,,,,,#', '#.................#,,,,,,#', '#.................#,,,,,,#',
    '#.................,,,,,,,#', '#.................,,,,,,,#',
    '#........................#', '#........................#', '#........................#',
    '###########,,,############', 'xxxxxxxxxxx,,,xxxxxxxxxxxx'],
  dark: 0.72, tint: '#07060a', ambience: 'room_rain', music: 'melancholy', dust: true,
  props: [
    { kind: 'window', x: 1.5, y: 1.3, interact: { id: 'br_window', verb: 'examine' } }, { kind: 'window', x: 6, y: 1.3 },
    { kind: 'portrait_frame', x: 9.2, y: 1.6, interact: { id: 'br_photos', verb: 'examine' } }, { kind: 'portrait_frame', x: 10.2, y: 1.5 },
    { kind: 'painting', x: 11.4, y: 1.45, tint: P.grey2, interact: { id: 'br_group', verb: 'examine', steps: [['if', 'ev:e_orphan_photo', [['doc', 'e_orphan_photo']], [['note', 'int.br_group'], ['say', 'edith', 'int.br_group_edith'], ['give', 'e_orphan_photo']]]] } },
    { kind: 'portrait_frame', x: 13.1, y: 1.6 },
    { kind: 'clock', x: 15, y: 1.45, interact: { id: 'br_clock', verb: 'examine' } },
    { kind: 'calendar', x: 16.6, y: 1.5, interact: { id: 'br_calendar', verb: 'read' } },
    { kind: 'crucifix', x: 21.6, y: 1.5, interact: { id: 'br_crucifix', verb: 'examine' } },
    { kind: 'window_dark', x: 23.2, y: 1.3 },
    { kind: 'hospital_bed', x: 1.2, y: 3.2, interact: { id: 'br_beds', verb: 'examine' } }, { kind: 'hospital_bed', x: 2.7, y: 3.2 },
    { kind: 'bookshelf', x: 4.4, y: 3, interact: { id: 'br_books', verb: 'examine' } },
    { kind: 'radiator', x: 6.4, y: 3 },
    { kind: 'piano', x: 8.5, y: 3.2, interact: { id: 'br_piano', verb: 'use', steps: [['sfx', 'note'], ['note', 'int.br_piano']] } },
    { kind: 'cabinet', x: 13, y: 3, interact: { id: 'br_cabinet', verb: 'open', steps: [['if', 'ev:e_work_book', [['doc', 'e_work_book']], [['sfx', 'paper'], ['note', 'int.br_cabinet'], ['give', 'e_work_book']]]] } },
    { kind: 'tv', x: 15.2, y: 3.4, interact: { id: 'br_tv', verb: 'examine' } },
    { kind: 'rug', x: 5.4, y: 6, tint: P.red1 },
    { kind: 'armchair', x: 4.7, y: 6.6, tint: P.grn3 },
    { kind: 'table_round', x: 6.6, y: 6.8 },
    { kind: 'item_cups', x: 6.85, y: 7.0, interact: { id: 'br_tea', verb: 'examine' } },
    { kind: 'lamp_floor', x: 10.2, y: 6.1 },
    { kind: 'sofa', x: 1.3, y: 9.3, tint: P.blu3, interact: { id: 'br_sofa', verb: 'examine' } },
    { kind: 'trolley', x: 14, y: 7, interact: { id: 'br_trolley', verb: 'examine' } },
    { kind: 'coatrack', x: 9.9, y: 9.6 },
    { kind: 'lamp_floor', x: 16.8, y: 8.3 },
    { kind: 'boxes', x: 21.5, y: 9.3, interact: { id: 'br_toys', verb: 'open' } },
    { kind: 'plant', x: 24, y: 9.2 },
    // chapel corner
    { kind: 'candle_stand67', x: 19.4, y: 3.4 },
    { kind: 'table', x: 20.6, y: 3.3, tint: P.wood2 },
    { kind: 'item_book', x: 21.1, y: 3.5, interact: { id: 'br_prayer', verb: 'read' } },
    { kind: 'item_flowers', x: 22.1, y: 3.45 },
    { kind: 'candle_stand67', x: 23.4, y: 3.4, interact: { id: 'br_candles', verb: 'use', steps: [['sfx', 'lighter'], ['note', 'int.br_candles']] } },
    { kind: 'chair_row', x: 19.4, y: 5.4, interact: { id: 'br_pews', verb: 'examine' } }, { kind: 'chair_row', x: 19.4, y: 6.9 },
  ],
  lights: [
    { x: 2, y: 2.7, r: 40, color: '#7393b0', intensity: 0.35 }, { x: 6.5, y: 2.7, r: 40, color: '#7393b0', intensity: 0.35 },
    { x: 7, y: 6.6, r: 64, color: '#f2c27a', intensity: 0.55 },
  ],
  npcs: [{ id: 'edith', x: 8.3, y: 6.6, dir: 'left', dialogue: 'd_edith', idle: 'sit', cond: 'ch>=6' }],
  exits: [{ x: 11, y: 12, w: 3, h: 1, to: 'st_brigid_yard', spawn: 'yard' }],
  triggers: [{ id: 'enter', x: 10, y: 8, w: 5, h: 3, cond: 'ch=6', steps: [['note', 'int.br_enter']] }],
  spawns: { yard: [12, 10, 'up'] },
}

// ---------- hooks in chapter-1 rooms ----------
extendRoom('kettle_st', { spawns: { bus: [25, 9.6, 'up'] } })

extendRoom('precinct', {
  props: [
    { kind: 'nameplate67', x: 2.05, y: 4.0, cond: 'ch>=6', interact: { id: 'pr_nameplate', verb: 'examine', steps: [['if', 'ev:e_nameplate', [['note', 'int.pr_nameplate2']], [['note', 'int.pr_nameplate'], ['give', 'e_nameplate']]]] } },
    { kind: 'item_phone', x: 3.45, y: 3.75, cond: 'ch>=6', interact: { id: 'pr_portellis', verb: 'call', steps: [['if', 'ev:e_t_portellis', [['note', 'int.pr_portellis2']], [['sfx', 'phonePick'], ['dialogue', 'd_portellis'], ['give', 'e_t_portellis'], router6]]] } },
  ],
  triggers: [
    { id: 'ch6_after_morrow', x: 1, y: 3, w: 20, h: 8, cond: ['ch=6', 'flag:morrow_confessed', '!ded:d_no_transfer'], steps: [['note', 'int.pr6_morrow_board'], router6] },
    { id: 'ch6_brigid', x: 1, y: 3, w: 20, h: 8, cond: ['ch=6', 'flag:morrow_confessed', 'ded:d_no_transfer', '!ev:e_t_edith'], steps: [['note', 'int.pr6_brigid'], router6] },
    { id: 'ch6_end', x: 1, y: 3, w: 20, h: 8, cond: ['ch=6', 'ev:e_t_edith', 'ded:d_no_transfer', 'flag:morrow_confessed'],
      steps: [['letterbox', true], ['sfx', 'phoneRing'], ['wait', 500], ['face', 'brandt', 'down'], ['dialogue', 'd_ch6_end'], ['letterbox', false], ['music', 'melancholy'], ['card', 'ch6.end_card'], ['autosave'], ['chapterEnd', 6]] },
  ],
})

register({
  rooms: [stBrigidYard, stBrigid],
  evidence: [
    { id: 'e_t_morrow', category: 'testimony', chapter: 6, source: 'morrow_office', characters: ['morrow'], locations: ['morrow_office', 'precinct'], importance: 'key', view: 'testimony' },
    { id: 'e_t_portellis', category: 'testimony', chapter: 6, source: 'precinct', characters: ['clerk'], locations: ['precinct'], importance: 'key', view: 'testimony' },
    { id: 'e_nameplate', category: 'physical', chapter: 6, source: 'precinct', characters: ['hale'], locations: ['precinct'], importance: 'optional', view: 'object', art: 'nameplate_dh' },
    { id: 'e_t_edith', category: 'testimony', chapter: 6, source: 'st_brigid', characters: ['edith'], locations: ['st_brigid'], importance: 'key', view: 'testimony' },
    { id: 'e_orphan_photo', category: 'photo', chapter: 6, source: 'st_brigid', characters: ['edith', 'hale'], locations: ['st_brigid'], importance: 'key', view: 'photo', art: 'orphan_group',
      hotspots: [{ id: 'scratched', x: 134, y: 64, r: 8 }, { id: 'sling', x: 142, y: 78, r: 7 }, { id: 'caption', x: 120, y: 108, r: 12 }] },
    { id: 'e_work_book', category: 'archive', chapter: 6, source: 'st_brigid', characters: ['edith'], locations: ['st_brigid'], importance: 'support', view: 'document', pages: 2 },
  ],
  questions: [{ id: 'q_exist', chapter: 6, required: true }, { id: 'q_children', chapter: 6, required: false }],
  deductions: [
    { id: 'd_no_transfer', chapter: 6, question: 'q_exist', links: [['e_t_portellis', 'e_transfer']], effects: ['obj:ch6_o3'] },
    { id: 'd_one_or_two', chapter: 6, question: 'q_exist', links: [['e_t_edith', 'e_orphan_photo']] },
    { id: 'd_came_back', chapter: 6, question: 'q_exist', links: [['e_t_morrow', 'e_personnel71']] },
    { id: 'd_sent_out', chapter: 6, question: 'q_children', links: [['e_work_book', 'e_shift_log']] },
  ],
  comparisons: [
    { a: 'e_t_edith', b: 'e_burn_card', key: 'c_edith_card', effects: [] },
    { a: 'e_orphan_photo', b: 'e_orphan_record', key: 'c_photo_record', effects: [] },
    { a: 'e_nameplate', b: 'e_register', key: 'c_nameplate', effects: [] },
  ],
  dialogues: [
    { id: 'd_portellis', start: [{ node: 'call' }],
      nodes: {
        call: { who: ['hale', 'clerk', 'hale', 'clerk', 'clerk', 'hale', 'clerk'], next: 'menu' },
        menu: { who: [], choices: [{ next: 'who', kind: 'ask', once: true }, { next: 'bye', kind: 'leave' }] },
        who: { who: ['clerk', 'clerk'], next: 'menu' },
        bye: { who: ['hale', 'clerk'] },
      } },
    { id: 'd_edith', start: [{ cond: '!seen:dlg.d_edith.hello', node: 'hello' }, { node: 'again' }],
      asks: { e_orphan_photo: 'a_photo', e_scar: 'a_scar', e_burn_card: 'a_card', e_orphan_record: 'a_record', e_death_cert: 'a_cert', e_transfer: 'a_transfer', e_photo: 'a_polaroid', e_work_book: 'a_book' }, askDefault: 'a_def',
      nodes: {
        hello: { who: ['edith', 'hale', 'edith', 'edith'], next: 'menu' },
        menu: { who: [], choices: [
          { next: 'boys', kind: 'ask', once: true, effects: ['give:e_t_edith'] },
          { next: 'october', kind: 'ask' },
          { next: 'fire', kind: 'ask' },
          { next: 'mill', kind: 'ask', cond: 'ev:e_work_book' },
          { next: 'shoulder', kind: 'say', once: true, cond: 'seen:dlg.d_edith.boys' },
          { next: null, kind: 'leave' },
        ] },
        boys: { who: ['edith', 'edith', 'hale', 'edith', 'edith'], steps: [router6], next: 'menu' },
        october: { who: ['edith', 'edith', 'hale', 'edith'], next: 'menu' },
        fire: { who: ['edith', 'edith', 'edith'], next: 'menu' },
        mill: { who: ['edith', 'hale', 'edith'], next: 'menu' },
        shoulder: { who: ['edith'], choices: [
          { next: 'show', kind: 'say', effects: ['flag:edith_saw_scar', 'trust:edith+=1'] },
          { next: 'noshow', kind: 'say' },
        ] },
        show: { who: ['edith', 'edith', 'hale', 'edith'], next: 'menu' },
        noshow: { who: ['edith'], next: 'menu' },
        again: { who: ['edith'], next: 'menu' },
        a_photo: { who: ['edith', 'edith', 'edith'] }, a_scar: { who: ['edith'] }, a_card: { who: ['edith', 'edith'] },
        a_record: { who: ['edith'] }, a_cert: { who: ['edith'] }, a_transfer: { who: ['edith'] }, a_polaroid: { who: ['edith'] },
        a_book: { who: ['edith'] }, a_def: { who: ['edith'] },
      } },
    { id: 'd_ch6_end', start: [{ node: 'call' }], nodes: { call: { who: ['brandt', 'brandt', 'hale', 'brandt', 'hale'] } } },
  ],
  chapter: {
    n: 6, room: 'precinct', spawn: 'street',
    intro: [['card', 'ch6.card'], ['note', 'ch6.start'], ['dialogue', 'd_brandt'], router6],
    objectives: [
      { id: 'ch6_o1', doneWhen: 'ev:e_t_portellis' },
      { id: 'ch6_o2', doneWhen: 'ded:d_no_transfer' },
      { id: 'ch6_o3', doneWhen: 'flag:morrow_confessed' },
      { id: 'ch6_o4', doneWhen: 'ev:e_t_edith' },
      { id: 'ch6_o5', doneWhen: 'ch>=7' },
    ],
  },
})
