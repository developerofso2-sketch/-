# CASE №67 — Game Design Document

**Genre:** psychological noir detective, narrative adventure, exploration. **View:** top-down 3/4 pixel art.
**Platforms:** browser, Yandex Games, Android (one build). **Languages:** Russian (primary), English.
**Session:** 8 chapters, each 20–40 minutes for a careful player; full playthrough ≈ 3–5 hours (see PRODUCTION_PLAN.md
for the honest gap to the 10–12 h target).

## Concept
Greywood, 1978. Four people vanished; each door is marked inside with two chalk rings. Detective Thomas Hale gets Case 67
and slowly realises the case is about the 1958 mill fire — and about himself: the burn scar on his shoulder is the sign.

## Core loop
1. A new task / lead (objective in the HUD, journal).
2. Explore rooms; notice details yourself (only the object in front of Hale gets a prompt; hint dots are an opt-in setting).
3. Examine / take / read / listen; evidence arrives as cards (document, newspaper, photo, audio tape, testimony, object, note).
4. Study evidence in viewers: turn pages, zoom photos and **tap the details** (hidden hotspots), play tapes.
5. **Compare** two pieces of evidence in the journal; **link** cards with thread on the **board**.
6. Links that match produce **conclusions** (versions). Plausible wrong versions are accepted silently and can be
   **refuted** later by new evidence.
7. Talk: topics, revisiting topics, presenting evidence, hidden lines behind conditions, trust.
8. Decisions (Nora, Gus, the 1971 file, the scar, Owen, the final report) change later lines, epilogue and the ending.
9. New rooms and chapters open.

## Systems
| System | Where | Notes |
|---|---|---|
| Movement | `game.ts` | walk/run, sliding along corners, keyboard, virtual stick |
| Interaction | `game.ts`, `world/room.ts` | facing probe, context verbs (Осмотреть, Взять, Прочитать, Прослушать, Говорить, Открыть, Войти, Снять трубку) |
| Evidence | `investigation/`, `ui/journal.ts` | 10 categories, id, name, description, source, time, people, places, events, importance, study state, reinterpretation after the twist |
| Board | `ui/board.ts` | pan/zoom/drag, tray of unpinned evidence, threads, conclusion cards, refuted versions, questions panel |
| Dialogue | `dialogue/runner.ts` | multi-line nodes, choices (ask/say/leave/accuse), once, conditions, effects, evidence presentation, trust |
| Scripts / cutscenes | `narrative/script.ts` | reusable steps: camera pans/zooms, actor moves, cards, fades, letterbox, sound, branches |
| Journal | `ui/journal.ts` | Case (objectives per chapter, conclusions, secrets count), Evidence (filters, sorting, statuses), People (bios unlock), Places |
| Saves | `save/` | 3 slots + autosave, checksum, backup, migrations, cloud copy on Yandex |
| Settings | `ui/menus.ts` | language, 4 volume sliders + mutes, text speed/size, skip read lines, hints level, reduce flicker/motion, film grain, run toggle, touch side and size |
| Audio | `audio/` | ambience presets per room, generative score with states, synthesized SFX, mute on pause/hidden |

## Progression
Each chapter's objectives are listed in `content/chapters/chN.ts`. Required board questions gate progression; optional
ones deepen understanding and change epilogue/ending options (the hidden fourth ending needs two optional conclusions).

## Endings
A — name Daniel; B — name himself; C — leave the case open (loop); D (hidden) — write the nine names of the dead.
Epilogue cards reflect five decisions. No ending answers who survived the fire.

## Accessibility
Text never only colour; scalable text; adjustable text speed; skip seen lines; reduce flicker/motion; subtitles are the
text itself (no voice acting); full keyboard and touch support; no time pressure anywhere.
