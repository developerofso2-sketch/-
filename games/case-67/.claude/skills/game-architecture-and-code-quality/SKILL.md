---
name: game-architecture-and-code-quality
description: Use when structuring modules, refactoring, reviewing code, or deciding where new code belongs in CASE №67's custom Canvas 2D engine. Triggers - "refactor", "architecture", "code review", "clean up", "module boundaries", "scene manager", "event bus", "tech debt", "types".
---

# Game Architecture & Code Quality (CASE №67)

## 1. Purpose
Keep the custom TypeScript engine (no Phaser) small, layered and testable so that 8 chapters of
content can be added without the code rotting.

## 2. When to use
- Before adding a new module or folder.
- When a file passes ~400 lines or a function ~60 lines.
- When reviewing a diff, or when a bug came from hidden coupling.

## 3. Tasks it solves
- Deciding layer ownership (engine vs game vs content vs UI vs platform).
- Designing the scene/room manager, entity model, event bus, script runner.
- Enforcing data-driven content and pure game logic.
- Keeping TypeScript strict and the build warning-free.

## 4. Step-by-step method
1. Respect the dependency direction:
   `content (data) → game logic → engine services`; `ui` and `audio` subscribe to events;
   `platform` is injected at boot. Engine never imports from `content` or `ui`.
2. Suggested layout:
   - `src/core/ + src/render/ + src/world/` loop, time, input, camera, renderer (y-sort), lighting, particles, tween.
   - `src/art/` palettes, pixel maps, draw helpers, sprite cache.
   - `src/game.ts + src/narrative/` GameState, rooms, interaction, evidence, board, dialogue runner, script runner.
   - `src/content/` pure data per chapter; `src/locales/` text.
   - `src/ui/` DOM overlay; `src/audio/` synth + buses; `src/save/`; `src/platform/`.
3. Loop: `requestAnimationFrame` → clamp dt → `update(dt)` → `render(alpha)`; systems are plain
   objects with `update`/`render`, not a deep class hierarchy.
4. Entities: plain data + small behaviour functions; render list sorted by foot y (bottom anchor).
5. Communication: a typed event bus (`EventMap` interface) instead of cross-module calls.
6. Script runner: cutscene/dialogue steps are data interpreted by one runner with awaitable steps.
7. Refactor in small commits that keep `npm test` and the e2e playthrough green.

## 5. Quality rules
- `strict: true`, no `any` outside `src/platform/` SDK shims; no non-null `!` on content lookups —
  use `getOrThrow(id)` with a clear message.
- Pure functions for rules (conditions, effects, deductions, endings) → unit-tested.
- No globals except the single `game` composition root created in `main.ts`.
- Dispose pattern: every listener/subscription returns an unsubscribe used on room/scene exit.
- No allocation-heavy work per frame (see `performance-optimization-web`).
- Names: ids `snake_case` (`ev_ring_photo`), types `PascalCase`, files `camelCase.ts`.

## 6. Common mistakes
- UI code mutating `GameState` directly.
- Content files containing logic (functions) — keep them serialisable data.
- God-object `Game.ts` that knows every system.
- Mixing world pixel coordinates and CSS pixels without conversion helpers.
- Duplicated condition evaluators in dialogue vs scripts vs board.

## 7. Tools & tech
- TypeScript strict, Vite, vitest, Playwright, `tsx scripts/check-content.ts`.
- Optional: `tsc --noEmit --noUnusedLocals --noUnusedParameters` in review.

## 8. How to verify
- `npx tsc --noEmit` clean.
- `grep -rn "from '../ui" src/core + src/render src/game.ts` returns nothing (no upward imports).
- `npm test`, `npm run check:content`, `npm run e2e` all green after the refactor.
- Spot check: each new rule function has a unit test.

## 9. Definition of done
- Code sits in the right layer, dependencies point one way.
- No new `any`, no dead code, listeners disposed.
- All checks green; behaviour unchanged (e2e screenshots match).
