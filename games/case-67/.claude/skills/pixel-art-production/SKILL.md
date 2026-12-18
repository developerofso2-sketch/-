---
name: pixel-art-production
description: Use when creating or changing any procedural pixel art in CASE №67 - tiles, props, characters, portraits, evidence icons - drawn from palette-limited string pixel maps and draw helpers in src/art/. Triggers - "sprite", "tile", "pixel art", "palette", "draw prop", "new room art", "evidence icon", "character design".
---

# Pixel Art Production (CASE №67)

## 1. Purpose
Produce consistent, readable noir pixel art for Greywood 1978 entirely from code: palette-limited
string pixel maps and draw helpers, rendered at runtime onto a 320x180 world canvas.

## 2. When to use
- New room, tile, prop, character, evidence icon or UI pixel element.
- Art looks muddy, noisy, off-palette or inconsistent with other rooms.

## 3. Tasks it solves
- Authoring 16x16 tiles and 16x24 characters (4 directions, bottom-centre anchor).
- Keeping a strict palette per mood (interior, street-night, rain, archive, police station).
- Building props from reusable helpers (rect, line, dither, outline, shade ramp).
- Rendering sprites once into cached offscreen canvases.

## 4. Step-by-step method
1. Pick the palette from `src/art/palette.ts` (a named ramp set: e.g. coal, sodium-amber, rain-blue,
   brick, skin, paper, blood-accent). Max ~4 shades per ramp, 1 accent colour per room.
2. Write the pixel map as an array of equal-length strings; each char is a palette key,
   `.` = transparent. Example: `'..kkkk..'`. Keep a legend object next to it.
3. For large/repetitive art use helpers in `src/art/pixel.ts` (`fillRect`, `hline`, `ditherRect`,
   `outline`, `shadeRamp`) with a seeded RNG for wear/cracks so output is deterministic.
4. Silhouette first: check readability in pure black at 1x. Then 2–3 value shades, then the accent.
5. Light from the room's key light source (lamp/window); top-left default. Shade consistently.
6. Characters: 16x24, feet on the bottom row, centred x=8. Thomas Hale: long coat, hat; face is
   **never drawn** — the head is hat + brim shadow (dark band) in every frame and direction.
7. Evidence icons: 16x16 (board pins may use 24x24), category-readable silhouettes.
8. Bake via `makeSprite(map, palette)` → `OffscreenCanvas`/canvas cached by id; never re-parse per frame.
9. Draw at integer positions (`Math.round`) on the low-res canvas.

## 5. Quality rules
- Only palette colours; no anti-aliasing, no blurred `drawImage` (set `imageSmoothingEnabled=false`).
- Outlines: selective dark outline (not pure black) for characters; tiles usually unoutlined.
- No pillow shading, no single-pixel noise "texture" spam; dither only for gradients/light falloff.
- Tiles tile seamlessly; test 3x3 repetition.
- Every map row has identical length; unknown chars throw at bake time.
- Hale's face never visible, including portraits and the mirror scene (reflection shows only the
  double-ring burn scar on the hand/wrist, the face stays in shadow).

## 6. Common mistakes
- Using hex colours inline instead of palette keys.
- Characters anchored top-left → y-sort and lighting offsets break.
- Sub-pixel rendering causing shimmer while the camera moves.
- Too many mid-tones → flat, low-contrast noir.
- Re-baking sprites every frame (GC spikes).

## 7. Tools & tech
- `src/art/palette.ts`, `src/art/pixel.ts`, `src/art/props.ts*.ts`, sprite cache.
- Canvas 2D, `imageSmoothingEnabled = false`, CSS `image-rendering: pixelated`.
- Playwright screenshot script to dump sprite sheets to PNG for review.

## 8. How to verify
- Unit test: every pixel map has equal row lengths and only legend keys.
- Render a debug sprite sheet (all sprites at 4x) via Playwright and inspect it.
- Check tiles in a 3x3 repeat, characters next to props for scale (16px tile, 24px person).
- View in-game under the room's lighting overlay, not only on a flat background.

## 9. Definition of done
- Art reads clearly at native 320x180 and on a phone screen.
- On-palette, deterministic, cached, correctly anchored.
- Reviewed in-game under lighting; Hale's face rule respected.
