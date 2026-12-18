// Ambience presets: looping layers + sparse random events. Cross-fades on room change.
import { audio } from './engine'
import { sfx } from './sfx'

interface Layer { g: GainNode; stop: () => void }
interface Preset { layers: () => Layer[]; events?: [number, () => void][] }

function loop(kind: 'white' | 'pink' | 'brown', type: BiquadFilterType, f: number, q: number, g: number): Layer {
  const n = audio.noiseLoop(kind, type, f, q, g, audio.ambience)
  return { g: n.g, stop: () => { try { n.src.stop(audio.ctx!.currentTime + 3) } catch { /* already stopped */ } } }
}
function hum(f: number, g: number): Layer {
  const ctx = audio.ctx!
  const o = ctx.createOscillator(); o.type = 'sawtooth'; o.frequency.value = f
  const lp = ctx.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = f * 3
  const gn = ctx.createGain(); gn.gain.value = 0
  o.connect(lp).connect(gn).connect(audio.ambience); o.start()
  gn.gain.setTargetAtTime(g, ctx.currentTime, 1)
  return { g: gn, stop: () => { try { o.stop(ctx.currentTime + 3) } catch { /* stopped */ } } }
}
const P: Record<string, Preset> = {
  none: { layers: () => [] },
  rain_street: { layers: () => [loop('pink', 'bandpass', 2400, 0.4, 0.22), loop('brown', 'lowpass', 300, 0.7, 0.35), loop('white', 'highpass', 6000, 0.5, 0.04)], events: [[0.05, () => sfx.car()], [0.03, () => sfx.horn()], [0.02, () => sfx.thunder()]] },
  drizzle_street: { layers: () => [loop('pink', 'bandpass', 3000, 0.5, 0.1), loop('brown', 'lowpass', 220, 0.7, 0.32)], events: [[0.06, () => sfx.car()], [0.03, () => sfx.horn()]] },
  night_street: { layers: () => [loop('brown', 'lowpass', 180, 0.7, 0.3), loop('pink', 'bandpass', 900, 0.4, 0.03)], events: [[0.04, () => sfx.car()], [0.025, () => sfx.horn()]] },
  day_street: { layers: () => [loop('brown', 'lowpass', 300, 0.7, 0.35), loop('pink', 'bandpass', 1200, 0.5, 0.05)], events: [[0.12, () => sfx.car()], [0.05, () => sfx.bird()]] },
  room_rain: { layers: () => [loop('pink', 'lowpass', 900, 0.5, 0.12), loop('brown', 'lowpass', 140, 0.7, 0.2)], events: [[0.015, () => sfx.thunder()], [0.03, () => sfx.car()]] },
  room_quiet: { layers: () => [loop('brown', 'lowpass', 120, 0.7, 0.12), hum(60, 0.012)], events: [[0.02, () => sfx.drip()]] },
  office: { layers: () => [loop('brown', 'lowpass', 160, 0.7, 0.15), hum(120, 0.015), loop('pink', 'bandpass', 1500, 2, 0.015)], events: [[0.25, () => { for (let i = 0; i < 6 + Math.random() * 10; i++) setTimeout(() => sfx.type(), i * 90 + Math.random() * 60) }], [0.05, () => sfx.phoneRing()]] },
  factory: { layers: () => [loop('brown', 'lowpass', 200, 0.7, 0.4), hum(50, 0.04), loop('white', 'bandpass', 3500, 3, 0.015)], events: [[0.25, () => sfx.clank()], [0.04, () => sfx.horn()]] },
  railyard: { layers: () => [loop('brown', 'lowpass', 220, 0.7, 0.35), loop('pink', 'bandpass', 600, 0.6, 0.04)], events: [[0.2, () => sfx.clank()], [0.05, () => sfx.horn()]] },
  hospital: { layers: () => [loop('brown', 'lowpass', 140, 0.7, 0.12), hum(120, 0.02)], events: [[0.15, () => { audio.tone({ f: 988, d: 0.12, g: 0.02 }) }]] },
  archive: { layers: () => [loop('brown', 'lowpass', 100, 0.7, 0.1), hum(100, 0.008)], events: [[0.08, () => sfx.paper()], [0.4, () => audio.tone({ f: 1800, d: 0.02, g: 0.015, type: 'square', lp: 3000 })]] },
  basement: { layers: () => [loop('brown', 'lowpass', 90, 0.7, 0.2), hum(43, 0.02)], events: [[0.35, () => sfx.drip()], [0.03, () => sfx.clank()]] },
  wind: { layers: () => [loop('pink', 'bandpass', 500, 1.5, 0.12), loop('brown', 'lowpass', 150, 0.6, 0.25)], events: [[0.04, () => sfx.horn()]] },
  river: { layers: () => [loop('pink', 'lowpass', 700, 0.6, 0.18), loop('brown', 'lowpass', 160, 0.6, 0.3)], events: [[0.06, () => sfx.horn()]] },
  void: { layers: () => [hum(41, 0.03), loop('brown', 'lowpass', 70, 0.7, 0.12)] },
}

let current: { name: string; layers: Layer[] } | null = null
let acc = 0
export const ambience = {
  set(name: string) {
    if (!audio.ctx || current?.name === name) return
    if (current) for (const l of current.layers) { l.g.gain.setTargetAtTime(0, audio.ctx.currentTime, 0.6); l.stop() }
    const p = P[name] ?? P.none
    current = { name, layers: p.layers() }
  },
  get name() { return current?.name ?? 'none' },
  update(dt: number) {
    if (!current || !audio.ctx || audio.ctx.state !== 'running') return
    acc += dt
    if (acc < 1) return
    acc -= 1
    for (const [rate, fn] of P[current.name]?.events ?? []) if (Math.random() < rate) fn()
  },
  presets: () => Object.keys(P),
}
