// Procedural 16x24 character sprites: 4 directions × idle/walk/act/talk.
// Bottom-centre anchor (8,23). The hero (faceHidden) never gets face pixels in any frame.
import type { CharSprite, Dir } from '../content/types'
import { P, shade } from './palette'
import { canvas, flipX, outline, rect, px, type Ctx } from './pixel'

export type Anim = 'idle' | 'walk' | 'act' | 'talk' | 'sit'
export type CharSheet = Record<Dir, Record<Anim, HTMLCanvasElement[]>>
interface Pose { lift: -1 | 0 | 1; swing: number; bob: number; reach: boolean; gesture: boolean; sit: boolean }

const SHADOW_FACE = '#17161b'

function head(ctx: Ctx, s: CharSprite, dir: Dir, y: number) {
  const hair = s.hair, skin = s.skin
  const hidden = !!s.faceHidden
  if (dir === 'up') {
    rect(ctx, 5, y + 1, 6, 5, s.hat === 'fedora' || s.hat === 'cap' ? hair : hair)
    rect(ctx, 5, y + 5, 6, 1, shade(hair, -0.3))
  } else if (dir === 'down') {
    rect(ctx, 5, y, 6, 6, hidden ? SHADOW_FACE : skin)
    if (!hidden) {
      rect(ctx, 5, y, 6, 1, shade(skin, -0.12))
      px(ctx, 6, y + 2, P.ink1); px(ctx, 9, y + 2, P.ink1)
      if (s.glasses) { rect(ctx, 5, y + 2, 6, 1, P.grey3); px(ctx, 6, y + 2, P.ink1); px(ctx, 9, y + 2, P.ink1) }
      rect(ctx, 7, y + 4, 2, 1, shade(skin, -0.3))
      if (s.beard) { rect(ctx, 5, y + 3, 6, 3, s.hair); rect(ctx, 7, y + 4, 2, 1, shade(skin, -0.35)) }
      rect(ctx, 5, y, 1, 2, hair); rect(ctx, 10, y, 1, 2, hair)
      px(ctx, 10, y + 3, shade(skin, -0.2))
    } else {
      // collar up + hat shadow: only a sliver of jaw catches light
      rect(ctx, 5, y + 4, 6, 2, shade(s.coat, -0.15))
      px(ctx, 9, y + 3, shade(s.skin, -0.55))
    }
  } else {
    // left-facing (right is mirrored)
    rect(ctx, 5, y, 6, 6, hidden ? SHADOW_FACE : skin)
    if (!hidden) {
      px(ctx, 4, y + 3, skin)
      px(ctx, 6, y + 2, P.ink1)
      rect(ctx, 9, y, 2, 3, hair); px(ctx, 10, y + 3, hair)
      px(ctx, 6, y + 4, shade(skin, -0.3))
      if (s.glasses) { rect(ctx, 5, y + 2, 3, 1, P.grey3); px(ctx, 6, y + 2, P.ink1) }
      if (s.beard) { rect(ctx, 5, y + 3, 5, 3, s.hair) }
    } else {
      rect(ctx, 5, y + 4, 6, 2, shade(s.coat, -0.15))
      px(ctx, 5, y + 3, shade(s.skin, -0.55))
    }
  }
}

function hat(ctx: Ctx, s: CharSprite, dir: Dir, y: number) {
  const h = s.hat ?? 'none'
  if (h === 'fedora') {
    const c = shade(s.coat2 ?? s.coat, -0.25)
    rect(ctx, 5, y - 3, 6, 3, c)
    rect(ctx, 6, y - 4, 4, 1, c)
    rect(ctx, 5, y - 1, 6, 1, P.ink1) // band
    if (dir === 'left') rect(ctx, 2, y, 11, 1, shade(c, -0.1))
    else rect(ctx, 3, y, 10, 1, shade(c, -0.1))
    rect(ctx, 6, y - 4, 2, 1, shade(c, 0.2))
  } else if (h === 'cap') {
    const c = shade(s.coat, -0.2)
    rect(ctx, 5, y - 2, 6, 3, c)
    if (dir === 'down') rect(ctx, 5, y + 1, 6, 1, shade(c, -0.3))
    if (dir === 'left') rect(ctx, 3, y, 3, 1, shade(c, -0.3))
  } else if (h === 'nurse') {
    rect(ctx, 6, y - 2, 4, 2, P.grey5); px(ctx, 7, y - 1, P.red3)
    rect(ctx, 5, y - 1, 6, 1, s.hair)
  } else if (h === 'scarf') {
    const c = s.coat2 ?? P.red2
    rect(ctx, 4, y - 2, 8, 3, c)
    if (dir !== 'up') { rect(ctx, 4, y + 1, 1, 4, c); rect(ctx, 11, y + 1, 1, 4, c) } else rect(ctx, 4, y, 8, 6, c)
  } else {
    rect(ctx, 5, y - 2, 6, 2, s.hair)
    rect(ctx, 5, y - 2, 6, 1, shade(s.hair, 0.15))
  }
}

function body(ctx: Ctx, s: CharSprite, dir: Dir, pose: Pose) {
  const wide = s.build === 'wide', old = s.build === 'old'
  const top = 10 + pose.bob + (old ? 1 : 0)
  const coat = s.coat, dark = shade(coat, -0.28), light = shade(coat, 0.12)
  const legTop = pose.sit ? 19 : 19
  // legs
  if (!pose.sit) {
    if (dir === 'down' || dir === 'up') {
      const lh = 4 - (pose.lift === -1 ? 1 : 0), rh = 4 - (pose.lift === 1 ? 1 : 0)
      rect(ctx, 6, legTop, 2, lh, s.pants); rect(ctx, 6, legTop + lh, 2, 1, P.ink1)
      rect(ctx, 8, legTop, 2, rh, shade(s.pants, -0.15)); rect(ctx, 8, legTop + rh, 2, 1, P.ink1)
    } else {
      const sp = pose.lift === 0 ? 0 : 2
      rect(ctx, 7 - sp, legTop, 2, 4, s.pants); rect(ctx, 6 - sp, legTop + 4, 3, 1, P.ink1)
      rect(ctx, 7 + sp, legTop, 2, 4, shade(s.pants, -0.2)); rect(ctx, 7 + sp, legTop + 4, 2, 1, P.ink1)
    }
  } else {
    rect(ctx, 5, 18, 6, 2, s.pants); rect(ctx, 5, 20, 2, 3, s.pants); rect(ctx, 9, 20, 2, 3, s.pants)
    rect(ctx, 5, 23, 2, 1, P.ink1); rect(ctx, 9, 23, 2, 1, P.ink1)
  }
  // torso / coat (long coat covers top of legs)
  const x0 = dir === 'left' ? 5 : wide ? 4 : 5, w = dir === 'left' ? 6 : wide ? 8 : 6
  const hem = s.skirt ? 20 : pose.sit ? 18 : 20
  rect(ctx, x0, top, w, hem - top, coat)
  rect(ctx, x0, top, w, 1, light)
  if (s.skirt) rect(ctx, x0 - 1, 16, w + 2, 4 + (pose.sit ? 0 : 0), shade(coat, -0.08))
  // shoulders
  if (dir !== 'left') rect(ctx, x0 - 1, top + 1, w + 2, 2, coat)
  else rect(ctx, x0, top + 1, w, 2, coat)
  if (dir === 'down') {
    rect(ctx, 7, top + 1, 2, hem - top - 1, dark) // lapels / opening
    px(ctx, 7, top, light); px(ctx, 8, top, light)
    px(ctx, 6, top + 6, dark); px(ctx, 9, top + 6, dark)
  } else if (dir === 'up') {
    rect(ctx, 7, top + 3, 2 - 1, hem - top - 3, dark)
  } else {
    rect(ctx, x0 + w - 1, top + 1, 1, hem - top - 1, dark)
  }
  rect(ctx, x0, hem - 1, w, 1, dark)
  // arms
  const armC = s.coat2 ?? dark
  if (dir === 'down' || dir === 'up') {
    const ax = x0 - 1, bx = x0 + w
    const sl = Math.round(pose.swing), sr = -sl
    rect(ctx, ax, top + 2 + sl, 1, 6, armC); px(ctx, ax, top + 8 + sl, s.skin)
    if (pose.reach && dir === 'up') { rect(ctx, bx, top - 1, 1, 6, armC); px(ctx, bx, top - 2, s.skin) }
    else if (pose.gesture) { rect(ctx, bx, top + 2, 1, 4, armC); rect(ctx, bx + 1, top + 4, 1, 2, armC); px(ctx, bx + 1, top + 3, s.skin) }
    else { rect(ctx, bx, top + 2 + sr, 1, 6, armC); px(ctx, bx, top + 8 + sr, s.skin) }
    if (pose.reach && dir === 'down') { rect(ctx, ax + 1, top + 5, 3, 1, armC); px(ctx, ax + 4, top + 5, s.skin) }
  } else {
    if (pose.reach) { rect(ctx, 4, top + 3, 4, 2, armC); px(ctx, 3, top + 3, s.skin) }
    else if (pose.gesture) { rect(ctx, 6, top + 2, 2, 3, armC); rect(ctx, 4, top + 2, 2, 1, armC); px(ctx, 3, top + 2, s.skin) }
    else {
      const sw = Math.round(pose.swing)
      rect(ctx, 7 + sw, top + 2, 2, 6, armC); px(ctx, 7 + sw, top + 8, s.skin)
    }
  }
  return top
}

function drawChar(s: CharSprite, dir: Dir, pose: Pose) {
  const [c, ctx] = canvas(16, 24)
  const d = dir === 'right' ? 'left' : dir
  const top = body(ctx, s, d, pose)
  const hy = top - 6 + (pose.gesture ? 0 : 0)
  head(ctx, s, d, hy)
  hat(ctx, s, d, hy)
  const o = outline(c, 'rgba(8,8,12,0.75)')
  return dir === 'right' ? flipX(o) : o
}

const cache = new Map<string, CharSheet>()
export function charSheet(s: CharSprite): CharSheet {
  const key = JSON.stringify(s)
  const hit = cache.get(key)
  if (hit) return hit
  const base: Pose = { lift: 0, swing: 0, bob: 0, reach: false, gesture: false, sit: false }
  const sheet = {} as CharSheet
  for (const dir of ['down', 'up', 'left', 'right'] as Dir[]) {
    sheet[dir] = {
      idle: [drawChar(s, dir, base), drawChar(s, dir, { ...base, bob: 1 })],
      walk: [
        drawChar(s, dir, { ...base, lift: 0, swing: 0 }),
        drawChar(s, dir, { ...base, lift: -1, swing: 1, bob: -1 }),
        drawChar(s, dir, { ...base, lift: 0, swing: 0 }),
        drawChar(s, dir, { ...base, lift: 1, swing: -1, bob: -1 }),
      ],
      act: [drawChar(s, dir, { ...base, reach: true })],
      talk: [drawChar(s, dir, base), drawChar(s, dir, { ...base, gesture: true })],
      sit: [drawChar(s, dir, { ...base, sit: true }), drawChar(s, dir, { ...base, sit: true, bob: 1 })],
    }
  }
  cache.set(key, sheet)
  return sheet
}
