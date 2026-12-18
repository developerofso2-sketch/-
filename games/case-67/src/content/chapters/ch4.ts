// Chapter 4 — "The Archive": the city archive on Kettle Street (reading room, stacks, flooded basement), Iris Calloway,
// the 1958 report and the 1971 tape.
import '../../art/props_ch45'
import { P } from '../../art/palette'
import { extendRoom, register } from '../registry'
import type { PropPlacement as PP, RoomDef, Step } from '../types'

const W = (n: number) => '#'.repeat(n)
const row = (l: string, fill: string, n: number, r = l) => l + fill.repeat(n - 2) + r

// Kettle Street: the archive door (ks_archive, ch1) needs a spawn to come back to.
extendRoom('kettle_st', { spawns: { archive: [21, 4, 'down'] } })

/** All three basement finds collected → next objective. */
const basementDone: Step = ['if', ['ev:e_personnel71', 'ev:e_orphan_record', 'ev:e_tape71'], [['objective', 'ch4_o4']]]

// ---------------------------------------------------------------- reading room
const hallRow = '#' + '.'.repeat(9) + ',,,,' + '.'.repeat(9) + '#'
export const archiveHall: RoomDef = {
  id: 'archive_hall', floor: 'wood', floor2: 'carpet', wall: 'panel', wallColor: '#3a3226',
  tiles: [W(24), W(24), W(24), ...Array(8).fill(hallRow), '##########,,,,##########', 'xxxxxxxxxx,,,,xxxxxxxxxx'],
  dark: 0.72, tint: '#07060a', ambience: 'archive', music: 'investigation', dust: true,
  props: [
    // wall
    { kind: 'window', x: 1.6, y: 1.3, interact: { id: 'ah_window', verb: 'examine' } },
    { kind: 'window', x: 4.4, y: 1.3 },
    { kind: 'clock', x: 7.2, y: 1.45, interact: { id: 'ah_clock', verb: 'examine' } },
    { kind: 'portrait_frame', x: 10.5, y: 1.5, interact: { id: 'ah_founder', verb: 'examine' } },
    { kind: 'calendar', x: 12.4, y: 1.5 },
    { kind: 'poster', x: 18.2, y: 1.5, tint: P.grn3, interact: { id: 'ah_rules', verb: 'read' } },
    { kind: 'door_glass', x: 20.5, y: 1.25, interact: { id: 'ah_stacks', verb: 'enter', steps: [['sfx', 'door'], ['go', 'archive_stacks', 'hall']] } },
    { kind: 'calendar', x: 22.3, y: 1.5, interact: { id: 'ah_calendar', verb: 'read' } },
    // left: radiator, card catalogue island
    { kind: 'radiator', x: 2.2, y: 3.05 },
    { kind: 'card_catalogue', x: 1.3, y: 5.2, interact: { id: 'ah_catalogue', verb: 'read', steps: [['sfx', 'click'], ['choose', 'int.ah_cat_q',
      ['int.ah_cat_fire', [['sfx', 'paper'], ['note', 'int.ah_cat_fire_r']]],
      ['int.ah_cat_hale', [['sfx', 'paper'], ['note', 'int.ah_cat_hale_r']]],
      ['int.ah_cat_67', [['sfx', 'paper'], ['note', 'int.ah_cat_67_r']]],
      ['int.ah_cat_one', [['sfx', 'paper'], ['note', 'int.ah_cat_one_r'], ['effects', 'egg:case1']]],
      ['int.ah_cat_close', []]]] } },
    { kind: 'card_catalogue', x: 3.3, y: 5.2, interact: { id: 'ah_catalogue2', verb: 'examine' } },
    // Iris's desk
    { kind: 'bookshelf', x: 14.2, y: 3 }, { kind: 'bookshelf', x: 15.8, y: 3, interact: { id: 'ah_shelf', verb: 'examine' } },
    { kind: 'filing', x: 13, y: 3.1 },
    { kind: 'counter', x: 9.5, y: 5, tint: P.wood2 },
    { kind: 'item_lamp', x: 9.7, y: 5.1, light: { r: 40, color: '#f2c27a', intensity: 0.8 } },
    { kind: 'item_paper', x: 10.7, y: 5.2 },
    { kind: 'item_book', x: 11.6, y: 5.15, interact: { id: 'ah_journal', verb: 'read', steps: [['if', 'ev:e_signout', [['doc', 'e_signout']], [['note', 'int.ah_journal']]]] } },
    { kind: 'item_cups', x: 12.2, y: 5.25, interact: { id: 'ah_cup', verb: 'examine' } },
    // reading tables
    { kind: 'rug', x: 2.2, y: 7.3, tint: P.grn2 },
    { kind: 'chair', x: 3.1, y: 7.35 }, { kind: 'chair', x: 4.2, y: 7.35 },
    { kind: 'table', x: 3, y: 8 },
    { kind: 'item_book', x: 3.2, y: 8.15, interact: { id: 'ah_readbook', verb: 'read' } },
    { kind: 'item_lamp', x: 4.4, y: 8.05, light: { r: 34, color: '#f2c27a', intensity: 0.7 } },
    { kind: 'chair_back', x: 3.35, y: 8.95 }, { kind: 'chair_back', x: 4.25, y: 8.95 },
    { kind: 'rug', x: 15.2, y: 7.3, tint: P.grn2 },
    { kind: 'chair', x: 16.1, y: 7.35 },
    { kind: 'table', x: 16, y: 8 },
    { kind: 'item_tapedeck', x: 16.2, y: 8.1, interact: { id: 'ah_deck', verb: 'use', steps: [['if', 'ev:e_tape71',
      [['if', ['ded:d_coverup', 'ded:d_signatories'],
        [['letterbox', true], ['sfx', 'cassette'], ['note', 'int.ah_deck_play'], ['doc', 'e_tape71'], ['effects', 'flag:ch4_tape'], ['wait', 500], ['sfx', 'click'], ['note', 'ch4.after1'], ['note', 'ch4.after2'], ['letterbox', false], ['card', 'ch4.end_card'], ['chapterEnd', 4]],
        [['if', '!ded:d_coverup', [['note', 'int.ah_deck_wait1']], [['note', 'int.ah_deck_wait2']]]]]],
      [['note', 'int.ah_deck']]]] } },
    { kind: 'item_lamp', x: 17.5, y: 8.05, light: { r: 34, color: '#f2c27a', intensity: 0.7 } },
    { kind: 'chair_back', x: 16.4, y: 8.95 },
    // the rest
    { kind: 'coatrack', x: 21.8, y: 8.8, interact: { id: 'ah_coatrack', verb: 'examine' } },
    { kind: 'plant', x: 22.2, y: 4.4 }, { kind: 'plant', x: 7.4, y: 9.6 },
    { kind: 'chair_row', x: 18.6, y: 10.2 },
    { kind: 'item_paper', x: 19.4, y: 10.25, interact: { id: 'ah_leaflet', verb: 'read' } },
  ],
  lights: [
    { x: 11, y: 5.8, r: 76, color: '#f2c27a', intensity: 0.5 },
    { x: 3, y: 2.9, r: 40, color: '#7393b0', intensity: 0.35 },
    { x: 11.5, y: 9.5, r: 60, color: '#e8d6a8', intensity: 0.3, flicker: 0.03 },
  ],
  npcs: [{ id: 'iris', x: 10.6, y: 3.7, dir: 'down', idle: 'work', dialogue: 'd_iris' }],
  exits: [{ x: 10, y: 12, w: 4, h: 1, to: 'kettle_st', spawn: 'archive' }],
  triggers: [{ id: 'enter', x: 9, y: 7, w: 6, h: 4, cond: 'ch=4', steps: [['note', 'int.ah_enter']] }],
  onEnter: [['if', ['ded:d_coverup', 'ded:d_signatories', 'ev:e_tape71', '!flag:ch4_tape'], [['objective', 'ch4_o5']]]],
  spawns: { street: [11.5, 9.6, 'up'], stacks: [21, 3.3, 'down'] },
}

// ---------------------------------------------------------------- stacks
const shelfRow = (y: number, xs: number[], ids: Record<number, PP['interact']> = {}): PP[] =>
  xs.map((x) => ({ kind: 'shelf_archive', x, y, interact: ids[x] }))
export const archiveStacks: RoomDef = {
  id: 'archive_stacks', floor: 'linoleum', floor2: 'concrete', wall: 'concrete', wallColor: '#3b3a36',
  tiles: [W(28), W(28), W(28), ...Array(9).fill(row('#', '.', 28)), '##,,,#######################', 'xx,,,xxxxxxxxxxxxxxxxxxxxxxx'].map((r) => r.slice(0, 28)),
  dark: 0.8, tint: '#05060a', ambience: 'archive', music: 'melancholy', dust: true,
  props: [
    { kind: 'poster', x: 2.6, y: 1.5, tint: P.red2, interact: { id: 'as_nosmoke', verb: 'read' } },
    { kind: 'sign', x: 12.5, y: 1.4, tint: P.grey2 },
    { kind: 'clock', x: 20, y: 1.45 },
    { kind: 'window_dark', x: 23.4, y: 1.3 },
    // sorting desk by the door
    { kind: 'desk_small', x: 1.4, y: 4 },
    { kind: 'item_lamp', x: 1.6, y: 4.05, light: { r: 34, color: '#f2c27a', intensity: 0.7, flicker: 0.04 } },
    { kind: 'item_folder', x: 2.3, y: 4.15, interact: { id: 'as_sorting', verb: 'read' } },
    { kind: 'boxes', x: 1.3, y: 7.2, interact: { id: 'as_boxes', verb: 'examine' } }, { kind: 'crate', x: 2.6, y: 7.7 },
    // row 1
    ...shelfRow(4.6, [6, 8, 10, 12], {
      6: { id: 'as_births', verb: 'examine' },
      10: { id: 'as_mill', verb: 'examine' },
    }),
    ...shelfRow(4.6, [16, 18, 20, 22], {
      18: { id: 'as_police', verb: 'examine' },
    }),
    { kind: 'ladder', x: 22.8, y: 4.7, interact: { id: 'as_ladder', verb: 'use', steps: [['if', 'ev:e_fire_report', [['note', 'int.as_ladder2']], [['sfx', 'clank'], ['note', 'int.as_ladder'], ['sfx', 'paper'], ['give', 'e_fire_report'], ['objective', 'ch4_o3']]]] } },
    // row 2
    ...shelfRow(7.9, [6, 8, 10, 12], {
      8: { id: 'as_pell', verb: 'open', steps: [['if', 'ev:e_pell_memo', [['note', 'int.as_pell2']], [['sfx', 'paper'], ['note', 'int.as_pell'], ['give', 'e_pell_memo']]]] },
      12: { id: 'as_press', verb: 'examine' },
    }),
    ...shelfRow(7.9, [16, 18, 20], {
      20: { id: 'as_gap', verb: 'examine' },
    }),
    // reading nook with the bound newspapers, stairs to the basement
    { kind: 'table', x: 24.6, y: 7.9 },
    { kind: 'item_book', x: 24.9, y: 8.05, interact: { id: 'as_binder', verb: 'read', steps: [['if', 'ev:e_ledger58', [['doc', 'e_ledger58']], [['sfx', 'page'], ['note', 'int.as_binder'], ['give', 'e_ledger58']]]] } },
    { kind: 'chair_back', x: 25.2, y: 8.9 },
    { kind: 'paper_scatter', x: 14.2, y: 6.4, interact: { id: 'as_scatter', verb: 'examine' } },
    { kind: 'stairs_down', x: 25.4, y: 10.6, interact: { id: 'as_stairs', verb: 'enter', steps: [['if', 'seen:dlg.d_iris.basement', [['sfx', 'doorMetal'], ['go', 'archive_basement', 'stairs']], [['note', 'int.as_stairs_locked']]]] } },
    { kind: 'item_tools', x: 8.4, y: 10.6 },
  ],
  lights: [
    { x: 3, y: 5, r: 46, color: '#e8d6a8', intensity: 0.45 },
    { x: 15, y: 6.8, r: 62, color: '#e8d6a8', intensity: 0.55, flicker: 0.06 },
    { x: 25.4, y: 8.4, r: 50, color: '#e8d6a8', intensity: 0.45 },
    { x: 9, y: 10.3, r: 46, color: '#e8d6a8', intensity: 0.3, flicker: 0.12 },
  ],
  exits: [{ x: 2, y: 13, w: 3, h: 1, to: 'archive_hall', spawn: 'stacks' }],
  triggers: [{ id: 'enter', x: 1, y: 8, w: 6, h: 4, steps: [['note', 'int.as_enter']] }],
  spawns: { hall: [3, 10.6, 'up'], basement: [23.8, 10.4, 'left'] },
}

// ---------------------------------------------------------------- basement
const bas = (y: number) => {
  // flooded bottom-right corner: '~' is water (not walkable), ':' wet concrete
  const water: Record<number, [number, number]> = { 8: [24, 29], 9: [22, 29], 10: [21, 29], 11: [20, 29], 12: [20, 29] }
  const wet: Record<number, [number, number]> = { 7: [22, 29], 8: [20, 24], 9: [19, 22], 10: [18, 21], 11: [17, 20], 12: [17, 20] }
  let s = '#'
  for (let x = 1; x < 29; x++) {
    const w = water[y], d = wet[y]
    s += w && x >= w[0] && x < w[1] ? '~' : d && x >= d[0] && x < d[1] ? ':' : '.'
  }
  return s + '#'
}
export const archiveBasement: RoomDef = {
  id: 'archive_basement', floor: 'concrete', floor3: 'concrete', wall: 'stone', wallColor: '#2c2a28', flashlight: true,
  tiles: [W(30), W(30), W(30), ...[3, 4, 5, 6, 7, 8, 9, 10, 11, 12].map(bas), W(30)],
  dark: 0.93, tint: '#020306', ambience: 'basement', music: 'tension', dust: true,
  props: [
    { kind: 'door_metal', x: 2, y: 1.25, interact: { id: 'ab_up', verb: 'open', steps: [['sfx', 'doorMetal'], ['go', 'archive_stacks', 'basement']] } },
    { kind: 'item_lantern', x: 3.5, y: 2.9, interact: { id: 'ab_lantern', verb: 'examine' } },
    { kind: 'pipes', x: 5, y: 1.2 }, { kind: 'pipes', x: 19, y: 1.2 },
    { kind: 'window_broken', x: 14.6, y: 1.3, interact: { id: 'ab_grate', verb: 'examine' } },
    // left: old shelves, boiler
    { kind: 'shelf_archive', x: 5, y: 3.2 }, { kind: 'shelf_archive', x: 7.2, y: 3.2, interact: { id: 'ab_shelf', verb: 'examine' } },
    { kind: 'boiler', x: 1.4, y: 8.4, interact: { id: 'ab_boiler', verb: 'examine' } },
    { kind: 'boxes', x: 5, y: 7 }, { kind: 'boxes', x: 6.2, y: 7.6 }, { kind: 'crate', x: 5.4, y: 10.2 },
    // police personnel cabinets
    { kind: 'filing', x: 11, y: 3.3 }, { kind: 'filing', x: 12, y: 3.3, interact: { id: 'ab_personnel', verb: 'open', steps: [['if', 'ev:e_personnel71', [['doc', 'e_personnel71']], [['sfx', 'click'], ['note', 'int.ab_personnel'], ['give', 'e_personnel71'], basementDone]]] } },
    { kind: 'filing', x: 13, y: 3.3 },
    // the watchman's desk: two cups again
    { kind: 'desk_small', x: 9.4, y: 7.2 },
    { kind: 'item_cups', x: 9.6, y: 7.35, interact: { id: 'ab_cups', verb: 'examine' } },
    { kind: 'chair', x: 9.9, y: 6.6 }, { kind: 'chair_back', x: 9.9, y: 8.1 },
    { kind: 'chalk_ring', x: 11.8, y: 9.4, interact: { id: 'ab_chalk', verb: 'examine' } },
    // St Brigid's boxes near the water
    { kind: 'shelf_archive', x: 16, y: 3.2 }, { kind: 'boxes', x: 18.6, y: 3.6 },
    { kind: 'crate', x: 16.4, y: 6.4, interact: { id: 'ab_brigid', verb: 'open', steps: [['if', 'ev:e_orphan_record', [['doc', 'e_orphan_record']], [['sfx', 'paper'], ['note', 'int.ab_brigid'], ['give', 'e_orphan_record'], basementDone]]] } },
    { kind: 'boxes', x: 17.6, y: 6.6 },
    // the 67/1971 box on the last dry shelf
    { kind: 'shelf_archive', x: 23, y: 3.2 }, { kind: 'shelf_archive', x: 25.2, y: 3.2 },
    { kind: 'boxes', x: 25.6, y: 5.4, interact: { id: 'ab_box67', verb: 'open', steps: [['if', 'ev:e_tape71', [['note', 'int.ab_box67_2']],
      [['sfx', 'paper'], ['note', 'int.ab_box67'], ['give', 'e_tape71'],
        ['choose', 'int.ab_file_q',
          ['int.ab_file_log', [['effects', 'dec:file=logged'], ['note', 'int.ab_file_log_r']]],
          ['int.ab_file_take', [['effects', 'dec:file=taken'], ['sfx', 'paper'], ['note', 'int.ab_file_take_r']]]],
        basementDone]]] } },
    // the flooded corner
    { kind: 'crate', x: 23.2, y: 10.3 }, { kind: 'boxes', x: 26, y: 9.4 },
    { kind: 'paper_scatter', x: 18.2, y: 10.6 },
    { kind: 'item_duck', x: 20.2, y: 9.6, interact: { id: 'ab_duck', verb: 'examine', steps: [['note', 'int.ab_duck'], ['choose', 'int.ab_duck_q',
      ['int.ab_duck_yes', [['note', 'int.ab_duck_1'], ['note', 'int.ab_duck_2'], ['note', 'int.ab_duck_3'], ['if', 'ev:e_tape71', [['note', 'int.ab_duck_4b']], [['note', 'int.ab_duck_4']]], ['sfx', 'drip'], ['note', 'int.ab_duck_5'], ['effects', 'egg:duck']]],
      ['int.ab_duck_no', [['note', 'int.ab_duck_no_r']]]]] } },
    { kind: 'item_paper', x: 19.2, y: 8.9, interact: { id: 'ab_wetpage', verb: 'read' } },
    { kind: 'puddle', x: 8, y: 11 }, { kind: 'puddle', x: 13.5, y: 11.6 },
  ],
  lights: [
    { x: 3.5, y: 3.3, r: 26, color: '#f2c27a', intensity: 0.55, flicker: 0.08 },
    { x: 15.2, y: 3.6, r: 44, color: '#7393b0', intensity: 0.4 },
    { x: 2.6, y: 9.4, r: 34, color: '#d06030', intensity: 0.5, flicker: 0.2 },
    { x: 24, y: 10.6, r: 36, color: '#46627f', intensity: 0.25, flicker: 0.1 },
  ],
  triggers: [{ id: 'enter', x: 1, y: 3, w: 4, h: 3, steps: [['sfx', 'drip'], ['note', 'int.ab_enter']] }],
  spawns: { stairs: [2.5, 3.4, 'down'] },
}

register({
  rooms: [archiveHall, archiveStacks, archiveBasement],
  evidence: [
    { id: 'e_fire_report', category: 'document', chapter: 4, source: 'archive_stacks', characters: ['vey', 'fenn'], locations: ['archive_stacks'], events: ['fire1958'], importance: 'key', view: 'document', pages: 3 },
    { id: 'e_signout', category: 'document', chapter: 4, source: 'archive_hall', characters: ['iris', 'hale'], locations: ['archive_hall'], importance: 'support', view: 'document', pages: 1, reinterpretedBy: 'flag:mirror_seen' },
    { id: 'e_t_iris', category: 'testimony', chapter: 4, source: 'archive_hall', characters: ['iris'], locations: ['archive_hall'], importance: 'support', view: 'testimony' },
    { id: 'e_pell_memo', category: 'archive', chapter: 4, source: 'archive_stacks', characters: [], locations: ['archive_stacks'], events: ['fire1958'], importance: 'optional', view: 'note', pages: 1 },
    { id: 'e_ledger58', category: 'document', chapter: 4, source: 'archive_stacks', characters: [], locations: ['archive_stacks'], events: ['fire1958'], importance: 'optional', view: 'newspaper', pages: 1 },
    { id: 'e_orphan_record', category: 'archive', chapter: 4, source: 'archive_basement', characters: ['hale', 'daniel'], locations: ['archive_basement'], events: ['fire1958'], importance: 'key', view: 'document', pages: 1, reinterpretedBy: 'flag:mirror_seen' },
    { id: 'e_personnel71', category: 'archive', chapter: 4, source: 'archive_basement', characters: ['hale', 'morrow'], locations: ['archive_basement', 'precinct'], importance: 'key', view: 'document', pages: 1 },
    { id: 'e_tape71', category: 'audio', chapter: 4, source: 'archive_basement', characters: ['hale71', 'vey'], locations: ['archive_basement'], events: ['fire1958'], importance: 'key', view: 'audio', transcript: ['hale71', 'vey', 'hale71', 'vey', 'vey', 'hale71'], reinterpretedBy: 'flag:ch4_tape' },
  ],
  questions: [{ id: 'q_report', chapter: 4, required: true }, { id: 'q_1971', chapter: 4, required: false }],
  deductions: [
    { id: 'd_coverup', chapter: 4, question: 'q_report', links: [['e_fire_report', 'e_shift_log']] },
    { id: 'd_signatories', chapter: 4, question: 'q_missing', links: [['e_fire_report', 'e_casefile']] },
    { id: 'd_hale1971', chapter: 4, question: 'q_1971', links: [['e_personnel71', 'e_tape71']] },
  ],
  comparisons: [
    { a: 'e_signout', b: 'e_register', key: 'c_signout', effects: [] },
    { a: 'e_pell_memo', b: 'e_fire_report', key: 'c_pell_memo', effects: [] },
    { a: 'e_ledger58', b: 'e_fire_report', key: 'c_ledger58', effects: [] },
    { a: 'e_orphan_record', b: 'e_transfer', key: 'c_portellis', effects: [] },
  ],
  dialogues: [
    { id: 'd_iris',
      start: [
        { cond: '!seen:dlg.d_iris.hello', node: 'hello' },
        { cond: ['dec:file=logged', '!seen:dlg.d_iris.logged'], node: 'logged' },
        { cond: ['dec:file=taken', '!seen:dlg.d_iris.taken'], node: 'taken' },
        { node: 'again' },
      ],
      asks: { e_fire_report: 'a_report', e_personnel71: 'a_personnel', e_orphan_record: 'a_orphan', e_tape71: 'a_tape', e_register: 'a_reg', e_casefile: 'a_case', e_pell_memo: 'a_pell', e_shift_log: 'a_shift', e_logo: 'a_logo' },
      askDefault: 'a_def',
      nodes: {
        hello: { who: ['iris', 'hale', 'iris', 'iris'], effects: ['obj:ch4_o2'], next: 'menu' },
        menu: { who: [], choices: [
          { next: 'fire', kind: 'ask' },
          { next: 'signed', kind: 'ask', cond: 'ev:e_signout' },
          { next: 'halecard', kind: 'ask', cond: 'seen:dlg.d_iris.fire' },
          { next: 'basement', kind: 'ask', cond: 'seen:dlg.d_iris.halecard' },
          { next: 'self', kind: 'ask' },
          { next: null, kind: 'leave' },
        ] },
        fire: { who: ['hale', 'iris', 'iris', 'iris'], effects: ['give:e_signout'], next: 'menu' },
        signed: { who: ['hale', 'iris', 'iris', 'hale', 'iris'], effects: ['give:e_t_iris'], next: 'menu' },
        halecard: { who: ['iris', 'iris'], next: 'menu' },
        basement: { who: ['iris', 'hale', 'iris'], next: 'menu' },
        self: { who: ['hale', 'iris', 'iris'], next: 'menu' },
        logged: { who: ['iris', 'hale', 'iris', 'iris'], effects: ['trust:iris+=1'], next: 'menu' },
        taken: { who: ['iris', 'hale', 'iris'], next: 'menu' },
        again: { who: ['iris'], next: 'menu' },
        a_report: { who: ['iris', 'iris'] },
        a_personnel: { who: ['iris', 'iris'] },
        a_orphan: { who: ['iris'] },
        a_tape: { who: ['iris'] },
        a_reg: { who: ['iris'] },
        a_case: { who: ['iris'] },
        a_pell: { who: ['iris'] },
        a_shift: { who: ['iris'] },
        a_logo: { who: ['iris'] },
        a_def: { who: ['iris'] },
      } },
  ],
  chapter: {
    n: 4, room: 'kettle_st', spawn: 'archive',
    intro: [['card', 'ch4.card'], ['note', 'ch4.wake'], ['objective', 'ch4_o1']],
    objectives: [
      { id: 'ch4_o1', doneWhen: 'seen:dlg.d_iris.hello' },
      { id: 'ch4_o2', doneWhen: 'ev:e_fire_report' },
      { id: 'ch4_o3', doneWhen: ['ev:e_personnel71', 'ev:e_orphan_record', 'ev:e_tape71'] },
      { id: 'ch4_o4', doneWhen: ['ded:d_coverup', 'ded:d_signatories'] },
      { id: 'ch4_o5', doneWhen: 'flag:ch4_tape' },
    ],
  },
})
