// Atmospheric particles: rain (screen space with splashes in world), fog layers, dust motes, smoke/steam.
import { rng } from '../core/math'
import { settings } from '../save/settings'

interface Drop { x: number; y: number; v: number; l: number }
interface Puff { x: number; y: number; vx: number; vy: number; life: number; max: number; r: number; color: string }
interface Splash { x: number; y: number; t: number }

export class Atmosphere {
  drops: Drop[] = []
  splashes: Splash[] = []
  puffs: Puff[] = []
  motes: { x: number; y: number; p: number }[] = []
  weather: 'rain' | 'drizzle' | 'fog' | 'snow' | 'none' = 'none'
  emitters: { x: number; y: number; kind: 'smoke' | 'steam' | 'cig'; acc: number }[] = []
  private fog?: HTMLCanvasElement
  private r = rng(67)
  private lightning = 0

  setWeather(w: Atmosphere['weather'], dust: boolean, roomW: number, roomH: number) {
    this.weather = w
    this.drops = []
    this.puffs = []
    this.splashes = []
    const n = w === 'rain' ? 260 : w === 'drizzle' ? 90 : w === 'snow' ? 120 : 0
    for (let i = 0; i < n; i++) this.drops.push({ x: this.r() * 500, y: this.r() * 300, v: 180 + this.r() * 120, l: 3 + this.r() * 4 })
    this.motes = dust ? Array.from({ length: 40 }, () => ({ x: this.r() * roomW, y: this.r() * roomH, p: this.r() * 6.28 })) : []
  }
  update(dt: number, vw: number, vh: number, ox: number, oy: number, roomH: number) {
    const intensity = settings.reduceMotion ? 0.5 : 1
    for (const d of this.drops) {
      if (this.weather === 'snow') { d.y += d.v * 0.12 * dt; d.x += Math.sin(d.y * 0.05 + d.l) * 10 * dt }
      else { d.y += d.v * dt; d.x -= d.v * 0.18 * dt }
      if (d.y > vh + 8) {
        if (this.weather !== 'snow' && this.r() < 0.5 * intensity) this.splashes.push({ x: d.x + ox, y: Math.min(roomH - 4, d.y - 8 - this.r() * vh * 0.9 + oy + vh * 0.4), t: 0 })
        d.y = -8 - this.r() * 40; d.x = this.r() * (vw + 60)
      }
      if (d.x < -10) d.x += vw + 40
    }
    this.splashes = this.splashes.filter((s) => (s.t += dt) < 0.25)
    for (const e of this.emitters) {
      e.acc += dt
      const every = e.kind === 'cig' ? 0.35 : 0.18
      while (e.acc > every) {
        e.acc -= every
        const steam = e.kind === 'steam'
        this.puffs.push({ x: e.x + (this.r() - 0.5) * 3, y: e.y, vx: (this.r() - 0.3) * 6, vy: -(steam ? 14 : 9) - this.r() * 5, life: 0, max: e.kind === 'cig' ? 1.6 : 2.6, r: e.kind === 'cig' ? 1.5 : 3, color: steam ? '220,226,235' : e.kind === 'cig' ? '200,200,205' : '120,120,128' })
      }
    }
    this.puffs = this.puffs.filter((p) => { p.life += dt; p.x += p.vx * dt; p.y += p.vy * dt; p.r += dt * 2.2; return p.life < p.max })
    for (const m of this.motes) { m.p += dt * 0.5; m.x += Math.sin(m.p) * 2 * dt; m.y += Math.cos(m.p * 0.7) * 1.5 * dt }
    if (this.weather === 'rain' && !settings.reduceFlicker && this.r() < dt * 0.02) this.lightning = 0.35
    this.lightning = Math.max(0, this.lightning - dt * 1.6)
  }
  /** world-space parts (splashes, smoke, motes) — drawn before lighting so lights affect them */
  drawWorld(ctx: CanvasRenderingContext2D, ox: number, oy: number) {
    ctx.fillStyle = 'rgba(170,190,215,0.55)'
    for (const s of this.splashes) { const k = s.t / 0.25, x = Math.round(s.x - ox), y = Math.round(s.y - oy); ctx.fillRect(x - 1 - k * 2, y, 1, 1); ctx.fillRect(x + 1 + k * 2, y, 1, 1); if (k < 0.5) ctx.fillRect(x, y - 1, 1, 1) }
    for (const p of this.puffs) {
      const a = (1 - p.life / p.max) * 0.35
      ctx.fillStyle = `rgba(${p.color},${a})`
      const r = Math.round(p.r)
      ctx.fillRect(Math.round(p.x - ox - r), Math.round(p.y - oy - r / 2), r * 2, r)
    }
    ctx.fillStyle = 'rgba(255,236,190,0.5)'
    for (const m of this.motes) ctx.fillRect(Math.round(m.x - ox), Math.round(m.y - oy), 1, 1)
  }
  /** screen-space parts (rain streaks, fog, lightning) — drawn after lighting */
  drawScreen(ctx: CanvasRenderingContext2D, vw: number, vh: number, _ox: number, _t: number) {
    if (this.weather === 'rain' || this.weather === 'drizzle') {
      ctx.strokeStyle = this.weather === 'rain' ? 'rgba(160,180,205,0.35)' : 'rgba(160,180,205,0.22)'
      ctx.lineWidth = 1
      ctx.beginPath()
      for (const d of this.drops) { ctx.moveTo(Math.round(d.x), Math.round(d.y)); ctx.lineTo(Math.round(d.x - d.l * 0.25), Math.round(d.y - d.l)) }
      ctx.stroke()
    } else if (this.weather === 'snow') {
      ctx.fillStyle = 'rgba(230,235,245,0.7)'
      for (const d of this.drops) ctx.fillRect(Math.round(d.x), Math.round(d.y), 1, 1)
    }
    if (this.lightning > 0) { ctx.fillStyle = `rgba(200,215,235,${this.lightning * 0.25})`; ctx.fillRect(0, 0, vw, vh) }
  }
  /** fog sits under the lighting pass so lamps light it up */
  drawFog(ctx: CanvasRenderingContext2D, vw: number, vh: number, ox: number, t: number) {
    if (this.weather !== 'fog' && this.weather !== 'rain' && this.weather !== 'drizzle') return
    const fog = this.fogTex()
    ctx.globalAlpha = this.weather === 'fog' ? 0.34 : 0.18
    const off = Math.round((t * 4 + ox * 0.3) % 128)
    for (let x = -off - 128; x < vw; x += 128) for (let y = 0; y < vh; y += 128) ctx.drawImage(fog, x, y)
    ctx.globalAlpha = 1
  }
  private fogTex() {
    if (this.fog) return this.fog
    const c = document.createElement('canvas'); c.width = c.height = 128
    const g = c.getContext('2d')!
    const r = rng(5)
    for (let i = 0; i < 60; i++) {
      const x = r() * 128, y = r() * 128, rad = 12 + r() * 30
      for (const dx of [-128, 0, 128]) for (const dy of [-128, 0, 128]) {
        const gr = g.createRadialGradient(x + dx, y + dy, 0, x + dx, y + dy, rad)
        gr.addColorStop(0, 'rgba(170,180,195,0.35)'); gr.addColorStop(1, 'rgba(170,180,195,0)')
        g.fillStyle = gr; g.fillRect(x + dx - rad, y + dy - rad, rad * 2, rad * 2)
      }
    }
    this.fog = c
    return c
  }
}
