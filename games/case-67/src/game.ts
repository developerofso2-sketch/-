// World orchestration: room lifecycle, player control, interactions, transitions and the render pass.
import { characters } from './content/characters'
import { rooms } from './content/registry'
import type { Dir } from './content/types'
import { input } from './core/input'
import { bus } from './core/events'
import { check, state } from './narrative/state'
import { camera } from './render/camera'
import { drawLighting } from './render/lighting'
import { Atmosphere } from './render/particles'
import { view, worldCtx } from './render/view'
import { Actor } from './world/actor'
import { RoomRuntime, type Hotspot, type NpcInst } from './world/room'
import { TILE } from './art/tiles'
import { sfx } from './audio/sfx'
import { ambience } from './audio/ambience'
import { music } from './audio/music'
import { settings } from './save/settings'
import { runSteps } from './narrative/script'
import { runDialogue } from './dialogue/runner'
import { ui } from './ui/ui'
import { P } from './art/palette'

export type Focus = { kind: 'hotspot'; h: Hotspot } | { kind: 'npc'; n: NpcInst } | null

export const game = {
  room: null as RoomRuntime | null,
  player: null as unknown as Actor,
  atmos: new Atmosphere(),
  focus: null as Focus,
  busy: 0,
  paused: false,
  active: false,
  flashlight: false,
  blackout: 0,
  t: 0,
  lockedNoteCooldown: 0,

  initPlayer() {
    this.player = new Actor('hale', characters.hale.sprite, 0, 0)
    this.player.onStep = (a) => { if (this.room) sfx.step(this.room.floorAt(a.x, a.y), a.speed > 60) }
  },

  /** Load a room and place the hero. Hard camera cut (no slingshot across the map). */
  enterRoom(id: string, spawn: string | [number, number, Dir]) {
    const def = rooms[id]
    if (!def) throw new Error(`room ${id} missing`)
    this.room = new RoomRuntime(def)
    state.room = id
    const [x, y, dir] = typeof spawn === 'string' ? this.room.spawn(spawn) : [spawn[0], spawn[1], spawn[2]]
    this.player.x = x; this.player.y = y; this.player.dir = dir; this.player.stop()
    state.pos = { x, y, dir }
    camera.setBounds(this.room.w, this.room.h)
    camera.release(); camera.zoom = 1
    camera.cut(x, y - 8)
    this.atmos.setWeather(def.weather ?? 'none', !!def.dust, this.room.w, this.room.h)
    this.refreshEmitters()
    this.flashlight = !!def.flashlight
    ambience.set(def.ambience)
    if (def.music) music.play(def.music)
    bus.emit('room:entered', { id })
  },
  refreshEmitters() {
    const r = this.room
    if (!r) return
    this.atmos.emitters = []
    for (const n of r.npcs) if (n.actor.idle === 'smoke') this.atmos.emitters.push({ x: n.actor.x + 3, y: n.actor.y - 16, kind: 'cig', acc: 0 })
    for (const p of r.props) {
      if (p.kind === 'boiler') this.atmos.emitters.push({ x: p.x + 14, y: p.y + 2, kind: 'steam', acc: 0 })
      if (p.kind === 'manhole' || p.kind === 'item_cigarette') this.atmos.emitters.push({ x: p.x + 4, y: p.y, kind: p.kind === 'manhole' ? 'steam' : 'cig', acc: 0 })
    }
  },
  /** Re-check conditional room content after story changes */
  refreshRoom() {
    if (!this.room) return
    this.room.refresh()
    this.refreshEmitters()
  },

  async goTo(id: string, spawn: string) {
    this.busy++
    try {
      await ui.fade(true, 350)
      this.enterRoom(id, spawn)
      await ui.fade(false, 350)
      const r = this.room!
      if (r.def.onEnter) await runSteps(r.def.onEnter)
      ui.autosaveSoon()
    } finally { this.busy-- }
  },

  actor(id: string): Actor | null {
    if (id === 'hale') return this.player
    return this.room?.npcs.find((n) => n.place.id === id)?.actor ?? null
  },

  computeFocus(): Focus {
    const r = this.room, p = this.player
    if (!r) return null
    const off = { down: [0, 9], up: [0, -9], left: [-9, -2], right: [9, -2] }[p.dir]
    const fx = p.x + off[0], fy = p.y + off[1]
    let best: Focus = null, bestD = 18
    for (const n of r.npcs) {
      if (n.actor.hidden) continue
      const d = Math.hypot(n.actor.x - fx, n.actor.y - 4 - fy)
      if (d < bestD) { bestD = d; best = { kind: 'npc', n } }
    }
    for (const h of r.hotspots) {
      const inside = fx >= h.rect.x && fx <= h.rect.x + h.rect.w && fy >= h.rect.y && fy <= h.rect.y + h.rect.h
      const d = inside ? 0 : Math.hypot(Math.max(h.rect.x - fx, 0, fx - h.rect.x - h.rect.w), Math.max(h.rect.y - fy, 0, fy - h.rect.y - h.rect.h)) + 4
      if (d < bestD) { bestD = d; best = { kind: 'hotspot', h } }
    }
    return best
  },

  async interact(f: Focus) {
    if (!f || this.busy) return
    this.busy++
    try {
      if (f.kind === 'npc') {
        const a = f.n.actor, p = this.player
        p.faceToward(a.x, a.y - 4)
        const prev = a.dir
        a.faceToward(p.x, p.y)
        a.forced = 'talk'
        await runDialogue(f.n.place.dialogue, f.n.place.id)
        a.forced = null
        if (f.n.actor.idle !== 'pace') a.dir = prev
      } else {
        const def = f.h.def
        this.player.forced = 'act'
        sfx.ui()
        setTimeout(() => { if (this.player.forced === 'act') this.player.forced = null }, 260)
        state.seen[`int.${def.id}`] = true
        await runSteps(def.steps ?? [['note', `int.${def.id}`]])
        state.used[def.id] = true
      }
      this.refreshRoom()
    } finally {
      this.busy--
      this.player.forced = null
    }
  },

  update(dt: number) {
    this.t += dt
    if (!this.active || this.paused || !this.room) return
    state.playtime += dt
    const r = this.room, p = this.player
    const free = !this.busy && !input.worldBlocked
    if (free) {
      const ax = input.axis()
      const run = settings.runToggle ? !input.isDown('run') : input.isDown('run')
      p.speed = run ? 86 : 52
      const mag = Math.hypot(ax.x, ax.y)
      if (mag > 0.15) {
        const vx = ax.x * p.speed * dt, vy = ax.y * p.speed * dt
        const bw = 10, bh = 5
        if (!r.blocked(p.x + vx - bw / 2, p.y - bh + 1, bw, bh)) p.x += vx
        else if (Math.abs(vy) < 0.01) { // slide around corners
          for (const n of [3, -3]) if (!r.blocked(p.x + vx - bw / 2, p.y + n - bh + 1, bw, bh)) { p.y += Math.sign(n) * p.speed * dt * 0.6; break }
        }
        if (!r.blocked(p.x - bw / 2, p.y + vy - bh + 1, bw, bh)) p.y += vy
        else if (Math.abs(vx) < 0.01) {
          for (const n of [3, -3]) if (!r.blocked(p.x + n - bw / 2, p.y + vy - bh + 1, bw, bh)) { p.x += Math.sign(n) * p.speed * dt * 0.6; break }
        }
        p.dir = Math.abs(ax.x) > Math.abs(ax.y) ? (ax.x < 0 ? 'left' : 'right') : ax.y < 0 ? 'up' : 'down'
        p.moving = true
      } else p.moving = false
      state.pos = { x: Math.round(p.x), y: Math.round(p.y), dir: p.dir }
      this.focus = this.computeFocus()
      if (input.consume('interact') || input.consume('confirm')) void this.interact(this.focus)
      // exits & triggers
      this.lockedNoteCooldown -= dt
      for (const e of r.def.exits ?? []) {
        const ex = e.x * TILE, ey = e.y * TILE, ew = e.w * TILE, eh = e.h * TILE
        if (p.x > ex && p.x < ex + ew && p.y > ey && p.y < ey + eh) {
          if (check(e.cond)) { void this.goTo(e.to, e.spawn); break }
          else {
            const back = { down: [0, -6], up: [0, 6], left: [6, 0], right: [-6, 0] }[p.dir]
            p.x += back[0]; p.y += back[1]
            if (this.lockedNoteCooldown <= 0 && e.lockedNote) { this.lockedNoteCooldown = 2; this.busy++; void runSteps([['note', e.lockedNote]]).finally(() => this.busy--) }
          }
        }
      }
      for (const tr of r.triggers) {
        const tx = tr.x * TILE, ty = tr.y * TILE
        if (p.x > tx && p.x < tx + tr.w * TILE && p.y > ty && p.y < ty + tr.h * TILE && check(tr.cond)) {
          if (tr.once !== false) state.used[`trig.${r.def.id}.${tr.id}`] = true
          this.busy++
          void runSteps(tr.steps).finally(() => { this.busy--; this.refreshRoom() })
          r.triggers = r.triggers.filter((x) => x !== tr)
          break
        }
      }
    } else {
      if (!p.busy) p.moving = false
      this.focus = null
    }
    p.update(dt)
    r.update(dt)
    camera.update(dt)
    camera.follow(p.x, p.y - 10, dt)
    const [ox, oy] = camera.origin()
    this.atmos.update(dt, view.w, view.h, ox, oy, r.h)
  },

  draw() {
    const ctx = worldCtx()
    ctx.setTransform(1, 0, 0, 1, 0, 0)
    ctx.fillStyle = P.ink0
    ctx.fillRect(0, 0, view.w, view.h)
    const r = this.room
    if (!r || !this.active) return
    const z = camera.zoom
    const [ox, oy] = camera.origin()
    ctx.setTransform(z, 0, 0, z, 0, 0)
    ctx.drawImage(r.base, -ox, -oy)
    ctx.drawImage(r.decals, -ox, -oy)
    // y-sorted props and actors
    const list: { y: number; draw: () => void }[] = []
    for (const p of r.props) list.push({ y: p.sortY, draw: () => ctx.drawImage(p.frames[p.frame], p.x - ox, p.y - oy) })
    for (const n of r.npcs) list.push({ y: n.actor.y, draw: () => n.actor.draw(ctx, ox, oy) })
    list.push({ y: this.player.y, draw: () => this.player.draw(ctx, ox, oy) })
    list.sort((a, b) => a.y - b.y)
    for (const it of list) it.draw()
    this.atmos.drawWorld(ctx, ox, oy)
    // hint markers (accessibility setting "clear")
    if (settings.hints === 'clear' && !this.busy) {
      ctx.fillStyle = 'rgba(242,211,122,0.8)'
      for (const h of r.hotspots) {
        if (state.used[h.def.id]) continue
        if (Math.hypot(h.cx - this.player.x, h.cy - this.player.y) > 56) continue
        const b = Math.sin(this.t * 3 + h.cx) > 0 ? 1 : 0
        ctx.fillRect(Math.round(h.cx - ox), Math.round(h.rect.y - oy - 3 - b), 1, 1)
        ctx.fillRect(Math.round(h.cx - ox) - 1, Math.round(h.rect.y - oy - 2 - b), 3, 1)
      }
    }
    ctx.setTransform(1, 0, 0, 1, 0, 0)
    this.atmos.drawFog(ctx, view.w, view.h, ox, this.t)
    const lights = this.flashlight ? [...r.lights, { x: this.player.x + { left: -4, right: 4, up: 0, down: 0 }[this.player.dir], y: this.player.y - 12, r: 96, color: '#fff3d0', intensity: 0.95, cone: this.player.dir, on: true, seed: 1 }] : r.lights
    drawLighting(ctx, view.w, view.h, ox, oy, z, Math.min(0.95, r.def.dark + this.blackout), r.def.tint ?? '#05060a', lights, this.t)
    this.atmos.drawScreen(ctx, view.w, view.h, ox, this.t)
  },
}
