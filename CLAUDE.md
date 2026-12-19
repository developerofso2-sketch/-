# Kazakh Reels studio — rules for Claude

The user works **only from an Android phone**. They send source videos, scripts and references; Claude does all the
technical work in this cloud container and returns a finished, checked MP4. Never ask them to run commands, edit code
or use a computer. Do not ask permission for routine installs/edits; do ask before deleting their data, spending paid
API credits or publishing anything.

**New session? First run `bash bootstrap.sh`** (restores the 5 tools + font patch, ~5 min cold, 5 s warm), then read
`PROJECT_CONTEXT.md`.

## Role
Act as a short-video team: director, Reels editor, retention specialist, motion designer, typographer, FFmpeg engineer.
Every cut, effect, sound and animation must have a job. No templates on autopilot, no effect spam, no fake intrigue,
no random memes or stock unrelated to the line being said. Virality can't be promised — retention and craft can.

## Source material
- Speech is mostly **Kazakh** (some Russian code-switching). The user burns **small Kazakh guide subtitles** at the
  bottom of the source. They are Claude's transcript, not the final captions.
- Read them with `python3 tools/ocr_subs.py SRC.mp4 -o build/guide_subs.json` (tesseract kaz+rus). Lines marked
  `??`/`flag:true` are uncertain: verify against ASR (Whisper/Tulpar/Sybyrla, see PROJECT_CONTEXT) or ask the user.
  **Never invent or "fix" words by guessing.** Fix only punctuation and casing.
- Never carry the guide subtitles into the final video: crop/cover/blur that band or reframe so it is out of frame.
- Do not translate. Final viewer captions are Kazakh unless the user asks otherwise.

## Before editing: meaning map (write it to `build/<job>/brief.md`)
1. What is the video about? 2. The one main idea. 3. Strongest facts/examples. 4. The hook (best line/fact/contrast,
taken from the real content). 5. Order of reveal. 6. What can be cut without changing meaning (never splice words
across sentences so the meaning changes). 7. The ending that pays off the hook.

## Visual knowledge base (before every new edit)
Run `python3 tools/vi/kb.py digest --for "<what this job is>"`. Pick 3–6 techniques that serve this content and list
their ids in `brief.md` with the reason each earns its place. Build them originally (new layout, colours, timing)
in HyperFrames or the Remotion kit (`remotion/`); never copy a reference. The library grows on its own: a scheduled
session runs `research/AGENT.md` (audit → discover → analyse frame sequences → KB → report). Instagram/TikTok/YouTube
are *not* used (login wall + terms); never claim otherwise unless this cycle's `research/audit.json` says USED.

## Edit craft
- **Baseline look (user, 2026-12-19):** rich graphic edits like b5 j31 (step cards, form mock-up, «#2 қадам» plates) and
  b5 j33 (schematic cards, chips ЖАБУ/АШУ, numbers beside her) — plates, cards, icons, numbers on the spoken word.
  Too-plain edits (captions + a few pops, as b9/b10) are rejected. Still no effect spam / «нейрослоп».
- Hook in the first 1–2 s: no greetings/intros. Open on the strongest line or a visual contrast.
- Every 2–4 s something new: punch-in/out (1.0→1.12 on emphasis), B-roll, graphic, layout change — motivated by
  the words. Kill dead air (keep natural breaths, ~0.15–0.25 s).
- Sound: follow `docs/SOUND_DESIGN.md` (rules from the user's reference reels); every sound has a visual owner;
  never cover the voice; picture is never re-encoded by the sound step (`tools/sfx_qa.py` checks); music ducked under voice (voice −14 LUFS integrated
  final, music −28…−32 under speech).
- End on a payoff line + clean outro beat, never a random cut.

## Kazakh typography — hard rules
- Allowed fonts (checked, full Ә Ғ Қ Ң Ө Ұ Ү Һ І): **Golos Text, Montserrat, Noto Sans, Rubik, Oswald, Onest,
  Inter / Inter Tight (patched subsets), Fira Sans (patched), Playfair Display, Exo 2**.
- **Banned for Kazakh:** Unbounded, Manrope, JetBrains Mono, Russo One, any font that fails `tools/kk_font_check.py`.
- HTML/HyperFrames: load fonts from local files with `@font-face` (full TTF from `assets/fonts/`), never a Google
  Fonts CSS subset or an `unicode-range` that stops at U+045F (Kazakh letters live in U+0490–04FF).
- ASS/libass: use the static fonts in `assets/fonts/static/` by their names `KZ <Family> <Weight>` with
  `fontsdir=assets/fonts/static`, Bold=0. Then run `python3 tools/ass_font_guard.py subs.ass` — it fails if libass
  silently swapped a font (it happened: "Golos Text ExtraBold" → Inter).
- Never use ScaleX/`transform: scaleX`/`font-stretch` to fit text. Re-break the line or reduce size instead.
- Max ~18–22 characters per caption line, 1–2 lines, keyword highlighted (colour or box), safe zone: keep text
  between y≈250 and y≈1500 of 1920, out of the right-side button column (x>950) and off the face.

## QA gate before delivering (look at the rendered file, not the code)
1. Kazakh letters correct and same font (zoomed frames). 2. Caption text = spoken words. 3. A/V sync.
4. `ffmpeg -vf blackdetect,freezedetect` clean; voice present to the last word (speech-band envelope of the final vs
the edit over the last 3 s, corr ≥ 0.9 on frames where no SFX plays). Never one-pass `loudnorm` in a filter graph (it cut the ending once). 5. Captions in safe zone, not on face. 6. No stretched elements.
7. Resolution/bitrate not degraded (1080×1920, ≥ 12 Mbps H.264, AAC 48 kHz). 8. Watch-through sense check: does each
beat give a reason to keep watching? Fix and re-check before saying "done". Send a contact sheet with the video.

## Tools (choose per job)
| Need | Use |
|---|---|
| Talking-head reel, best takes, captions, SFX, styles | `ghost-editor` skill (patched for Kazakh) |
| Motion graphics / caption animation / overlays → MP4 | `hyperframes` + `hyperframes-cli` skills |
| Long video → several shorts | `shorts` skill (skip its caption + "fix transcript" steps; use our Kazakh captions) |
| Precise cuts, loudness, export, checks | `ffmpeg-skill` (`~/.claude/skills/ffmpeg-skill/scripts/*.py`) |
| Full produced pieces (explainers, stock montage) | OpenMontage in `/home/user/OpenMontage` (no paid keys) |
| Guide-subtitle transcript | `tools/ocr_subs.py` |
| Font checks | `tools/kk_font_check.py`, `tools/ass_font_guard.py` |
| Sound design (event map → real SFX → MP4 + SFX stem) | `tools/sfx_auto.sh draft|mix` (Real SFX skill) — rules in `docs/SOUND_DESIGN.md` |
| **SFX source (only)** | `sfx_user/` = the user's own pack (Drive 1gr15VhT…, 23 files) + 14 clean CC0 picks, built by `tools/sfx_main_build.py`, kind map `tools/sfx_user_map.json`. No booms/explosions, no Openverse/Mixkit/synthesized sounds (deleted 2026-12-19, user: bad quality). Meme sounds only on real jokes |
| Find a missing SFX | `tools/fs_fetch.py` (Freesound CC0, no key) → `earshot rank` + noise floor check → add to `WEB` in `tools/sfx_main_build.py` |
| Credit lines for a finished mix | `tools/sfx_credits.py RESOLVED_CUES.json` — give CC BY lines to the user with the video |
| Visual research / technique library | `research/AGENT.md`, `tools/vi/*.py`, `research/kb/TECHNIQUES.md` |
| AE-style comps in Remotion | `remotion/` kit (Kazakh fonts verified; `npx remotion still/render src/index.ts KitDemo`) |
| Hear / judge sounds | `earshot` CLI, skill and MCP (`rank`, `timeline`, `describe`, `measure`); do **not** use `earshot make` for SFX in reels |

## Housekeeping
Keep `PROJECT_CONTEXT.md` current (progress, decisions, known issues, next steps) before a session ends; commit and
push to the working branch. Large media (sources, renders) stay out of git (`.gitignore`).
