// The critical path of every chapter (plus a few optional detours), as a player would do it.
// Each step: [verb, ...args]. Verbs: act id [picks], go room spawn, stand x y, link a b, expect cond, room id (assert).
/** State a chapter expects from earlier ones, applied only when a test starts mid-game */
export const prereq = { 8: ['flag:ch8_basement'] }
export const walkthrough = {
  1: [
    ['act', 'hr_coat'], ['act', 'hr_suitcase'], ['act', 'hr_radio'], ['act', 'hr_door'],
    ['stand', 3, 4], ['expect', 'seen:dlg.d_victor1.hello'], ['act', 'hl_register'],
    ['go', 'kettle_st', 'hotel'], ['act', 'martha'],
    ['go', 'precinct', 'street'], ['act', 'brandt'], ['act', 'pr_morrow_door'], ['act', 'morrow'], ['expect', 'flag:ch1_case'],
    ['go', 'precinct', 'office'], ['act', 'pr_board'],
    ['go', 'foundry_ln', 'kettle'], ['act', 'fl_vey_door'],
    ['act', 'va_chalk'], ['act', 'va_plate'], ['act', 'va_cups'], ['act', 'va_calendar'],
    ['link', 'e_chalk', 'e_logo'], ['expect', 'ded:d_mill_symbol'],
    ['link', 'e_transfer', 'e_register'], ['link', 'e_twocups', 'e_casefile'],
    ['go', 'kettle_st', 'west'], ['stand', 16, 6], ['act', 'ks_booth'], ['expect', 'ch=2'],
  ],
  8: [
    ['act', 'pr8_note'], ['act', 'pr8_key'], ['stand', 10, 6], ['act', 'pr_basement'],
    ['stand', 9.5, 4.5], ['act', 'oh_paper'], ['act', 'oh_67'],
    // entering the office starts the conversation; it runs through the report, ending, epilogue and credits
    ['stand', 6.5, 6, ['Это вы приходили', 'Кто из нас', 'Почему я ничего', 'Хватит', 'Вписать девять имён', 'Не установлен']],
    ['expect', 'ending:unsolved'],
  ],
}
