// Critical path for chapters 2 ("Чужие воспоминания") and 3 ("Пустые улицы"), with the two eggs.
// Verbs: act id [picks], go room spawn, stand x y, link a b, give ev, expect cond.
/** Flags earlier chapters would have set (applied only when a run starts mid-game) */
export const prereq = {
  2: ['flag:ch1_case', 'flag:ch1_symbol', 'flag:ch1_call', 'flag:tut_board'],
  3: ['flag:ch1_case', 'flag:ch1_symbol', 'flag:ch1_call', 'flag:tut_board', 'flag:lefty_noticed', 'flag:ch2_wetcoat', 'flag:ch2_wetcoat_seen'],
}
export const steps = {
  2: [
    // chapter-1 evidence that ch2 links use (no-ops after a full run)
    ['give', 'e_transfer'], ['give', 'e_matchbook'], ['give', 'e_ledger1'],
    // Victor and Martha (testimonies wired in ch1 dialogues)
    ['go', 'hotel_lobby', 'stairs'], ['act', 'victor'], ['expect', 'ev:e_t_victor'],
    ['go', 'kettle_st', 'hotel'], ['act', 'martha'], ['expect', 'ev:e_t_martha'],
    // the market square: Owen, the pigeon egg, the chalk on the pavement
    ['act', 'ks_alley'], ['expect', 'room:market_sq'],
    ['act', 'owen'], ['expect', 'ev:e_ledger2'],
    ['act', 'ms_bundles'], ['expect', 'egg:pigeon'],
    ['act', 'ms_chalk'],
    // Nora
    ['act', 'ms_nora'], ['act', 'na_flyer'], ['act', 'nora'],
    ['expect', 'ev:e_t_nora'], ['expect', 'ev:e_nora_letter'],
    // back through Kettle Street (the "three witnesses" trigger) to the hotel: the polaroid
    ['go', 'kettle_st', 'alley'], ['expect', 'flag:ch2_three'],
    ['go', 'hotel_room', 'door'], ['act', 'hr_polaroid'], ['expect', 'ev:e_photo'],
    // board: the wrong version first, then the real one refutes it
    ['link', 'e_t_martha', 'e_ledger1'], ['expect', 'ded:d_wrong_martha'],
    ['link', 'e_t_nora', 'e_t_martha'], ['link', 'e_t_martha', 'e_t_victor'], ['expect', 'ded:d_three_places'],
    ['link', 'e_photo', 'e_matchbook'], ['expect', 'ded:d_room67'],
    // Nora's decision
    ['go', 'nora_apt', 'door'], ['act', 'nora', ['Я не знаю']], ['expect', 'dec:nora=honest'],
    // home: sleep, wet coat, chapter end
    ['go', 'hotel_room', 'door'], ['expect', 'ch=3'],
  ],
  3: [
    ['give', 'e_casefile'], ['give', 'e_vey_calendar'],
    ['go', 'mill_yard', 'lane'], ['expect', 'flag:ch3_yard'],
    ['act', 'my_coal'], ['act', 'my_plinth'],
    // railyard: the coin on the rail, then Gus
    ['go', 'railyard', 'yard'], ['act', 'ry_rail', ['Положить монету']], ['expect', 'flag:ch3_coin'],
    ['act', 'ry_box'], ['act', 'sb_log'], ['act', 'gus', ['Я ничего не видел']],
    ['expect', 'ev:e_t_gus'], ['expect', 'flag:ch3_mill_open'], ['expect', 'dec:gus=spare'],
    // the mill floor in the dark
    ['go', 'mill_yard', 'rail'], ['act', 'my_mill'], ['expect', 'room:mill_floor'],
    ['stand', 9, 8], ['expect', 'flag:ch3_knew_way'],
    ['act', 'mf_log'], ['act', 'mf_stairs'], ['act', 'mf_door'], ['act', 'mf_cups'],
    ['expect', 'ev:e_mill_door'], ['expect', 'ev:e_shift_log'],
    ['act', 'mf_up'], ['go', 'mill_yard', 'mill'],
    // the embankment: Pell's glasses and notebook
    ['go', 'railyard', 'yard'], ['go', 'embankment', 'rail'],
    ['act', 'em_glasses'], ['act', 'em_boat'], ['act', 'owen'], ['expect', 'ev:e_pell_notebook'],
    // board
    ['link', 'e_shift_log', 'e_pell_notebook'], ['expect', 'ded:d_children'],
    ['link', 'e_mill_door', 'e_vey_calendar'], ['expect', 'ded:d_locked'],
    ['link', 'e_casefile', 'e_pell_notebook'], ['expect', 'ded:d_victims_1958'],
    // the train
    ['go', 'railyard', 'river'], ['expect', 'egg:coin'], ['expect', 'ch=4'],
  ],
}
