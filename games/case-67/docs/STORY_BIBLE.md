# CASE №67 — Story Bible

Canonical source for plot, cast, chronology, IDs and cross-chapter dependencies.
Content files must match this document; `npm run check:content` verifies the IDs.

## Premise

Greywood, an industrial town of ~40,000, November 1978. Four people have disappeared in six weeks. On each door, drawn in
chalk on the **inside**: two interlocked rings. In each flat: two chairs facing each other, two cups — one used, one clean.
Detective **Thomas Hale**, "transferred from Port Ellis", gets the file numbered **67**.

The investigation turns into an investigation of Hale himself.

## The truth (as far as anyone can know it)

* **13–14 November 1958.** Ashgrove Mill burns. Nine dead. Among the night shift were orphans from **St Brigid's** working
  illegally: among them the twins **Thomas and Daniel Hale**, 12. The fire door — cast iron with the mill emblem (two
  interlocked rings) — was locked from outside "to stop theft". One twin dragged the other out through the red-hot door; the
  survivor's left shoulder carries the emblem burned in: **two rings**.
* **The nine dead:** adults Walter Green 48, Martha Doyle 39, Ivan Petrek 55, Samuel Oakley 61, Betty Lang 27; children from
  St Brigid's Mary Flynn 13, Peter Ross 12, Joseph Kane 13, Daniel Hale 12 (RU: Уолтер Грин, Марта Дойл, Иван Петрек,
  Сэмюэл Окли, Бетти Ланг, Мэри Флинн, Питер Росс, Джозеф Кейн, Дэниел Хейл). The shift list shows "Т. и Д. Хейл, 12".
* The cover-up: an official report "accident, faulty wiring, nine adult workers" was signed by **Conrad Pell** (fire inspector),
  **Harold Vey** (night foreman, who had the key), **Dr Abel Fenn** (death certificates), **Agnes Whitlow** (Ledger editor,
  press statement) and **Simon Ashgrove** (owner's son, signed for his father).
* Records: St Brigid's register says *Daniel Hale — died 14.XI.1958*; *Thomas Hale — adopted to a family in Port Ellis, 1959*.
  Fenn's medical card #112 says the burned boy "insists his name is Thomas; his brother calls him Danny". The twins were
  always confused. **Nobody can say which twin survived. The game never says it either.**
* **1969–1971.** A Detective **T. Hale** served at Precinct 4, reopened the fire as **Case 67/1971**, interviewed Vey on tape,
  was ordered off the case. Captain **Morrow** closed it. Hale left; his photo was cut out of the personnel card.
* **Autumn 1978.** The signatories disappear one by one. Each leaves a letter "to Detective Hale" (found in ch7): they go of
  their own will to "where we left them" — to answer for the nine. Who drew the rings and sat with each of them is open:
  Hale in his lost hours / Daniel, alive / Daniel as a part of Hale / no one — the signatories themselves.
* **11 Nov 1978** "D. Hale" checks into Hotel Meridian room 67. **14 Nov** "T. Hale" — same hand — arrives with a transfer
  order Morrow never signed. Port Ellis never had a Thomas Hale.

Rules: never diagnose Hale; never link mental illness to violence. "Lost hours", unreliable memory and doubles stay
ambiguous and humane. The hero's face is never shown (hat shadow, steam, framing).

## Cast (ids)

| id | Name | Age | Role / voice |
|---|---|---|---|
| hale | Thomas Hale | 32 | hero, terse, observant, first-person notes; doesn't smoke but carries matches; avoids mirrors; counts stairs |
| daniel | "the second detective" (Daniel Hale) | 32 | ch8, sits in the dark of Office 67; calm, amused, tender, never raises his voice |
| morrow | Capt. Ruth Morrow | 56 | dry, tired, protective; closed Case 67 in 1971 |
| brandt | Sgt. Leo Brandt | 27 | warm, chatty, bad coffee; slips and calls Hale "Danny" |
| victor | Victor Lusk | 52 | night clerk, never confuses guests, speaks in precise small facts |
| martha | Martha Quill | 71 | kiosk, remembers how people *stand*, not faces |
| nora | Nora Vey | 38 | Harold's sister, music teacher, controlled grief |
| gus | Gus Tamm | 61 | signalman, pulled bodies out in 1958, sells coal from the yard on the side |
| iris | Iris Calloway | 44 | archivist, precise, quotes catalogue cards |
| fenn | Dr Abel Fenn | 63 | signed the certificates; trembling hands; becomes the 5th missing (ch7) |
| edith | Edith Marr | 79 | ex-matron of St Brigid's (now a home for the elderly) |
| owen | Owen Pike | 24 | Ledger reporter, eager, idealistic |
| vey | Harold Vey | — | heard only on the 1971 tape |
| voice | Voice on the phone | — | ch1 call (ambiguous: Daniel / Hale's own recording) |
| hale71 | Detective Hale (1971) | — | voice on the tape |
| clerk | Port Ellis duty clerk | — | ch6 phone call |

## Chapters

Each chapter: start room, rooms, evidence, board questions/deductions, decisions, ending. All text keys follow
docs/ARCHITECTURE.md. Flags listed are the cross-chapter contract.

### 1 — Case №67 (done: `src/content/chapters/ch1.ts`)
Rooms: hotel_room, hotel_lobby, kettle_st, precinct, morrow_office, foundry_ln, vey_apt.
Evidence: e_transfer, e_matchbook, e_register, e_ledger1, e_casefile, e_chalk, e_twocups, e_logo, e_vey_calendar, e_call.
Deductions: d_mill_symbol (req), d_two_dates, d_guest. Ends at the phone booth (`flag:ch1_call`).

### 2 — Other People's Memories
Start: hotel_room (morning). New room: **nora_apt** (above a closed music shop, reached from kettle_st right? — no: from
**market_sq**, a new outdoor square reached by the kettle_st bottom-right… *implementation: kettle_st has no free edge, so
market_sq is entered through a new door prop on kettle_st `ks_alley` (cond ch>=2)*). Rooms: nora_apt, market_sq (day,
drizzle, with Owen selling nothing — he hangs around the Ledger van).
* Nora: testimony **e_t_nora** — on 21 Oct at 23:00 she saw a tall man in a grey coat and hat leave Harold's building on
  Foundry Lane, walking left-handedly lighting a match. She gives **e_nora_letter** (Harold to Nora, 1971: "Detective Hale
  came again. Asked about the night of the fire.").
* Martha (kettle_st, already wired in ch1 dialogue `oct21` → **e_t_martha**): 22:55 at the kiosk, same man, smiled, left hand.
* Victor (lobby, wired: choice `ch2` → **e_t_victor**): 23:00 the same man entered the hotel soaked, asked for room 67.
* Owen (market_sq): asks for an interview; gives **e_ledger2** (his article draft "THE TWO-RING MAN").
* A polaroid slipped under Hale's door when he returns to hotel_room: **e_photo** (photo, art `polaroid_back`; hotspots:
  `hand` — left hand holds chalk; `tag` — hotel key tag "67" on the coat; `glass` — the hat reflected in the door glass;
  `date` — written on the back "21.X.78").
* Deductions: **d_three_places** (q_man, required): links (e_t_nora,e_t_martha) + (e_t_martha,e_t_victor) — "Three witnesses,
  the same minute, three places: either they lie or there is more than one man in grey". **d_room67** (q_photo): (e_photo,
  e_matchbook) — "the photo points to room 67 — mine". Wrong version **d_wrong_martha** (q_man, wrong): (e_t_martha,
  e_ledger1) "Martha confused the date (Saturday paper)" — refuted later by **d_three_places**.
* Decision: Nora — `dec:nora=honest` (tell her Harold may not come back) / `dec:nora=promise` (promise to find him).
* End: Hale wakes again in a wet coat (`flag:ch2_wetcoat`, `flag:ch2_wetcoat_seen`); card; chapterEnd 2.
Eggs: `egg:dial67` (booth, wired), `egg:cat` (market_sq black cat sprite? use a `item_*`… optional), `egg:pigeon` (Ledger
classifieds in e_ledger2: "Pigeon detective seeks partner").

### 3 — Empty Streets
Start: foundry_ln (dawn, fog). Rooms: **mill_yard** (exterior ruins; entered from foundry_ln left exit, spawn `lane`),
**railyard** (from mill_yard), **signal_box** (interior, Gus), **mill_floor** (dark, `flashlight: true`), **embankment**
(river, from railyard).
* Gus: **e_t_gus** — "You came last week, asked the same questions. Lit a cigarette with your left hand."
* Embankment: Pell's glasses **e_pell_glasses** (object art `glasses`) and Pell's notebook **e_pell_notebook** (2 pages:
  night shift list incl. "T. & D. Hale, 12, St Brigid's"; last entry 28 Oct: "He came. Said he is the one who lived. I can't
  remember which one he was.").
* mill_floor: the iron fire door **e_mill_door** (photo art `mill_door`; hotspots `logo`, `hand` small scorched handprint at
  child height, `chalk` fresh rings, `bolt` — bolt on the outside). Shift log **e_shift_log** (archive, 1 page: night 13 Nov
  1958, 9 names incl. 4 children). Hale "knows the way": trigger in the dark where he walks straight to a hidden stair
  (`flag:ch3_knew_way`).
* Deductions: **d_children** (q_1958, required): (e_shift_log, e_pell_notebook). **d_victims_1958** (q_missing):
  (e_casefile, e_pell_notebook) — all missing are tied to the 1958 fire. **d_locked** (q_1958): (e_mill_door, e_vey_calendar)
  — "the door was bolted from outside; Vey: 'I didn't lock that door'".
* Decision: Gus sells coal from the yard — `dec:gus=report` / `dec:gus=spare`.
* Egg: `egg:six_seven` graffiti on foundry_ln (wired), `egg:coin` (coin on the rail before the train → flattened coin).
* End: railyard — train scene (`scene:train`); across the tracks, a man in grey; after the train he's gone. chapterEnd 3.

### 4 — The Archive
Start: kettle_st. Rooms: **archive_hall** (entered from kettle_st door `ks_archive`, cond ch>=4), **archive_stacks**,
**archive_basement** (dark, flashlight).
* Iris. **e_fire_report** (document, 3 pages, the 1958 official report: "adult workers only"; signed Pell, Vey, Fenn,
  Whitlow, Ashgrove). **e_orphan_record** (archive: Thomas & Daniel Hale, b. 3.III.1946; "Daniel — died 14.XI.1958 (fire)";
  "Thomas — adopted, Port Ellis, 1959"). **e_personnel71** (archive: Det. T. Hale, Precinct 4, 1969–1971, Case 67/1971,
  dismissed XII.1971, photo cut out). **e_signout** (document: archive sign-out: "3 Oct 1978 — Ashgrove 1958 — D. Hale").
  **e_tape71** (audio, transcript speakers [hale71, vey, hale71, vey, vey, hale71]: Vey: "the twins… I didn't lock the door,
  I swear… Ashgrove's son had the key"; the detective's voice is Hale's own).
* Deductions: **d_coverup** (q_report, required): (e_fire_report, e_shift_log). **d_signatories** (q_missing, required):
  (e_fire_report, e_casefile) — every missing person signed the report. **d_hale1971** (q_1971): (e_personnel71, e_tape71).
* Decision: take the 1971 file `dec:file=taken` (hidden under coat) / `dec:file=logged`.
* Egg: `egg:duck` (rubber duck in archive_basement, "debugging duck"), `egg:case1` (catalogue card "Case No. 1 — stolen bicycle.
  Solved.").
* End: Hale listens to the tape: card "It is my voice." chapterEnd 4.

### 5 — Reflection
Start: kettle_st (night). Rooms: **hospital_hall**, **hospital_ward**, **fenn_office** (entered from kettle_st door
`ks_hospital`, cond ch>=5). Back to hotel_room for the mirror.
* Fenn: **e_t_fenn**; **e_death_cert** (document: Daniel Hale, signed A. Fenn; margin note "error? see card 112");
  **e_burn_card** (archive: card #112). Hospital has an uncovered mirror egg (`egg:late_reflection`: look 3 times → the
  reflection moves late).
* After Fenn: `flag:ch5_mirror_ready` → hotel_room mirror → `scene:mirror` (wired) → dialogue **d_after_mirror** (Hale alone;
  then a phone call from Morrow: decision `dec:scar=told` / `dec:scar=hidden`) → give **e_scar** (secret, art `scar_mirror`).
  `flag:mirror_seen` reinterprets e_chalk, e_matchbook (and e_photo, e_t_gus defined in their chapters).
* Deductions: **d_survivor_scar** (q_survivor, required): (e_burn_card, e_scar). Wrong: **d_daniel_dead** (q_survivor, wrong):
  (e_death_cert, e_orphan_record) — refuted by **d_cert_doubt**: (e_burn_card, e_death_cert) "the certificate may name the
  wrong brother", refutes d_daniel_dead.
* End: after the mirror, card; chapterEnd 5.

### 6 — The Absent Man
Start: precinct (night). Rooms: precinct, morrow_office (Morrow `ch6` node — wired, gives **e_t_morrow**), **st_brigid**
(home for the elderly, Edith) + **st_brigid_yard** (swing, rain) — entered from kettle_st door `ks_bus` (bus stop sign,
cond ch>=6) — and kettle_st booth.
* Brandt `ch6` node (wired): Port Ellis never had a Thomas Hale → give **e_t_portellis** via the booth or Brandt.
* Hale's desk nameplate now reads "D. Hale" (prop interaction in precinct, cond ch>=6).
* Edith: **e_t_edith** ("There was only one Hale boy. Tommy-Danny. He answered to both."); **e_orphan_photo** (photo art
  `orphan_group`; hotspots `scratched` face scratched out, `sling` one boy's arm in a sling, `caption` "T. Hale, D. Hale").
* Deductions: **d_no_transfer** (q_exist, required): (e_t_portellis, e_transfer). **d_one_or_two** (q_exist): (e_t_edith,
  e_orphan_photo) "they were always confused — maybe in the records too".
* End: Brandt: "Fenn called — someone's in his kitchen." chapterEnd 6.

### 7 — The Other Face
Start: kettle_st (night, rain). Rooms: **fenn_house** (chalk rings, two chairs), **ledger_office** (Owen), **mill_office**
(hidden office in the mill: nine chairs in a circle, candles, letters).
* **e_fenn_letter** (note: "To Detective Hale — the other one, or the same. Nobody took us. We go where we left them.").
  **e_letters** (object art `letters`: four letters from Vey, Pell, Whitlow, Ashgrove, all "To Detective Hale"; "He drew the
  sign so we would not forget"). **e_nine_chairs** (photo art `nine_chairs`). **e_owen_photo** (photo art `fenn_flash`: Owen's
  flash photo of a man in grey at Fenn's door last night; hotspot `hand` left/right ambiguous, `date`).
* Nora returns if `dec:nora=honest` (trust): gives **e_vey_last** (Harold's last note: "He said: I am Thomas. But he smiled
  like Danny.").
* Deductions (versions, none "correct"): **d_left_by_choice** (q_where): (e_fenn_letter, e_letters). **d_hale_took** (q_where):
  (e_owen_photo, e_fenn_letter). **d_ring_bearer** (q_who): (e_scar, e_chalk). **d_ring_lefty** (q_who): (e_t_gus, e_photo).
* Decision: Owen — `dec:owen=story` / `dec:owen=silent`.
* End: Brandt: light in Office 67 in the precinct basement, sealed since 1971 → `flag:ch8_basement`. chapterEnd 7.

### 8 — The Last Case
Start: precinct (night, empty; Brandt gone home). Rooms: **office67_hall** (basement corridor, flashlight), **office67**.
* Daniel in the dark. Dialogue **d_daniel**: themes — two people always confused; what makes a person the same; unreliable
  memory; where one man ends and another begins; responsibility. Presenting evidence works (asks). Daniel never confirms what
  he is (twin alive / Hale's other half / something else). Node `twins` sets his bio.
* Final report (`choose`): **ending A "daniel"** (name Daniel Hale), **B "thomas"** (name Thomas Hale — himself), **C
  "unsolved"**, **D "names"** — hidden, requires `ded:d_left_by_choice` + `ded:d_one_or_two`: write the nine names of the dead
  instead of a culprit.
* Epilogue cards vary by decisions: nora, gus, file, owen, scar. Then credits.

## Cross-chapter contract (flags, decisions, eggs)

Flags: ch1_case, ch1_symbol, ch1_call, tut_board, lefty_noticed, ch2_wetcoat, ch2_wetcoat_seen, ch3_knew_way, ch5_mirror_ready,
mirror_seen, morrow_confessed, morrow_out, ch8_basement.
Decisions: nora, gus, file, scar, owen, report.
Eggs (registry `src/content/eggs.ts`): numbers_station, empty_lift, jukebox, pixel_detective, dial67, report_typed,
six_seven, pigeon, coin, duck, case1, late_reflection, two_cups_ending, konami.
