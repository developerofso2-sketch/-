// Critical path of chapters 4 ("Архив") and 5 ("Отражение"), plus a few optional detours (eggs, optional evidence).
// Cross-chapter evidence is re-given with `give` (idempotent) so a test can start mid-game.
export const prereq = { 4: [], 5: [] }
export const steps = {
  4: [
    // from earlier chapters, needed for the board links
    ['give', 'e_casefile'], ['give', 'e_shift_log'],
    ['act', 'ks_archive'], ['expect', 'room:archive_hall'],
    ['act', 'iris'], ['expect', 'ev:e_signout'], ['expect', 'seen:dlg.d_iris.basement'],
    ['act', 'ah_catalogue', ['Самая первая']], ['expect', 'egg:case1'],
    ['act', 'ah_stacks'], ['expect', 'room:archive_stacks'],
    ['act', 'as_ladder'], ['expect', 'ev:e_fire_report'],
    ['act', 'as_pell'], ['act', 'as_binder'],
    ['act', 'as_stairs'], ['expect', 'room:archive_basement'],
    ['act', 'ab_personnel'], ['act', 'ab_brigid'],
    ['act', 'ab_box67', ['Отнести наверх']], ['expect', 'dec:file=logged'],
    ['act', 'ab_duck', ['Рассказать']], ['expect', 'egg:duck'],
    ['expect', ['ev:e_personnel71', 'ev:e_orphan_record', 'ev:e_tape71']],
    ['link', 'e_fire_report', 'e_shift_log'], ['expect', 'ded:d_coverup'],
    ['link', 'e_fire_report', 'e_casefile'], ['expect', 'ded:d_signatories'],
    ['link', 'e_personnel71', 'e_tape71'], ['expect', 'ded:d_hale1971'],
    ['act', 'ab_up'], ['go', 'archive_hall', 'stacks'],
    ['act', 'iris'], ['expect', 'seen:dlg.d_iris.logged'],
    ['act', 'ah_deck'], ['expect', 'flag:ch4_tape'],
    ['expect', 'ch=5'],
  ],
  5: [
    ['give', 'e_orphan_record'],
    ['act', 'ks_hospital'], ['expect', 'room:hospital_hall'],
    ['act', 'hh_visitors'], ['act', 'hh_cabinet'],
    ['act', 'hh_ward'], ['expect', 'room:hospital_ward'],
    ['act', 'hw_bed4'], ['act', 'hw_mirror'], ['act', 'hw_mirror'], ['act', 'hw_mirror'], ['expect', 'egg:late_reflection'],
    ['go', 'hospital_hall', 'ward'],
    ['act', 'hh_fenn'], ['expect', 'room:fenn_office'],
    ['act', 'fo_xray'],
    ['act', 'fenn'], ['expect', ['ev:e_t_fenn', 'ev:e_death_cert', 'ev:e_burn_card', 'flag:ch5_mirror_ready']],
    ['link', 'e_death_cert', 'e_orphan_record'], ['expect', 'ded:d_daniel_dead'],
    ['link', 'e_burn_card', 'e_death_cert'], ['expect', 'ded:d_cert_doubt'],
    ['go', 'hospital_hall', 'fenn'], ['go', 'kettle_st', 'hospital'],
    ['act', 'ks_hotel'], ['act', 'hl_stairs'], ['expect', 'room:hotel_room'],
    // mirror scene → d_after_mirror (decision: tell Morrow) → e_scar → board → card → chapterEnd 5
    ['act', 'hr_mirror', ['кое-что показать']],
    ['expect', 'ch=6'],
    ['expect', ['flag:mirror_seen', 'dec:scar=told', 'ev:e_scar']],
    // the required link uses e_scar, which only arrives at the very end of the chapter
    ['link', 'e_burn_card', 'e_scar'], ['expect', 'ded:d_survivor_scar'],
  ],
}
