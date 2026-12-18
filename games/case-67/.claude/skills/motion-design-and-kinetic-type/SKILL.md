---
name: motion-design-and-kinetic-type
description: Use when animating DOM/CSS UI and typography in CASE №67 - typewriter text, evidence-acquired toasts, case board pin/string animations, menu transitions, chapter text reveals. Triggers - "UI animation", "kinetic type", "typewriter", "transition", "easing", "toast", "string animation", "menu motion", "micro-interaction".
---

# Motion Design & Kinetic Type (CASE №67)

## 1. Purpose
Give the DOM/CSS overlay restrained, purposeful motion that matches noir pacing: paper, ink,
typewriters, pins and string — never bouncy app-style motion.

## 2. When to use
- Animating dialogue text, toasts ("Evidence added: ..."), notebook pages, the cork board,
  menus, the final report screen.
- Motion feels cheap, too fast, too slow, or janky on mobile.

## 3. Tasks it solves
- Typewriter reveal with punctuation pauses and skip-to-end.
- Evidence card entrance (slide + slight rotation, settle), pin drop, string draw between pins.
- Screen transitions (fade through black, paper slide).
- Kinetic chapter/ending type.

## 4. Step-by-step method
1. Choose the motion's job: inform (state change), guide (attention), or mood. If none — cut it.
2. Durations: micro 120–180 ms; panels 220–320 ms; dramatic type 600–1200 ms. Exits ~30% faster than entrances.
3. Easing: `cubic-bezier(.2,.7,.2,1)` for entrances, `cubic-bezier(.4,0,1,1)` exits; no elastic/back
   except a tiny pin "settle" (≤ 2px overshoot).
4. Animate only `transform` and `opacity` (plus `clip-path`/`stroke-dashoffset` for strings).
5. Typewriter: reveal by characters using game time, ~40 chars/s default (setting), extra pause
   after `.,!?…—`; click/tap completes the line; one soft procedural key tick every 2–3 chars.
6. Board strings: SVG line from pin to pin, draw via `stroke-dashoffset`, slight sag (quadratic curve);
   confirmed deductions red string, theories dashed/grey.
7. Stagger lists by 30–50 ms, max ~6 items animated, others appear instantly.
8. Respect `prefers-reduced-motion` and the in-game reduced-motion toggle (fade-only).

## 5. Quality rules
- Motion never blocks input longer than 300 ms; everything is skippable.
- Kazakh/Cyrillic + Latin fonts are local files; no layout shift during reveal (reserve the box first).
- Text reveal must not split grapheme clusters; use `Array.from()` or `Intl.Segmenter`.
- One focal animation at a time on screen.

## 6. Common mistakes
- Animating `top/left/width` → layout thrash on mobile.
- Using CSS animation durations tied to wall clock while the game is paused.
- Typewriter re-measuring layout each char (reflow); instead render full text with hidden spans.
- Over-animating every button hover.

## 7. Tools & tech
- CSS transitions/keyframes, Web Animations API (`element.animate`) for scripted sequences.
- SVG for strings on the board; `src/ui/` components; local `@font-face`.
- Installed `motion-design` skill (LottieFiles) for principles; this skill for project specifics.

## 8. How to verify
- Playwright: screenshots mid-animation and end state; check no layout shift.
- Chrome DevTools performance (or Playwright tracing) shows no layout/paint spikes on transitions.
- Toggle reduced motion → only fades remain.
- Test RU and EN long strings in typewriter boxes.

## 9. Definition of done
- Each animation has a stated job, correct duration/easing, is skippable and reduced-motion safe.
- Only compositor-friendly properties; smooth on a mid-range Android WebView.
