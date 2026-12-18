# Skill routing — CASE №67 / ДЕЛО №67

Pick the project skill first (it knows this stack: TypeScript + Vite, custom Canvas 2D engine at
320x180, procedural pixel art, DOM/CSS UI, procedural Web Audio, localStorage saves, browser /
Yandex / Android-Capacitor adapters). Add an external skill for general theory.

| Task | Primary skill(s) | Supporting skill(s) |
|---|---|---|
| End-to-end feature across engine/UI/audio/save/platform | full-stack-game-engineering | game-architecture-and-code-quality |
| Module layout, refactor, code review | game-architecture-and-code-quality | game-docs |
| Yandex SDK, Capacitor, pause/mute/back button, language detect | cross-platform-single-codebase | input-systems |
| Tiles, props, characters, evidence icons (procedural pixel maps) | pixel-art-production | create-game-assets |
| Walk/idle/interact cycles, prop loops | pixel-art-animation | game-feel |
| Opening titles, chapter cards, ending cards, credits | cinematic-title-sequences | motion-design-and-kinetic-type, atmospheric-audio-design |
| Cutscene scripts, camera pan/zoom/hold, mirror twist, Daniel Hale reveal | cutscene-and-camera-direction | camera-systems, noir-lighting-and-atmosphere |
| Camera follow/clamp/room cut bugs | cutscene-and-camera-direction | camera-systems |
| Lighting overlay, glows, flicker, rain/fog/dust/smoke/steam | noir-lighting-and-atmosphere | performance-optimization-web |
| UI animation, typewriter text, board strings, toasts | motion-design-and-kinetic-type | motion-design, game-feel |
| Story, chapter beats, branching dialogue, ask-about-evidence | narrative-design-and-dialogue | dialogue-systems |
| Evidence, cork board, deductions/theories, contradictions, final report, endings | detective-game-systems | narrative-design-and-dialogue, game-ui-ux-case67 |
| Procedural sound, music states, buses, ducking | atmospheric-audio-design | audio-design |
| Menus, HUD, notebook, inventory, settings, touch controls, RU/EN fit | game-ui-ux-case67 | game-ui-ux, input-systems |
| Saves, slots, autosave, checksum/backup, migrations, Yandex cloud | save-systems-and-data-migration | save-systems |
| Room layout, interactable placement, navigation flow | level-design | pixel-art-production, noir-lighting-and-atmosphere |
| Input mapping (keyboard/mouse/touch/back) | input-systems | game-ui-ux-case67, cross-platform-single-codebase |
| Juice: interaction feedback, impact, screen shake | game-feel | motion-design-and-kinetic-type |
| Unit tests, Playwright playthrough, bug repro | game-qa-and-regression | — |
| FPS drops, GC, load time, bundle size | performance-optimization-web | performance-optimization |
| Browser/Yandex zip/Android APK builds, versioning | release-and-build-engineering | cross-platform-single-codebase, game-qa-and-regression |
| Story consistency, timeline, RU/EN parity, spoiler check | narrative-continuity-qa | narrative-design-and-dialogue, game-docs |
| Design docs, GDD, story bible, changelog | game-docs | narrative-continuity-qa |

## Skills inventory

**External — github.com/gamedev-skills/awesome-gamedev-agent-skills** (engine-neutral, installed as-is):
game-feel, game-ui-ux, audio-design, save-systems, dialogue-systems, camera-systems,
create-game-assets, performance-optimization, level-design, input-systems, game-docs.

**External — github.com/LottieFiles/motion-design-skill:** motion-design.

**Written for this project** (stack- and game-specific):
full-stack-game-engineering, cross-platform-single-codebase, game-architecture-and-code-quality,
pixel-art-production, pixel-art-animation, cinematic-title-sequences, cutscene-and-camera-direction,
noir-lighting-and-atmosphere, motion-design-and-kinetic-type, narrative-design-and-dialogue,
detective-game-systems, atmospheric-audio-design, game-ui-ux-case67, save-systems-and-data-migration,
game-qa-and-regression, performance-optimization-web, release-and-build-engineering,
narrative-continuity-qa.
(`game-ui-ux-case67` and `performance-optimization-web` carry suffixes because the external
`game-ui-ux` and `performance-optimization` folders already exist.)

**Reviewed, not installed — charlie947/motion-graphics-skills:** its skills produce marketing
videos (HTML/Three.js rendered to MP4), not in-engine animation, so they do not fit this game.
