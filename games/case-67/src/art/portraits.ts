// 40x48 dialogue portraits, painted with the same palette as sprites (3/4 bust, side light from the left).
import type { PortraitSpec } from '../content/types'
import { P, shade } from './palette'
import { canvas, dither, ellipse, px, rect } from './pixel'

const cache = new Map<string, string>()
export function portraitURL(spec: PortraitSpec, mood: 'neutral' | 'dark' = 'neutral'): string {
  const key = JSON.stringify(spec) + mood
  const hit = cache.get(key)
  if (hit) return hit
  const [c, ctx] = canvas(40, 48)
  rect(ctx, 0, 0, 40, 48, mood === 'dark' ? P.ink0 : P.ink2)
  dither(ctx, 0, 0, 40, 48, mood === 'dark' ? P.ink1 : P.ink3, 0.25)
  // shoulders / coat
  ellipse(ctx, 20, 50, 18, 12, spec.coat)
  ellipse(ctx, 26, 50, 10, 12, shade(spec.coat, -0.25))
  rect(ctx, 17, 34, 6, 8, spec.faceHidden ? shade(spec.coat, -0.1) : shade(spec.skin, -0.15))
  // collar
  for (let i = 0; i < 6; i++) { px(ctx, 14 + i, 36 + i, shade(spec.coat, 0.15)); px(ctx, 26 - i, 36 + i, shade(spec.coat, 0.1)) }
  if (spec.scarf) { rect(ctx, 13, 33, 14, 4, P.red2); rect(ctx, 22, 37, 3, 6, P.red1) }
  // head
  const skin = spec.faceHidden ? '#1b1a20' : spec.skin
  ellipse(ctx, 20, 22, 8, 11, skin)
  if (!spec.faceHidden) {
    ellipse(ctx, 24, 23, 4, 9, shade(skin, -0.18)) // shadow side
    px(ctx, 16, 21, P.ink1); px(ctx, 17, 21, P.ink1); px(ctx, 23, 21, P.ink1); px(ctx, 24, 21, P.ink1)
    px(ctx, 16, 19, shade(spec.hair, -0.1)); px(ctx, 17, 19, shade(spec.hair, -0.1)); px(ctx, 23, 19, shade(spec.hair, -0.1)); px(ctx, 24, 19, shade(spec.hair, -0.1))
    rect(ctx, 20, 22, 1, 4, shade(skin, -0.25)); px(ctx, 19, 26, shade(skin, -0.3))
    rect(ctx, 18, 29, 5, 1, shade(skin, -0.38))
    if (spec.glasses) { for (const x of [14, 22]) { rect(ctx, x, 20, 5, 1, P.grey3); rect(ctx, x, 23, 5, 1, P.grey3); px(ctx, x, 21, P.grey3); px(ctx, x + 4, 21, P.grey3); px(ctx, x, 22, P.grey3); px(ctx, x + 4, 22, P.grey3) } rect(ctx, 19, 21, 3, 1, P.grey3) }
    if (spec.mustache) rect(ctx, 17, 27, 7, 1, spec.hair)
    if (spec.beard) { ellipse(ctx, 20, 30, 7, 4, spec.hair); rect(ctx, 18, 28, 5, 1, shade(skin, -0.35)) }
  } else {
    // only the jaw edge catches light
    for (let i = 0; i < 6; i++) px(ctx, 14 + i, 30 + (i > 3 ? 1 : 0), shade(spec.skin, -0.5))
    rect(ctx, 12, 26, 16, 10, shade(spec.coat, -0.05)) // turned-up collar
    for (let i = 0; i < 16; i++) px(ctx, 12 + i, 26, shade(spec.coat, 0.18))
  }
  // hair
  const h = spec.hair
  switch (spec.hairStyle) {
    case 'short': ellipse(ctx, 20, 13, 8, 4, h); rect(ctx, 12, 13, 2, 7, h); break
    case 'grey': ellipse(ctx, 20, 13, 8, 4, P.grey4); rect(ctx, 12, 13, 2, 6, P.grey4); rect(ctx, 27, 13, 2, 6, P.grey3); break
    case 'bald': ellipse(ctx, 20, 12, 7, 2, shade(skin, 0.12)); rect(ctx, 12, 17, 2, 5, P.grey3); rect(ctx, 27, 17, 2, 5, P.grey3); break
    case 'long': ellipse(ctx, 20, 14, 9, 6, h); rect(ctx, 11, 14, 4, 20, h); rect(ctx, 26, 14, 4, 20, shade(h, -0.2)); break
    case 'bun': ellipse(ctx, 20, 13, 8, 4, h); ellipse(ctx, 20, 7, 4, 3, h); break
    case 'curly': for (let i = 0; i < 40; i++) px(ctx, 12 + ((i * 7) % 17), 9 + ((i * 5) % 7), i % 3 ? h : shade(h, 0.2)); break
  }
  if (spec.hat === 'fedora') {
    const k = shade(spec.coat, -0.3)
    rect(ctx, 13, 6, 14, 8, k); rect(ctx, 15, 4, 10, 2, k); rect(ctx, 13, 12, 14, 2, P.ink1)
    rect(ctx, 6, 14, 28, 2, shade(k, -0.1)); rect(ctx, 6, 14, 28, 1, shade(k, 0.15))
    if (!spec.faceHidden) dither(ctx, 12, 16, 16, 4, 'rgba(0,0,0,0.6)', 0.5)
  } else if (spec.hat === 'cap') {
    rect(ctx, 12, 8, 16, 6, shade(spec.coat, -0.2)); rect(ctx, 8, 13, 14, 2, shade(spec.coat, -0.35))
  }
  const url = c.toDataURL()
  cache.set(key, url)
  return url
}
