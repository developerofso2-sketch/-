// Pixel drawing helpers. All art is integer-aligned; no anti-aliasing.
import { shade } from './palette'

export type Ctx = CanvasRenderingContext2D
export function canvas(w: number, h: number): [HTMLCanvasElement, Ctx] {
  const c = document.createElement('canvas')
  c.width = Math.max(1, w); c.height = Math.max(1, h)
  const ctx = c.getContext('2d')!
  ctx.imageSmoothingEnabled = false
  return [c, ctx]
}
export function px(ctx: Ctx, x: number, y: number, c: string) { ctx.fillStyle = c; ctx.fillRect(x | 0, y | 0, 1, 1) }
export function rect(ctx: Ctx, x: number, y: number, w: number, h: number, c: string) { ctx.fillStyle = c; ctx.fillRect(x | 0, y | 0, w | 0, h | 0) }
/** Box with lit top edge and dark bottom/right edge: the house style for furniture */
export function box(ctx: Ctx, x: number, y: number, w: number, h: number, c: string, light = 0.18, dark = -0.35) {
  rect(ctx, x, y, w, h, c)
  rect(ctx, x, y, w, 1, shade(c, light))
  rect(ctx, x, y + h - 1, w, 1, shade(c, dark))
  rect(ctx, x + w - 1, y, 1, h, shade(c, dark * 0.6))
}
export function hline(ctx: Ctx, x: number, y: number, w: number, c: string) { rect(ctx, x, y, w, 1, c) }
export function vline(ctx: Ctx, x: number, y: number, h: number, c: string) { rect(ctx, x, y, 1, h, c) }
export function ellipse(ctx: Ctx, cx: number, cy: number, rx: number, ry: number, c: string) {
  ctx.fillStyle = c
  for (let y = -ry; y <= ry; y++) {
    const w = Math.round(rx * Math.sqrt(Math.max(0, 1 - (y * y) / (ry * ry || 1))))
    ctx.fillRect(Math.round(cx - w), Math.round(cy + y), w * 2 + 1, 1)
  }
}
export function circleRing(ctx: Ctx, cx: number, cy: number, r: number, c: string) {
  ctx.fillStyle = c
  for (let a = 0; a < 360; a += 4) {
    const x = Math.round(cx + Math.cos((a * Math.PI) / 180) * r), y = Math.round(cy + Math.sin((a * Math.PI) / 180) * r)
    ctx.fillRect(x, y, 1, 1)
  }
}
/** Ordered-dither fill between two colours (density 0..1) */
const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
export function dither(ctx: Ctx, x: number, y: number, w: number, h: number, c: string, density: number) {
  ctx.fillStyle = c
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) if (BAYER[((y + j) & 3) * 4 + ((x + i) & 3)] / 16 < density) ctx.fillRect(x + i, y + j, 1, 1)
}
/** Sprite from a character map: rows of chars, '.' = transparent */
export function fromMap(rows: string[], colors: Record<string, string>): HTMLCanvasElement {
  const [c, ctx] = canvas(rows[0].length, rows.length)
  rows.forEach((row, y) => [...row].forEach((ch, x) => { if (ch !== '.' && colors[ch]) px(ctx, x, y, colors[ch]) }))
  return c
}
export function flipX(src: HTMLCanvasElement) {
  const [c, ctx] = canvas(src.width, src.height)
  ctx.translate(src.width, 0); ctx.scale(-1, 1); ctx.drawImage(src, 0, 0)
  return c
}
/** 1px dark outline around opaque pixels (used for characters to read on busy floors) */
export function outline(src: HTMLCanvasElement, color: string) {
  const w = src.width, h = src.height
  const [c, ctx] = canvas(w, h)
  const d = src.getContext('2d')!.getImageData(0, 0, w, h).data
  const a = (x: number, y: number) => x >= 0 && y >= 0 && x < w && y < h && d[(y * w + x) * 4 + 3] > 0
  ctx.fillStyle = color
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (!a(x, y) && (a(x - 1, y) || a(x + 1, y) || a(x, y - 1) || a(x, y + 1))) ctx.fillRect(x, y, 1, 1)
  ctx.drawImage(src, 0, 0)
  return c
}
