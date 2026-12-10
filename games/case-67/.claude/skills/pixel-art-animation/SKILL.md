---
name: pixel-art-animation
description: Use when animating procedural pixel sprites in CASE №67 - walk/idle/interact cycles, 4-direction characters, prop animation (flickering signs, steam, doors, rain on windows). Triggers - "walk cycle", "idle animation", "frames", "sprite animation", "direction facing", "animate prop", "jitter", "foot sliding".
---

# Pixel Art Animation (CASE №67)

## 1. Purpose
Give characters and props readable, low-frame-count animation that fits a slow, heavy noir mood,
built from code-defined frames of 16x24 characters with a bottom-centre anchor.

## 2. When to use
- New character or new direction/frame set.
- Animation looks floaty, jittery, or feet slide over the floor.
- Adding animated props (neon sign, ceiling fan, dripping pipe, typewriter).

## 3. Tasks it solves
- Frame sets: `idle` (2–4 frames), `walk` (4 frames), `interact` (2–3 frames) × 4 directions
  (down, up, left, right — right may mirror left only if the design is symmetric).
- Timing tables per animation, speed coupled to movement.
- Event frames (footstep sound, interaction hit frame).

## 4. Step-by-step method
1. Define frames as pixel maps that share the same 16x24 box and foot baseline (row 23).
2. Build from a base pose + per-frame diff helpers (offset legs/arms) to avoid copy drift.
3. Timing: walk 4 frames at ~8 fps for walking speed ~40 px/s; idle 2–3 frames at 2–3 fps with
   long holds (breathing, coat sway, cigarette smoke particle). Interact: anticipation → hit → hold.
4. Tie walk frame advance to distance moved (`frame = floor(distAccum / stepPx) % 4`) to stop foot sliding.
5. Facing: pick from the dominant input axis; keep last facing when stopped.
6. Mark event frames in data (`events: { 1: 'footstep', 3: 'footstep' }`) → audio bus picks surface sound.
7. Props: small loops with irregular timing (neon flicker uses random hold lengths, not a sine).
8. Bake each frame once into the sprite cache; animation just selects an index.

## 5. Quality rules
- Position always rounded to integers; the anchor never moves between frames.
- Hale's head = hat + brim shadow in all frames/directions; no face pixels even in "up" or "turn".
- Silhouette changes between walk frames must be visible at 1x (legs/coat tail).
- No more frames than needed: noir pacing favours holds over motion.
- Animations pause with the game (use game dt, not wall-clock time).

## 6. Common mistakes
- Different baselines per frame → bobbing/jitter.
- Time-based walk frames when speed changes → foot sliding.
- Mirroring sprites with asymmetric details (badge, holster) → side swaps.
- Using `performance.now()` so animation keeps running during pause/cutscene freeze.

## 7. Tools & tech
- `src/art/sprites/characters/*.ts` frame maps, `src/engine/animation.ts` (clips, events).
- Canvas 2D sprite cache; `ctx.scale(-1,1)` mirroring only for symmetric sprites.
- Playwright: capture a strip of frames for review; vitest for frame/box consistency.

## 8. How to verify
- Unit test: every frame of a clip has the same size and non-empty row 23 (feet).
- Debug overlay showing anchor point and frame index.
- Record a short Playwright clip (sequential screenshots) of walking in 4 directions.
- Footstep events fire at the right frames (check audio event log in dev).

## 9. Definition of done
- All 4 directions × walk/idle/interact present for the character.
- No foot sliding, no jitter, face rule kept, event frames wired to audio.
