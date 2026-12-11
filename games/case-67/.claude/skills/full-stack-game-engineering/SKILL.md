---
name: full-stack-game-engineering
description: Use when building or changing any end-to-end feature of CASE №67 that touches more than one layer (engine loop, content data, DOM UI, audio, saves, platform adapters). Triggers - "add a feature", "wire up", "new system", "implement chapter mechanic", "end-to-end", "hook into the game loop".
---

# Full-Stack Game Engineering (CASE №67)

## 1. Purpose
Ship complete, working features across the whole TypeScript + Vite stack of CASE №67 — from the
Canvas 2D engine and content data to the DOM UI overlay, procedural audio, save data and platform
adapters — without leaving half-wired layers behind.

## 2. When to use
- A feature needs engine code + content + UI + save state (e.g. a new evidence category, a new
  interaction verb, the mirror twist scene, the final report screen).
- Something "works in dev" but breaks after reload, on Yandex, or on Android.
- You are unsure which layer owns a piece of state.

## 3. Tasks it solves
- Adding a new gameplay system (e.g. "ask about evidence" in dialogue, board deductions).
- Threading new state through `GameState` → save JSON → migration → UI.
- Wiring a content-driven event (script step, flag, chapter transition) to audio and camera.
- Making features platform-safe (pause, autosave, back button).

## 4. Step-by-step method
1. **Locate the layers.** Engine: `src/core/ + src/render/ + src/world/` (loop, input, camera, renderer, lighting,
   particles). Art: `src/art/`. UI: `src/ui/` (DOM/CSS overlay). Audio: `src/audio/`.
   Content: `src/content/` (rooms, characters, evidence, dialogues, scripts per chapter).
   Text: `src/locales/{ru,en}/*.json`. Saves: `src/save/`. Platform: `src/platform/`.
2. **Define data first.** Write/extend the TS types for the content (ids, conditions, effects).
   Content references ids only; display text lives in locale JSON.
3. **State.** Add fields to the single serialisable `GameState` (plain JSON: no class instances,
   no Maps without conversion, no functions). Bump save version + write a migration
   (see `save-systems-and-data-migration`).
4. **Logic.** Implement as pure functions where possible (`applyEffect(state, effect)`,
   `checkCondition(state, cond)`) so vitest can cover it.
5. **Presentation.** Engine draws to the 320x180 world canvas; menus/text/board are DOM in
   `src/ui/`. Never draw text-heavy UI into the pixel canvas.
6. **Feedback.** Emit events on the game event bus (e.g. `evidence:added`) that UI and audio
   subscribe to; do not call UI from logic directly.
7. **Platform.** Make sure pause/resume and autosave hooks still fire through the platform adapter.
8. **Content + text.** Add RU and EN keys, run `npm run check:content`.
9. **Tests.** Unit test the logic in `tests/unit`, extend the Playwright playthrough in `tests/e2e`.

## 5. Quality rules
- One source of truth per piece of state; UI reads state, never owns it.
- Fixed-timestep or dt-clamped update (clamp dt to ≤ 0.1 s after tab switches).
- No `any` in public types; content ids are string-literal-checked by `scripts/check-content.ts`.
- No network or file assets required at runtime except fonts bundled locally.
- Every new player-visible string exists in both `ru` and `en`.

## 6. Common mistakes
- Storing derived data (e.g. computed deductions) in the save instead of recomputing.
- Hard-coding Russian/English text in TS or HTML.
- Forgetting the save migration so old saves crash on load.
- Calling `window.localStorage` directly instead of the storage adapter.
- Reading `Date.now()` inside logic (breaks deterministic tests) — pass time in.
- Adding DOM listeners on each room load without removing them (leaks, double inputs).

## 7. Tools & tech
- TypeScript (strict), Vite (`npm run dev`, `npm run build` = `tsc --noEmit && vite build`).
- Canvas 2D at 320x180, scaled with `image-rendering: pixelated`.
- DOM/CSS overlay for UI, local `@font-face` fonts.
- Web Audio API procedural synth (no audio files).
- vitest (`npm test`), Playwright via `require('playwright')` (`npm run e2e`),
  `npm run check:content`.

## 8. How to verify
- `npx tsc --noEmit` clean; `npm test` green; `npm run check:content` green.
- `npm run e2e` reaches the feature in the headless playthrough and screenshots it.
- Save → reload → load: the feature state survives.
- Toggle tab visibility: game pauses, audio mutes, autosave written.

## 9. Definition of done
- Feature works in browser build; no console errors.
- Types, logic, content, RU/EN text, UI, audio cue and save path all exist.
- Unit + e2e coverage added; content check passes.
- Old saves still load (migration tested).
