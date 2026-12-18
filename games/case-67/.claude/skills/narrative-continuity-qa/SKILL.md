---
name: narrative-continuity-qa
description: Use when checking CASE №67's story for consistency across 8 chapters - timeline, names, facts, evidence availability, foreshadowing of the mirror twist, Thomas vs Daniel Hale, endings, RU/EN parity. Triggers - "continuity", "plot hole", "consistency check", "timeline", "lore check", "story bible", "contradiction in story", "translation mismatch", "spoiler leak".
---

# Narrative Continuity QA (CASE №67)

## 1. Purpose
Keep a mystery fair and coherent: every fact, name, date, clue and reveal must agree across
chapters, dialogues, evidence texts, scripts and both languages — a detective story with plot holes
collapses.

## 2. When to use
- After writing or editing any chapter, dialogue, evidence text or ending.
- Before a release; when players or testers report "that doesn't add up".

## 3. Tasks it solves
- Maintaining a story bible (`docs/story-bible.md`): characters, ages, addresses, dates in 1978,
  relationships, the killer's double-ring symbol, what each character knows and when.
- Fact ledger: for each fact, where it is first revealed (chapter, node/evidence id).
- Fairness audit: twist foreshadowing (Thomas's burn scar) present and not prematurely spoiled.
- Thomas Hale vs Daniel Hale distinction (names, pronouns, who knows what, final chapter only).
- RU/EN parity of meaning, names, dates and numbers.

## 4. Step-by-step method
1. Extract: write/run a small `tsx` script that dumps all dialogue nodes, evidence texts and script
   lines per chapter in reading order from `src/content` + `src/locales/{ru,en}` into plain text.
2. Check against the story bible: names/spellings (Greywood, Hale, ДЕЛО №67), dates, weekdays,
   times of day, locations, weather continuity (rain scenes), 1978 tech level.
3. Knowledge check: no character (including Hale's inner voice) refers to a fact before the player
   could have learned it — compare with the fact ledger and the conditions on each node.
4. Evidence check: every evidence mentioned in dialogue is obtainable before that node; categories
   fit (a testimony isn't filed as physical).
5. Twist audit: list every seed of the scar/ring symbol; confirm ≥ 3 seeds before the mirror scene and
   no explicit reveal before it. Hale's face never described or shown.
6. Daniel Hale: appears only in the final chapter; references earlier are deliberate and consistent.
7. Endings: each of the 3 endings follows logically from report choices; no ending contradicts facts.
8. Parity: compare RU vs EN for each key — numbers, names, dates, negations identical in meaning.
9. File issues as a list `[chapter][id] problem → fix`, fix in content/locales, rerun `npm run check:content`.

## 5. Quality rules
- Fair-play mystery: all clues for the true solution are available to the player before the report.
- No spoilers in chapter titles, evidence names or UI toasts.
- One canonical spelling per name in each language; transliterations fixed in the bible.
- Fixes must not change gameplay logic unintentionally — rerun tests.

## 6. Common mistakes
- Fixing text in one locale only.
- Retconning a fact in a later chapter without updating early references.
- Hale's inner monologue knowing the twist too early.
- Dates that contradict weekdays or the chapter order.
- Evidence description revealing more than the moment it is found.

## 7. Tools & tech
- `src/content/`, `src/locales/{ru,en}/`, `scripts/check-content.ts`, `tsx` dump scripts.
- `docs/story-bible.md` and fact ledger (create if missing when the user asks for docs).
- Installed `game-docs` skill for document structure.

## 8. How to verify
- Dump-and-read pass done for both languages; issue list empty or resolved.
- `npm run check:content` and `npm test` green after fixes.
- e2e playthrough for each ending still passes.

## 9. Definition of done
- No unresolved continuity, knowledge-order, parity or spoiler issues; story bible updated;
  twist fairly seeded; all checks green.
