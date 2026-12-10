// Gameplay follow camera + cutscene shots. Smoothing is frame-rate independent; clamped to room bounds;
// hard cut on room change (no slingshot).
import { clamp, damp, easeInOut } from '../core/math'
import { view } from './view'

interface Tween { fx: number; fy: number; tx: number; ty: number; fz: number; tz: number; t: number; dur: number; done?: () => void }
export const camera = {
  x: 0, y: 0, zoom: 1,
  mode: 'follow' as 'follow' | 'scripted',
  bounds: { w: 320, h: 180 },
  tween: null as Tween | null,
  setBounds(w: number, h: number) { this.bounds.w = w; this.bounds.h = h },
  /** visible world size at current zoom */
  vw() { return view.w / this.zoom }, vh() { return view.h / this.zoom },
  clampPos(x: number, y: number): [number, number] {
    const vw = this.vw(), vh = this.vh(), b = this.bounds
    const cx = b.w <= vw ? b.w / 2 : clamp(x, vw / 2, b.w - vw / 2)
    const cy = b.h <= vh ? b.h / 2 : clamp(y, vh / 2, b.h - vh / 2)
    return [cx, cy]
  },
  cut(x: number, y: number) { [this.x, this.y] = this.clampPos(x, y) },
  follow(tx: number, ty: number, dt: number) {
    if (this.mode !== 'follow') return
    const [cx, cy] = this.clampPos(tx, ty)
    const k = damp(6, dt)
    this.x += (cx - this.x) * k
    this.y += (cy - this.y) * k
  },
  pan(x: number, y: number, ms: number, zoomTo?: number): Promise<void> {
    const zoom = zoomTo ?? this.zoom
    this.mode = 'scripted'
    return new Promise((done) => { this.tween = { fx: this.x, fy: this.y, tx: x, ty: y, fz: this.zoom, tz: zoom, t: 0, dur: Math.max(1, ms) / 1000, done } })
  },
  release() { this.mode = 'follow'; this.tween = null },
  update(dt: number) {
    const tw = this.tween
    if (!tw) return
    tw.t += dt
    const k = easeInOut(Math.min(1, tw.t / tw.dur))
    this.zoom = tw.fz + (tw.tz - tw.fz) * k
    const [tx, ty] = this.clampPos(tw.tx, tw.ty)
    this.x = tw.fx + (tx - tw.fx) * k
    this.y = tw.fy + (ty - tw.fy) * k
    if (tw.t >= tw.dur) { this.tween = null; tw.done?.() }
  },
  /** top-left world coordinate of the view, pixel-snapped */
  origin(): [number, number] { return [Math.round(this.x - this.vw() / 2), Math.round(this.y - this.vh() / 2)] },
}
