---
name: noir-lighting-and-atmosphere
description: Use when working on lighting, darkness, glows, flicker, rain, fog, dust, smoke and steam in CASE №67's Canvas 2D renderer. Triggers - "lighting", "light overlay", "darkness", "lamp", "glow", "flicker", "rain", "fog", "particles", "mood", "atmosphere", "too dark", "too bright".
---

# Noir Lighting & Atmosphere (CASE №67)

## 1. Purpose
Make Greywood feel like 1978 noir: deep shadows, pools of sodium/tungsten light, wet streets, smoke
and steam — using a dark overlay canvas with radial cut-outs, additive glows, flicker and particles.

## 2. When to use
- New room lighting setup or mood change (night, blackout, interrogation lamp).
- Scenes are unreadable, flat, banded, or too expensive.
- Adding weather/particles.

## 3. Tasks it solves
- Light definitions per room in content: `{x,y,radius,color,intensity,flicker?,cone?}`.
- Darkness overlay composition and additive glow pass.
- Flicker patterns (failing bulb, neon, candle) and scripted light events.
- Particle systems: rain, fog, dust, smoke, steam with pooling.

## 4. Step-by-step method
1. Render order on the 320x180 buffer: tiles → y-sorted entities → particles (behind/front split) →
   lighting overlay → additive glows → front particles (rain streaks) → DOM UI.
2. Lighting overlay: a separate 320x180 canvas, fill with ambient darkness (`rgba(5,6,12,0.82)` style,
   per-room). For each light, `globalCompositeOperation='destination-out'` with a radial gradient
   to cut the hole. Then draw the overlay on top of the world.
3. Glows: `globalCompositeOperation='lighter'` small radial gradients tinted warm (sodium amber) or
   cold (rain blue) at lamp positions, low alpha.
4. Quantise light falloff into 3–4 steps or dither to keep it pixel-styled and avoid banding.
5. Flicker: smoothed noise + occasional dropouts (`intensity *= rng() < 0.02 ? 0.2 : 1`), seeded per light.
6. Particles: fixed-size pools, struct-of-arrays or reused objects; rain as 1x3 slanted lines with
   splash sprites at ground; fog as large slow low-alpha blobs; steam rising from grates.
7. Light the player: a soft personal light radius small enough to keep the noir contrast.
8. Cache static light holes per room when lights do not flicker; redraw only animated ones.

## 5. Quality rules
- Interactables and exits must remain readable (min contrast; optional subtle rim glow when near).
- Maximum 1 warm + 1 cold dominant tint per room; accent red only for story-critical items.
- Flicker never exceeds 3 strong flashes per second (photosensitivity); setting to reduce flicker.
- Hale's brim shadow is stable under any light — never light his face.
- Particles pause with the game and respect a "reduced effects" option.

## 6. Common mistakes
- Creating gradients every frame for static lights (perf); allocating particles per frame.
- Overlay sized to the screen instead of the 320x180 buffer → blurry and slow.
- Forgetting to reset `globalCompositeOperation` to `source-over`.
- Pure black ambient → player can't navigate; gameplay readability loses to mood.
- Lights in world coords not offset by camera.

## 7. Tools & tech
- `src/render/lighting.ts`, `src/render/particles.ts`, room light data in `src/content/chapters/`.
- Canvas 2D composite ops `destination-out`, `lighter`; offscreen canvases.
- Seeded RNG for deterministic flicker (stable screenshots in tests).

## 8. How to verify
- Playwright screenshots of each room in normal and reduced-effects mode; check readability.
- Perf: frame time under budget with max rain + all lights (see `performance-optimization-web`).
- Unit test flicker function: bounded 0..1, flash-rate limit.
- Visual check on a phone-sized viewport (dark scenes look darker on mobile).

## 9. Definition of done
- Room has defined ambient, lights, glows, particles; readable and on-mood.
- Within perf budget; flicker safe; composite state reset; reduced-effects works.
