// Props and evidence art for chapters 6–7 (St Brigid's, Fenn's house, the Ledger, the mill office).
import { P, shade } from './palette'
import { box, circleRing, defineProp, dither, ellipse, hline, px, rect, vline } from './props'
import { definePainter } from './evidenceArt'

// Brass nameplate on Hale's desk: "D. HALE"
defineProp('nameplate67', { w: 10, h: 4, fw: 0, fh: 0, layer: 'obj', solid: false, draw: (c) => {
  rect(c, 0, 0, 10, 4, P.amb2); hline(c, 0, 0, 10, P.amb4); hline(c, 0, 3, 10, P.amb1)
  px(c, 2, 1, P.ink2); px(c, 2, 2, P.ink2); px(c, 3, 1, P.ink2); hline(c, 5, 1, 4, P.ink2); hline(c, 5, 2, 3, P.ink2)
} })

// Brass plaque by an entrance
defineProp('plaque67', { w: 14, h: 9, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 14, 9, P.amb2); rect(c, 1, 1, 12, 7, P.amb3); hline(c, 3, 3, 8, P.amb1); hline(c, 3, 5, 6, P.amb1)
} })

// Front door with two chalk rings on its inner side
defineProp('door_chalk67', { w: 16, h: 28, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  const k = P.grn2
  box(c, 0, 0, 16, 28, P.wood0); rect(c, 2, 2, 12, 26, k); rect(c, 4, 15, 8, 9, shade(k, -0.12)); px(c, 12, 15, P.amb3)
  circleRing(c, 6, 8, 3, P.grey5); circleRing(c, 10, 8, 3, P.grey5); px(c, 11, 25, P.grey4); px(c, 9, 26, P.grey4)
} })

// A cluster of candles on the floor (flickering)
defineProp('candles67', { w: 16, h: 12, fw: 14, fh: 4, layer: 'obj', solid: false, frames: 2,
  light: { x: 8, y: 3, r: 72, color: '#ffb36b', intensity: 0.95, flicker: 0.18 }, draw: (c, f) => {
    ellipse(c, 8, 10, 7, 2, 'rgba(0,0,0,0.35)')
    const cs: [number, number, number][] = [[3, 6, 4], [7, 4, 6], [11, 5, 5], [9, 8, 3]]
    for (const [x, y, hgt] of cs) {
      rect(c, x - 1, y, 3, hgt, P.pap0); vline(c, x + 1, y, hgt, P.pap2)
      px(c, x, y - 1, f ? P.amb4 : P.amb5); px(c, x, y - 2, f ? P.amb3 : P.amb4)
    }
  } })

// Tall church candle stand
defineProp('candle_stand67', { w: 10, h: 22, fw: 8, fh: 4, layer: 'obj', solid: true, frames: 2,
  light: { x: 5, y: 3, r: 46, color: '#ffb36b', intensity: 0.8, flicker: 0.14 }, draw: (c, f) => {
    rect(c, 4, 8, 2, 12, P.amb1); rect(c, 1, 19, 8, 3, P.amb1); hline(c, 0, 7, 10, P.amb2)
    for (const x of [1, 4, 7]) { rect(c, x, 4, 2, 3, P.pap0); px(c, x, 3, f ? P.amb4 : P.amb5); px(c, x + (f ? 1 : 0), 2, P.amb3) }
  } })

// Close-up of the nameplate (object art, 96x72)
definePainter('nameplate_dh', (c, w, h) => {
  rect(c, 0, 0, w, h, P.wood2); dither(c, 0, 0, w, h, P.wood1, 0.3)
  box(c, 14, 24, 68, 24, P.amb2); rect(c, 16, 26, 64, 20, P.amb3); hline(c, 16, 26, 64, P.amb4)
  // "Д. ХЕЙЛ" as blocky engraved strokes
  const s = P.amb0
  rect(c, 22, 31, 6, 1, s); vline(c, 22, 31, 9, s); vline(c, 27, 31, 9, s); rect(c, 20, 39, 10, 1, s); px(c, 32, 39, s)
  for (const x0 of [37, 46, 55, 64, 72]) { vline(c, x0, 31, 9, s); hline(c, x0, 35, 5, s) }
  vline(c, 41, 31, 9, s); vline(c, 50, 31, 9, s); hline(c, 55, 31, 5, s); hline(c, 55, 39, 5, s)
  // scratches where an older plate was unscrewed
  px(c, 15, 22, P.wood4); px(c, 81, 22, P.wood4); px(c, 15, 50, P.wood4); px(c, 81, 50, P.wood4)
  hline(c, 18, 52, 30, shade(P.wood2, 0.15))
})
