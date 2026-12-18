---
name: performance-optimization-web
description: Use when CASE №67 stutters, drains battery, loads slowly or exceeds bundle size on web, Yandex or Android WebView - Canvas 2D render cost, lighting/particles, GC, DOM UI, Web Audio voices, Vite bundle. Triggers - "slow", "lag", "fps drop", "stutter", "jank", "performance", "memory leak", "bundle size", "load time", "battery".
---

# Performance Optimization — Web (CASE №67)

## 1. Purpose
Hold a steady 60 fps (≥ 30 fps on low-end Android WebView) and fast loading for a Canvas 2D +
DOM + Web Audio game, by measuring first and fixing the real hotspot.
Generic engine advice lives in the external `performance-optimization` skill.

## 2. When to use
- Frame time spikes, rain/lighting heavy rooms slow, long sessions get slower, slow first load.

## 3. Tasks it solves
- Render budget on the 320x180 buffer: tiles, y-sort, lighting overlay, glows, particles.
- Garbage reduction in the update loop.
- DOM overlay cost (layout thrash, too many nodes on the board).
- Audio node leaks / voice explosion.
- Bundle size and load time (Yandex requires fast first frame).

## 4. Step-by-step method
1. Measure: dev FPS/frame-time overlay with per-system timings (`performance.now()` around update,
   world, lighting, particles, UI). Use Playwright tracing or Chrome performance profile; test with
   CPU throttling 4x.
2. Static layers: pre-render each room's tile layer to an offscreen canvas once; redraw only on change.
3. Sprites: baked canvases from the sprite cache; `drawImage` with integer coordinates; no per-frame
   `getImageData`/`putImageData`.
4. Lighting: cache gradients/light-hole stamps per radius; redraw overlay only if lights or camera
   moved; keep overlay at 320x180.
5. Particles: fixed pools, cap counts by quality preset (low/med/high), cull outside view.
6. Y-sort: insertion sort on a nearly-sorted array each frame, no new arrays.
7. Avoid allocations in hot loops (no closures/objects/array spreads per frame); reuse vectors.
8. DOM: update text/classes only on change; animate transform/opacity; board pins virtualised if many.
9. Audio: voice caps per sound, disconnect on ended; one shared noise buffer.
10. Bundle: dynamic import for platform adapters and heavy UI panels; check `vite build` report;
    fonts subset only if Cyrillic+Latin coverage preserved.
11. Pause rAF work when hidden (platform pause) to save battery.

## 5. Quality rules
- Budget: update ≤ 4 ms, render ≤ 6 ms on mid-range phone; zero long tasks > 50 ms during play.
- No regressions without measurement before/after numbers.
- Quality preset auto-downgrades particles/glows if average frame time > 20 ms for 3 s.
- Visual result identical at "high" after optimisation (compare screenshots).

## 6. Common mistakes
- Optimising without profiling; scaling the full-size display canvas instead of the 320x180 buffer.
- `ctx.save/restore` and `filter`/`shadowBlur` per sprite (very slow).
- Creating `CanvasGradient` per light per frame.
- Leaving dev overlays/test API in production.
- Running at device-pixel-ratio-sized canvas for the world (unnecessary; scale with CSS).

## 7. Tools & tech
- Chrome DevTools / Playwright `context.tracing`, CDP `Emulation.setCPUThrottlingRate`.
- `performance.now()`, `performance.memory` (Chromium), dev overlay in `window.__case67 (src/main.ts)`.
- Vite build output, `rollup-plugin-visualizer` if needed (dev only).

## 8. How to verify
- Playwright script: worst room (rain + many lights) for 30 s with 4x throttle → record average and
  p95 frame time before/after.
- Heap after 10-minute soak returns to baseline after GC; audio node count stable.
- `dist/` size noted; first frame time measured on `vite preview`.

## 9. Definition of done
- Hotspot identified with numbers, fixed, measured improvement recorded, visuals unchanged,
  budgets met on throttled profile.
