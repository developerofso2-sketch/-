// Meme easter eggs: 100+ small animated parodies placed automatically on free floor in every room,
// each with a soft glow so they are easy to notice while walking. Found ones count in the journal.
import '../art/props_memes'
import { propDef } from '../art/props'
import { TILE } from '../art/tiles'
import { hashStr } from '../core/math'
import { eggs } from './eggs'
import { MEMES } from './memes.data'
import { rooms } from './registry'
import type { RoomDef } from './types'

interface R { x: number; y: number; w: number; h: number }
const hit = (a: R, b: R) => a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y
const isFloor = (c: string | undefined) => c === '.' || c === ',' || c === ':'

function occupied(r: RoomDef): R[] {
  const out: R[] = []
  for (const p of r.props) {
    const d = propDef(p.kind), x = p.x * TILE, y = p.y * TILE
    if (d.layer === 'wall') out.push({ x: x - 4, y, w: d.w + 8, h: Math.max(d.h, 16) + 18 })
    else if (d.fh === 0) out.push({ x: x - 6, y: y - d.h - 6, w: d.w + 12, h: d.h + 18 })
    else out.push({ x: x + (d.fw - d.w) / 2 - 4, y: y + d.fh - d.h - 4, w: d.w + 8, h: d.h + 10 })
  }
  for (const [x, y] of Object.values(r.spawns)) out.push({ x: x * TILE - 16, y: y * TILE - 16, w: 48, h: 48 })
  for (const e of r.exits ?? []) out.push({ x: e.x * TILE - 16, y: e.y * TILE - 24, w: e.w * TILE + 32, h: e.h * TILE + 32 })
  for (const n of r.npcs ?? []) out.push({ x: n.x * TILE - 12, y: n.y * TILE - 16, w: 40, h: 44 })
  for (const t of r.triggers ?? []) if (t.w * t.h <= 6) out.push({ x: t.x * TILE, y: t.y * TILE, w: t.w * TILE, h: t.h * TILE })
  return out
}

function place(r: RoomDef, ids: string[]): [number, number][] {
  const occ = occupied(r)
  const rows = r.tiles.length, cols = r.tiles[0].length
  const cands: { tx: number; ty: number; score: number }[] = []
  for (let ty = 3; ty < rows - 1; ty++) for (let tx = 1; tx < cols - 1; tx++) {
    if (!isFloor(r.tiles[ty][tx]) || !isFloor(r.tiles[ty][tx - 1]) || !isFloor(r.tiles[ty][tx + 1])) continue
    const box = { x: tx * TILE - 2, y: ty * TILE - 4, w: 20, h: 22 }
    if (occ.some((o) => hit(o, box))) continue
    const nearWall = r.tiles[ty - 1]?.[tx] === '#' || r.tiles[ty + 1]?.[tx] === '#' ? 2 : 0
    cands.push({ tx, ty, score: nearWall + (hashStr(`${r.id}:${tx}:${ty}`) % 1000) / 1000 })
  }
  cands.sort((a, b) => b.score - a.score)
  const chosen: [number, number][] = []
  for (let minD = 4; minD >= 1 && chosen.length < ids.length; minD--) {
    for (const c of cands) {
      if (chosen.length >= ids.length) break
      if (chosen.some(([x, y]) => Math.hypot(x - c.tx, y - c.ty) < minD)) continue
      chosen.push([c.tx, c.ty])
    }
  }
  if (chosen.length < ids.length) console.warn(`[memes] ${r.id}: only ${chosen.length}/${ids.length} spots`)
  return chosen
}

const byRoom = new Map<string, [string, string][]>()
for (const [id, sprite, room] of MEMES) { if (!byRoom.has(room)) byRoom.set(room, []); byRoom.get(room)!.push([id, sprite]) }
for (const [roomId, list] of byRoom) {
  const r = rooms[roomId]
  if (!r) { console.warn('[memes] no room', roomId); continue }
  const spots = place(r, list.map(([id]) => id))
  list.forEach(([id, sprite], i) => {
    const s = spots[i]
    if (!s) return
    const eggId = `meme_${id}`
    r.props.push({
      kind: `meme_${sprite}`, x: s[0], y: s[1] + 1,
      light: { r: 22, color: '#f2d37a', intensity: 0.5, flicker: 0.05 },
      interact: { id: `meme_${id}`, verb: 'examine', steps: [['sfx', 'egg'], ['note', `meme.${id}`], ['effects', `egg:${eggId}`]] },
    })
    eggs.push({ id: eggId, chapter: 0, where: roomId, how: 'examine', why: 'pop-culture parody, easy to spot (glow + bob)' })
  })
}
export const MEME_COUNT = MEMES.length
