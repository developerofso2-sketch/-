---
name: game-qa-and-regression
description: Use when testing CASE №67 or guarding against regressions - vitest unit tests, Playwright headless playthrough, content validation, screenshot review, bug reproduction. Triggers - "test", "QA", "regression", "playthrough", "e2e", "bug", "repro", "vitest", "Playwright", "screenshot check", "before release".
---

# Game QA & Regression (CASE №67)

## 1. Purpose
Catch bugs before players do with a layered test setup: pure-logic unit tests, content validation,
and a headless Playwright playthrough that drives the real game through all chapters and endings.

## 2. When to use
- After any feature, content or refactor change; before any build for Yandex/Android.
- Reproducing and locking down a reported bug.

## 3. Tasks it solves
- Unit tests (`tests/unit`, vitest): conditions/effects, deductions, endings, save/migrations,
  camera math, flicker bounds, pixel-map validity, dB mapping.
- Content validation (`npm run check:content`): ids, locale keys RU/EN, script references.
- E2E (`tests/e2e/playthrough.mjs`, `require('playwright')`, Chromium preinstalled): boot → menu →
  new game → scripted path per chapter → board → report → ending; screenshots and console-error capture.
- Debug hooks: `window.__case67` test API (dev/test builds only) to read state, teleport, give
  evidence, skip scripts, set seed.

## 4. Step-by-step method
1. Reproduce: write the minimal failing test first (unit if logic, e2e if integration).
2. Make the game deterministic for tests: seeded RNG, injectable clock, `?test=1` flag that
   speeds text and exposes `window.__case67`.
3. E2E structure: one step list per chapter (`walkTo`, `interact`, `choose`, `pin`, `link`, `save`, `load`)
   using the test API for movement; assert state after each chapter; screenshot to `tests/e2e/out/`.
4. Collect `page.on('console')` errors and `pageerror` → fail the run on any error.
5. Cover all 3 endings via report variations; cover save/load at a mid-chapter point.
6. Run: `npx tsc --noEmit && npm test && npm run check:content && npm run build && npm run e2e`.
7. Review screenshots visually for lighting, overflow, wrong language, face-rule violations.
8. Add the bug's test to the suite permanently.

## 5. Quality rules
- Test logic, not implementation details; no sleeps — wait on game state (`waitForFunction`).
- Test API excluded from production builds (`import.meta.env.MODE`) — verify by grep in `dist/`.
- E2E runs headless in < ~5 min; flaky tests are bugs.
- Both locales exercised in e2e at least for boot + one chapter.

## 6. Common mistakes
- Fixed `waitForTimeout` causing flakes.
- E2E relying on pixel coordinates of clicks instead of test API/DOM selectors.
- Forgetting to build before e2e (testing stale `dist/`).
- Unit tests that touch real localStorage/AudioContext instead of fakes.
- Ignoring console warnings that later become crashes on Android WebView.

## 7. Tools & tech
- vitest (`npm test`), Playwright (`require('playwright')`, `chromium.launch()`), `tsx`.
- `vite preview` or Vite dev server as e2e target; `scripts/check-content.ts`.
- Installed `game-docs` skill for documenting test plans if needed.

## 8. How to verify
- All commands in step 6 exit 0.
- Screenshots folder reviewed; no console errors logged.
- New bug test fails on the old code and passes on the fix.

## 9. Definition of done
- Regression test added, full pipeline green, endings reachable, screenshots reviewed,
  test hooks absent from production bundle.
