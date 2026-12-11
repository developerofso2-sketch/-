// Critical path for chapters 6 ("Отсутствующий человек") and 7 ("Другое лицо").
// Verbs: act id [picks], go room spawn, stand x y, link a b, give ev, expect cond.
/** Flags earlier chapters would have set (applied only when a run starts mid-game) */
export const prereq = {
  6: ['flag:ch1_case', 'flag:ch1_symbol', 'flag:ch1_call', 'flag:tut_board', 'flag:lefty_noticed', 'flag:ch2_wetcoat', 'flag:ch2_wetcoat_seen', 'flag:ch3_knew_way', 'flag:ch5_mirror_ready', 'flag:mirror_seen'],
  7: ['flag:ch1_case', 'flag:ch1_symbol', 'flag:ch1_call', 'flag:tut_board', 'flag:lefty_noticed', 'flag:ch2_wetcoat', 'flag:ch2_wetcoat_seen', 'flag:ch3_knew_way', 'flag:ch5_mirror_ready', 'flag:mirror_seen', 'flag:morrow_confessed'],
}
export const steps = {
  6: [
    // evidence from earlier chapters that ch6 links use
    ['give', 'e_transfer'], ['give', 'e_register'], ['give', 'e_personnel71'], ['give', 'e_shift_log'],
    // precinct at night: Brandt's Port Ellis news ran in the intro; check it myself
    ['act', 'pr_portellis'], ['expect', 'ev:e_t_portellis'],
    ['act', 'pr_nameplate'], ['expect', 'ev:e_nameplate'],
    ['link', 'e_t_portellis', 'e_transfer'], ['expect', 'ded:d_no_transfer'],
    // Morrow's confession
    ['act', 'pr_morrow_door'], ['act', 'morrow'], ['act', 'morrow'], // twice: a mid-game start shows her ch1 briefing first
    ['expect', 'flag:morrow_confessed'], ['expect', 'ev:e_t_morrow'],
    ['go', 'precinct', 'office'], // fires the St Brigid's hint trigger
    ['link', 'e_t_morrow', 'e_personnel71'],
    // bus to St Brigid's
    ['go', 'kettle_st', 'precinct'], ['act', 'ks_bus'], ['expect', 'room:st_brigid_yard'],
    ['act', 'sy_bench'], ['act', 'sy_door'], ['expect', 'room:st_brigid'],
    ['act', 'br_cabinet'], ['expect', 'ev:e_work_book'],
    ['act', 'br_group'], ['expect', 'ev:e_orphan_photo'],
    ['act', 'edith', ['Расстегнуть ворот']], ['expect', 'ev:e_t_edith'],
    ['link', 'e_t_edith', 'e_orphan_photo'], ['expect', 'ded:d_one_or_two'],
    ['link', 'e_work_book', 'e_shift_log'],
    // back to the precinct: Brandt and Fenn's call end the chapter
    ['go', 'st_brigid_yard', 'yard'], ['act', 'sy_bus'], ['expect', 'room:kettle_st'],
    ['go', 'precinct', 'street'],
    ['expect', 'ch=7'],
  ],
  7: [
    ['give', 'e_scar'], ['give', 'e_chalk'], ['give', 'e_photo'], ['give', 'e_t_gus'],
    // Fenn's house on Foundry Lane
    ['go', 'foundry_ln', 'kettle'], ['act', 'fl_fenn'], ['expect', 'room:fenn_house'],
    ['act', 'fh_letter'], ['expect', 'ev:e_fenn_letter'],
    ['act', 'fh_keys'], ['act', 'fh_owen_note'], ['act', 'fh_cups'],
    ['act', 'fh_door', ['Выйти на улицу']], ['expect', 'room:foundry_ln'],
    // the Ledger: Owen's photo, the decision, Whitlow's diaries
    ['go', 'kettle_st', 'west'], ['act', 'ks_ledger'], ['expect', 'room:ledger_office'],
    ['act', 'owen', ['Пишите']], ['expect', 'ev:e_owen_photo'], ['expect', 'dec:owen=story'],
    ['act', 'lo_whitlow'], ['expect', 'ev:e_whitlow_note'],
    // the hidden office in the mill
    ['go', 'mill_yard', 'lane'], ['act', 'my_office'], ['expect', 'room:mill_office'],
    ['act', 'mo_circle'], ['expect', 'ev:e_nine_chairs'],
    ['act', 'mo_letters'], ['expect', 'ev:e_letters'],
    ['link', 'e_fenn_letter', 'e_letters'], ['expect', 'ded:d_left_by_choice'],
    ['link', 'e_owen_photo', 'e_fenn_letter'], ['expect', 'ded:d_hale_took'],
    ['link', 'e_scar', 'e_chalk'], ['link', 'e_t_gus', 'e_photo'],
    // back to Brandt: the light in Office 67
    ['go', 'precinct', 'street'],
    ['expect', 'ch=8'],
  ],
}
