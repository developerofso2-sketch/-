---
name: game-ui-ux-case67
description: Use when designing or implementing CASE №67's DOM/CSS UI overlay - HUD prompts, dialogue box, notebook/case file, evidence inventory, cork board, final report, menus, settings, touch controls, RU/EN text fit. Triggers - "UI", "UX", "menu", "HUD", "dialogue box", "inventory", "notebook", "settings screen", "touch controls", "mobile layout", "font", "button".
---

# Game UI/UX — CASE №67

## 1. Purpose
Build a readable, tactile, period-styled (1978 case file, typewriter, paper, cork) UI as a DOM/CSS
overlay above the pixel canvas, working with mouse, keyboard, touch and the Android back button.
Generic HUD rules live in the external `game-ui-ux` skill; this one is project-specific.

## 2. When to use
- Any screen or widget in `src/ui/`.
- Text overflows in RU, buttons too small on phones, focus lost, back button misbehaves.

## 3. Tasks it solves
- Layer stack: world canvas → HUD (interaction prompt, toasts) → dialogue → panels
  (notebook, evidence, board, report) → modal (pause, settings, confirm).
- Input mapping: keyboard (WASD/arrows, E/Enter interact, Tab notebook, Esc back), mouse,
  touch (virtual joystick or tap-to-move + action button), Android back = Esc.
- Settings: language RU/EN, volumes per bus, text speed, reduced motion/flicker, fullscreen.

## 4. Step-by-step method
1. Container `#ui-root` absolutely positioned over the game area; the 16:9 game area is
   letterboxed; UI uses CSS variables for scale (`--u` based on game area height).
2. Each panel is a component with `mount/unmount`, subscribes to state/events, unsubscribes on unmount.
3. A UI stack manager owns open layers; Esc/back pops the top; gameplay input is blocked while
   any panel is open.
4. Fonts: local `@font-face` (woff2/ttf in `public/fonts/`), with full Cyrillic coverage; no Google CDN.
5. All strings via `t('key')` from `src/locales/{ru,en}`; design for RU length (+20–30% vs EN).
6. Touch targets ≥ 44 CSS px; safe-area insets (`env(safe-area-inset-*)`) for Android notches.
7. Evidence UI: grid by category with icon, title, NEW marker; detail view with description and
   "present"/"pin to board" actions.
8. Accessibility: focus-visible styles, keyboard focus order, contrast ≥ 4.5:1 for body text,
   text size option.

## 5. Quality rules
- Never block the canvas with UI during free exploration except the small prompt and toasts.
- No text rendered into the 320x180 canvas (except diegetic signs in pixel art).
- No `transform: scaleX` / squashed text to fit — re-layout or wrap.
- UI state derived from game state; closing and reopening shows the same data.
- Pause menu always reachable in ≤ 1 action on every input method.

## 6. Common mistakes
- Hard-coded px sizes that break on 720p phones and 4K monitors.
- Click handlers firing through to the canvas (missing `stopPropagation`/pointer-events).
- Forgetting to restore focus after closing a modal.
- English-only layout testing; RU overflows.
- Hover-only affordances on touch devices.

## 7. Tools & tech
- DOM + CSS (grid/flex, variables, `clamp()`), SVG for board strings, local fonts.
- `src/ui/` components, `src/locales/`, input layer in `src/engine/input.ts`.
- Playwright with mobile viewports (e.g. 360x800 landscape/portrait handling) for screenshots.

## 8. How to verify
- Playwright screenshots of every panel in RU and EN at 1280x720, 1920x1080, 800x360 (phone landscape).
- Keyboard-only and touch-only (Playwright `hasTouch`) walkthrough of menus.
- Text overflow check: script scans elements for `scrollWidth > clientWidth`.
- Android: back button closes layers in order.

## 9. Definition of done
- Screen works with all input methods, both languages, all target viewports.
- Stack/back behaviour correct, accessible focus and contrast, no overflow, local fonts only.
