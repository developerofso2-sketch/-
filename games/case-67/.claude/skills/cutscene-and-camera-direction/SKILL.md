---
name: cutscene-and-camera-direction
description: Use when writing or directing cutscene scripts and camera work in CASE №67 - pans, zooms, holds, room cuts, the mirror twist scene, Daniel Hale's reveal. Triggers - "cutscene", "camera pan", "zoom", "shot", "script step", "staging", "blocking", "mirror scene", "reveal", "camera shake".
---

# Cutscene & Camera Direction (CASE №67)

## 1. Purpose
Direct in-engine scenes with film language on a 320x180 canvas: deliberate shots, smooth camera,
clear staging, and scripts that are data, skippable and save-safe.

## 2. When to use
- Writing a chapter script with movement, dialogue and camera shots.
- Camera feels floaty, jittery, or reveals things outside the room.
- Key story beats: the mirror twist (double-ring burn scar), Daniel Hale's arrival, endings.

## 3. Tasks it solves
- Script steps: `moveTo`, `face`, `say` (dialogue id), `shot` (pan/zoom/hold), `wait`, `fade`,
  `setFlag`, `giveEvidence`, `music`, `sfx`, `light`, `particles`.
- Camera: exponential follow `pos += (target - pos) * (1 - exp(-k*dt))`, clamped to room bounds,
  hard cut on room change, scripted shots overriding follow.
- Staging characters for readability in top-down 3/4.

## 4. Step-by-step method
1. Write the beat list first (what the player must understand in each shot).
2. Encode it in `src/content/chapters/chNN.ts*.ts` as typed step arrays; dialogue text via ids only.
3. Shots: `{type:'pan', to:{x,y}, dur, ease:'inOutSine'}`, `{type:'zoom', scale:1→1.5, dur}`,
   `{type:'hold', dur}`. Zoom on a 320x180 buffer = render a smaller source rect then scale up;
   only use integer-ish zoom steps (1, 1.5, 2) to keep pixels crisp, or accept a brief blur-free nearest scale.
4. Camera follow: k ≈ 6–10 for walking; snap (no smoothing) on room change and after loading a save.
5. Clamp camera to room bounds after every update (also during pans) — never show void.
6. Mirror scene: slow push-in on the mirror, hold on the hand with the double-ring scar,
   lighting flicker, music drops to drone, cut to black on the realisation line.
7. Make scripts skippable: skipping applies all remaining state effects instantly and ends in the
   final positions.
8. Disable save during cutscenes or save only at step boundaries with a resumable step index.

## 5. Quality rules
- Each shot has a purpose; hold ≥ 0.6 s after a camera move before text appears.
- No camera motion during long dialogue lines; motion between lines.
- Screen shake only for physical impacts, low amplitude (1–2 px), integer offsets.
- Characters face whom they speak to; speaker visible in frame when a line starts.
- Hale's face never visible: keep camera angles and lighting so the brim shadow holds.

## 6. Common mistakes
- Linear `lerp(a,b,0.1)` per frame (frame-rate dependent) instead of `1-exp(-k*dt)`.
- Forgetting to clamp during scripted pans → black edges.
- Smoothing across room changes → camera sweeps through walls.
- Scripts using `setTimeout`; dialogue text hard-coded in scripts.
- Unskippable story scenes on second playthrough.

## 7. Tools & tech
- `src/render/camera.ts`, `src/narrative/script.ts`, `src/content/chapters/`.
- Tween/easing helpers in `src/core/math.ts`.
- `scripts/check-content.ts` validates script references (dialogue ids, evidence ids, rooms).
- Playwright timestamped screenshots for shot review.

## 8. How to verify
- Unit test: camera follow converges identically at 30/60/144 fps; clamp holds at room edges.
- Unit test: skipping any script at any step yields the same final state as playing it.
- `npm run check:content` clean.
- e2e: run the scene, capture frames at key beats, review composition.

## 9. Definition of done
- Script is data, localised, validated, skippable and save-safe.
- Camera smooth, clamped, hard-cuts between rooms; composition reviewed on screenshots.
