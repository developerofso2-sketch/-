// Close-up art for photos and objects (160x120 photos, 96x72 objects). Same palette and pixel rules as the world.
import { rng } from '../core/math'
import { P, shade } from './palette'
import { box, canvas, circleRing, dither, ellipse, hline, px, rect, vline, type Ctx } from './pixel'

type Painter = (c: Ctx, w: number, h: number) => void
const sepia = (c: Ctx, w: number, h: number, k = 0.35) => { c.fillStyle = `rgba(112,84,40,${k})`; c.globalCompositeOperation = 'color'; c.fillRect(0, 0, w, h); c.globalCompositeOperation = 'source-over' }
const grain = (c: Ctx, w: number, h: number, seed: number, n = 400) => { const r = rng(seed); for (let i = 0; i < n; i++) px(c, r() * w, r() * h, r() < 0.5 ? 'rgba(255,255,255,0.08)' : 'rgba(0,0,0,0.15)') }
const rings = (c: Ctx, x: number, y: number, r: number, col: string) => { circleRing(c, x, y, r, col); circleRing(c, x + r * 1.3, y, r, col) }
function door(c: Ctx, x: number, y: number, w: number, h: number, col: string = P.wood2) {
  box(c, x - 3, y - 3, w + 6, h + 3, P.wood0); rect(c, x, y, w, h, col); rect(c, x + 5, y + 6, w - 10, h * 0.35, shade(col, -0.1)); rect(c, x + 5, y + h * 0.5, w - 10, h * 0.42, shade(col, -0.1)); ellipse(c, x + w - 8, y + h * 0.52, 2, 2, P.amb3)
}
function figureBack(c: Ctx, x: number, y: number, s = 1, coat: string = P.grey0) {
  rect(c, x - 10 * s, y - 8 * s, 20 * s, 8 * s, shade(coat, -0.3)); rect(c, x - 7 * s, y - 13 * s, 14 * s, 5 * s, shade(coat, -0.3))
  ellipse(c, x, y + 4 * s, 7 * s, 6 * s, P.ink2)
  rect(c, x - 12 * s, y + 8 * s, 24 * s, 50 * s, coat); vline(c, x, y + 14 * s, 44 * s, shade(coat, -0.25))
  rect(c, x - 15 * s, y + 10 * s, 4 * s, 34 * s, shade(coat, -0.15)); rect(c, x + 11 * s, y + 10 * s, 4 * s, 34 * s, shade(coat, -0.15))
}
const PAINTERS: Record<string, Painter> = {
  chalk_door: (c, w, h) => {
    rect(c, 0, 0, w, h, P.grn1); dither(c, 0, 0, w, h, P.grn0, 0.3)
    door(c, 48, 10, 64, 110)
    for (let a = 0; a < 360; a += 3) { const r = (a * Math.PI) / 180; px(c, 68 + Math.cos(r) * 11, 46 + Math.sin(r) * 11, P.grey5); px(c, 84 + Math.cos(r) * 11, 46 + Math.sin(r) * 11, P.grey5) }
    rect(c, 0, 108, w, 12, P.wood1); hline(c, 0, 108, w, P.wood3)
    rect(c, 100, 96, 10, 1, P.grey4); px(c, 96, 104, P.grey5) // chalk dust on the floor
    grain(c, w, h, 1)
  },
  logo_plate: (c, w, h) => {
    rect(c, 0, 0, w, h, P.wood1); dither(c, 0, 0, w, h, P.wood0, 0.3)
    ellipse(c, 80, 62, 46, 40, P.pap0); ellipse(c, 80, 62, 38, 32, P.pap1); circleRing(c, 80, 62, 43, P.blu4)
    rings(c, 66, 58, 12, P.blu3); rings(c, 66, 58, 11, P.blu3)
    for (let i = 0; i < 12; i++) px(c, 58 + i * 3, 82, P.blu3)
    hline(c, 60, 88, 40, P.blu4); grain(c, w, h, 2, 200)
  },
  polaroid_back: (c, w, h) => {
    rect(c, 0, 0, w, h, P.ink2); dither(c, 0, 0, w, h, P.ink1, 0.4)
    door(c, 90, 6, 48, 112, P.wood1)
    for (let a = 0; a < 360; a += 4) { const r = (a * Math.PI) / 180; px(c, 106 + Math.cos(r) * 7, 36 + Math.sin(r) * 7, P.grey4); px(c, 117 + Math.cos(r) * 7, 36 + Math.sin(r) * 7, P.grey4) }
    figureBack(c, 60, 22, 1.4, P.grey1)
    rect(c, 36, 74, 4, 4, P.skin2); rect(c, 34, 72, 3, 3, P.grey5) // left hand + chalk
    rect(c, 79, 70, 3, 5, P.amb3); px(c, 80, 76, P.amb2) // key tag
    rect(c, 96, 12, 34, 20, P.blu2); ellipse(c, 112, 20, 5, 3, P.ink2) // glass reflection (hat)
    const g = c.createRadialGradient(20, 10, 0, 20, 10, 140); g.addColorStop(0, 'rgba(255,240,200,0.35)'); g.addColorStop(1, 'rgba(0,0,0,0)'); c.fillStyle = g; c.fillRect(0, 0, w, h)
    grain(c, w, h, 3, 600)
  },
  mill_door: (c, w, h) => {
    rect(c, 0, 0, w, h, P.ink3); dither(c, 0, 0, w, h, P.grey0, 0.3)
    box(c, 34, 6, 92, 114, P.grey1, 0.1, -0.2)
    for (let y = 14; y < 118; y += 12) hline(c, 36, y, 88, P.grey0)
    for (let i = 0; i < 6; i++) { px(c, 38, 10 + i * 18, P.grey3); px(c, 121, 10 + i * 18, P.grey3) }
    ellipse(c, 80, 50, 22, 14, P.grey0); rings(c, 72, 50, 8, P.grey3); rings(c, 72, 50, 7, P.grey2)
    dither(c, 40, 60, 80, 56, P.ink1, 0.45) // scorch
    for (let i = 0; i < 5; i++) { rect(c, 58 + i * 3, 84 - (i % 2) * 2, 2, 8, P.ink0) } rect(c, 56, 90, 16, 6, P.ink0) // small hand print
    for (let a = 0; a < 360; a += 4) { const r = (a * Math.PI) / 180; px(c, 100 + Math.cos(r) * 6, 100 + Math.sin(r) * 6, P.grey5); px(c, 110 + Math.cos(r) * 6, 100 + Math.sin(r) * 6, P.grey5) }
    grain(c, w, h, 4)
  },
  orphan_group: (c, w, h) => {
    rect(c, 0, 0, w, h, P.grey3); rect(c, 0, 70, w, 50, P.grey2)
    box(c, 10, 8, 140, 60, P.grey1); for (let x = 20; x < 140; x += 24) { rect(c, x, 18, 12, 16, P.grey0) }
    const r = rng(8)
    for (let i = 0; i < 9; i++) {
      const x = 14 + i * 15, y = 64 + (i % 2) * 4
      ellipse(c, x, y, 4, 5, P.grey4); rect(c, x - 5, y + 5, 10, 22, r() < 0.5 ? P.grey1 : P.ink3); px(c, x - 1, y, P.ink2); px(c, x + 1, y, P.ink2)
    }
    // the two boys at the end: one face scratched out
    ellipse(c, 146, 66, 4, 5, P.grey4); rect(c, 141, 71, 10, 22, P.ink3)
    for (let i = 0; i < 14; i++) px(c, 128 + r() * 10, 58 + r() * 12, P.grey5)
    rect(c, 140, 74, 3, 8, P.grey5) // sling
    ellipse(c, 70, 50, 6, 7, P.grey4); rect(c, 63, 56, 14, 28, P.ink2) // matron
    sepia(c, w, h, 0.5); grain(c, w, h, 5, 700)
  },
  fenn_flash: (c, w, h) => {
    rect(c, 0, 0, w, h, P.ink1)
    door(c, 88, 8, 50, 110, P.grn2)
    for (let a = 0; a < 360; a += 4) { const r = (a * Math.PI) / 180; px(c, 104 + Math.cos(r) * 7, 40 + Math.sin(r) * 7, P.grey5); px(c, 115 + Math.cos(r) * 7, 40 + Math.sin(r) * 7, P.grey5) }
    figureBack(c, 52, 18, 1.5, P.grey1)
    const g = c.createRadialGradient(40, 60, 0, 40, 60, 120); g.addColorStop(0, 'rgba(255,255,255,0.55)'); g.addColorStop(1, 'rgba(0,0,0,0)'); c.fillStyle = g; c.fillRect(0, 0, w, h)
    rect(c, 150, 4, 6, 4, P.red3) // date stamp
    grain(c, w, h, 6, 600)
  },
  nine_chairs: (c, w, h) => {
    rect(c, 0, 0, w, h, P.ink2); dither(c, 0, 0, w, h, P.wood0, 0.25)
    const g = c.createRadialGradient(80, 66, 0, 80, 66, 80); g.addColorStop(0, 'rgba(242,194,122,0.35)'); g.addColorStop(1, 'rgba(0,0,0,0)'); c.fillStyle = g; c.fillRect(0, 0, w, h)
    for (let i = 0; i < 9; i++) {
      const a = (i / 9) * Math.PI * 2, x = 80 + Math.cos(a) * 52, y = 66 + Math.sin(a) * 30
      box(c, x - 5, y - 10, 10, 8, P.wood2); box(c, x - 6, y - 2, 12, 3, P.wood3); vline(c, x - 5, y + 1, 6, P.wood1); vline(c, x + 4, y + 1, 6, P.wood1)
    }
    rect(c, 76, 62, 2, 6, P.pap0); px(c, 76, 60, P.amb4); rect(c, 82, 64, 2, 4, P.pap0); px(c, 82, 62, P.amb4)
    grain(c, w, h, 7)
  },
  street_rain: (c, w, h) => {
    rect(c, 0, 0, w, h, P.blu1); rect(c, 0, 80, w, 40, P.ink3)
    for (let x = 0; x < w; x += 34) { box(c, x, 10 + (x % 3) * 6, 30, 70, P.red0); for (let y = 20; y < 70; y += 14) { rect(c, x + 5, y + (x % 3) * 6, 8, 8, (x + y) % 3 ? P.ink2 : P.amb2) } }
    vline(c, 90, 30, 70, P.ink1); rect(c, 86, 28, 9, 4, P.amb4)
    const g = c.createRadialGradient(90, 30, 0, 90, 30, 50); g.addColorStop(0, 'rgba(242,194,122,0.4)'); g.addColorStop(1, 'rgba(0,0,0,0)'); c.fillStyle = g; c.fillRect(0, 0, w, h)
    for (let i = 0; i < 60; i++) { const r = rng(i); vline(c, r() * w, r() * h, 4, 'rgba(170,190,215,0.5)') }
    hline(c, 70, 96, 40, P.amb2); sepia(c, w, h, 0.2); grain(c, w, h, 8)
  },
  mill_ruins: (c, w, h) => {
    rect(c, 0, 0, w, h, P.grey2); rect(c, 0, 90, w, 30, P.grey1)
    box(c, 20, 30, 120, 62, P.red1); for (let x = 30; x < 130; x += 16) rect(c, x, 44, 8, 14, P.ink1)
    rect(c, 110, 4, 12, 30, P.red0); rect(c, 60, 20, 40, 12, P.ink2); dither(c, 20, 30, 120, 30, P.ink1, 0.5)
    rings(c, 70, 76, 5, P.grey4); sepia(c, w, h, 0.45); grain(c, w, h, 9, 700)
  },
  mirror_covered: (c, w, h) => {
    rect(c, 0, 0, w, h, P.grn1); dither(c, 0, 0, w, h, P.grn0, 0.3)
    box(c, 48, 10, 64, 90, P.grey3); rect(c, 52, 14, 56, 82, P.pap1); for (let y = 20; y < 92; y += 8) hline(c, 52, y, 56, P.pap2)
    box(c, 40, 100, 80, 12, P.grey5); sepia(c, w, h, 0.25); grain(c, w, h, 10)
  },
  scar_mirror: (c, w, h) => {
    rect(c, 0, 0, w, h, P.blu1); box(c, 10, 4, 140, 112, P.grey3); rect(c, 14, 8, 132, 104, P.blu2)
    ellipse(c, 92, 120, 60, 50, P.skin3); ellipse(c, 110, 120, 30, 50, shade(P.skin3, -0.2))
    rings(c, 74, 84, 7, P.red1); rings(c, 74, 84, 6, shade(P.skin4, 0.1))
    dither(c, 14, 8, 132, 50, 'rgba(220,230,240,0.35)', 0.4) // steam hides the face
    grain(c, w, h, 11)
  },
  // ---- objects ----
  matchbook: (c, w, h) => {
    rect(c, 0, 0, w, h, P.ink2); box(c, 24, 14, 48, 44, P.red2); rect(c, 24, 14, 48, 10, P.red1); hline(c, 28, 34, 40, P.pap0); hline(c, 30, 40, 36, P.pap1)
    rect(c, 46, 46, 18, 8, P.pap0); hline(c, 48, 49, 4, P.ink3); hline(c, 54, 49, 4, P.ink3)
  },
  cups: (c, w, h) => {
    rect(c, 0, 0, w, h, P.wood1); ellipse(c, 48, 50, 40, 14, P.wood2)
    for (const x of [30, 62]) { rect(c, x - 8, 30, 16, 16, P.grey5); ellipse(c, x, 30, 8, 3, P.grey4); ellipse(c, x, 30, 6, 2, x === 30 ? P.wood0 : P.grey4); rect(c, x + 8, 34, 3, 6, P.grey5) }
  },
  glasses: (c, w, h) => {
    rect(c, 0, 0, w, h, P.grey1); dither(c, 0, 0, w, h, P.grey0, 0.4)
    circleRing(c, 34, 36, 12, P.amb2); circleRing(c, 62, 36, 12, P.amb2); hline(c, 46, 34, 4, P.amb2); px(c, 30, 30, P.blu6); for (let i = 0; i < 8; i++) px(c, 58 + i, 30 + i, P.grey5)
  },
  cassette: (c, w, h) => {
    rect(c, 0, 0, w, h, P.ink2); box(c, 14, 16, 68, 42, P.ink3); rect(c, 20, 20, 56, 14, P.pap1); hline(c, 24, 24, 40, P.ink3); hline(c, 24, 28, 28, P.red3)
    ellipse(c, 34, 44, 6, 6, P.grey0); ellipse(c, 62, 44, 6, 6, P.grey0); rect(c, 34, 42, 28, 4, P.wood1)
  },
  letters: (c, w, h) => {
    rect(c, 0, 0, w, h, P.wood1); for (let i = 0; i < 5; i++) { box(c, 12 + i * 12, 14 + i * 6, 44, 30, i % 2 ? P.pap1 : P.pap0); hline(c, 18 + i * 12, 24 + i * 6, 26, P.grey3) }
  },
  calendar: (c, w, h) => {
    rect(c, 0, 0, w, h, P.grn2); box(c, 20, 8, 56, 58, P.pap0); rect(c, 20, 8, 56, 12, P.red3)
    for (let y = 26; y < 62; y += 7) for (let x = 24; x < 74; x += 7) px(c, x, y, P.grey2)
    circleRing(c, 45, 40, 4, P.red2)
  },
  key67: (c, w, h) => {
    rect(c, 0, 0, w, h, P.wood1); ellipse(c, 30, 36, 8, 8, P.amb3); ellipse(c, 30, 36, 4, 4, P.wood1); rect(c, 38, 34, 30, 4, P.amb3); rect(c, 60, 38, 3, 5, P.amb3); rect(c, 66, 38, 3, 4, P.amb3)
    box(c, 14, 46, 18, 12, P.red2); hline(c, 17, 51, 4, P.pap0); hline(c, 23, 51, 4, P.pap0)
  },
  coin: (c, w, h) => { rect(c, 0, 0, w, h, P.grey1); ellipse(c, 48, 36, 22, 14, P.amb2); ellipse(c, 48, 36, 18, 10, P.amb3); hline(c, 36, 36, 24, P.amb2) },
  duck: (c, w, h) => { rect(c, 0, 0, w, h, P.blu2); ellipse(c, 46, 46, 18, 12, P.amb3); ellipse(c, 58, 30, 9, 9, P.amb3); rect(c, 66, 30, 8, 4, P.red4); px(c, 60, 28, P.ink1) },
}
/** Extension point for chapter modules: add a 160x120 photo or 96x72 object painter */
export function definePainter(name: string, p: Painter) { if (PAINTERS[name]) throw new Error(`painter ${name} exists`); PAINTERS[name] = p }
export { sepia, grain, rings, door as paintDoor, figureBack }
export function paintEvidence(art: string, big = true): HTMLCanvasElement {
  const w = big ? 160 : 96, h = big ? 120 : 72
  const [cv, ctx] = canvas(w, h)
  const p = PAINTERS[art]
  if (p) p(ctx, w, h)
  else { rect(ctx, 0, 0, w, h, P.ink3); hline(ctx, 10, h / 2, w - 20, P.grey1) }
  return cv
}
export const hasArt = (a: string) => a in PAINTERS
export const artNames = () => Object.keys(PAINTERS)
