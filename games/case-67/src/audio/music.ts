// Generative noir score. States share one scheduler; switching cross-fades. Themes:
//  investigation – walking double-bass + brushed pulse + sparse piano in D minor
//  tension – low cluster pulse; melancholy – slow piano, Rhodes-like pad; daniel – celesta motif in a different key, off-grid
//  title – muted trumpet line over pad; mirror – near-silence drone; ending – resolved but not happy (Dm add9 → Bb maj7)
import { audio } from './engine'

type State = 'none' | 'title' | 'investigation' | 'tension' | 'melancholy' | 'daniel' | 'mirror' | 'ending' | 'calm'
const midi = (n: number) => 440 * Math.pow(2, (n - 69) / 12)

interface Theme { bpm: number; chords: number[][]; bass?: boolean; piano?: number; pad?: number; pulse?: boolean; lead?: number[]; celesta?: boolean; drone?: number; brush?: boolean }
const THEMES: Record<Exclude<State, 'none'>, Theme> = {
  title: { bpm: 62, chords: [[50, 53, 57, 60], [46, 50, 53, 57], [43, 46, 50, 53], [45, 49, 52, 55]], pad: 0.05, lead: [74, 72, 69, 70, 69, 65, 67, 69, -1, 62, 65, 64], piano: 0.03 },
  investigation: { bpm: 84, chords: [[50, 53, 57, 60], [43, 46, 50, 53], [46, 50, 53, 57], [45, 49, 52, 55]], bass: true, piano: 0.035, brush: true, pad: 0.018 },
  tension: { bpm: 70, chords: [[38, 39, 45], [38, 41, 44], [37, 40, 46], [38, 39, 45]], pulse: true, pad: 0.03, drone: 36 },
  melancholy: { bpm: 56, chords: [[50, 57, 60, 65], [46, 53, 57, 62], [48, 55, 58, 64], [45, 52, 57, 61]], piano: 0.045, pad: 0.03 },
  daniel: { bpm: 60, chords: [[49, 52, 56, 59], [47, 51, 54, 58], [45, 49, 52, 56], [44, 48, 51, 56]], celesta: true, pad: 0.025, drone: 37 },
  mirror: { bpm: 40, chords: [[38, 50], [37, 49], [38, 50], [39, 51]], drone: 26, pad: 0.025 },
  ending: { bpm: 54, chords: [[50, 57, 64, 65], [46, 53, 57, 62], [43, 50, 55, 58], [46, 50, 57, 62]], piano: 0.04, pad: 0.035, lead: [69, -1, 67, 65, -1, 64, 62, -1] },
  calm: { bpm: 60, chords: [[48, 55, 60, 64], [45, 52, 57, 60], [41, 48, 53, 57], [43, 50, 55, 59]], piano: 0.035, pad: 0.02 },
}

let state: State = 'none'
let bus: GainNode | null = null
let nextBeat = 0, beat = 0
let timer: number | undefined

function pad(freqs: number[], t: number, dur: number, g: number, out: AudioNode) {
  const ctx = audio.ctx!
  const lp = ctx.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = 900; lp.Q.value = 0.3
  const gn = ctx.createGain(); gn.gain.setValueAtTime(0.0001, t); gn.gain.linearRampToValueAtTime(g, t + dur * 0.35); gn.gain.linearRampToValueAtTime(0.0001, t + dur)
  lp.connect(gn).connect(out)
  for (const f of freqs) for (const d of [-7, 7]) {
    const o = ctx.createOscillator(); o.type = 'sawtooth'; o.frequency.value = f; o.detune.value = d
    o.connect(lp); o.start(t); o.stop(t + dur + 0.1)
  }
}
function note(f: number, t: number, d: number, g: number, type: OscillatorType, out: AudioNode, lp = 2500, vib = 0) {
  const ctx = audio.ctx!
  const o = ctx.createOscillator(); o.type = type; o.frequency.value = f
  if (vib) { const l = ctx.createOscillator(); l.frequency.value = 5; const lg = ctx.createGain(); lg.gain.value = vib; l.connect(lg).connect(o.frequency); l.start(t); l.stop(t + d + 0.1) }
  const fl = ctx.createBiquadFilter(); fl.type = 'lowpass'; fl.frequency.value = lp
  const gn = ctx.createGain(); gn.gain.setValueAtTime(0.0001, t); gn.gain.exponentialRampToValueAtTime(g, t + 0.01); gn.gain.exponentialRampToValueAtTime(0.0001, t + d)
  o.connect(fl).connect(gn).connect(out); o.start(t); o.stop(t + d + 0.05)
}

function schedule() {
  const ctx = audio.ctx
  if (!ctx || state === 'none' || !bus) return
  const th = THEMES[state]
  const spb = 60 / th.bpm
  while (nextBeat < ctx.currentTime + 0.4) {
    const t = nextBeat
    const bar = Math.floor(beat / 4), inBar = beat % 4
    const chord = th.chords[bar % th.chords.length]
    if (inBar === 0 && th.pad) pad(chord.map(midi), t, spb * 4.2, th.pad, bus)
    if (inBar === 0 && th.drone) note(midi(th.drone), t, spb * 4, 0.06, 'sawtooth', bus, 180)
    if (th.bass) {
      const walk = [chord[0], chord[0] + 7, chord[1] + 12 - 12, chord[0] + (inBar === 3 ? 5 : 3)]
      note(midi(walk[inBar] - 12 + (inBar === 2 ? 12 : 0) - (inBar === 2 ? 12 : 0)), t, spb * 0.9, 0.13, 'triangle', bus, 500)
    }
    if (th.brush) { audio.burst({ t: t + spb * 0.5 - ctx.currentTime, d: 0.12, g: 0.02, f: 6000, q: 0.5, type: 'highpass', bus }); if (inBar % 2 === 1) audio.burst({ t: t - ctx.currentTime, d: 0.2, g: 0.03, f: 4000, q: 0.4, type: 'highpass', bus }) }
    if (th.pulse) { note(midi(chord[0] - 12), t, spb * 0.5, 0.14, 'sine', bus, 300); if (inBar === 1) note(midi(chord[0] - 12), t + spb * 0.25, spb * 0.4, 0.08, 'sine', bus, 300) }
    if (th.piano && Math.random() < (state === 'melancholy' ? 0.75 : 0.45)) {
      const n = chord[Math.floor(Math.random() * chord.length)] + 12 + (Math.random() < 0.3 ? 12 : 0)
      note(midi(n), t + (Math.random() < 0.3 ? spb * 0.5 : 0), spb * 3, th.piano, 'triangle', bus, 2200)
      note(midi(n) * 2.01, t, spb * 1.5, th.piano * 0.25, 'sine', bus, 4000)
    }
    if (th.celesta && (inBar === 0 || Math.random() < 0.25)) {
      const motif = [73, 76, 80, 75, 71]
      const n = motif[(beat + bar) % motif.length]
      note(midi(n), t + spb * 0.33, spb * 2.5, 0.03, 'sine', bus, 6000); note(midi(n) * 2.76, t + spb * 0.33, spb * 1.2, 0.012, 'sine', bus, 8000)
    }
    if (th.lead) {
      const n = th.lead[beat % th.lead.length]
      if (n > 0) note(midi(n - 12), t, spb * 1.6, 0.035, 'sawtooth', bus, 1100, 3)
    }
    beat++
    nextBeat += spb
  }
}

export const music = {
  get state() { return state },
  play(s: string) {
    const ctx = audio.ctx
    const ns = (s in THEMES || s === 'none' ? s : 'none') as State
    if (!ctx || ns === state) { state = ns; return }
    if (bus) { const old = bus; old.gain.setTargetAtTime(0, ctx.currentTime, 0.9); setTimeout(() => old.disconnect(), 5000) }
    state = ns
    if (ns === 'none') { bus = null; return }
    bus = ctx.createGain(); bus.gain.value = 0; bus.connect(audio.music)
    bus.gain.setTargetAtTime(1, ctx.currentTime + 0.2, 1.2)
    nextBeat = ctx.currentTime + 0.25; beat = 0
    if (timer === undefined) timer = window.setInterval(schedule, 120)
  },
}
