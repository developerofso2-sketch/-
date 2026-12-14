# Visual Intelligence agent — playbook

An autonomous research loop that keeps a library of motion-design techniques (`research/kb/`) growing, so every
edit starts from fresh, verified craft knowledge. The user is not an operator: they never send references for it,
never log in anywhere, never run anything. A scheduled cloud session runs this playbook; progress lives in git.

## Hard rules
1. **Audit first, every cycle** (`tools/vi/audit.py`). Never say Instagram/TikTok (or any source) is connected unless
   this cycle's audit marks it USED. Today Instagram, TikTok and YouTube are *not used*. Their pages put content
   behind a login wall and captcha, and their terms forbid automated collection and downloading. If that ever
   changes, record it in the audit. Do not work around it.
2. No passwords, no user accounts, no captcha solving, no rotating IPs or user agents to evade limits, no downloading
   where the source's terms forbid it. Honour `Retry-After`.
3. **Motion, not thumbnails.** A technique may enter the KB only from a frame *sequence* you looked at (sheets from
   `analyze.py`: 6 frames across every shot + the first 3 s at 6 fps) together with the measured numbers. Record
   `frames_seen` honestly.
4. **Never invent a work.** Every evidence key must exist in `research/kb/seen.json` with its URL and licence.
5. Text-only sources (web search, Motionographer articles) may inform the *trend notes* of a report, marked as text,
   never as an analysed motion work.

## One cycle (≈ 30–60 min of a session)
```bash
bash bootstrap.sh                      # tools, fonts, SFX (idempotent)
python3 tools/vi/cycle.py run --n 4    # audit -> discover -> fetch -> analyse -> research/pending.json
python3 tools/vi/cycle.py pending      # works waiting for a visual review, with their sheet paths
```
For each pending work:
1. Read its `research/analyses/<slug>.json`: shots, camera type, speed curves, colour, palette, audio, cut-on-onset ratio.
2. **Look at its sheets** (Read tool on the jpgs). Decide whether there is real craft in it. A plain stock background
   loop or a non-motion film is noted and skipped.
3. Write the techniques you actually saw to `research_cache/obs/<slug>.json`. Follow the schema in `tools/vi/kb.py`:
   - name, one of the 10 categories, and a description of the motion over time;
   - a recipe with numbers: durations, eases, offsets, colours, and HyperFrames/GSAP or Remotion terms;
   - evidence: key, t0, t1, frames_seen.
4. `python3 tools/vi/kb.py add research_cache/obs/<slug>.json` (merges near-duplicates, scores novelty), then
   `python3 tools/vi/cycle.py done <key>`.

Then:
```bash
python3 tools/vi/kb.py dedupe
# optional: 1–3 WebSearch queries on current motion-design trends -> research_cache/notes.md (text, with URLs)
python3 tools/vi/cycle.py report --notes research_cache/notes.md   # research/reports/<date>.md
git add research tools/vi && git commit -m "Visual research cycle <date>" && git push
```

## The 10 analysis dimensions
motion_design · kinetic_typography · transitions · camera_movement · masking · compositing · color_grading ·
sound_design · timing · visual_hierarchy

## Production integration (every new edit job)
Before designing any edit:
```bash
python3 tools/vi/kb.py digest --for "<job words: talking head, ad, numbers, list, dark, …>" --n 12
```
Pick 3–6 techniques that serve this content. Write their ids into the job's `brief.md` with the reason each one
earns its place, then build them **originally**: new layout, colours and timing for this video. Never copy a
reference frame-for-frame. Build in HyperFrames, or in Remotion with the kit in `remotion/` (Kazakh fonts, verified).

## Files
| Path | What |
|---|---|
| `research/audit.json` | latest capability audit |
| `research/queue.json` | candidates of the last discovery |
| `research/pending.json` / `reviewed.json` | works waiting for review / reviewed log |
| `research/analyses/*.json` | measured analyses (one per work) |
| `research/kb/techniques.json` / `TECHNIQUES.md` | the knowledge base (machine / human) |
| `research/kb/seen.json` | every analysed work: url, licence, frames, date (dedupe + provenance) |
| `research/kb/trends.json` | observations per category per month |
| `research/reports/<date>.md` | cycle reports |
| `research_cache/` (not in git) | downloaded media, sheets, observation drafts |
