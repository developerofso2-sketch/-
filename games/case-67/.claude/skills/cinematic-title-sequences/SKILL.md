---
name: cinematic-title-sequences
description: Use when building the opening titles, chapter title cards, credits or ending cards of CASE №67 / ДЕЛО №67 inside the game (canvas + DOM, not a video file). Triggers - "title sequence", "opening", "chapter card", "credits", "logo reveal", "intro", "ending card", "main menu reveal".
---

# Cinematic Title Sequences (CASE №67)

## 1. Purpose
Create in-engine, film-noir title moments — opening, 8 chapter cards, ending cards and credits —
that set the tone of Greywood 1978 without pre-rendered video or audio files.

## 2. When to use
- Opening sequence before the main menu or on New Game.
- Chapter transitions ("Chapter 3 — ..."), the three ending cards, credits roll.

## 3. Tasks it solves
- Composing pixel scenes (rain over the city, case file folder, typewriter stamp "ДЕЛО №67").
- Timing title text with procedural music stings.
- Bilingual titles (RU / EN) that both fit and look intentional.
- Skippable, resumable sequences that never block saves.

## 4. Step-by-step method
1. Write the sequence as a script in `src/cinematics/scenes.ts*.ts` (steps: `shot`, `wait`,
   `text`, `sfx`, `music`, `fade`) executed by the cutscene runner.
2. Visual layer: world canvas renders a low-res backdrop (city skyline, rain particles, sodium lamps);
   DOM overlay renders typography (local fonts, letter-spacing, typewriter reveal).
3. Beat structure (opening, ~20–35 s): black + rain sound → city establishing pan → case folder
   close-up → stamp "CASE №67" / "ДЕЛО №67" with impact sting → subtitle "Greywood, 1978" → menu.
4. Chapter card (~3–4 s): fade to black, chapter number, title, hold, fade in to first room.
5. Sync: timestamps come from the script; audio stings triggered by the same step, not by setTimeout.
6. Skip: any input after 1 s offers skip; second press skips to the end state of the sequence
   (all flags/effects applied).
7. Localisation: text keys `titles.chapter_3.title` in `src/locales/{ru,en}/titles.json`;
   check the longer language for fit.

## 5. Quality rules
- One idea per card; maximum 2 lines; generous hold (reading time ≥ 1.5 s + 60 ms/char).
- Typography restrained: serif/typewriter feel, no rainbow effects, no bouncy easings.
- Never show Hale's face, even in silhouette close-ups.
- Respect reduced-motion setting (replace pans with cuts/fades).
- Works at all aspect ratios: letterbox within the 16:9 game area.

## 6. Common mistakes
- Sequences driven by `setTimeout` that desync when the tab is hidden.
- Unskippable openings on replay.
- Title text burned into pixel canvas → blurry scaling and untranslatable.
- Overlong logo animations that delay the first interaction.

## 7. Tools & tech
- Cutscene runner + camera shots (`cutscene-and-camera-direction`).
- DOM/CSS animations (`transform`, `opacity`, `clip-path`) in `src/cinematics/scenes.ts`.
- Procedural audio stings via the music bus (`atmospheric-audio-design`).
- Playwright screenshots at fixed timestamps for review.

## 8. How to verify
- Run the sequence in RU and EN, screenshot each card at mid-hold.
- Skip at random times → state equals the non-skipped end state (unit-test the runner).
- Hide tab mid-sequence → resumes in sync.
- Check on narrow (phone) and wide viewports.

## 9. Definition of done
- Opening, chapter cards, endings and credits scripted, skippable, localised.
- Audio and text in sync; reduced-motion respected; no face shown.
