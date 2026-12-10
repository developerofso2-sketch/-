// Prop library. Every prop: sprite size, footprint (collision, px, bottom-aligned), layer and painter.
// Placement origin (x,y in tiles) = top-left of the footprint for 'obj'/'floor', top-left of sprite for 'wall'.
import { rng } from '../core/math'
import { P, shade } from './palette'
import { box, canvas, circleRing, dither, ellipse, hline, px, rect, vline, type Ctx } from './pixel'

export interface PropLight { x: number; y: number; r: number; color: string; intensity: number; flicker?: number }
export interface PropDef {
  w: number; h: number
  fw: number; fh: number
  layer: 'obj' | 'wall' | 'floor'
  solid: boolean
  frames?: number
  light?: PropLight
  draw: (ctx: Ctx, f: number, tint?: string) => void
}

const D: Record<string, PropDef> = {}
const def = (name: string, d: PropDef) => { D[name] = d }

// ---------- furniture ----------
def('bed', { w: 24, h: 34, fw: 24, fh: 30, layer: 'obj', solid: true, draw: (c, _f, t) => {
  box(c, 0, 0, 24, 8, P.wood2); box(c, 0, 26, 24, 8, P.wood1)
  rect(c, 1, 7, 22, 21, P.grey4); rect(c, 2, 8, 20, 6, P.grey5); hline(c, 2, 13, 20, P.grey3)
  rect(c, 1, 14, 22, 13, t ?? P.blu3); dither(c, 1, 14, 22, 13, shade(t ?? P.blu3, -0.25), 0.25); hline(c, 1, 14, 22, shade(t ?? P.blu3, 0.2))
} })
def('desk', { w: 32, h: 22, fw: 32, fh: 12, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 32, 10, P.wood3); hline(c, 0, 10, 32, P.wood1)
  box(c, 1, 10, 12, 12, P.wood2); box(c, 19, 10, 12, 12, P.wood2)
  hline(c, 4, 13, 6, P.wood4); hline(c, 4, 17, 6, P.wood4); hline(c, 22, 13, 6, P.wood4); hline(c, 22, 17, 6, P.wood4)
  rect(c, 13, 10, 6, 10, P.ink2)
} })
def('desk_small', { w: 20, h: 18, fw: 20, fh: 10, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 20, 8, P.wood3); box(c, 1, 8, 4, 10, P.wood2); box(c, 15, 8, 4, 10, P.wood2); rect(c, 5, 8, 10, 2, P.wood1)
} })
def('table', { w: 32, h: 18, fw: 32, fh: 10, layer: 'obj', solid: true, draw: (c, _f, t) => {
  box(c, 0, 0, 32, 10, t ?? P.wood3); rect(c, 2, 10, 2, 8, P.wood1); rect(c, 28, 10, 2, 8, P.wood1); rect(c, 2, 10, 28, 1, P.wood0)
} })
def('table_round', { w: 20, h: 18, fw: 18, fh: 10, layer: 'obj', solid: true, draw: (c, _f, t) => {
  ellipse(c, 10, 5, 9, 4, t ?? P.wood3); ellipse(c, 10, 4, 8, 3, shade(t ?? P.wood3, 0.1)); rect(c, 9, 9, 2, 8, P.wood1); rect(c, 6, 17, 8, 1, P.wood0)
} })
def('chair', { w: 10, h: 16, fw: 10, fh: 6, layer: 'obj', solid: true, draw: (c) => {
  box(c, 1, 0, 8, 8, P.wood2); box(c, 0, 8, 10, 3, P.wood3); vline(c, 1, 11, 5, P.wood1); vline(c, 8, 11, 5, P.wood1)
} })
def('chair_back', { w: 10, h: 14, fw: 10, fh: 6, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 4, 10, 3, P.wood3); vline(c, 1, 7, 7, P.wood1); vline(c, 8, 7, 7, P.wood1); box(c, 1, 8, 8, 6, P.wood2)
} })
def('armchair', { w: 18, h: 20, fw: 18, fh: 10, layer: 'obj', solid: true, draw: (c, _f, t) => {
  const k = t ?? P.red2
  box(c, 2, 0, 14, 10, k); box(c, 0, 6, 4, 12, shade(k, -0.1)); box(c, 14, 6, 4, 12, shade(k, -0.1)); box(c, 3, 10, 12, 6, shade(k, 0.08)); rect(c, 2, 17, 14, 3, P.wood0)
} })
def('sofa', { w: 40, h: 20, fw: 40, fh: 10, layer: 'obj', solid: true, draw: (c, _f, t) => {
  const k = t ?? P.grn2
  box(c, 2, 0, 36, 10, k); box(c, 0, 6, 5, 12, shade(k, -0.12)); box(c, 35, 6, 5, 12, shade(k, -0.12)); box(c, 4, 10, 32, 6, shade(k, 0.08)); vline(c, 20, 10, 6, shade(k, -0.2)); rect(c, 2, 17, 36, 3, P.wood0)
} })
def('wardrobe', { w: 24, h: 36, fw: 24, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 24, 36, P.wood2); vline(c, 12, 2, 32, P.wood0); px(c, 10, 18, P.amb3); px(c, 13, 18, P.amb3); hline(c, 0, 2, 24, P.wood3)
} })
def('cabinet', { w: 16, h: 20, fw: 16, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 16, 20, P.wood2); hline(c, 1, 7, 14, P.wood0); hline(c, 1, 13, 14, P.wood0); px(c, 7, 4, P.amb3); px(c, 7, 10, P.amb3); px(c, 7, 16, P.amb3)
} })
def('filing', { w: 14, h: 26, fw: 14, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 14, 26, P.grey1, 0.2); for (let i = 0; i < 4; i++) { hline(c, 1, 6 * i + 6, 12, P.ink2); rect(c, 5, 6 * i + 2, 4, 1, P.grey4) }
} })
def('bookshelf', { w: 24, h: 36, fw: 24, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  const r = rng(77)
  box(c, 0, 0, 24, 36, P.wood1)
  for (let s = 0; s < 4; s++) {
    const y = 2 + s * 8
    rect(c, 2, y, 20, 7, P.wood0)
    for (let x = 2; x < 22;) { const w = 1 + Math.floor(r() * 3), h = 4 + Math.floor(r() * 3); const col = [P.red2, P.grn3, P.blu3, P.pap2, P.wood4, P.plum2][Math.floor(r() * 6)]; rect(c, x, y + 7 - h, w, h, col); x += w + (r() < 0.2 ? 1 : 0) }
    hline(c, 1, y + 7, 22, P.wood3)
  }
} })
def('shelf_archive', { w: 32, h: 40, fw: 32, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  const r = rng(12)
  for (let s = 0; s < 4; s++) { const y = 4 + s * 9; hline(c, 0, y + 8, 32, P.grey3); for (let x = 1; x < 31; x += 7) { const col = r() < 0.7 ? P.pap2 : P.pap3; if (r() < 0.85) { box(c, x, y + 2, 6, 6, col, 0.15, -0.3); hline(c, x + 2, y + 4, 2, P.ink3) } } }
  vline(c, 0, 0, 40, P.grey2); vline(c, 31, 0, 40, P.grey1)
} })
def('boxes', { w: 18, h: 18, fw: 18, fh: 10, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 6, 11, 12, P.pap3); box(c, 8, 8, 10, 10, P.pap2); box(c, 2, 0, 9, 7, P.pap2); hline(c, 3, 3, 7, P.wood3); hline(c, 9, 12, 8, P.wood3)
} })
def('crate', { w: 16, h: 16, fw: 16, fh: 10, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 16, 16, P.wood3); rect(c, 1, 1, 14, 14, P.wood2); for (let i = 1; i < 15; i++) px(c, i, i, P.wood4); hline(c, 0, 0, 16, P.wood4)
} })
def('barrel', { w: 12, h: 16, fw: 12, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  rect(c, 1, 1, 10, 15, P.red1); ellipse(c, 6, 2, 5, 2, P.red2); hline(c, 1, 5, 10, P.grey1); hline(c, 1, 11, 10, P.grey1); vline(c, 10, 2, 13, P.red0)
} })
def('coatrack', { w: 10, h: 28, fw: 6, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  vline(c, 4, 4, 22, P.wood1); rect(c, 2, 26, 6, 2, P.wood1); rect(c, 1, 3, 8, 1, P.wood1); rect(c, 0, 6, 5, 10, P.ink3); rect(c, 1, 4, 3, 2, P.ink2)
} })
def('plant', { w: 12, h: 20, fw: 10, fh: 5, layer: 'obj', solid: true, draw: (c) => {
  box(c, 2, 13, 8, 7, P.red2); const r = rng(5); for (let i = 0; i < 26; i++) px(c, 2 + Math.floor(r() * 8 + Math.sin(i) * 2), 1 + Math.floor(r() * 12), r() < 0.5 ? P.grn3 : P.grn2)
} })
def('radiator', { w: 18, h: 12, fw: 18, fh: 3, layer: 'obj', solid: true, draw: (c) => {
  for (let i = 0; i < 18; i += 3) box(c, i, 0, 2, 12, P.grey3, 0.3, -0.3); hline(c, 0, 10, 18, P.grey2)
} })
def('lamp_floor', { w: 10, h: 30, fw: 6, fh: 4, layer: 'obj', solid: true, light: { x: 5, y: 4, r: 78, color: '#f2c27a', intensity: 1 }, draw: (c) => {
  rect(c, 1, 0, 8, 6, P.amb3); hline(c, 1, 0, 8, P.amb4); hline(c, 0, 5, 10, P.amb2); vline(c, 4, 6, 22, P.ink2); rect(c, 2, 28, 6, 2, P.ink2)
} })
def('streetlamp', { w: 12, h: 48, fw: 4, fh: 4, layer: 'obj', solid: true, light: { x: 6, y: 6, r: 82, color: '#e8c27a', intensity: 1, flicker: 0.04 }, draw: (c) => {
  vline(c, 5, 6, 40, P.ink3); vline(c, 6, 6, 40, P.grey0); rect(c, 3, 44, 6, 4, P.ink3)
  rect(c, 2, 2, 8, 4, P.ink2); rect(c, 3, 5, 6, 2, P.amb4); hline(c, 1, 2, 10, P.grey0)
} })
def('phone_booth', { w: 18, h: 36, fw: 18, fh: 10, layer: 'obj', solid: true, light: { x: 9, y: 8, r: 34, color: '#f0e6b8', intensity: 0.7, flicker: 0.08 }, draw: (c) => {
  box(c, 0, 4, 18, 32, P.red2); rect(c, 2, 8, 14, 22, P.blu3); dither(c, 2, 8, 14, 22, P.blu5, 0.2)
  rect(c, 1, 0, 16, 5, P.red1); rect(c, 3, 1, 12, 2, P.amb4); vline(c, 9, 8, 22, P.red1); hline(c, 2, 18, 14, P.red1); rect(c, 6, 14, 4, 5, P.ink2)
} })
def('kiosk', { w: 40, h: 36, fw: 40, fh: 14, layer: 'obj', solid: true, light: { x: 20, y: 20, r: 40, color: '#f2d37a', intensity: 0.6 }, draw: (c) => {
  box(c, 0, 8, 40, 28, P.grn2); rect(c, 0, 0, 40, 9, P.grn1); for (let i = 0; i < 40; i += 6) rect(c, i, 6, 3, 3, P.pap1)
  rect(c, 3, 12, 34, 12, P.ink2); rect(c, 4, 13, 32, 10, P.amb1)
  const r = rng(3); for (let i = 0; i < 6; i++) { const x = 5 + i * 5; rect(c, x, 14 + (i % 2), 4, 7, r() < 0.5 ? P.pap1 : P.pap0); hline(c, x, 15 + (i % 2), 4, P.ink3) }
  box(c, 2, 24, 36, 4, P.wood2); rect(c, 3, 28, 34, 8, P.grn1)
} })
def('bench', { w: 32, h: 14, fw: 32, fh: 6, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 32, 4, P.wood2); box(c, 0, 5, 32, 3, P.wood3); vline(c, 2, 8, 6, P.ink2); vline(c, 29, 8, 6, P.ink2)
} })
def('car', { w: 48, h: 28, fw: 48, fh: 18, layer: 'obj', solid: true, draw: (c, _f, t) => {
  const k = t ?? P.blu3
  ellipse(c, 24, 25, 22, 3, 'rgba(0,0,0,0.35)')
  box(c, 0, 9, 48, 14, k); box(c, 10, 2, 26, 9, shade(k, -0.1)); rect(c, 12, 3, 10, 6, P.blu5); rect(c, 24, 3, 10, 6, P.blu4); dither(c, 12, 3, 22, 6, P.blu6, 0.15)
  hline(c, 0, 15, 48, shade(k, 0.2)); rect(c, 0, 12, 3, 3, P.amb4); rect(c, 45, 12, 3, 3, P.red3)
  rect(c, 6, 20, 8, 6, P.ink1); rect(c, 34, 20, 8, 6, P.ink1); rect(c, 8, 22, 4, 2, P.grey2); rect(c, 36, 22, 4, 2, P.grey2)
} })
def('trashcan', { w: 10, h: 14, fw: 10, fh: 6, layer: 'obj', solid: true, draw: (c) => {
  box(c, 1, 2, 8, 12, P.grey1, 0.25); rect(c, 0, 1, 10, 2, P.grey2); for (let i = 2; i < 9; i += 2) vline(c, i, 4, 9, P.grey0)
} })
def('hydrant', { w: 8, h: 12, fw: 6, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  box(c, 2, 2, 4, 10, P.red3); rect(c, 1, 5, 6, 2, P.red2); rect(c, 2, 0, 4, 2, P.red2)
} })
def('mailbox', { w: 10, h: 18, fw: 8, fh: 5, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 10, 12, P.blu3); rect(c, 2, 3, 6, 1, P.ink1); vline(c, 4, 12, 6, P.ink2); vline(c, 5, 12, 6, P.ink2)
} })
def('tree_bare', { w: 32, h: 48, fw: 6, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  const r = rng(9)
  rect(c, 14, 20, 4, 28, P.wood0)
  const branch = (x: number, y: number, a: number, l: number, d: number): void => { if (d > 4 || l < 2) return; for (let i = 0; i < l; i++) px(c, x + Math.cos(a) * i, y - Math.sin(a) * i, d < 2 ? P.wood0 : P.wood1); branch(x + Math.cos(a) * l, y - Math.sin(a) * l, a + 0.5 + r() * 0.3, l * 0.7, d + 1); branch(x + Math.cos(a) * l, y - Math.sin(a) * l, a - 0.5 - r() * 0.3, l * 0.7, d + 1) }
  branch(16, 22, Math.PI / 2, 10, 0)
} })
def('fence', { w: 16, h: 20, fw: 16, fh: 3, layer: 'obj', solid: true, draw: (c) => {
  hline(c, 0, 4, 16, P.grey1); hline(c, 0, 14, 16, P.grey1); for (let i = 1; i < 16; i += 4) { vline(c, i, 0, 20, P.grey0); px(c, i, 0, P.grey2) }
} })
def('wire_fence', { w: 16, h: 24, fw: 16, fh: 3, layer: 'obj', solid: true, draw: (c) => {
  vline(c, 0, 0, 24, P.grey1); for (let y = 0; y < 22; y += 3) for (let x = (y / 3) % 2; x < 16; x += 2) px(c, x, y + (x % 3 === 0 ? 1 : 0), P.grey2)
} })
def('bus_stop', { w: 14, h: 34, fw: 4, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  vline(c, 6, 10, 24, P.grey1); vline(c, 7, 10, 24, P.grey0); box(c, 0, 0, 14, 12, P.ink3); rect(c, 2, 2, 10, 4, P.amb3); hline(c, 3, 8, 8, P.grey4); rect(c, 4, 32, 6, 2, P.ink3)
} })
def('suitcase', { w: 18, h: 12, fw: 18, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 2, 18, 10, P.wood2); hline(c, 0, 6, 18, P.wood1); rect(c, 6, 0, 6, 3, P.ink3); px(c, 3, 4, P.amb3); px(c, 14, 4, P.amb3)
} })
def('graffiti67', { w: 30, h: 14, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  const k = '#c9c4b0'
  rect(c, 2, 2, 7, 2, k); rect(c, 2, 2, 2, 10, k); rect(c, 2, 10, 7, 2, k); rect(c, 7, 6, 2, 6, k); rect(c, 2, 6, 7, 2, k)
  rect(c, 16, 2, 9, 2, k); for (let i = 0; i < 9; i++) rect(c, 23 - Math.floor(i / 1.5), 4 + i, 2, 1, k); px(c, 12, 7, k); px(c, 27, 12, k)
} })
def('typewriter_desk', { w: 32, h: 26, fw: 32, fh: 12, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 4, 32, 10, P.wood3); hline(c, 0, 14, 32, P.wood1); box(c, 1, 14, 12, 12, P.wood2); box(c, 19, 14, 12, 12, P.wood2); rect(c, 13, 14, 6, 10, P.ink2)
  box(c, 9, 0, 14, 7, P.ink3, 0.25); rect(c, 11, 0, 10, 2, P.pap0); rect(c, 24, 5, 6, 4, P.pap1); hline(c, 25, 6, 4, P.grey3)
} })
// ---------- machines / industrial ----------
def('machine', { w: 40, h: 34, fw: 40, fh: 18, layer: 'obj', solid: true, draw: (c, f) => {
  box(c, 0, 8, 40, 26, P.grey1, 0.2); box(c, 4, 0, 32, 12, P.teal1); rect(c, 8, 3, 6, 6, P.ink2); circleRing(c, 11, 6, 3, P.grey3)
  for (let i = 0; i < 5; i++) vline(c, 18 + i * 3, 14, 16, P.pap1)
  rect(c, 2, 20, 36, 2, P.ink3); px(c, 30, 4, f % 2 ? P.red4 : P.red1); rect(c, 22, 3, 10, 2, P.grey3)
} , frames: 2 })
def('boiler', { w: 28, h: 40, fw: 28, fh: 16, layer: 'obj', solid: true, draw: (c) => {
  rect(c, 2, 4, 24, 34, P.red1); ellipse(c, 14, 5, 12, 4, P.red2); vline(c, 24, 6, 30, P.red0); rect(c, 10, 22, 8, 8, P.ink2); rect(c, 11, 24, 6, 4, P.amb1)
  for (let y = 10; y < 38; y += 8) hline(c, 2, y, 24, P.red0); circleRing(c, 14, 14, 3, P.grey3)
} })
def('pipes', { w: 32, h: 24, fw: 32, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  rect(c, 0, 4, 32, 3, P.grey2); hline(c, 0, 4, 32, P.grey3); rect(c, 0, 14, 32, 4, P.red1); hline(c, 0, 14, 32, P.red2); rect(c, 10, 4, 3, 20, P.grey1); rect(c, 26, 7, 2, 7, P.grey1)
} })
def('conveyor', { w: 48, h: 16, fw: 48, fh: 12, layer: 'obj', solid: true, frames: 4, draw: (c, f) => {
  box(c, 0, 2, 48, 8, P.ink3); for (let i = (f * 2) % 6; i < 48; i += 6) vline(c, i, 3, 6, P.grey1); rect(c, 2, 10, 2, 6, P.grey0); rect(c, 44, 10, 2, 6, P.grey0)
} })
def('train_wagon', { w: 80, h: 36, fw: 80, fh: 16, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 4, 80, 26, P.red1); for (let i = 4; i < 80; i += 8) vline(c, i, 6, 22, P.red0); rect(c, 30, 8, 18, 20, P.red0); vline(c, 39, 8, 20, P.ink2)
  rect(c, 0, 30, 80, 2, P.ink1); for (const x of [8, 22, 56, 70]) { ellipse(c, x, 32, 4, 3, P.ink2); px(c, x, 32, P.grey2) }
  rect(c, 6, 10, 18, 3, P.pap2); hline(c, 7, 11, 16, P.ink3)
} })
def('signal_box', { w: 48, h: 56, fw: 48, fh: 20, layer: 'obj', solid: true, light: { x: 24, y: 20, r: 50, color: '#f0c070', intensity: 0.8 }, draw: (c) => {
  box(c, 2, 24, 44, 32, P.wood1); rect(c, 0, 0, 48, 8, P.ink3); box(c, 4, 8, 40, 16, P.wood2); rect(c, 8, 11, 32, 9, P.amb2); dither(c, 8, 11, 32, 9, P.amb3, 0.4)
  for (let i = 8; i < 40; i += 8) vline(c, i, 11, 9, P.wood0); rect(c, 18, 38, 10, 18, P.ink2); for (let y = 30; y < 56; y += 4) hline(c, 2, y, 44, P.wood0)
} })
def('signal_post', { w: 10, h: 40, fw: 4, fh: 4, layer: 'obj', solid: true, frames: 2, light: { x: 5, y: 5, r: 18, color: '#ff4a3a', intensity: 0.6 }, draw: (c, f) => {
  vline(c, 4, 8, 32, P.grey1); rect(c, 1, 0, 8, 12, P.ink2); ellipse(c, 5, 4, 2, 2, f ? P.red4 : P.red1); ellipse(c, 5, 9, 2, 2, P.grn1)
} })
def('crane_hook', { w: 16, h: 40, fw: 0, fh: 0, layer: 'obj', solid: false, draw: (c) => {
  vline(c, 7, 0, 30, P.grey2); vline(c, 8, 0, 30, P.grey1); rect(c, 5, 30, 6, 4, P.grey3); rect(c, 7, 34, 2, 4, P.grey3); px(c, 6, 37, P.grey3)
} })
def('rubble', { w: 24, h: 12, fw: 24, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  const r = rng(41); for (let i = 0; i < 40; i++) { const x = Math.floor(r() * 22), y = 3 + Math.floor(r() * 8); rect(c, x, y, 2, 2, r() < 0.5 ? P.grey1 : r() < 0.5 ? P.wood1 : P.red1) }
  vline(c, 4, 0, 8, P.wood0); hline(c, 3, 2, 8, P.wood0)
} })
def('burnt_beam', { w: 40, h: 10, fw: 40, fh: 6, layer: 'obj', solid: true, draw: (c) => {
  rect(c, 0, 3, 40, 5, P.ink2); dither(c, 0, 3, 40, 5, P.ink0, 0.5); hline(c, 0, 3, 40, P.grey0); px(c, 12, 4, P.red2); px(c, 30, 6, P.amb1)
} })
// ---------- hospital / institutional ----------
def('hospital_bed', { w: 20, h: 32, fw: 20, fh: 28, layer: 'obj', solid: true, draw: (c) => {
  rect(c, 0, 0, 20, 2, P.grey3); vline(c, 0, 0, 30, P.grey3); vline(c, 19, 0, 30, P.grey3); rect(c, 1, 3, 18, 26, P.grey5); rect(c, 3, 4, 14, 5, P.pap0); rect(c, 1, 12, 18, 16, P.blu5); hline(c, 1, 12, 18, P.blu6); rect(c, 0, 29, 20, 3, P.grey2)
} })
def('curtain', { w: 32, h: 34, fw: 32, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  hline(c, 0, 0, 32, P.grey3); for (let x = 0; x < 32; x += 4) { rect(c, x, 1, 3, 33, P.grn4); vline(c, x + 2, 1, 33, P.grn3) }
} })
def('trolley', { w: 16, h: 16, fw: 16, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  hline(c, 0, 4, 16, P.grey3); hline(c, 0, 10, 16, P.grey3); vline(c, 1, 4, 10, P.grey2); vline(c, 14, 4, 10, P.grey2); rect(c, 3, 1, 4, 3, P.pap0); rect(c, 9, 2, 2, 2, P.blu5); px(c, 1, 15, P.ink2); px(c, 14, 15, P.ink2)
} })
def('counter', { w: 48, h: 20, fw: 48, fh: 12, layer: 'obj', solid: true, draw: (c, _f, t) => {
  const k = t ?? P.wood2; box(c, 0, 0, 48, 6, shade(k, 0.15)); box(c, 0, 6, 48, 14, k); for (let i = 6; i < 48; i += 12) vline(c, i, 8, 10, shade(k, -0.25))
} })
def('water_cooler', { w: 10, h: 22, fw: 8, fh: 5, layer: 'obj', solid: true, draw: (c) => {
  rect(c, 2, 0, 6, 8, P.blu5); dither(c, 2, 0, 6, 8, P.blu6, 0.3); box(c, 1, 8, 8, 14, P.grey4); px(c, 3, 12, P.blu4); px(c, 6, 12, P.red3)
} })
def('chair_row', { w: 40, h: 16, fw: 40, fh: 6, layer: 'obj', solid: true, draw: (c) => {
  for (let i = 0; i < 4; i++) { box(c, i * 10 + 1, 0, 8, 7, P.teal1); box(c, i * 10, 7, 10, 3, P.teal2) } hline(c, 0, 11, 40, P.grey2); vline(c, 2, 11, 5, P.grey1); vline(c, 37, 11, 5, P.grey1)
} })
def('cell_bars', { w: 16, h: 32, fw: 16, fh: 3, layer: 'obj', solid: true, draw: (c) => {
  hline(c, 0, 0, 16, P.grey2); for (let i = 1; i < 16; i += 3) vline(c, i, 0, 32, P.grey2)
} })
def('vending', { w: 16, h: 30, fw: 16, fh: 8, layer: 'obj', solid: true, light: { x: 8, y: 10, r: 24, color: '#ffb36b', intensity: 0.45 }, draw: (c) => {
  box(c, 0, 0, 16, 30, P.red2); rect(c, 2, 3, 12, 14, P.amb2); for (let y = 4; y < 16; y += 3) for (let x = 3; x < 14; x += 3) rect(c, x, y, 2, 2, [P.pap0, P.red3, P.blu5][(x + y) % 3]); rect(c, 4, 22, 8, 2, P.ink2)
} })
def('piano', { w: 32, h: 26, fw: 32, fh: 10, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 32, 18, P.ink2, 0.25); rect(c, 2, 14, 28, 4, P.grey5); for (let i = 3; i < 30; i += 3) px(c, i, 14, P.ink1); box(c, 0, 18, 32, 4, P.ink1); vline(c, 2, 22, 4, P.ink1); vline(c, 29, 22, 4, P.ink1)
} })
def('stove', { w: 16, h: 18, fw: 16, fh: 10, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 16, 18, P.grey4, 0.2); ellipse(c, 4, 3, 2, 1, P.ink2); ellipse(c, 11, 3, 2, 1, P.ink2); rect(c, 2, 8, 12, 7, P.grey2); hline(c, 3, 9, 10, P.grey3)
} })
def('fridge', { w: 14, h: 28, fw: 14, fh: 8, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 14, 28, P.pap1, 0.2); hline(c, 0, 9, 14, P.pap3); vline(c, 11, 3, 4, P.grey2); vline(c, 11, 12, 8, P.grey2)
} })
def('sink', { w: 14, h: 16, fw: 14, fh: 6, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 14, 6, P.grey5, 0.1); rect(c, 2, 1, 10, 3, P.grey3); vline(c, 6, 6, 10, P.grey3); vline(c, 7, 6, 10, P.grey2); px(c, 7, 0, P.grey2)
} })
def('bathtub', { w: 36, h: 18, fw: 36, fh: 14, layer: 'obj', solid: true, draw: (c) => {
  box(c, 0, 0, 36, 16, P.grey5, 0.1); rect(c, 3, 2, 30, 10, P.grey3); rect(c, 4, 3, 28, 8, P.blu4); px(c, 2, 16, P.amb2); px(c, 33, 16, P.amb2)
} })
def('tv', { w: 16, h: 18, fw: 14, fh: 6, layer: 'obj', solid: true, frames: 3, light: { x: 8, y: 7, r: 22, color: '#9ab8d6', intensity: 0.5, flicker: 0.2 }, draw: (c, f) => {
  box(c, 0, 0, 16, 12, P.wood1); rect(c, 2, 2, 10, 8, P.blu3); dither(c, 2, 2, 10, 8, P.blu6, 0.2 + f * 0.15); px(c, 13, 3, P.grey3); px(c, 13, 6, P.grey3); vline(c, 2, 12, 6, P.ink2); vline(c, 13, 12, 6, P.ink2)
} })
def('radio', { w: 14, h: 10, fw: 0, fh: 0, layer: 'obj', solid: false, draw: (c) => {
  box(c, 0, 1, 14, 9, P.wood3); rect(c, 2, 3, 5, 5, P.pap2); dither(c, 2, 3, 5, 5, P.wood2, 0.5); px(c, 10, 4, P.amb3); px(c, 10, 7, P.grey3); hline(c, 3, 0, 6, P.grey2)
} })
def('jukebox', { w: 18, h: 28, fw: 18, fh: 8, layer: 'obj', solid: true, light: { x: 9, y: 10, r: 30, color: '#ff8a5a', intensity: 0.5, flicker: 0.05 }, draw: (c) => {
  box(c, 0, 6, 18, 22, P.wood2); ellipse(c, 9, 7, 9, 6, P.amb3); ellipse(c, 9, 7, 7, 4, P.red3); rect(c, 3, 14, 12, 6, P.amb4); for (let i = 4; i < 14; i += 2) vline(c, i, 21, 5, P.wood0)
} })
def('swing', { w: 24, h: 34, fw: 24, fh: 4, layer: 'obj', solid: true, draw: (c) => {
  hline(c, 0, 0, 24, P.grey1); vline(c, 0, 0, 34, P.grey1); vline(c, 23, 0, 34, P.grey1); vline(c, 8, 1, 22, P.grey2); vline(c, 15, 1, 22, P.grey2); rect(c, 7, 23, 10, 2, P.wood2)
} })
def('stairs_down', { w: 16, h: 16, fw: 16, fh: 16, layer: 'floor', solid: false, draw: (c) => {
  for (let i = 0; i < 4; i++) { rect(c, 0, i * 4, 16, 4, shade(P.grey1, -i * 0.18)); hline(c, 0, i * 4, 16, shade(P.grey2, -i * 0.15)) }
} })
// ---------- floor decals ----------
def('rug', { w: 48, h: 32, fw: 48, fh: 32, layer: 'floor', solid: false, draw: (c, _f, t) => {
  const k = t ?? P.red2; rect(c, 0, 0, 48, 32, shade(k, -0.25)); rect(c, 2, 2, 44, 28, k); dither(c, 2, 2, 44, 28, shade(k, -0.2), 0.2); rect(c, 6, 6, 36, 20, shade(k, -0.15)); rect(c, 8, 8, 32, 16, k); rect(c, 22, 14, 4, 4, P.amb2)
} })
def('puddle', { w: 24, h: 8, fw: 24, fh: 8, layer: 'floor', solid: false, draw: (c) => {
  ellipse(c, 12, 4, 11, 3, P.blu2); ellipse(c, 11, 3, 7, 1, P.blu3); hline(c, 8, 3, 3, P.blu5)
} })
def('manhole', { w: 14, h: 8, fw: 14, fh: 8, layer: 'floor', solid: false, draw: (c) => {
  ellipse(c, 7, 4, 6, 3, P.ink2); ellipse(c, 7, 4, 5, 2, P.grey0); hline(c, 3, 4, 8, P.ink3)
} })
def('chalk_ring', { w: 20, h: 12, fw: 20, fh: 12, layer: 'floor', solid: false, draw: (c) => {
  for (let a = 0; a < 360; a += 5) { const rad = (a * Math.PI) / 180; px(c, 7 + Math.cos(rad) * 5, 6 + Math.sin(rad) * 4, P.grey5); px(c, 13 + Math.cos(rad) * 5, 6 + Math.sin(rad) * 4, P.grey5) }
} })
def('paper_scatter', { w: 24, h: 12, fw: 24, fh: 12, layer: 'floor', solid: false, draw: (c) => {
  rect(c, 1, 2, 6, 4, P.pap1); rect(c, 10, 6, 5, 4, P.pap2); rect(c, 17, 1, 6, 5, P.pap0); hline(c, 2, 3, 4, P.grey3); hline(c, 18, 3, 4, P.grey3)
} })
def('blood_stain', { w: 16, h: 8, fw: 16, fh: 8, layer: 'floor', solid: false, draw: (c) => { ellipse(c, 8, 4, 6, 2, P.red0); px(c, 2, 5, P.red0); px(c, 13, 2, P.red0) } })
def('shadow_patch', { w: 32, h: 16, fw: 32, fh: 16, layer: 'floor', solid: false, draw: (c) => { dither(c, 0, 0, 32, 16, 'rgba(0,0,0,0.5)', 0.5) } })
// ---------- wall-mounted ----------
def('window', { w: 20, h: 18, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c, _f, t) => {
  box(c, 0, 0, 20, 18, P.wood1); rect(c, 2, 2, 16, 13, t ?? P.blu2); dither(c, 2, 2, 16, 13, P.blu3, 0.3); vline(c, 10, 2, 13, P.wood1); hline(c, 2, 8, 16, P.wood1); hline(c, 0, 16, 20, P.wood3)
  for (let i = 0; i < 4; i++) px(c, 4 + i * 4, 4 + (i % 3) * 3, P.blu5)
} })
def('window_lit', { w: 20, h: 18, fw: 0, fh: 0, layer: 'wall', solid: false, light: { x: 10, y: 9, r: 26, color: '#f2c27a', intensity: 0.6 }, draw: (c) => {
  box(c, 0, 0, 20, 18, P.ink3); rect(c, 2, 2, 16, 13, P.amb3); dither(c, 2, 2, 16, 13, P.amb4, 0.3); vline(c, 10, 2, 13, P.ink3); hline(c, 2, 8, 16, P.ink3); rect(c, 3, 9, 6, 6, P.amb2)
} })
def('window_dark', { w: 20, h: 18, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 20, 18, P.ink3); rect(c, 2, 2, 16, 13, P.ink1); vline(c, 10, 2, 13, P.ink3); hline(c, 2, 8, 16, P.ink3); px(c, 5, 4, P.blu3)
} })
def('window_broken', { w: 20, h: 18, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 20, 18, P.ink3); rect(c, 2, 2, 16, 13, P.ink0); for (let i = 0; i < 6; i++) { px(c, 3 + i, 3 + i * 2, P.blu4); px(c, 16 - i, 4 + i, P.blu4) } rect(c, 11, 2, 7, 4, P.blu3)
} })
def('door', { w: 16, h: 28, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c, _f, t) => {
  const k = t ?? P.wood2; box(c, 0, 0, 16, 28, P.wood0); rect(c, 2, 2, 12, 26, k); rect(c, 4, 4, 8, 8, shade(k, -0.12)); rect(c, 4, 15, 8, 9, shade(k, -0.12)); px(c, 12, 15, P.amb3)
} })
def('door_glass', { w: 16, h: 28, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 16, 28, P.wood0); rect(c, 2, 2, 12, 26, P.wood2); rect(c, 4, 4, 8, 10, P.pap2); dither(c, 4, 4, 8, 10, P.pap0, 0.3); hline(c, 5, 7, 6, P.ink3); px(c, 12, 16, P.amb3)
} })
def('door_metal', { w: 16, h: 28, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 16, 28, P.ink3); rect(c, 2, 2, 12, 26, P.grey1); for (let y = 5; y < 26; y += 7) hline(c, 2, y, 12, P.grey0); px(c, 11, 15, P.grey3)
} })
def('elevator', { w: 24, h: 30, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 24, 30, P.amb1); rect(c, 2, 4, 20, 26, P.grey2); vline(c, 11, 4, 26, P.grey0); vline(c, 12, 4, 26, P.grey3); rect(c, 8, 0, 8, 3, P.ink2); px(c, 11, 1, P.amb4)
} })
def('painting', { w: 18, h: 14, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c, _f, t) => {
  box(c, 0, 0, 18, 14, P.amb1); rect(c, 2, 2, 14, 10, t ?? P.grn2); rect(c, 2, 8, 14, 4, P.grn1); ellipse(c, 11, 5, 2, 2, P.amb3)
} })
def('portrait_frame', { w: 12, h: 16, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 12, 16, P.amb1); rect(c, 2, 2, 8, 12, P.ink2); ellipse(c, 6, 6, 2, 3, P.skin3); rect(c, 3, 10, 6, 4, P.ink3)
} })
def('poster', { w: 12, h: 16, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c, _f, t) => {
  rect(c, 0, 0, 12, 16, P.pap1); rect(c, 1, 1, 10, 7, t ?? P.red3); for (let y = 10; y < 15; y += 2) hline(c, 2, y, 8, P.grey2)
} })
def('wanted', { w: 12, h: 16, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  rect(c, 0, 0, 12, 16, P.pap2); hline(c, 2, 2, 8, P.ink2); rect(c, 3, 4, 6, 7, P.grey1); ellipse(c, 6, 6, 1, 1, P.ink2); rect(c, 4, 8, 4, 3, P.ink2); hline(c, 2, 13, 8, P.ink3)
} })
def('corkboard', { w: 40, h: 26, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 40, 26, P.wood1); rect(c, 2, 2, 36, 22, P.wood4); dither(c, 2, 2, 36, 22, P.wood3, 0.35)
  const notes: [number, number, string][] = [[5, 4, P.pap0], [16, 6, P.pap1], [28, 3, P.grey5], [8, 14, P.pap2], [22, 15, P.pap0], [31, 13, P.pap1]]
  for (const [x, y, k] of notes) { rect(c, x, y, 7, 6, k); px(c, x + 3, y, P.red3) }
  hline(c, 8, 7, 12, P.red3); for (let i = 0; i < 10; i++) px(c, 12 + i, 10 + (i >> 1), P.red3)
} })
def('clock', { w: 10, h: 10, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  ellipse(c, 5, 5, 4, 4, P.wood2); ellipse(c, 5, 5, 3, 3, P.pap0); vline(c, 5, 2, 3, P.ink1); hline(c, 5, 5, 2, P.ink1)
} })
def('mirror', { w: 14, h: 20, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c, _f, t) => {
  box(c, 0, 0, 14, 20, P.grey3); rect(c, 2, 2, 10, 16, t ?? P.blu4); dither(c, 2, 2, 10, 16, P.blu5, 0.25); vline(c, 4, 3, 10, P.blu6); vline(c, 5, 5, 4, P.blu6)
} })
def('mirror_covered', { w: 14, h: 20, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 14, 20, P.grey3); rect(c, 1, 1, 12, 18, P.pap1); for (let y = 3; y < 18; y += 3) hline(c, 1, y, 12, P.pap2); rect(c, 1, 16, 12, 3, P.pap3)
} })
def('key_rack', { w: 20, h: 12, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 20, 12, P.wood2); for (let i = 0; i < 5; i++) { px(c, 2 + i * 4, 3, P.amb3); vline(c, 2 + i * 4, 4, i === 3 ? 0 : 4, P.amb2) }
} })
def('calendar', { w: 10, h: 14, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  rect(c, 0, 0, 10, 14, P.pap0); rect(c, 0, 0, 10, 4, P.red3); for (let y = 6; y < 13; y += 2) for (let x = 1; x < 9; x += 2) px(c, x, y, P.grey2); px(c, 5, 8, P.red3)
} })
def('sign', { w: 32, h: 10, fw: 0, fh: 0, layer: 'wall', solid: false, frames: 2, light: { x: 16, y: 5, r: 34, color: '#ff6b4a', intensity: 0.55, flicker: 0.1 }, draw: (c, f, t) => {
  box(c, 0, 0, 32, 10, P.ink2); for (let i = 3; i < 29; i += 3) rect(c, i, 3, 2, 4, f ? shade(t ?? P.red4, 0.2) : t ?? P.red4)
} })
def('xray', { w: 20, h: 16, fw: 0, fh: 0, layer: 'wall', solid: false, light: { x: 10, y: 8, r: 24, color: '#cfe0ef', intensity: 0.5 }, draw: (c) => {
  box(c, 0, 0, 20, 16, P.grey2); rect(c, 2, 2, 16, 12, P.blu6); for (let i = 0; i < 4; i++) hline(c, 5, 5 + i * 2, 10, P.grey3); vline(c, 10, 3, 10, P.grey4)
} })
def('blackboard', { w: 36, h: 20, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => {
  box(c, 0, 0, 36, 20, P.wood1); rect(c, 2, 2, 32, 15, P.grn1); for (let i = 0; i < 4; i++) hline(c, 4 + i * 3, 5 + i * 3, 10 + i * 3, P.grey4); hline(c, 2, 18, 32, P.wood3)
} })
def('crucifix', { w: 8, h: 12, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c) => { vline(c, 3, 0, 12, P.wood1); vline(c, 4, 0, 12, P.wood2); hline(c, 0, 3, 8, P.wood2) } })
def('logo_rings', { w: 22, h: 14, fw: 0, fh: 0, layer: 'wall', solid: false, draw: (c, _f, t) => {
  const k = t ?? P.grey3; circleRing(c, 7, 7, 5, k); circleRing(c, 14, 7, 5, k); circleRing(c, 7, 7, 4, shade(k, -0.2)); circleRing(c, 14, 7, 4, shade(k, -0.2))
} })
// ---------- small items (on surfaces, no collision) ----------
const item = (name: string, w: number, h: number, draw: (c: Ctx) => void) => def(name, { w, h, fw: 0, fh: 0, layer: 'obj', solid: false, draw })
item('item_paper', 8, 6, (c) => { rect(c, 0, 0, 8, 6, P.pap0); hline(c, 1, 2, 6, P.grey3); hline(c, 1, 4, 4, P.grey3) })
item('item_folder', 10, 7, (c) => { rect(c, 0, 1, 10, 6, P.pap2); rect(c, 0, 0, 4, 1, P.pap2); hline(c, 2, 3, 5, P.red2) })
item('item_photo', 7, 6, (c) => { rect(c, 0, 0, 7, 6, P.grey5); rect(c, 1, 1, 5, 3, P.grey1) })
item('item_cassette', 8, 5, (c) => { rect(c, 0, 0, 8, 5, P.ink3); rect(c, 1, 1, 6, 2, P.pap1); px(c, 2, 2, P.ink1); px(c, 5, 2, P.ink1) })
item('item_key', 6, 4, (c) => { ellipse(c, 1, 2, 1, 1, P.amb3); hline(c, 2, 2, 4, P.amb3); px(c, 5, 3, P.amb3) })
item('item_bottle', 4, 9, (c) => { rect(c, 1, 0, 2, 3, P.grn3); rect(c, 0, 3, 4, 6, P.grn2); px(c, 1, 4, P.grn5) })
item('item_cups', 10, 5, (c) => { rect(c, 0, 1, 3, 4, P.grey5); px(c, 3, 2, P.grey5); rect(c, 6, 1, 3, 4, P.grey5); px(c, 9, 2, P.grey5) })
item('item_book', 8, 5, (c) => { rect(c, 0, 0, 8, 5, P.red2); hline(c, 0, 4, 8, P.pap1) })
item('item_box', 8, 7, (c) => { box(c, 0, 0, 8, 7, P.wood3) })
item('item_typewriter', 14, 9, (c) => { box(c, 0, 3, 14, 6, P.ink3, 0.25); rect(c, 2, 0, 10, 4, P.pap0); rect(c, 1, 4, 12, 1, P.grey2); for (let i = 2; i < 12; i += 2) px(c, i, 6, P.grey4) })
item('item_phone', 9, 6, (c) => { box(c, 1, 2, 7, 4, P.ink2, 0.3); rect(c, 0, 0, 9, 2, P.ink3); px(c, 4, 3, P.grey3) })
item('item_lamp', 8, 12, (c) => { rect(c, 1, 0, 6, 4, P.grn3); hline(c, 0, 4, 8, P.grn2); vline(c, 3, 4, 7, P.amb2); rect(c, 1, 11, 6, 1, P.amb2) })
item('item_ashtray', 6, 3, (c) => { ellipse(c, 3, 1, 3, 1, P.grey2); px(c, 2, 1, P.pap0); px(c, 4, 1, P.ink3) })
item('item_glove', 6, 4, (c) => { rect(c, 0, 1, 5, 3, P.wood1); for (let i = 0; i < 4; i++) px(c, i + 1, 0, P.wood1) })
item('item_doll', 6, 9, (c) => { ellipse(c, 3, 2, 2, 2, P.pap1); rect(c, 1, 4, 4, 4, P.red2); px(c, 2, 2, P.ink1); px(c, 4, 2, P.ink1) })
item('item_badge', 6, 6, (c) => { ellipse(c, 3, 3, 2, 3, P.amb3); px(c, 3, 3, P.amb5) })
item('item_matches', 5, 4, (c) => { rect(c, 0, 0, 5, 4, P.red3); hline(c, 0, 1, 5, P.pap0) })
item('item_ring_mark', 8, 5, (c) => { circleRing(c, 2, 2, 2, P.red3); circleRing(c, 5, 2, 2, P.red3) })
item('item_letter', 8, 6, (c) => { rect(c, 0, 0, 8, 6, P.pap1); hline(c, 0, 0, 8, P.pap2); px(c, 1, 1, P.pap2); px(c, 6, 1, P.pap2); px(c, 3, 2, P.pap2); px(c, 4, 2, P.pap2) })
item('item_tools', 10, 4, (c) => { hline(c, 0, 1, 7, P.grey3); rect(c, 7, 0, 3, 3, P.wood2); hline(c, 1, 3, 8, P.grey2) })
item('item_flowers', 6, 9, (c) => { rect(c, 1, 5, 4, 4, P.grey3); px(c, 1, 1, P.red3); px(c, 3, 0, P.pap0); px(c, 5, 2, P.red3); vline(c, 2, 2, 3, P.grn3); vline(c, 4, 2, 3, P.grn3) })
item('item_coat', 12, 8, (c) => { rect(c, 0, 1, 12, 7, P.grey1); hline(c, 0, 1, 12, P.grey2); vline(c, 6, 1, 7, P.ink3) })
item('item_reel', 8, 8, (c) => { ellipse(c, 4, 4, 3, 3, P.ink3); circleRing(c, 4, 4, 3, P.grey2); px(c, 4, 4, P.grey3) })
item('item_cigarette', 4, 2, (c) => { hline(c, 0, 0, 3, P.pap0); px(c, 3, 0, P.amb3) })

/** Extension point: chapter modules may add their own props (keep the palette and house style). */
export function defineProp(name: string, d: PropDef) { if (D[name]) throw new Error(`prop ${name} exists`); D[name] = d }
export { box, canvas, circleRing, dither, ellipse, hline, px, rect, vline }
export function propDef(kind: string): PropDef {
  const d = D[kind]
  if (!d) throw new Error(`Unknown prop: ${kind}`)
  return d
}
export function hasProp(kind: string) { return kind in D }
export const allProps = () => Object.keys(D)

const spriteCache = new Map<string, HTMLCanvasElement[]>()
export function propSprite(kind: string, tint?: string, flip = false): HTMLCanvasElement[] {
  const key = `${kind}|${tint ?? ''}|${flip}`
  let s = spriteCache.get(key)
  if (s) return s
  const d = propDef(kind)
  s = []
  for (let f = 0; f < (d.frames ?? 1); f++) {
    const [cv, ctx] = canvas(d.w, d.h)
    if (flip) { ctx.translate(d.w, 0); ctx.scale(-1, 1) }
    d.draw(ctx, f, tint)
    s.push(cv)
  }
  spriteCache.set(key, s)
  return s
}
