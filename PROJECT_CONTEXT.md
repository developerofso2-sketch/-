# PROJECT_CONTEXT — Kazakh Reels studio

_Last updated: 2026-12-05_

## Status
Setup phase complete. Toolchain installed and verified in the cloud container; Kazakh typography problem diagnosed,
fixed and tested in both render engines. **No reel edited yet in this repo** — waiting for the first source video.

## Why earlier reels had broken Kazakh letters (diagnosed 2026-12-05)
1. **ghost-editor ships Cyrillic font subsets without Kazakh letters** (Inter, Inter Tight, Montserrat, Oswald,
   Caveat, Fira Sans, Unbounded, JetBrains Mono miss ӘҒҚҢӨҮҺ). The browser drew those letters from another font →
   letters of a different style/width ("stretched Қ").
2. Its `@font-face unicode-range` (`U+0400-045F, U+0490-0491, U+04B0-04B1`) **also excluded** the Kazakh codepoints,
   so even a good font file would not have been used for them.
3. Display fonts Unbounded / Russo One have no Kazakh glyphs at all.
4. Found while testing: libass with variable fonts ignores Bold, and a non-matching family name is **silently
   replaced** by a system font (Golos → Inter).

Fixes: full-coverage subsets rebuilt from Google Fonts masters (`patches/ghost-editor/…`), unicode-range widened to
`U+0400-04FF` in all ghost-editor scripts/recipes, static named fonts `KZ <Family> <Weight>` for libass, two checkers.
Evidence: `tests/kk_typography/chromium_test.png`, `tests/kk_typography/libass_test.png`,
`tests/kk_hyperframes/kk_test.mp4` + `sheet.png` (real HyperFrames render, 1080×1920, 30 fps).

## Installed tools (cloud container; restored by `bootstrap.sh`)
| Repo | Kind | Location | Notes |
|---|---|---|---|
| kajisho5/ffmpeg-skill 4.40.8 | Claude skill (stdlib Python + ffmpeg) | `~/.claude/skills/ffmpeg-skill` | doctor: 94 caps ok; no local ASR engine registered |
| AgriciDaniel/claude-shorts | Claude skill `shorts` + Remotion | `~/.claude/skills/shorts`, venv `~/.shorts-skill` (py3.12, mediapipe 0.10.21) | rsync step fails in install.sh → we copy remotion manually; skip its caption/transcript-fix steps |
| heygen-com/hyperframes | Claude skills: hyperframes, hyperframes-cli, -registry, media-use, reverse-any-video, style-sampling | `~/.claude/skills/…` | CLI 0.10.15 via `node ~/.claude/skills/hyperframes/scripts/plugin-cli.mjs`; Chrome at /usr/bin/google-chrome; render works (screenshot mode, software GL). Telemetry `events` not sent. |
| kurbaitaev/ghost-editor | Claude skill | `~/.claude/skills/ghost-editor` | Mac-first, works here; Kazakh font patch applied; SFX kit (79) + music restored; no Gemini key (B-roll vision check skipped); optional venvs not installed |
| calesthio/OpenMontage | standalone agent project (AGPL-3.0) | `/home/user/OpenMontage` (.venv py3.12) | 27 tools discovered; .env has no paid keys — keep it that way unless the user consents |
| Clones for reading | — | `/home/user/tools/` | |

Conflicts: shorts (Remotion) and ghost-editor/OpenMontage (HyperFrames) use different renderers — no shared files,
no conflict. ghost-editor pins hyperframes 0.8.159 via its own `scripts/HF_VERSION`; standalone skills use 0.10.15.

Also available: tesseract 5 with `kaz` + `rus`; openai-whisper; Playwright Chromium; ffmpeg 6.1.1 (libass, libvpx,
x264/x265). ElevenLabs connector is attached (paid credits — ask first).

## Sound design (added 2026-12-05)
- References: 7 TikToks the user likes, analysed in `docs/SOUND_DESIGN.md` (media in `refs/src/`, git-ignored).
- **Real SFX** (Clipwing/skills/real-sfx): skill at `~/.claude/skills/real-sfx`, uisfx (78 CC0 UI cues), yamnet ears
  installed; libraries in its `config.json`: `kz_library` = `sfx_library/` (ours), `ghost_mixkit` (78 Mixkit files).
  Tested end to end on ref3/ref7: picture MD5 identical, lag 0 ms, original kept (corr 1.000), separate SFX WAV.
- **earshot 1.0.0** (Leonxlnx/earshot): `uv tool` at `~/.local/bin/earshot` (py3.12, CPU torch), extras
  listen/measure/images/mcp, models cached (~2.2 GB in `~/.cache/earshot`), skills `earshot` + `real-sound`,
  MCP server `earshot` (user scope, 20 tools — verified with a JSON-RPC handshake). `make`, `build`, `timeline` tested.
- **Openverse**: the GitHub repo is the web service itself (Django API + Airflow catalog + Nuxt site); self-hosting
  it gives an empty index, so we use its **public API** via `tools/openverse_sfx.py` (licence filter cc0/pdm/by,
  sound_effect category, trim + normalise, catalog.csv in Real SFX format, CREDITS.md). Anonymous quota is per IP
  (1000/day) and the cloud IP is shared → often 429. Fix: personal API key (needs an email — ask the user).
- Pipeline: `tools/sfx_auto.sh draft|mix`, hard QA `tools/sfx_qa.py`.

## Fonts (`assets/fonts/`)
Variable masters: Golos Text, Montserrat (+Italic), Noto Sans, Rubik, Oswald, Onest. Static instances in
`static/` named `KZ <Family> <Weight>` (Medium/SemiBold/Bold/ExtraBold/Black). Rejected sample: `_bad/Unbounded`.
Default pairing: **Golos Text 800 captions + Golos 900 / Montserrat 900 caps for hooks**, Oswald 600 for condensed
headlines.

## Repo layout
- `CLAUDE.md` rules · `PROJECT_CONTEXT.md` this file · `bootstrap.sh` restore
- `tools/kk_font_check.py`, `tools/ass_font_guard.py`, `tools/ocr_subs.py`
- `patches/ghost-editor/` Kazakh-complete woff2 subsets
- `tests/` typography + HyperFrames + OCR tests
- `jobs/<name>/` per-reel work (sources and renders git-ignored)

## Working commands
```bash
bash bootstrap.sh
python3 tools/kk_font_check.py FONT...
python3 tools/ass_font_guard.py subs.ass
python3 tools/ocr_subs.py SRC.mp4 -o jobs/X/build/guide_subs.json --band 0.78,0.97
HF="node ~/.claude/skills/hyperframes/scripts/plugin-cli.mjs"; $HF lint; $HF render --quality delivery -o out.mp4
ffmpeg -i out.mp4 -vf "blackdetect=d=0.1,freezedetect=n=0.003:d=1" -f null -
```
Render target: 1080×1920, 30 fps (or source fps), H.264 high, CRF 16–18 / ≥12 Mbps, AAC 48 kHz 192k, −14 LUFS.

## Known issues
- OCR of guide subs: on very busy backgrounds `і` can read as `:`; such lines get flagged. Best accuracy when the
  user's guide subs are white with a black outline or on a dark box. Cross-check with ASR when flagged.
- Kazakh ASR (from earlier sessions, user memory): Sybyrla / Tulpar Whisper on CPU, ~2.2 min per 60 s, ~10.5 GB RAM;
  Russian loanwords may be misheard → never guess, flag.
- User's own SFX pack (`sfx_pack/`, earlier branch) is **not in this container** — ask the user to re-send the three
  SFX reference videos if needed; until then use ghost-editor's Mixkit kit.
- Environment setup script contains bare hostnames (fails with exit 127). Harmless but noisy; the user can replace it
  in environment settings (proposed fix was declined on 2026-12-05).
- ffmpeg 6.1.1 is older than upstream CVE-2026-8461 fix (MagicYUV decoder) — not used for our inputs.

## Jobs
- **j1** (2026-12-05) «Трейдингті тегін үйретемін», 29.5 s. Source 720×1280 one take; guide subs read by Claude from
  frames (tesseract fails on small yellow text); faster-whisper large-v3 (kk) for word timing via numpy input (PyAV
  `metadata_errors` bug with file paths). Edit: 3 gaps trimmed, guide band cropped, HyperFrames captions (Oswald 700,
  chest zone) + graphics ($100 counter, course cards, −$, 1 тиын crossed, ТЕГІН stamp, checklist, candles, ПОДРОБНЕЕ
  CTA). Music: Mixkit «brainiac» from 16.3 s, −31 LUFS, sidechain-ducked. SFX: 25 events, Real SFX critique PASS
  (lowest 8.3), sfx_qa all PASS, final −15.1 LUFS / −1.5 dBTP. Outputs in `jobs/j1/out/` (git-ignored).
  Open question for the user: 23.2–24.1 s guide «барлығының санын» vs ASR «барлың сағаны» — left without captions.
- **Bug fixed 2026-12-05 (user report):** voice vanished in the last 2.5 s — ffmpeg `loudnorm` (one pass, inside a
  filter graph with amix duration=first) truncated the voice stream. Never use one-pass loudnorm in a premix: measure
  LUFS, apply a fixed `volume`, then `alimiter`. QA must compare speech envelopes to the end of the file.
- **j2** (2026-12-05) «Авторлық стратегиямды тегін беремін», 27.9 s. Greeting cut, hook = punch-in on the cash.
  Graphics: day→month calendar + income line, cursor chasing a КУРС card, bank card −$, three mini cards crossed out
  (ҚАЖЕТІ ЖОҚ), «?», locked АВТОРЛЫҚ СТРАТЕГИЯ folder unlocking to ТЕГІН, ПОДРОБНЕЕ tap → paper plane → Telegram chip
  (×2), КУРС + ОБУЧЕНИЕ = ТЕГІН. Music: brainiac from 36 s. SFX 30 events, critique PASS (lowest 9.3), QA PASS.
  `tools/cut_edit.sh` now does the base cut for any job.
- **j3** (2026-12-05) «Курсқа ақша төлемей-ақ», 31.6 s. Hook = the source's own whip-pan chart→speaker. Graphics:
  BUY/SELL on a chart, cash → ТРЕЙДЕР, price tag $$$→0, guru bubbles glitching out (ҚАЖЕТІ ЖОҚ), growth bars
  КҮНІНЕ/АЙЫНА, progress 0→100 % ТЕГІН, CTA ×2. Face-tracked punch-ins (Haar, build/face.json). Music: brainiac
  from 1.0 s (d&b intro). SFX 31 events incl. Openverse clicks; critique PASS 9.9; QA PASS.
- **j4** (2026-12-05) «Тегін сигнал канал + куратор», 31.5 s. Free-items checklist → ТЕГІН stamp, crowd buying
  courses, falling НӘТИЖЕ line → receipt «ҚАЙТАРУ ✗», РОБОТ/ИНДИКАТОР ✗, signal channel with ▲▼ messages, КУРАТОР
  online + board, Telegram CTA. Music brainiac from 46 s. SFX 28 events, critique PASS 8.5 (remaining flag = hook
  whoosh over measured silence, false alarm), QA PASS. Jobs j3/j4 share `jobs/j3/build_comp_tpl.py` + per-job parts.py.
- **j5–j10** (2026-12-05 night batch, user asleep): signal-proof & free-course reels, 27–45 s each, all with the
  user's Telegram channel card (Едон трейдинг, t.me/edon_crypto, from their screenshot) at the CTA. Pipeline now:
  `tools/cut_edit.sh` → `jobs/jN/parts.py` + `tools/make_comp.py` (shared template) → HyperFrames render →
  `tools/finish_job.py` (voice chain, music, SFX by file name, critique, QA, deliverables) → `tools/kz_sheet.py`.
  Copies in `deliveries/` (git-ignored). Open caption questions listed in each `jobs/jN/brief.md`.
- **Fixed 2026-12-05:** phone videos are VFR; trim by time could add a frame per segment and concat padded audio →
  caption/SFX timing drifted up to 5 frames (j3 caught before render; j2 had ≤1 frame, j1 none). `cut_edit.sh` now
  applies fps=30 before trim → video and audio lengths equal the planned cut exactly.
- Quiet sources: compress (acompressor 3:1, -30 dB) before make-up gain; never push a limiter > ~4 dB.
- Lessons: word entrance overshoot (back.out 2.4) also closes word gaps → use back.out(1.3) + .16em margins;
  suffix after a highlighted word («TELEGRAM-ЫМА») must stay in the same word span; emoji render tiny in the
  headless renderer → draw icons as SVG.
- Lessons: keyword pulse must stay ≤ 1.05 or adjacent keywords touch; Real SFX index ids change after every
  `build_index.py` — map by searching again; give each repeat its own take (earshot `make "three variations…"`).

## Next steps (sound)
- `sfx_library/` filled 2026-12-05: 192 Openverse sounds (126 CC0, 51 CC BY → credit lines in CREDITS.md when used,
  a few PDM) + 14 earshot-made, 16 categories, indexed by Real SFX as `kz_library` (main). Wikimedia rate-limits bulk
  downloads (429) — fetch slowly. Openverse anonymous quota is shared per IP; a personal key needs the user's email.
- First real job: run the sound pipeline on the user's next reel.

## Next steps
1. User sends first source video (+ optional script and reference Reels).
2. OCR guide subs → meaning map → edit plan (hook, beats, B-roll/graphics, SFX) → render → QA gate → deliver.
3. Build a reusable Kazakh caption component (HyperFrames) from `tests/kk_hyperframes` once a real reel's style is set.
- **j17** (2026-12-08) «Бір күндік пайданы не істеймін?» — kindness reel, source from Google Drive (public link,
  drive.usercontent.google.com download works; user's chat upload limit is 30 MB). Style from ref8 (`refs/src/ref8_bauyrsak.mp4`):
  sparse two-line key-phrase captions (Montserrat 900, cream-yellow + white typewriter), long emotional takes, phone insert.
  Kazakh ASR: `d1nagul00/kazakh-whisper-turbo-ct2` (faster-whisper CT2) is much better than large-v3 → `ASR_MODEL=<path>` in
  tools/asr_chunked.py. Own comp script `jobs/j17/build_comp.py`; Kaspi receipt proof inserted (receipt № and sender blurred,
  phone numbers never shown). Music miss-you. Open: «бір гүл алсам бола ма» (models: болады ма / болма).
- **j18** (2026-12-09) giveaway reel «20 мың теңге ұтып ал», 26.2 s. User's CapCut export (28 MB, upscaled) matched by audio
  correlation to Drive source 107.4–143 → cut from the original. Motion: 0→20 000 ₸ counter + bill rain, random-pick progress
  card, whole Instagram DM as proof (both phone numbers, receipt № and sender hidden: gblur + filled box), coin burst,
  «+ ТІРКЕЛУ» tap. Music happy-times. Script `jobs/j18/build_comp.py` (edit-time based).
- **Batch 3, j19–j28** (2026-12-09): 10 talking-head trading reels, sources from a public Drive folder (`gdown --folder`,
  IMG_2659…2687.MOV, 1080p HEVC rotated). New generic pipeline:
  - `tools/b3_segs.py` (cut list from ASR words + speech energy: fillers/false starts dropped by index, silences > 0.28 s cut),
    snap to frames; `tools/cut_edit2.sh` (one ffmpeg per segment + concat; the one-graph cut OOMs on 1080p HEVC).
  - ASR: kk CT2 model + large-v3 cross-check (`asr_v3.json`); a word dropped as a "stutter" by one model can be real
    (j19 «номер») — always cross-check before dropping; recover gaps with a focused pass (j26 1.4–5.9 s).
  - `jobs/jN/spec.py` (CAPS in source time, GFX components, CTA) → `tools/b3_parts.py` → `parts.py` → make_comp (CAPFIT: one
    line, ≤21 chars auto-split) → `tools/b3_render.sh` (render --workers 3, finish with --ceiling -2.5: AAC overshoot on voice
    clipped at -1.5). `jobs/b3lib.py` validates: no overlapping graphics/captions, chip/stamp widths, every glyph present in
    Golos/Oswald (✓ and → are NOT in Oswald; ✓ not in Golos). Graphic zones: above head (y 130) or on the sweater (y 1060),
    captions at y 1390 with black stroke (white sweater).
  - QA sheet: `tools/b3_sheet.py jN` (frame 0.8 s after each graphic). Lists grow row by row (no empty panel).
- **Batch 4** (2026-12-11/12, Drive folder 1Ja93S…): 4 sources (IMG_3967 CTA, IMG_3968 profit proof, IMG_3969 unused,
  IMG_3970 359 s live giveaway) in `sources/b4/`, reference `refs/src/ref9_ad.mp4` (warm grade, lowercase captions,
  yellow keyword caps, big numbers behind subject, white end card).
  - **j29** ad reel 43.0 s from 3967+3968 (`tools/cut_multi.py` multi-source cuts with HLG→SDR + grade warm|film;
    `jobs/j29/build_comp.py` bespoke comp: counters, ДЕМО strike, VIP/+$50/20:00 behind subject via remove-background
    cutouts, Подробнее button + form card, ЖАБЫҚ ЧАТ end card with breathing hold). Music brainiac −20 dB.
  - **j30** premium «ЭФИРДЕГІ ҰТЫС» 63.8 s from 3970 (film grade, sentence captions on gradient band, countdown 1–10
    numerals synced to speech, winner lower third, call timer, closing «Балық емес — қармақ.»). Music drawing-the-sky −24 dB.
    Call SFX `sfx_library/16_notify_ding/call-pair|call-connect.wav` (earshot `make --sound notify/pair|lift`).
  - Open words: j30 «балық емес» (ASR «қал емес»), Laura's lines partly captioned; j29 «сегізінде».
  - `finish_job.py --ceiling` (−2.5 used), `build/sfx/overrides.json` gain offsets per cue time; `tools/gaps.py`
    lists quiet speech gaps to pick cut points.
- **Batch 5** (2026-12-12, Drive folder 1dBnkD…; the folder held 4 sources, not 5): IMG_4014/4015/4016/4019 (same trader,
  pink blazer, blue studio, all ads for 20:00 joint trading → «Подробнее» → form → Telegram). 7 user references in
  `refs/src/b5/r1…r7`, analysed in `jobs/b5/brief.md`. Five reels j31–j35, each in a different reference language:
  j31 step cards (r3/r4), j32 behind-subject + lime (r6), j33 explainer cards (r4/r5), j34 moody Playfair + B&W (r2/r5),
  j35 best-of typographic triads (r1). Deliveries `deliveries/b5_1_j31.mp4` … `b5_5_j35.mp4`.
  - Engine `jobs/b5/lib5.py`: hand-written caption TEXT with `|` chunks, timed 1:1 to ASR words through `build/map.json`
    (`word{n}` consumes n words, `~` hides one, `*x*` accent, `!` keyword chunk, `_` joins words). Fails loudly when
    the text and the words drift apart. Also the page skeleton, caps animation and the shared SFX map.
  - Render with `--video-bitrate 16M`: a plain `--quality delivery` render of mostly flat graphics came out at 8.6 Mbps.
  - Grades `soft` (bright studio) and `moody` added to `tools/cut_multi.py`.
  - Lesson: scaling `#cam` (punch-in) also scales behind-subject text inside it → size/position that text for the
    punched scale (j32: 250 px at top 300 under a 1.3–1.42 punch).
  - Lesson: white captions over full-screen white cards vanish → flip the caption layer's class to ink while a card is up.
  - Words flagged to the user: «жіберем», «тейкке жетті», «инфоцыгандардың», «тапқыңыз келсе», «трейдингпен»; «90–95 %» confirmed by both models.
- **SFX collection (2026-12-12):** the user sent their own SFX folder
  (https://drive.google.com/drive/folders/1VBARoQFH9cbmTuvJLPF2h2HKE0iU-YFC, 206 files) and said the sounds used so far
  are bad, so from now on everything comes from it. `tools/sfx_user_build.py` sorts the folder into
  `sfx_user/<NN_category>/*.wav` (48 kHz/24-bit, leading silence trimmed), 201 sounds:
  - whoosh 35, click 29, riser 12, subdrop 11, hit 14, digital 11, money 9, mechanical 9, fire 10, ambience 9, meme 12, …
  - `99_music_tracks` (2 songs) is excluded from the index;
  - 4 exact duplicates were skipped; «Paper Sounds Video.wav» is not audio (a 174-byte Apple plist).
  The real-sfx library `user_drive` is tier **main**; `kz_library` and `ghost_mixkit` are now **extra**. The default
  kind→sound map is `tools/sfx_user_map.json` (lib5 loads it). Default whoosh = the user's favourites «11 вуш классический
  (я его в 99% случаев использую)» and «вуш с затвором камеры». Large audio stays out of git (`sfx_drive/`, `sfx_user/`):
  `bootstrap.sh` re-downloads and rebuilds it. Test-mixed j31 with it: all 16 cues resolved from user_drive, QA passed.
  Collection names by type: Long/Normal/Short = whooshes by length, Other = deep cinematic whooshes, Marker = marker on paper.
- **Visual Intelligence agent (2026-12-14):** an autonomous motion-design research loop. The playbook is `research/AGENT.md`, the code `tools/vi/`:
  - `audit.py` re-checks every source each cycle;
  - `discover.py`: LottieFiles public GraphQL, Internet Archive CC items, Wikimedia Commons;
  - `fetch.py`: Lottie is rendered to video with Playwright + lottie-web;
  - `analyze.py`: frame sequences, with cuts, per-shot camera from RANSAC similarity on tracked corners, speed-curve shape, colour/palette, audio onsets and cuts-on-onsets; sheets of 6 frames per shot plus the first 3 s at 6 fps;
  - `kb.py`: `research/kb/techniques.json` + `TECHNIQUES.md`, with dedupe/merge, novelty, `trends.json` and `digest --for` for production;
  - `cycle.py`: run / pending / done / report.
  - **Audit 2026-12-14:** Instagram, TikTok and YouTube are NOT used. Their pages show a login wall and captcha, and their terms forbid automated collection and downloading. Vimeo, Behance and Reddit refuse with 403, Dribbble returns no content. Used: LottieFiles, Internet Archive, Commons (rate-limited 429 → slow), Motionographer and WebSearch (text only), and the user's references.
  - **First cycle:** 16 user references measured. r1–r7 were reviewed visually; the sequences of ref1–ref9 still await review (sheets committed in `research/sheets/` for the next session). 3 public works were analysed (2 Lottie, 1 IA template). KB: 42 techniques across all 10 categories. Report: `research/reports/2026-12-14.md`.
  - **Scheduled task** `trig_016ZznCrkTaP39iRqqPtq1Js`: a fresh session every Tue and Fri at 22:37 UTC, running one cycle and pushing to this branch. It stores no connectors and needs none.
  - Remotion kit `remotion/` (node_modules = symlink to OpenMontage's Remotion 4):
    - components TriadLockup, BlurWordBuild, MatteZoom (numeral matte + zoom-through into the stroke), CirclePipMorph (true circle → card) and DefocusSwap;
    - Kazakh fonts loaded via FontFace from `public/fonts`, checked on rendered stills (ӘҒҚҢӨҰҮҺІ OK);
    - render with `--browser-executable=/opt/pw-browsers/chromium-1243/chrome-linux64/chrome`.
  - Environment setup script fixed 2026-12-14: it held 3 hostnames and failed with exit 127; it is now a no-op, unproven until the next fresh container.
- **Batch 6 j36–j42 + b5 redo (2026-12-14):** 7 car reels (Drive 19AW3x…, ftt1–5, IMG_4024/4025). The user said «делай без ЦК»
  → `tools/cut_multi.py` grade `none` (matrix-only bt2020→bt709 scale, no tone-map/grade/sharpen) for j31–j42; never grade
  the trader client's footage again. Money sums / % / income promises cut out by word index (`tools/word_cut.py`).
  Engine `jobs/b6/lib6.py`. SFX gains ×0.6 (subdrop ×0.35) vs the old engine because the user's collection is louder;
  `build/sfx/overrides.json` now takes `gain_db` and `highpass`.
  b5 redo keeps the user's own CapCut soundtrack (`sources/b7/lv_*.mp4`, muxed "theirs", lag 0).
  **Phone-screen blur** (client MRB17): `tools/blur_regions.py` modes keys / auto (Telegram green) / track / auto_track /
  **yolo** (ultralytics YOLO11m COCO «cell phone», `~/.cache/yolo11m.pt`, boxes cached in `build/yolo_boxes.json`, ±4-frame
  hold, 8 % pad). The green detectors missed dark/tilted screens → yolo is the default for b5 j33–j35; j32 used keys+track.
- **j43 «ТӘУЕЛСІЗДІК КҮНІ»** (2026-12-14, school, 1920×1080, 52.5 s): `jobs/j43/brief.md`, `make_parts.py` (blue-gold grade
  — this client asked for one), HyperFrames `jobs/j43/hf/index.html` (title mask → zoom-through, whip, defocus, vertical push,
  B&W drain → archive 1986 from the user's 36995 recording 18.45–31.9 s only, year roll 1986→1991, gold sun match-cut to the
  flag, light leak, navy panel sweep, chorus, freeze + end title), sound `jobs/j43/mix.py` (per-clip measured gain, afftdn,
  sfx_user cues, `--music FILE --music-in S` ducks the song). Waiting for the user's «Мен қазақпын» audio file.
  Open words: s2 «биіктігі бен» (both models hear «бен», brief had «һәм»), s3 «азаттығын».
- **2026-12-15 b5 colour fix:** the user called the matrix-only HLG decode (grade none) «жёлтое». Fix: LUT
  `assets/luts/b5_match_capcut.cube` (quadratic fit of our renders → the user's own CapCut exports `sources/b7/lv_*`,
  median error 9/255) applied to `build/edit.mov` (backup `edit_naive.mov`; j32 cutout `cutW.webm` graded with alpha kept).
  Use the same LUT for any later iPhone-HLG job of this client.
- **2026-12-14/15 b6 j40–j42 redo:** `jobs/b6/lib7.py` (styles pro/type/cards; behind-subject type via per-segment
  `remove-background` cutouts inside #cam; zoom-blur cuts; clean list; CTA over blurred footage) + `tools/sfx_mix_simple.py`
  (peak-normalised real SFX, distinct per beat). User verdict: «type» (j41) good; glow/icon and card-heavy looks rejected as
  too busy / AI-slop → j40, j42 v3 restrained «pro» edits. Short captions (< entrance time) used to stick on screen — fixed in
  lib5.caps_js and merged in lib7.

## 2026-12-19 — colour fix (phone look)
- User: renders looked washed out ("аппақ") next to the source on their phone. Rule: **do not colour-correct**; match the phone.
- `assets/luts/phone_look.cube`: fitted from the naive iPhone-HLG matrix decode to the user's phone screenshot (IMG_4012 @1.067 s), median error <1/255.
  `tools/cut_multi.py` grade `srcwb` = this LUT. Use it for all iPhone-HLG sources.
- All 13 re-rendered with this LUT (montage/graphics/sound unchanged): b10 j49–j51, b9 j44–j48, b5 j31–j35 → `deliveries/*_жаңа_түс.mp4`
  (CRF 18 light copies, min PSNR ≥ 45 dB vs full).
- lib7 has a `pop` style (soft "bubble pop" on accent captions, from b10 refs). Drive connector can't upload >7 MB, so send videos as files in chat.
- Open: b10 j49 word checks («снр»→SNR?, «айтын курс»→«ай сайын курс»?) not yet answered.

## 2026-12-19 — new SFX library + style baseline (prep for future jobs, no re-render asked)
- User: sounds were low quality (explosion-like) → deleted `sfx_user` (old 200 files), `sfx_drive`, `sfx_library`.
  New `sfx_user/` = their pack (Drive 1gr15VhTFiOZvn5P3q9Hwn2pRKVJemtFJ, 23 files, raw in `sfx_drive2/`) + 14 CC0
  Freesound picks (earshot rank + noise floor), built by `tools/sfx_main_build.py`; candidates via `tools/fs_fetch.py`.
  `tools/sfx_user_map.json` and lib7 `POPS` point to it; real-sfx config keeps only `user_drive`. Old jobs' sfx cue files
  reference removed files (re-render them only with new cues).
- User: b9/b10 edits too plain. Baseline = b5 j31 / j33 graphic level (plates, cards, mock-ups). Written in CLAUDE.md.
