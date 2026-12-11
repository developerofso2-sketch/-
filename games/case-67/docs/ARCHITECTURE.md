# CASE №67 — Architecture

One game, one codebase, three launch targets (browser, Yandex Games, Android). Platform differences live only in
`src/platform/` and the Vite `mode`; game code, content, saves and art are shared.

## Stack
* **TypeScript + Vite** — build, dev server, `mode` = browser | yandex | android.
* **Custom Canvas 2D engine** (no third-party engine): low-res world canvas (≈320×180, integer-scaled, `image-rendering: pixelated`).
* **DOM/CSS UI layer** on top of the canvas: crisp Cyrillic typography, accessibility, scrolling panels.
* **Web Audio** procedural synthesis: no audio files.
* **Capacitor 9** for Android (WebView + `@capacitor/app` for back button and lifecycle).
* **vitest** unit tests, **Playwright** e2e playthrough and screenshots.

## Modules (`src/`)
| Folder | Responsibility |
|---|---|
| `core/` | `math` (damp, easing, seeded RNG), `events` (typed bus), `input` (keyboard / touch stick → actions) |
| `render/` | `view` (canvas sizing, integer scale), `camera` (follow, clamp, pans/zooms, hard cuts), `lighting` (darkness overlay + light cut-outs + additive glow + flicker + flashlight cone), `particles` (rain, splashes, fog, dust, smoke/steam, lightning) |
| `art/` | `palette` (master palette), `pixel` (draw helpers), `tiles` (floors/walls per style), `props` (prop library + `defineProp`), `characters` (16×24 sprites, 4 directions × idle/walk/act/talk/sit), `portraits` (40×48), `evidenceArt` (photo/object close-ups + `definePainter`) |
| `world/` | `room` (RoomDef → baked tile layer, decals, y-sorted props, lights, colliders, hotspots, NPCs, triggers), `actor` (characters, walk-to, animation, footsteps) |
| `game.ts` | room lifecycle, player control and collision, interaction focus, exits/triggers, render order |
| `narrative/` | `state` (the only saved data; conditions and effects), `script` (cutscene/event step runner, chapters) |
| `dialogue/` | dialogue runner: nodes, choices, conditions, once/hidden choices, presenting evidence |
| `investigation/` | evidence giving/studying, comparisons, board links → deductions, refutations |
| `cinematics/` | title sequence, mirror scene, train, special scenes |
| `audio/` | `engine` (buses master/music/ambience/sfx, ducking, pause), `sfx`, `ambience` presets, `music` (generative score with states) |
| `ui/` | façade `ui.ts` (say, note, choose, fade, cards, toasts…), `hud`, `journal` + evidence viewers, `board`, `menus` (title, slots, settings, pause, chapter summary, credits), `styles.css` (design system) |
| `save/` | `save` (slots, checksum, backup, migrations), `settings` (stored separately) |
| `i18n/` | key → string lookup, language detection |
| `platform/` | `browser`, `yandex`, `android` adapters behind one `Platform` interface |
| `content/` | data only: `types`, `registry` (+`extendRoom`), `characters`, `eggs`, `chapters/ch1..ch8` |
| `locales/{ru,en}/` | all text, one JSON per chapter + ui + characters |

## Rules between modules
* Content is **data**; systems read it from `content/registry.ts`. Text is never in code: keys are derived from ids
  (see `docs/CONTENT_AUTHORING.md` → Text keys).
* All progress is in `narrative/state.ts` (`GameState`), plain JSON. Nothing else is saved (settings excepted).
* Systems communicate through `core/events.ts` (toasts, evidence added, objective changed, room entered…).
* UI methods are awaitable; scripts read as a screenplay: `await ui.say(...)`.
* Platform specifics only through `platform/types.ts#Platform`.

## Data flow of an interaction
input → `game.computeFocus` (facing probe, nearest hotspot/NPC) → `game.interact` → `runSteps` / `runDialogue` →
`apply(effects)` mutates `state` → `bus` events → HUD/journal update → `room.refresh()` re-evaluates conditional props →
`ui.autosaveSoon()`.

## Render order (per frame)
baked tiles → decals → y-sorted props + actors → world particles (smoke, splashes, motes) → hint markers (if enabled) →
fog → lighting (darkness, cut-outs, glow) → screen particles (rain, lightning) → CSS film grain + vignette → DOM UI.

## Saves
`case67.save.{auto,s1,s2,s3}` + `.bak` copies. File = `{format, stateVersion, savedAt, chapter, room, playtime, sum, data}`;
checksum over `data`; on load: verify → fall back to `.bak` → migrate `version` step by step (`MIGRATIONS`) → fill new
fields with defaults. Autosave on room change, chapter start/end, after menus, on tab hide/app pause, on `beforeunload`.
Yandex: autosave text is mirrored to `player.setData` (throttled ≤ 1/min), adopted on boot if newer.

## Platform adapters
* **browser** — localStorage, visibility → pause + mute.
* **yandex** — `/sdk.js` injected only in `--mode yandex`; `YaGames.init()` with timeout (game still runs without SDK),
  `LoadingAPI.ready()` after the title is shown, `GameplayAPI.start/stop` around play vs menus/pause, `game_api_pause/resume`
  → mute and pause, `environment.i18n.lang` → language, cloud save. No ads are shown (none implemented).
* **android** — Capacitor `App.backButton` (closes the top panel → board → opens pause → exits from title),
  `appStateChange` → autosave + mute; immersive fullscreen and landscape lock in the native shell.

## Builds
`npm run build` (dist/), `npm run build:yandex` (dist-yandex/ + case67-yandex.zip), `npm run build:android` (dist-android/ →
`npx cap sync android` → `cd android && ./gradlew assembleDebug`).
