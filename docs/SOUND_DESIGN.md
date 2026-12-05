# Sound design system

Built 2026-12-05 from 7 reference TikToks the user likes (`refs/src/ref1..7.mp4`, not in git) — analysed with
earshot `timeline --detail high` (AST + CLAP listening models), Real SFX `look.py` / `listen.py voice`, and frame grids
(`refs/analysis/`). Numbers below are measured, not guessed; tags are model hints, checked against the frames.

## 1. What the references do

| Ref | Kind | Audio | Measured | Sound ↔ picture |
|---|---|---|---|---|
| ref1 | "ДО/ПОСЛЕ" reel-editing showcase, talking head + inserts | voice-over + funk bed, SFX | −20.9 LUFS, TP −1.0, 6.3 events/s | Hook packed with small **pops on every caption word** (0.3–2.0 s, one every 0.15–0.3 s); **whoosh on each insert cut** (8 cuts, 100 % have a sound within 100 ms, median 20 ms) |
| ref2 | same format, business reel (phone on red, money rain, numbers 100 000 / 50 000 / 150.000) | voice, almost no music | −33.7 LUFS (quiet master) | **Sub-boom on frame 1** (+59 dB over bed) = the hook; **whoosh cluster 9.3–9.8 s** on the money-rain insert; pops on number captions |
| ref3 | same format, website/UX reel (blue animated inserts, "5 элементов") | voice + funk bed | −24.4 LUFS | Sparse: whoosh/pop at insert cuts, **water-drop/bubble** on graphic reveals (2.5 s, 15.5 s) |
| ref4 | SFX pack demo ("SOUND EFFECTS for motion") | SFX only | −14.8 LUFS, LRA 15.5 | Names on screen = a motion-designer vocabulary: **Glass Shine, Inertia Ramp, Camera Flash, Glitch, Camera Charge, Riser, Low Rise, Thunder** |
| ref5 | "CLICK sound effects" pack | SFX only | peaks to 0 dBFS | 6 **different** clicks, each isolated: wood block, laptop key, shutter-like tick, plastic toggle, bubble pop, hi-click |
| ref6 | "Efeitos Sonoros Virais" meme pack | SFX only | −19.7 LUFS | Reaction sounds: Awkward Moment, Mario Beep, "Fah", Awkward Pause, Discord ping, Small Bell, boing |
| ref7 | Motion piece shown in an editor timeline (loader %, phone, ZOOM, highlighter on a book, stacked cards) | SFX only | −17.5 LUFS, 2.8 events/s | **One sound per visual event, frame-exact** (3 cuts, all within 1 frame): typing ticks under the loader count, water-drop pop as the phone card lands, glass clinks for letters, space-bar + whoosh on the book reveal, **riser into the highlighter stroke**, sub-whoosh, **three toggle clicks for three cards** (8.45/8.62/8.79 s), bubble pop on blur transition, kick on the final beat |

### Rules extracted
1. **Every sound has a visual owner.** No sound without an event on screen (ref7: 100 % of cuts within one frame).
2. **The hook gets the heaviest sound of the film** in the first 0.0–0.3 s: sub-boom (ref2) or whoosh + pops (ref1).
3. **Staggered elements = one small sound each**, same family, slightly varied pitch/timbre (ref7 three clicks, ref1
   caption pops). Never one sound for a group.
4. **Transitions**: whoosh whose loudest point lands on the cut (not its start). Inserts of full-screen graphics always
   get one.
5. **Reveals**: riser (0.6–1.5 s) that resolves into a hit / shine on the reveal frame (ref7 6.57 → highlighter).
6. **Clicks are not one sound** (ref5): choose by material — wood/plastic/key/glass/bubble — to match the object.
7. **Numbers & money**: counter ticks while digits roll, a coin/cash accent when the figure lands (ref2).
8. **Voice reels**: SFX are small, bright and short (pops, clicks, short whooshes) so they sit *around* the speech
   band; heavy hits only in pauses or on the hook. Music bed sits well under the voice (ref1/ref3 bed ≈ −30 LUFS
   under voice ≈ −21).
9. **Density**: voice reels ≈ 0.5–1 SFX per second in the hook, then ~1 per 2–3 s on cuts/graphics; SFX-only motion
   pieces 2–3 per second.
10. **Reactions/memes** (ref6) only where the content is actually ironic or a punchline. Not on serious finance lines.
11. End on a sound: final beat / kick / ding on the last graphic (ref7 12.57 s).

## 2. Category system (`sfx_library/`)

| Folder | Real SFX role | Use for (from refs) |
|---|---|---|
| `01_whoosh_transitions` | whoosh | cuts, inserts, card slides, zoom/punch-in, whip pans |
| `02_impacts` | hit / sub_drop | hook, big number, title slam, final beat |
| `03_ui_clicks` | click | taps, toggles, list items, cards — vary material |
| `04_risers_accents` | riser | build into a reveal; reverse cymbal; low rise |
| `05_glitch_digital` | glitch | glitch transitions, data, screens, error moments |
| `06_cinematic_atmos` | ambience | thunder, drones, heartbeat, room tone (bed under SFX-only pieces) |
| `07_text_appear` | pop | caption words, title letters, labels |
| `08_object_motion` | foley | objects sliding, swinging, dropping, springing |
| `09_camera_flash` | camera | photo inserts, flash frames, "camera charge" |
| `10_money_counter` | coin | prices, money, counters, cash |
| `11_reactions_meme` | meme/cartoon | ironic punchlines only |
| `12_typing_keys` | typing | typing text, loaders, search bars |
| `13_paper_marker` | paper | highlighter strokes, pages, writing |
| `14_shine_sparkle` | chime | glass shine, logo sparkle, "premium" reveals |
| `15_bubble_pop` | pop | soft appearances, blur transitions, drops |
| `16_notify_ding` | chime/ui | notifications, success, ticks of a checklist |

Sources, in order: **Openverse** (CC0 / PDM / CC BY only, `tools/openverse_sfx.py`, credits in
`sfx_library/CREDITS.md`) → ghost-editor Mixkit kit (78 files, Mixkit licence: commercial use OK, not redistributable as
files, so it is referenced by path, not copied into git) → uisfx (78 CC0 UI cues, inside Real SFX) → **earshot** for
anything missing (`earshot make` / `earshot build`, MIT, output is ours). The reference videos are *style targets only*;
their sounds are not cut into the library (unknown licence).

## 3. Levels (peak before master; Real SFX `ROLE_TARGET_PEAK_DB` already applies these)
hit/sub −4 dBFS · whoosh −9 · camera/glass −10 · riser/glitch/paper −12 · pop/ui/click/typing −14 · ambience −24.
Final master: **−14 LUFS integrated, ≤ −1 dBTP**, voice intelligibility first (`--voice-safe`, music `--duck`).

## 4. Pipeline (per video)
```
bash tools/sfx_auto.sh draft VIDEO.mp4 jobs/X/sfx [--hf HYPERFRAMES_PROJECT | --cues EVENTS.json]
#   -> look_*.png (frames + spectrogram), voice/music share, moments + draft cues.json
#   Claude: read the frames, rewrite cues.json by the rules above (event map with timecodes + frame files),
#   choose roles/categories, drop sounds without a visual owner, add hook/reveal/payoff
#   missing sound? earshot make "..." -o sfx_library/<cat>/<name>.wav ; python3 ~/.claude/skills/real-sfx/scripts/build_index.py
bash tools/sfx_auto.sh mix VIDEO.mp4 jobs/X/sfx [--music] [--lufs -14]
#   -> result/<name>_sfx.mp4 (picture stream-copied), result/<name>_sfx_sfx_track.wav (separate SFX stem),
#      cue report, critique.txt (Real SFX scoreboard, loop until every axis >= 8), qa.json
```
`tools/sfx_qa.py` hard gate: picture MD5 identical, same duration, audio lag 0 ms, original audio unchanged where
there is no SFX (corr ≥ 0.97), TP ≤ −1 dBTP (or not worse than a source that was already over), no new clipping.
For our own HyperFrames renders use `--hf PROJECT`: event times come straight from `data-start`, frame-exact.

Earshot also gives "ears": `earshot timeline RESULT.mp4` (what is heard when, sync to cuts), `earshot describe`,
`earshot compare A B`. Claude still cannot hear — always name the 3–5 moments the user should check by ear.
