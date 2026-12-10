// Characters in the world (hero and NPCs). Position = feet (bottom-centre).
import { charSheet, type Anim, type CharSheet } from '../art/characters'
import type { CharSprite, Dir } from '../content/types'

export class Actor {
  sheet: CharSheet
  dir: Dir = 'down'
  anim: Anim = 'idle'
  frame = 0
  t = 0
  speed = 52
  moving = false
  hidden = false
  idle: 'still' | 'smoke' | 'read' | 'pace' | 'sit' | 'work' = 'still'
  /** forced animation from scripts (act, talk) until cleared */
  forced: Anim | null = null
  private target: { x: number; y: number; done: () => void; speed: number } | null = null
  onStep?: (a: Actor) => void
  constructor(public id: string, spec: CharSprite, public x: number, public y: number) {
    this.sheet = charSheet(spec)
    this.t = Math.random() * 2
  }
  walkTo(x: number, y: number, speed = this.speed): Promise<void> {
    return new Promise((done) => { this.target = { x, y, done, speed } })
  }
  get busy() { return !!this.target }
  stop() { if (this.target) { const d = this.target.done; this.target = null; d() } }
  face(d: Dir) { this.dir = d }
  faceToward(x: number, y: number) {
    const dx = x - this.x, dy = y - this.y
    this.dir = Math.abs(dx) > Math.abs(dy) ? (dx < 0 ? 'left' : 'right') : dy < 0 ? 'up' : 'down'
  }
  update(dt: number) {
    if (this.target) {
      const dx = this.target.x - this.x, dy = this.target.y - this.y
      const d = Math.hypot(dx, dy)
      const step = this.target.speed * dt
      if (d <= step) { this.x = this.target.x; this.y = this.target.y; const done = this.target.done; this.target = null; this.moving = false; done() }
      else { this.x += (dx / d) * step; this.y += (dy / d) * step; this.moving = true; this.faceToward(this.target.x, this.target.y) }
    }
    const anim: Anim = this.forced ?? (this.moving ? 'walk' : this.idle === 'sit' ? 'sit' : 'idle')
    if (anim !== this.anim) { this.anim = anim; this.frame = 0; this.t = 0 }
    this.t += dt
    const fps = anim === 'walk' ? (this.speed > 70 ? 11 : 8) : anim === 'talk' ? 4 : anim === 'act' ? 1 : 1.1
    const frames = this.sheet[this.dir][anim].length
    const nf = Math.floor(this.t * fps) % frames
    if (nf !== this.frame) {
      this.frame = nf
      if (anim === 'walk' && (nf === 1 || nf === 3)) this.onStep?.(this)
    }
  }
  draw(ctx: CanvasRenderingContext2D, ox: number, oy: number) {
    if (this.hidden) return
    const x = Math.round(this.x - ox), y = Math.round(this.y - oy)
    ctx.fillStyle = 'rgba(0,0,0,0.35)'
    ctx.fillRect(x - 5, y - 1, 10, 2); ctx.fillRect(x - 3, y - 2, 6, 4)
    const img = this.sheet[this.dir][this.anim][this.frame] ?? this.sheet[this.dir].idle[0]
    ctx.drawImage(img, x - 8, y - 23)
  }
}
