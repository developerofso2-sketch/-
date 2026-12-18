// Props and close-up art for chapters 2–3: the market square, Nora's flat, the mill, the railyard, the embankment.
// Names are prefixed ch23_ so they never collide with other chapters' props.
import { rng } from '../core/math'
import { P, shade } from './palette'
import { box, circleRing, defineProp, dither, ellipse, hline, px, rect, vline } from './props'
import { definePainter, grain, rings } from './evidenceArt'

// ---------- market square ----------
/** Market stall: striped awning on posts over a tarp-covered table. Tint = awning colour. */
defineProp('ch23_stall', { w: 48, h: 34, fw: 48, fh: 10, layer: 'obj', solid: true, draw: (c, _f, t) => {
  const k = t ?? P.red2
  vline(c, 2, 6, 26, P.wood1); vline(c, 45, 6, 26, P.wood1)
  for (let i = 0; i < 48; i += 8) { rect(c, i, 0, 4, 9, k); rect(c, i + 4, 0, 4, 9, P.pap1) }
  hline(c, 0, 0, 48, shade(k, 0.2)); for (let i = 0; i < 48; i += 4) rect(c, i, 9, 3, 2, i % 8 ? P.pap1 : k)
  box(c, 1, 20, 46, 6, P.wood3); rect(c, 3, 26, 2, 8, P.wood1); rect(c, 43, 26, 2, 8, P.wood1)
  rect(c, 3, 16, 42, 5, P.grn2); dither(c, 3, 16, 42, 5, P.grn1, 0.35); hline(c, 3, 16, 42, P.grn3)
  const r = rng(t ? t.length * 7 : 3); for (let i = 0; i < 9; i++) ellipse(c, 6 + i * 4 + Math.floor(r() * 2), 15, 1, 1, r() < 0.5 ? P.red3 : P.amb3)
} })
/** The Ledger's delivery van. */
defineProp('ch23_van', { w: 60, h: 36, fw: 60, fh: 16, layer: 'obj', solid: true, draw: (c) => {
  ellipse(c, 30, 33, 28, 3, 'rgba(0,0,0,0.35)')
  box(c, 0, 4, 42, 26, P.grn2, 0.15); box(c, 42, 12, 17, 18, P.grn2, 0.15); rect(c, 44, 14, 11, 7, P.blu4); dither(c, 44, 14, 11, 7, P.blu6, 0.2)
  rect(c, 4, 10, 34, 9, P.pap1); for (let i = 0; i < 7; i++) rect(c, 6 + i * 4.5, 12, 3, 5, P.ink3)
  hline(c, 0, 22, 59, P.grn1); rect(c, 57, 24, 3, 3, P.amb4)
  ellipse(c, 11, 30, 5, 5, P.ink1); ellipse(c, 11, 30, 2, 2, P.grey2); ellipse(c, 48, 30, 5, 5, P.ink1); ellipse(c, 48, 30, 2, 2, P.grey2)
} })
/** Bundles of newspapers tied with string. */
defineProp('ch23_bundles', { w: 18, h: 14, fw: 18, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 6, 9, 8, P.pap1); box(c, 9, 6, 9, 8, P.pap2); box(c, 3, 0, 10, 7, P.pap0)
  vline(c, 4, 6, 8, P.wood3); vline(c, 13, 6, 8, P.wood3); vline(c, 8, 0, 7, P.wood3); for (let i = 0; i < 3; i++) hline(c, 4, 2 + i * 2, 7, P.grey3)
} })
/** Three wet pigeons. Two frames: one bobs. */
defineProp('ch23_pigeons', { w: 22, h: 8, fw: 0, fh: 0, layer: 'obj', solid: false, frames: 2, draw: (c, f) => {
  const bird = (x: number, y: number) => { ellipse(c, x + 3, y + 4, 3, 2, P.grey2); ellipse(c, x + 6, y + 2, 1, 1, P.grey1); px(c, x + 7, y + 2, P.amb3); hline(c, x + 1, y + 6, 4, P.grey0); px(c, x + 3, y + 3, P.teal2) }
  bird(0, 1); bird(8, f ? 0 : 2); bird(15, 1)
} })
/** A black cat sitting very straight. */
defineProp('ch23_cat', { w: 9, h: 10, fw: 0, fh: 0, layer: 'obj', solid: false, frames: 2, draw: (c, f) => {
  ellipse(c, 4, 7, 3, 3, P.ink1); ellipse(c, 4, 3, 2, 2, P.ink1); px(c, 2, 0, P.ink1); px(c, 6, 0, P.ink1)
  px(c, 3, 3, f ? P.ink1 : P.amb4); px(c, 5, 3, f ? P.ink1 : P.amb4); vline(c, 8, 5 + f, 4, P.ink1)
} })
/** Dead shop sign: "НОТЫ" in brass letters, no light. */
defineProp('ch23_shopsign', { w: 40, h: 10, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 40, 10, P.wood1); rect(c, 2, 2, 36, 6, P.wood0)
  for (let i = 0; i < 4; i++) { rect(c, 6 + i * 8, 3, 1, 4, P.amb2); rect(c, 9 + i * 8, 3, 1, 4, P.amb2); hline(c, 7 + i * 8, 4 + (i % 2), 2, P.amb2) }
  circleRing(c, 3, 5, 1, P.amb1)
} })

// ---------- Nora's flat ----------
defineProp('ch23_music_stand', { w: 12, h: 22, fw: 6, fh: 3, layer: 'obj', solid: true, draw: (c) => {
  rect(c, 0, 0, 12, 8, P.ink3); rect(c, 1, 1, 10, 6, P.pap1); for (let i = 0; i < 3; i++) hline(c, 2, 2 + i * 2, 8, P.grey3); px(c, 4, 3, P.ink2); px(c, 7, 5, P.ink2)
  vline(c, 5, 8, 12, P.ink2); vline(c, 6, 8, 12, P.grey0); hline(c, 2, 20, 8, P.ink2); px(c, 1, 21, P.ink2); px(c, 10, 21, P.ink2)
} })
defineProp('ch23_metronome', { w: 6, h: 8, fw: 0, fh: 0, layer: 'obj', solid: false, draw: (c) => {
  rect(c, 2, 0, 2, 2, P.wood3); rect(c, 1, 2, 4, 3, P.wood3); rect(c, 0, 5, 6, 3, P.wood2); vline(c, 3, 1, 5, P.amb3); hline(c, 0, 7, 6, P.wood0)
} })

// ---------- mill, railyard, signal box ----------
/** Row of signal levers in a frame. */
defineProp('ch23_levers', { w: 52, h: 24, fw: 52, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 14, 52, 10, P.grey0, 0.2); hline(c, 0, 18, 52, P.ink2)
  const cols = [P.red3, P.red3, P.blu4, P.ink3, P.amb3, P.red3, P.blu4, P.ink3]
  cols.forEach((k, i) => { const x = 3 + i * 6, lean = i % 3 === 1 ? 2 : 0; vline(c, x + lean, 1, 14, k); vline(c, x + 1 + lean, 1, 14, shade(k, -0.25)); rect(c, x - 1 + lean, 0, 4, 2, P.grey4) })
} })
/** Heap of coal with a shovel in it. */
defineProp('ch23_coal', { w: 34, h: 16, fw: 34, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  ellipse(c, 17, 11, 16, 5, P.ink1); ellipse(c, 15, 8, 11, 5, P.ink2); ellipse(c, 13, 6, 6, 3, P.ink1)
  const r = rng(41); for (let i = 0; i < 40; i++) px(c, 3 + r() * 28, 4 + r() * 10, r() < 0.5 ? P.grey0 : P.ink0)
  vline(c, 26, 0, 10, P.wood3); rect(c, 24, 9, 5, 4, P.grey2)
} })
/** Coal sacks stamped with the two rings. */
defineProp('ch23_sacks', { w: 22, h: 14, fw: 22, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  ellipse(c, 6, 9, 6, 5, P.wood2); ellipse(c, 15, 9, 6, 5, P.wood3); ellipse(c, 10, 4, 5, 4, P.wood2)
  circleRing(c, 13, 9, 2, P.ink3); circleRing(c, 16, 9, 2, P.ink3); px(c, 9, 0, P.ink3); px(c, 10, 0, P.ink3)
} })
/** A fishplate joint on the rail: somewhere to leave a coin. */
defineProp('ch23_rail_joint', { w: 16, h: 6, fw: 16, fh: 6, layer: 'floor', solid: false, draw: (c) => {
  rect(c, 2, 2, 12, 3, P.grey2); hline(c, 2, 2, 12, P.grey4); px(c, 4, 3, P.ink2); px(c, 7, 3, P.ink2); px(c, 10, 3, P.ink2); px(c, 12, 3, P.ink2)
} })
/** Candle stub. Gives its own small flickering light. */
defineProp('ch23_candle', { w: 4, h: 7, fw: 0, fh: 0, layer: 'obj', solid: false, light: { x: 2, y: 1, r: 34, color: '#f2b45a', intensity: 0.85, flicker: 0.25 }, draw: (c) => {
  px(c, 1, 0, P.amb5); px(c, 2, 0, P.amb4); px(c, 1, 1, P.amb3); rect(c, 0, 2, 4, 4, P.pap1); hline(c, 0, 6, 4, P.pap3)
} })
/** Empty stone plinth: where a memorial should be. */
defineProp('ch23_plinth', { w: 22, h: 18, fw: 22, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  box(c, 1, 4, 20, 14, P.grey2, 0.2); box(c, 0, 0, 22, 5, P.grey3, 0.2); dither(c, 1, 5, 20, 13, P.grn2, 0.15)
  px(c, 6, 2, P.grey1); px(c, 15, 2, P.grey1); hline(c, 4, 10, 14, P.grey1)
} })
/** Upturned rowing boat on the bank. */
defineProp('ch23_boat', { w: 44, h: 16, fw: 44, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  ellipse(c, 22, 10, 21, 6, P.teal1); ellipse(c, 22, 8, 19, 4, P.teal2); hline(c, 3, 13, 38, P.ink2)
  for (let x = 8; x < 38; x += 6) vline(c, x, 5, 7, P.teal1); dither(c, 4, 6, 36, 6, P.grey1, 0.12)
} })
defineProp('ch23_bollard', { w: 8, h: 10, fw: 6, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  rect(c, 1, 2, 6, 8, P.ink3); ellipse(c, 4, 2, 3, 1, P.grey1); hline(c, 1, 5, 6, P.grey0)
} })
/** Cast-iron river railing segment. */
defineProp('ch23_railing', { w: 16, h: 14, fw: 16, fh: 3, layer: 'obj', solid: true, draw: (c) => {
  hline(c, 0, 1, 16, P.ink3); hline(c, 0, 2, 16, P.grey0); hline(c, 0, 9, 16, P.ink3)
  for (let x = 1; x < 16; x += 3) vline(c, x, 1, 12, P.ink3); px(c, 7, 5, P.grey1); circleRing(c, 8, 5, 2, P.ink3)
} })
/** Pair of round spectacles on the stones. */
defineProp('ch23_glasses', { w: 8, h: 4, fw: 0, fh: 0, layer: 'obj', solid: false, draw: (c) => {
  circleRing(c, 2, 2, 1.6, P.grey4); circleRing(c, 6, 2, 1.6, P.grey4); px(c, 4, 1, P.grey4); px(c, 2, 2, P.blu6)
} })
/** Bucket and rope: Gus's water. */
defineProp('ch23_bucket', { w: 8, h: 8, fw: 8, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  rect(c, 1, 2, 6, 6, P.grey1); hline(c, 0, 2, 8, P.grey3); circleRing(c, 4, 2, 3, P.grey2); hline(c, 2, 4, 4, P.blu4)
} })

// ---------- close-up art ----------
/** Wet pavement with children's chalk rings (photo 160x120). */
definePainter('ch23_pavement', (c, w, h) => {
  rect(c, 0, 0, w, h, P.grey0)
  for (let y = 0; y < h; y += 14) for (let x = (y / 14) % 2 ? 0 : 10; x < w; x += 20) { rect(c, x, y, 19, 13, P.grey1); hline(c, x, y, 19, P.grey2) }
  dither(c, 0, 0, w, h, P.blu3, 0.18)
  rings(c, 62, 62, 14, P.pap0); rings(c, 62, 61, 13, P.pap1)
  for (let i = 0; i < 4; i++) { rect(c, 20 + i * 14, 98, 12, 12, 'rgba(0,0,0,0)'); circleRing(c, 26 + i * 15, 104, 5, P.pap2) }
  rect(c, 120, 90, 5, 2, P.pap0); rect(c, 124, 89, 2, 2, P.red3)
  ellipse(c, 118, 40, 18, 6, P.blu4); dither(c, 100, 34, 36, 12, P.blu6, 0.25)
  grain(c, w, h, 23, 500)
})
/** Tin mug with letters scratched on it (object 96x72). */
definePainter('ch23_tin_mug', (c, w, h) => {
  rect(c, 0, 0, w, h, P.ink2); dither(c, 0, 0, w, h, P.ink3, 0.3)
  box(c, 30, 16, 30, 40, P.grey2, 0.3); ellipse(c, 45, 16, 15, 4, P.grey3); ellipse(c, 45, 16, 12, 2, P.ink1)
  circleRing(c, 64, 34, 8, P.grey2); circleRing(c, 64, 34, 7, P.grey1)
  dither(c, 30, 40, 30, 16, P.ink1, 0.4)
  vline(c, 42, 26, 12, P.grey5); hline(c, 38, 26, 9, P.grey5) // Т
  hline(c, 39, 30, 7, P.grey4); vline(c, 39, 30, 9, P.grey4); vline(c, 46, 30, 9, P.grey4); hline(c, 37, 38, 11, P.grey4) // Д over it
  grain(c, w, h, 31, 200)
})
