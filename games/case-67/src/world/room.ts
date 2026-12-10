// Builds a playable room from RoomDef: baked tile/wall layer, y-sorted props, lights, colliders, hotspots.
import { characters } from '../content/characters'
import type { Dir, InteractDef, NpcPlacement, RoomDef, TriggerDef } from '../content/types'
import { propDef, propSprite } from '../art/props'
import { paintFloor, paintWall, TILE } from '../art/tiles'
import { canvas } from '../art/pixel'
import { P } from '../art/palette'
import type { Rect } from '../core/math'
import { check, state } from '../narrative/state'
import type { Light } from '../render/lighting'
import { Actor } from './actor'

export interface PropInst { kind: string; x: number; y: number; sortY: number; frames: HTMLCanvasElement[]; frame: number; id?: string; tint?: string }
export interface Hotspot { id: string; rect: Rect; def: InteractDef; cx: number; cy: number }
export interface NpcInst { place: NpcPlacement; actor: Actor }

const isWall = (c: string | undefined) => c === '#'
const isVoid = (c: string | undefined) => c === undefined || c === 'x' || c === ' '

export class RoomRuntime {
  w: number; h: number
  base: HTMLCanvasElement
  decals!: HTMLCanvasElement
  props: PropInst[] = []
  lights: Light[] = []
  solids: Rect[] = []
  hotspots: Hotspot[] = []
  npcs: NpcInst[] = []
  triggers: TriggerDef[] = []
  grid: boolean[]
  cols: number; rows: number
  t = 0

  constructor(public def: RoomDef) {
    this.rows = def.tiles.length
    this.cols = Math.max(...def.tiles.map((r) => r.length))
    this.w = this.cols * TILE; this.h = this.rows * TILE
    this.grid = []
    this.base = this.bakeTiles()
    this.refresh()
  }
  tile(tx: number, ty: number) { return this.def.tiles[ty]?.[tx] }
  floorAt(x: number, y: number) {
    const c = this.tile(Math.floor(x / TILE), Math.floor(y / TILE))
    return c === ',' ? this.def.floor2 ?? this.def.floor : c === ':' ? this.def.floor3 ?? this.def.floor : this.def.floor
  }
  private bakeTiles() {
    const [c, ctx] = canvas(this.w, this.h)
    const d = this.def
    const wet = !!d.outdoor && (d.weather === 'rain' || d.weather === 'drizzle')
    for (let ty = 0; ty < this.rows; ty++) for (let tx = 0; tx < this.cols; tx++) {
      const ch = this.tile(tx, ty)
      const x = tx * TILE, y = ty * TILE
      this.grid[ty * this.cols + tx] = isWall(ch) || isVoid(ch) || ch === '~'
      if (isVoid(ch)) { ctx.fillStyle = P.ink0; ctx.fillRect(x, y, TILE, TILE); continue }
      if (isWall(ch)) {
        const below = this.tile(tx, ty + 1), below2 = this.tile(tx, ty + 2)
        if (!isWall(below) && !isVoid(below)) paintWall(ctx, d.wall, d.wallColor, 'lower', x, y, tx, ty)
        else if (isWall(below) && !isWall(below2) && !isVoid(below2)) paintWall(ctx, d.wall, d.wallColor, 'upper', x, y, tx, ty)
        else paintWall(ctx, d.wall, d.wallColor, 'top', x, y, tx, ty)
        continue
      }
      const style = ch === ',' ? d.floor2 ?? d.floor : ch === ':' ? d.floor3 ?? d.floor : ch === '~' ? 'water' : d.floor
      paintFloor(ctx, style, x, y, tx, ty, wet)
      // ambient occlusion under walls
      if (isWall(this.tile(tx, ty - 1))) { ctx.fillStyle = 'rgba(0,0,0,0.28)'; ctx.fillRect(x, y, TILE, 3) }
      if (isWall(this.tile(tx - 1, ty))) { ctx.fillStyle = 'rgba(0,0,0,0.2)'; ctx.fillRect(x, y, 2, TILE) }
      if (isWall(this.tile(tx + 1, ty))) { ctx.fillStyle = 'rgba(0,0,0,0.2)'; ctx.fillRect(x + TILE - 2, y, 2, TILE) }
    }
    return c
  }
  /** Re-evaluates conditional content (props, NPCs, lights) after story state changes. */
  refresh(keepActors?: Map<string, Actor>) {
    const d = this.def
    const [dc, dctx] = canvas(this.w, this.h)
    this.decals = dc
    this.props = []; this.lights = []; this.solids = []; this.hotspots = []
    const prevNpcs = keepActors ?? new Map(this.npcs.map((n) => [n.place.id, n.actor]))
    this.npcs = []
    let seed = 1
    for (const p of d.props) {
      if (!check(p.cond)) continue
      if (p.interact?.once && state.used[p.interact.id]) continue
      const pd = propDef(p.kind)
      const px0 = p.x * TILE, py0 = p.y * TILE
      const frames = propSprite(p.kind, p.tint, p.flip)
      let sx: number, sy: number
      if (pd.layer === 'wall') { sx = px0; sy = py0 }
      else { sx = px0 + Math.round((pd.fw - pd.w) / 2); sy = py0 + pd.fh - pd.h; if (pd.fw === 0) { sx = px0; sy = py0 - pd.h } }
      if (pd.layer === 'obj') this.props.push({ kind: p.kind, x: sx, y: sy, sortY: py0 + pd.fh, frames, frame: 0, id: p.id, tint: p.tint })
      else if (!(pd.frames && pd.frames > 1)) dctx.drawImage(frames[0], sx, sy)
      else this.props.push({ kind: p.kind, x: sx, y: sy, sortY: -1000 + sy, frames, frame: 0, id: p.id })
      if ((p.solid ?? pd.solid) && pd.fh > 0) this.solids.push({ x: px0, y: py0, w: pd.fw, h: pd.fh })
      const L = p.light ?? (pd.light ? { ...pd.light, x: undefined, y: undefined } : undefined)
      if (L && check(L.cond) && !(L.id && state.lightsOff[L.id])) {
        const lx = p.light?.x !== undefined ? p.light.x * TILE : sx + (pd.light?.x ?? pd.w / 2)
        const ly = p.light?.y !== undefined ? p.light.y * TILE : sy + (pd.light?.y ?? pd.h / 2)
        this.lights.push({ x: lx, y: ly, r: L.r, color: L.color, intensity: L.intensity ?? 1, flicker: L.flicker, on: true, seed: seed++ * 1.7 })
      }
      if (p.interact && check(p.interact.cond)) {
        const a = p.interact.area
        let rect: Rect
        if (a) rect = { x: px0 + a.x * TILE, y: py0 + a.y * TILE, w: a.w * TILE, h: a.h * TILE }
        else if (pd.layer === 'wall') rect = { x: sx - 2, y: sy, w: pd.w + 4, h: Math.max(pd.h, 16) + 14 }
        else if (pd.fh === 0) rect = { x: sx - 4, y: sy - 4, w: pd.w + 8, h: pd.h + 12 }
        else rect = { x: px0 - 4, y: py0 - Math.min(10, pd.h - pd.fh), w: pd.fw + 8, h: pd.fh + Math.min(10, pd.h - pd.fh) + 8 }
        this.hotspots.push({ id: p.interact.id, rect, def: p.interact, cx: rect.x + rect.w / 2, cy: rect.y + rect.h / 2 })
      }
    }
    for (const l of d.lights ?? []) {
      if (!check(l.cond) || (l.id && state.lightsOff[l.id])) continue
      this.lights.push({ x: (l.x ?? 0) * TILE, y: (l.y ?? 0) * TILE, r: l.r, color: l.color, intensity: l.intensity ?? 1, flicker: l.flicker, cone: l.cone, on: true, seed: seed++ * 1.7 })
    }
    for (const n of d.npcs ?? []) {
      if (!check(n.cond) || state.hidden[n.id]) continue
      const ch = characters[n.id]
      if (!ch) { console.warn('npc missing', n.id); continue }
      let a = prevNpcs.get(n.id)
      if (!a) { a = new Actor(n.id, ch.sprite, n.x * TILE + 8, n.y * TILE + 14); a.dir = n.dir ?? 'down'; a.speed = 40 }
      a.idle = n.idle ?? 'still'
      this.npcs.push({ place: n, actor: a })
    }
    this.triggers = (d.triggers ?? []).filter((t) => check(t.cond) && !(t.once !== false && state.used[`trig.${d.id}.${t.id}`]))
  }
  blocked(x: number, y: number, w: number, h: number, ignore?: Actor) {
    const x0 = Math.floor(x / TILE), x1 = Math.floor((x + w - 1) / TILE)
    const y0 = Math.floor(y / TILE), y1 = Math.floor((y + h - 1) / TILE)
    for (let ty = y0; ty <= y1; ty++) for (let tx = x0; tx <= x1; tx++) {
      if (tx < 0 || ty < 0 || tx >= this.cols || ty >= this.rows) return true
      if (this.grid[ty * this.cols + tx]) return true
    }
    for (const s of this.solids) if (x < s.x + s.w && x + w > s.x && y < s.y + s.h && y + h > s.y) return true
    for (const n of this.npcs) {
      const a = n.actor
      if (a === ignore || a.hidden) continue
      if (x < a.x + 5 && x + w > a.x - 5 && y < a.y + 1 && y + h > a.y - 4) return true
    }
    return false
  }
  spawn(name: string): [number, number, Dir] {
    const s = this.def.spawns[name] ?? Object.values(this.def.spawns)[0]
    return [s[0] * TILE + 8, s[1] * TILE + 12, s[2]]
  }
  update(dt: number) {
    this.t += dt
    for (const p of this.props) if (p.frames.length > 1) p.frame = Math.floor(this.t * (p.kind === 'conveyor' ? 8 : p.kind === 'tv' ? 6 : 1.5)) % p.frames.length
    for (const n of this.npcs) n.actor.update(dt)
  }
}
