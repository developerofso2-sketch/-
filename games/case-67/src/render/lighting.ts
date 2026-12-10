// Noir lighting: darkness overlay with soft cut-outs for every light, then an additive colour glow pass.
// Lights are world-space; flicker is deterministic noise per light.
import type { Dir } from '../content/types'
import { settings } from '../save/settings'

export interface Light { x: number; y: number; r: number; color: string; intensity: number; flicker?: number; cone?: Dir; on: boolean; seed: number }
let dark: HTMLCanvasElement, dctx: CanvasRenderingContext2D
function ensure(w: number, h: number) {
  if (!dark) { dark = document.createElement('canvas'); dctx = dark.getContext('2d')! }
  if (dark.width !== w || dark.height !== h) { dark.width = w; dark.height = h }
}
function flick(l: Light, t: number) {
  if (!l.flicker || settings.reduceFlicker) return 1
  const n = Math.sin(t * 13.1 + l.seed) * Math.sin(t * 7.3 + l.seed * 2) * Math.sin(t * 2.1 + l.seed)
  const drop = Math.sin(t * 0.7 + l.seed) > 0.985 ? 0.35 : 0 // rare brown-out
  return Math.max(0.2, 1 - Math.abs(n) * l.flicker * 4 - drop)
}

export function drawLighting(ctx: CanvasRenderingContext2D, w: number, h: number, ox: number, oy: number, zoom: number, darkness: number, tint: string, lights: Light[], t: number) {
  if (darkness <= 0.01) return
  ensure(w, h)
  dctx.globalCompositeOperation = 'source-over'
  dctx.clearRect(0, 0, w, h)
  dctx.fillStyle = tint
  dctx.globalAlpha = darkness
  dctx.fillRect(0, 0, w, h)
  dctx.globalAlpha = 1
  dctx.globalCompositeOperation = 'destination-out'
  for (const l of lights) {
    if (!l.on) continue
    const x = (l.x - ox) * zoom, y = (l.y - oy) * zoom, r = l.r * zoom * (0.96 + 0.04 * flick(l, t))
    if (x < -r || y < -r || x > w + r || y > h + r) continue
    const k = l.intensity * flick(l, t)
    if (l.cone) {
      const ang = { right: 0, down: Math.PI / 2, left: Math.PI, up: -Math.PI / 2 }[l.cone]
      const g = dctx.createRadialGradient(x, y, 2, x, y, r)
      g.addColorStop(0, `rgba(0,0,0,${k})`); g.addColorStop(1, 'rgba(0,0,0,0)')
      dctx.fillStyle = g
      dctx.beginPath(); dctx.moveTo(x, y); dctx.arc(x, y, r, ang - 0.45, ang + 0.45); dctx.closePath(); dctx.fill()
      const g2 = dctx.createRadialGradient(x, y, 0, x, y, 14 * zoom)
      g2.addColorStop(0, `rgba(0,0,0,${k * 0.6})`); g2.addColorStop(1, 'rgba(0,0,0,0)')
      dctx.fillStyle = g2; dctx.fillRect(x - 14 * zoom, y - 14 * zoom, 28 * zoom, 28 * zoom)
    } else {
      const g = dctx.createRadialGradient(x, y, 0, x, y, r)
      g.addColorStop(0, `rgba(0,0,0,${k})`); g.addColorStop(0.3, `rgba(0,0,0,${k * 0.82})`); g.addColorStop(0.65, `rgba(0,0,0,${k * 0.35})`); g.addColorStop(1, 'rgba(0,0,0,0)')
      dctx.fillStyle = g
      dctx.fillRect(x - r, y - r, r * 2, r * 2)
    }
  }
  dctx.globalCompositeOperation = 'source-over'
  ctx.drawImage(dark, 0, 0)
  // additive glow
  ctx.globalCompositeOperation = 'lighter'
  for (const l of lights) {
    if (!l.on || l.cone) continue
    const x = (l.x - ox) * zoom, y = (l.y - oy) * zoom, r = l.r * zoom * 0.85
    if (x < -r || y < -r || x > w + r || y > h + r) continue
    const g = ctx.createRadialGradient(x, y, 0, x, y, r)
    const a = 0.3 * l.intensity * flick(l, t)
    g.addColorStop(0, hexA(l.color, a)); g.addColorStop(1, hexA(l.color, 0))
    ctx.fillStyle = g
    ctx.fillRect(x - r, y - r, r * 2, r * 2)
  }
  ctx.globalCompositeOperation = 'source-over'
}
function hexA(hex: string, a: number) {
  const n = parseInt(hex.slice(1), 16)
  return `rgba(${(n >> 16) & 255},${(n >> 8) & 255},${n & 255},${a})`
}
