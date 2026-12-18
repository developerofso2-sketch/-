// Props and close-up art for chapters 4–5: the city archive and St Mercy hospital.
import { P, shade } from './palette'
import { box, circleRing, defineProp, dither, ellipse, hline, px, rect, vline } from './props'
import { definePainter } from './evidenceArt'

// ---------- archive ----------
/** Library ladder leaning against the stacks. */
defineProp('ladder', { w: 14, h: 46, fw: 12, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  vline(c, 2, 0, 46, P.wood3); vline(c, 3, 0, 46, P.wood2); vline(c, 10, 0, 46, P.wood3); vline(c, 11, 0, 46, P.wood2)
  for (let y = 4; y < 44; y += 6) { hline(c, 3, y, 8, P.wood4); hline(c, 3, y + 1, 8, P.wood1) }
  rect(c, 1, 44, 3, 2, P.ink3); rect(c, 9, 44, 3, 2, P.ink3)
} })
/** Card catalogue: oak cabinet of many small drawers with brass label holders. */
defineProp('card_catalogue', { w: 32, h: 26, fw: 32, fh: 10, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 2, 32, 24, P.wood2); rect(c, 0, 0, 32, 3, P.wood3); hline(c, 0, 0, 32, P.wood4)
  for (let r = 0; r < 4; r++) for (let k = 0; k < 4; k++) {
    const x = 2 + k * 7, y = 5 + r * 5
    rect(c, x, y, 6, 4, P.wood1); hline(c, x, y, 6, P.wood3); rect(c, x + 2, y + 1, 2, 1, P.pap1); px(c, x + 3, y + 3, P.amb3)
  }
  rect(c, 3, 25, 26, 1, P.ink3)
} })
/** Rubber duck (no collision). */
defineProp('item_duck', { w: 7, h: 6, fw: 0, fh: 0, layer: 'obj', solid: false, draw: (c) => {
  ellipse(c, 3, 4, 3, 2, P.amb3); ellipse(c, 5, 1, 1, 1, P.amb3); px(c, 6, 1, P.red4); px(c, 5, 0, P.ink1); hline(c, 1, 5, 5, P.amb1)
} })
/** Reel-to-reel tape recorder on a table. */
defineProp('item_tapedeck', { w: 16, h: 10, fw: 0, fh: 0, layer: 'obj', solid: false, draw: (c) => {
  box(c, 0, 4, 16, 6, P.grey1); circleRing(c, 4, 4, 3, P.grey3); circleRing(c, 11, 4, 3, P.grey3); px(c, 4, 4, P.ink1); px(c, 11, 4, P.ink1)
  hline(c, 4, 7, 7, P.ink3); px(c, 13, 8, P.red3)
} })
/** Hand-held lantern / torch hanging on a nail. */
defineProp('item_lantern', { w: 6, h: 9, fw: 0, fh: 0, layer: 'obj', solid: false, draw: (c) => {
  hline(c, 2, 0, 2, P.grey3); box(c, 0, 1, 6, 7, P.grey1); rect(c, 1, 3, 4, 3, P.amb4); hline(c, 0, 8, 6, P.ink3)
} })

// ---------- hospital ----------
/** Brass service bell on the reception counter. */
defineProp('item_bell', { w: 6, h: 4, fw: 0, fh: 0, layer: 'obj', solid: false, draw: (c) => {
  ellipse(c, 3, 2, 2, 2, P.amb3); px(c, 3, 0, P.amb4); hline(c, 0, 3, 6, P.ink3); px(c, 2, 1, P.amb5)
} })
/** Folding screen of the ward, three white panels. */
defineProp('screen_ward', { w: 30, h: 30, fw: 30, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  for (let i = 0; i < 3; i++) { const x = i * 10; rect(c, x, 2, 10, 26, i === 1 ? P.grey4 : P.grey5); vline(c, x, 2, 26, P.grey2); hline(c, x, 2, 10, P.grey2); dither(c, x + 1, 18, 9, 10, shade(P.grey4, -0.1), 0.25) }
  vline(c, 29, 2, 26, P.grey2); for (const x of [1, 11, 21, 28]) vline(c, x, 28, 2, P.ink3)
} })
/** Wall chart of the night duty roster. */
defineProp('duty_board', { w: 18, h: 14, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 18, 14, P.grey5); for (let y = 3; y < 13; y += 2) { hline(c, 2, y, 8, P.grey2); hline(c, 12, y, 4, P.blu4) } rect(c, 0, 0, 18, 2, P.blu4)
} })

// ---------- close-ups ----------
const grainP = (c: Parameters<typeof rect>[0], w: number, h: number) => { for (let i = 0; i < 500; i++) px(c, (i * 73) % w, (i * 151) % h, i % 2 ? 'rgba(255,255,255,0.06)' : 'rgba(0,0,0,0.12)') }
/** X-ray film from card 112 (1958): a child's left shoulder, a mended collarbone. */
definePainter('xray_shoulder', (c, w, h) => {
  rect(c, 0, 0, w, h, P.ink0); dither(c, 0, 0, w, h, P.blu0, 0.4)
  ellipse(c, 92, 78, 52, 40, '#1d2a35'); ellipse(c, 92, 78, 44, 32, '#25343f')
  // ribs
  for (let i = 0; i < 5; i++) { const y = 70 + i * 9; for (let x = 60; x < 130; x++) px(c, x, y + Math.round(Math.sin((x - 60) / 22) * 5), '#5d7484') }
  // humerus head and shaft
  ellipse(c, 40, 52, 12, 11, '#8fa6b4'); ellipse(c, 40, 52, 8, 7, '#b9cad4'); rect(c, 34, 60, 11, 58, '#8fa6b4'); vline(c, 39, 62, 56, '#b9cad4')
  // scapula
  ellipse(c, 62, 66, 14, 22, '#4c6272')
  // clavicle with a healed fracture (a thick knot of callus in the middle)
  for (let x = 46; x < 122; x++) { const y = 38 + Math.round(((x - 84) * (x - 84)) / 260); px(c, x, y, '#c9d7df'); px(c, x, y + 1, '#9fb3bf'); px(c, x, y + 2, '#7d93a1') }
  ellipse(c, 82, 39, 5, 4, '#dfe8ee'); px(c, 80, 37, P.pap0)
  // film edge, pencil labels
  rect(c, 0, 0, w, 7, '#0a0e12'); for (let x = 4; x < w; x += 10) rect(c, x, 2, 5, 3, '#2a3640')
  hline(c, 120, 106, 28, '#c9d7df'); hline(c, 122, 110, 18, '#c9d7df'); px(c, 150, 110, '#c9d7df')
  grainP(c, w, h)
})
