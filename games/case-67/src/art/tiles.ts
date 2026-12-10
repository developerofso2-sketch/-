// 16px floor and wall tiles per style, seeded per position so repetition never reads as a grid.
import type { FloorStyle, WallStyle } from '../content/types'
import { rng } from '../core/math'
import { P, shade } from './palette'
import { canvas, dither, hline, px, rect, vline, type Ctx } from './pixel'

export const TILE = 16

export function paintFloor(ctx: Ctx, style: FloorStyle, x: number, y: number, tx: number, ty: number, wet = false) {
  const r = rng(tx * 7349 + ty * 9151 + style.length * 31)
  switch (style) {
    case 'wood': {
      const base = [P.wood2, P.wood3, shade(P.wood2, 0.06)][((ty * 3 + (tx >> 1)) % 3 + 3) % 3]
      rect(ctx, x, y, 16, 16, base)
      for (let i = 0; i < 4; i++) hline(ctx, x, y + i * 4 + 3, 16, P.wood1)
      for (let i = 0; i < 4; i++) { const off = ((tx * 5 + i * 7 + ty) % 4) * 4; vline(ctx, x + off, y + i * 4, 3, shade(P.wood1, 0.1)) }
      for (let i = 0; i < 6; i++) px(ctx, x + Math.floor(r() * 16), y + Math.floor(r() * 16), shade(base, 0.12))
      break
    }
    case 'tile': case 'checker': {
      const dark = style === 'checker' ? (tx + ty) % 2 === 0 : false
      const c = style === 'checker' ? (dark ? P.ink2 : P.grey1) : P.grey2
      for (let j = 0; j < 2; j++) for (let i = 0; i < 2; i++) {
        const cc = style === 'checker' ? c : ((i + j + tx + ty) % 2 ? P.grey2 : shade(P.grey2, -0.06))
        rect(ctx, x + i * 8, y + j * 8, 8, 8, cc)
        hline(ctx, x + i * 8, y + j * 8, 8, shade(cc, 0.12))
        vline(ctx, x + i * 8, y + j * 8, 8, shade(cc, -0.2))
      }
      if (r() < 0.25) px(ctx, x + 2 + Math.floor(r() * 12), y + 2 + Math.floor(r() * 12), P.grey1)
      break
    }
    case 'carpet': {
      rect(ctx, x, y, 16, 16, P.red1)
      dither(ctx, x, y, 16, 16, P.red0, 0.3)
      if ((tx + ty) % 4 === 0) { px(ctx, x + 7, y + 7, P.amb1); px(ctx, x + 8, y + 8, P.amb1) }
      break
    }
    case 'linoleum': {
      rect(ctx, x, y, 16, 16, '#2c3a33')
      dither(ctx, x, y, 16, 16, P.grn1, 0.22)
      if (r() < 0.3) hline(ctx, x + Math.floor(r() * 8), y + Math.floor(r() * 16), 4, shade(P.grn2, 0.1))
      break
    }
    case 'concrete': {
      rect(ctx, x, y, 16, 16, P.grey1)
      dither(ctx, x, y, 16, 16, P.grey0, 0.22)
      for (let i = 0; i < 5; i++) px(ctx, x + Math.floor(r() * 16), y + Math.floor(r() * 16), shade(P.grey1, 0.12))
      if (r() < 0.15) { const cx = x + Math.floor(r() * 10); for (let i = 0; i < 6; i++) px(ctx, cx + i, y + 8 + Math.round(Math.sin(i) * 2), P.ink3) }
      break
    }
    case 'asphalt': {
      rect(ctx, x, y, 16, 16, P.ink3)
      dither(ctx, x, y, 16, 16, P.grey0, 0.16)
      for (let i = 0; i < 4; i++) px(ctx, x + Math.floor(r() * 16), y + Math.floor(r() * 16), P.grey1)
      if (wet && r() < 0.35) { const w = 3 + Math.floor(r() * 7); hline(ctx, x + Math.floor(r() * (16 - w)), y + Math.floor(r() * 16), w, P.blu3) }
      break
    }
    case 'sidewalk': {
      rect(ctx, x, y, 16, 16, P.grey2)
      dither(ctx, x, y, 16, 16, P.grey1, 0.2)
      hline(ctx, x, y + 15, 16, P.grey1); vline(ctx, x + 15, y, 16, P.grey1)
      if (wet && r() < 0.3) hline(ctx, x + 3, y + 6 + Math.floor(r() * 6), 6, P.blu4)
      break
    }
    case 'cobble': {
      rect(ctx, x, y, 16, 16, P.grey0)
      for (let j = 0; j < 4; j++) for (let i = 0; i < 4; i++) {
        const ox = (j % 2) * 2
        const c = r() < 0.5 ? P.grey1 : shade(P.grey1, -0.08)
        rect(ctx, x + i * 4 + ox, y + j * 4, 3, 3, c)
        px(ctx, x + i * 4 + ox, y + j * 4, shade(c, 0.15))
      }
      break
    }
    case 'dirt': rect(ctx, x, y, 16, 16, P.wood1); dither(ctx, x, y, 16, 16, P.wood0, 0.3); for (let i = 0; i < 4; i++) px(ctx, x + Math.floor(r() * 16), y + Math.floor(r() * 16), P.grey1); break
    case 'gravel': rect(ctx, x, y, 16, 16, P.grey1); for (let i = 0; i < 18; i++) px(ctx, x + Math.floor(r() * 16), y + Math.floor(r() * 16), r() < 0.5 ? P.grey2 : P.ink3); break
    case 'grass': rect(ctx, x, y, 16, 16, P.grn1); dither(ctx, x, y, 16, 16, P.grn2, 0.3); for (let i = 0; i < 6; i++) vline(ctx, x + Math.floor(r() * 16), y + Math.floor(r() * 14), 2, P.grn3); break
    case 'rails': {
      rect(ctx, x, y, 16, 16, P.grey1)
      for (let i = 0; i < 10; i++) px(ctx, x + Math.floor(r() * 16), y + Math.floor(r() * 16), r() < 0.5 ? P.grey2 : P.ink3)
      rect(ctx, x, y + 2, 16, 3, P.wood1); rect(ctx, x, y + 10, 16, 3, P.wood1)
      for (let i = 0; i < 16; i += 4) rect(ctx, x + i, y, 2, 16, P.wood0)
      hline(ctx, x, y + 3, 16, P.grey3); hline(ctx, x, y + 11, 16, P.grey3)
      hline(ctx, x, y + 2, 16, P.grey4); hline(ctx, x, y + 10, 16, P.grey4)
      break
    }
    case 'water': {
      rect(ctx, x, y, 16, 16, P.blu1)
      dither(ctx, x, y, 16, 16, P.blu2, 0.25)
      if (r() < 0.4) hline(ctx, x + Math.floor(r() * 10), y + Math.floor(r() * 16), 5, P.blu3)
      break
    }
  }
}

export function wallColors(style: WallStyle, color?: string) {
  switch (style) {
    case 'wallpaper': return { base: color ?? P.grn2, line: shade(color ?? P.grn2, -0.2), top: P.ink2 }
    case 'brick': return { base: color ?? P.red1, line: P.ink2, top: P.ink2 }
    case 'plaster': return { base: color ?? P.pap3, line: shade(color ?? P.pap3, -0.15), top: P.ink2 }
    case 'concrete': return { base: P.grey1, line: P.grey0, top: P.ink2 }
    case 'panel': return { base: color ?? P.wood2, line: P.wood1, top: P.ink2 }
    case 'tileWall': return { base: color ?? P.grn4, line: shade(color ?? P.grn4, -0.2), top: P.ink2 }
    case 'metal': return { base: P.grey1, line: P.ink3, top: P.ink2 }
    case 'stone': return { base: P.grey0, line: P.ink3, top: P.ink2 }
    case 'fence': return { base: P.wood1, line: P.wood0, top: P.ink1 }
  }
}

/** part: 'face-upper' | 'face-lower' | 'top' */
export function paintWall(ctx: Ctx, style: WallStyle, color: string | undefined, part: 'upper' | 'lower' | 'top', x: number, y: number, tx: number, ty: number) {
  const { base, line, top } = wallColors(style, color)
  const r = rng(tx * 131 + ty * 977)
  if (part === 'top') {
    rect(ctx, x, y, 16, 16, top)
    dither(ctx, x, y, 16, 16, P.ink1, 0.25)
    return
  }
  rect(ctx, x, y, 16, 16, base)
  switch (style) {
    case 'brick': case 'stone': {
      const bh = style === 'stone' ? 5 : 4
      for (let j = 0; j < 16; j += bh) {
        hline(ctx, x, y + j, 16, line)
        const off = ((ty * 16 + j) / bh) % 2 === 0 ? 0 : 4
        for (let i = off; i < 16; i += 8) vline(ctx, x + i, y + j, bh, line)
        if (r() < 0.3) { const bx = x + Math.floor(r() * 12); rect(ctx, bx, y + j + 1, 4, bh - 1, shade(base, r() < 0.5 ? 0.08 : -0.1)) }
      }
      break
    }
    case 'wallpaper': {
      for (let i = 2; i < 16; i += 5) vline(ctx, x + i, y, 16, line)
      if ((tx + ty) % 2 === 0) { px(ctx, x + 4, y + 6, shade(base, 0.2)); px(ctx, x + 11, y + 12, shade(base, 0.2)) }
      break
    }
    case 'panel': {
      vline(ctx, x, y, 16, line); vline(ctx, x + 8, y, 16, shade(line, 0.15))
      break
    }
    case 'tileWall': {
      for (let j = 0; j < 16; j += 4) hline(ctx, x, y + j, 16, line)
      for (let i = 0; i < 16; i += 4) vline(ctx, x + i, y, 16, line)
      break
    }
    case 'concrete': dither(ctx, x, y, 16, 16, P.grey0, 0.2); if (part === 'upper') hline(ctx, x, y + 15, 16, P.grey0); break
    case 'metal': for (let i = 0; i < 16; i += 3) vline(ctx, x + i, y, 16, line); break
    case 'plaster': dither(ctx, x, y, 16, 16, line, 0.08); if (r() < 0.2) { const cx = x + Math.floor(r() * 12); for (let i = 0; i < 5; i++) px(ctx, cx + i, y + 4 + (i % 2), shade(base, -0.3)) } break
    case 'fence': for (let i = 0; i < 16; i += 4) { vline(ctx, x + i, y, 16, line); vline(ctx, x + i + 1, y, 16, shade(base, 0.1)) } break
  }
  if (part === 'lower') {
    // skirting board / plinth + contact shadow onto floor
    rect(ctx, x, y + 13, 16, 3, style === 'brick' || style === 'stone' ? P.ink3 : shade(base, -0.4))
    hline(ctx, x, y + 13, 16, shade(base, -0.15))
  }
  if (part === 'upper') hline(ctx, x, y, 16, shade(base, 0.2))
}

/** Single tile preview canvas (used by docs contact sheets) */
export function floorTile(style: FloorStyle) { const [c, ctx] = canvas(16, 16); paintFloor(ctx, style, 0, 0, 0, 0); return c }
