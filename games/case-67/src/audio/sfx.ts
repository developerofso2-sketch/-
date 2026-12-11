// Sound effects. Each is short, slightly randomised (no machine-gun repeats) and owned by a visible action.
import type { FloorStyle } from '../content/types'
import { audio } from './engine'

const rnd = (a: number, b: number) => a + Math.random() * (b - a)

export const sfx = {
  step(surface: FloorStyle, run = false) {
    if (!audio.ready) return
    const g = run ? 0.16 : 0.11
    switch (surface) {
      case 'wood': case 'linoleum': case 'checker': case 'tile':
        audio.burst({ d: 0.07, g, f: rnd(surface === 'wood' ? 380 : 900, surface === 'wood' ? 520 : 1300), q: 1.8 })
        audio.tone({ f: rnd(90, 120), d: 0.05, g: g * 0.5, type: 'sine' }); break
      case 'carpet': audio.burst({ d: 0.06, g: g * 0.5, f: rnd(250, 350), q: 0.8, kind: 'pink' }); break
      case 'gravel': case 'dirt': case 'rails': audio.burst({ d: 0.09, g: g * 1.2, f: rnd(1800, 2600), q: 0.7 }); break
      case 'water': audio.burst({ d: 0.12, g, f: rnd(700, 1100), q: 2, f2: 300 }); break
      default: audio.burst({ d: 0.07, g, f: rnd(600, 900), q: 1.2 }); if (Math.random() < 0.5) audio.burst({ t: 0.02, d: 0.08, g: g * 0.6, f: 2500, q: 1, type: 'highpass' })
    }
  },
  ui() { audio.tone({ f: rnd(1180, 1240), d: 0.04, g: 0.05, type: 'triangle' }) },
  uiBack() { audio.tone({ f: 700, d: 0.06, g: 0.05, type: 'triangle', f2: 500 }) },
  hover() { audio.tone({ f: 2400, d: 0.015, g: 0.015, type: 'sine' }) },
  type() { audio.burst({ d: 0.025, g: rnd(0.16, 0.24), f: rnd(2000, 3200), q: 3 }); audio.tone({ f: rnd(140, 180), d: 0.03, g: 0.05, type: 'square', lp: 600 }) },
  typeBell() { audio.tone({ f: 2093, d: 0.8, g: 0.08 }); audio.tone({ f: 4186, d: 0.4, g: 0.03 }) },
  carriage() { audio.burst({ d: 0.35, g: 0.14, f: 1500, q: 2, f2: 3500 }) },
  paper() { audio.burst({ d: rnd(0.12, 0.2), g: 0.14, f: rnd(3000, 4500), q: 0.6, kind: 'pink', a: 0.02 }) },
  page() { audio.burst({ d: 0.18, g: 0.12, f: 2500, q: 0.5, f2: 6000, kind: 'pink', a: 0.03 }); audio.burst({ t: 0.12, d: 0.05, g: 0.08, f: 1800, q: 1 }) },
  evidence() { this.paper(); audio.tone({ f: 523, t: 0.08, d: 0.6, g: 0.05, type: 'sine' }); audio.tone({ f: 784, t: 0.16, d: 0.8, g: 0.035, type: 'sine' }) },
  note() { audio.tone({ f: 660, d: 0.25, g: 0.03, type: 'sine' }) },
  pin() { audio.tone({ f: rnd(2600, 3000), d: 0.03, g: 0.08, type: 'triangle' }); audio.burst({ d: 0.04, g: 0.1, f: 1200, q: 2 }) },
  thread() { audio.tone({ f: rnd(180, 220), d: 0.4, g: 0.06, type: 'triangle', f2: 160 }) },
  deduction() { for (const [i, f] of [220, 277.2, 329.6, 415.3].entries()) audio.tone({ f, t: i * 0.07, d: 1.6, g: 0.045, type: 'triangle', lp: 1600 }); audio.duck(0.5, 1.2) },
  refute() { audio.tone({ f: 233, d: 0.7, g: 0.05, type: 'sawtooth', lp: 700, f2: 200 }) },
  door() { audio.burst({ d: 0.3, g: 0.12, f: 400, q: 4, f2: 250, kind: 'pink' }); audio.tone({ f: 85, t: 0.28, d: 0.25, g: 0.18 }); audio.burst({ t: 0.28, d: 0.08, g: 0.1, f: 900, q: 1 }) },
  doorMetal() { audio.burst({ d: 0.5, g: 0.1, f: 700, q: 8, f2: 400 }); audio.tone({ f: 60, t: 0.4, d: 0.4, g: 0.2 }) },
  phoneRing() { for (let i = 0; i < 10; i++) audio.tone({ f: i % 2 ? 1300 : 1100, t: i * 0.05, d: 0.04, g: 0.06, type: 'square', lp: 2500 }) },
  phonePick() { audio.burst({ d: 0.1, g: 0.15, f: 600, q: 1 }); audio.tone({ f: 425, t: 0.15, d: 0.6, g: 0.02, type: 'sine' }) },
  click() { audio.burst({ d: 0.02, g: 0.2, f: 3000, q: 2 }) },
  cassette() { this.click(); audio.burst({ t: 0.05, d: 0.15, g: 0.08, f: 300, q: 2, kind: 'brown' }) },
  lighter() { audio.burst({ d: 0.05, g: 0.2, f: 4000, q: 1 }); audio.burst({ t: 0.06, d: 0.5, g: 0.05, f: 800, q: 0.5, kind: 'pink' }) },
  switch() { audio.burst({ d: 0.02, g: 0.25, f: 1800, q: 4 }); audio.tone({ f: 120, d: 0.03, g: 0.1 }) },
  heartbeat() { audio.tone({ f: 55, d: 0.12, g: 0.35, f2: 40 }); audio.tone({ f: 50, t: 0.22, d: 0.14, g: 0.25, f2: 38 }) },
  thunder() { audio.burst({ d: 2.8, g: 0.3, f: 180, q: 0.5, kind: 'brown', a: 0.05, f2: 60 }) },
  train() {
    if (!audio.ctx) return
    audio.burst({ d: 6, g: 0.25, f: 220, q: 0.4, kind: 'brown', a: 1.8 })
    for (let i = 0; i < 24; i++) audio.burst({ t: 0.8 + i * 0.19 + (i % 2) * 0.05, d: 0.06, g: 0.12, f: 900, q: 2 })
    audio.tone({ f: 311, t: 0.3, d: 1.6, g: 0.05, type: 'sawtooth', lp: 900 }); audio.tone({ f: 370, t: 0.3, d: 1.6, g: 0.04, type: 'sawtooth', lp: 900 })
  },
  horn() { audio.tone({ f: 233, d: 2.2, g: 0.04, type: 'sawtooth', lp: 600, a: 0.3 }); audio.tone({ f: 277, d: 2.2, g: 0.035, type: 'sawtooth', lp: 600, a: 0.3 }) },
  glass() { for (let i = 0; i < 5; i++) audio.tone({ f: rnd(3000, 6000), t: i * 0.04, d: 0.3, g: 0.03 }); audio.burst({ d: 0.3, g: 0.12, f: 5000, q: 0.7 }) },
  drone(seconds = 4) { audio.tone({ f: 55, d: seconds, g: 0.12, type: 'sawtooth', lp: 220, a: 1 }); audio.tone({ f: 58.3, d: seconds, g: 0.08, type: 'sawtooth', lp: 200, a: 1.2 }) },
  sting() { audio.tone({ f: 110, d: 2.2, g: 0.12, type: 'sawtooth', lp: 500, a: 0.02 }); audio.tone({ f: 116.5, d: 2.2, g: 0.1, type: 'sawtooth', lp: 500, a: 0.02 }); audio.burst({ d: 1.2, g: 0.08, f: 6000, q: 0.5, type: 'highpass' }) },
  egg() { for (const [i, f] of [659, 784, 988, 1319].entries()) audio.tone({ f, t: i * 0.09, d: 0.25, g: 0.03, type: 'square', lp: 3000 }) },
  /** Retro "pixel voice" (matched to the reference clip): one 80 ms bloop per syllable, gliding up ~5%,
   *  randomly on the base note or an octave above, soft near-sine timbre. Pitch is per character. */
  blip(pitch: number, wave: OscillatorType) {
    const ctx = audio.ctx
    if (!ctx) return
    const base = pitch * 3.6
    const f = Math.random() < 0.3 ? base : base * 2.1
    const t0 = ctx.currentTime
    const o = ctx.createOscillator(); o.type = wave === 'sawtooth' ? 'square' : wave
    o.frequency.setValueAtTime(f * 0.97, t0); o.frequency.linearRampToValueAtTime(f * 1.05, t0 + 0.075)
    const lp = ctx.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = wave === 'square' || wave === 'sawtooth' ? 1600 : 2600
    const g = ctx.createGain()
    g.gain.setValueAtTime(0.0001, t0); g.gain.exponentialRampToValueAtTime(0.07, t0 + 0.006); g.gain.setValueAtTime(0.07, t0 + 0.05); g.gain.exponentialRampToValueAtTime(0.0001, t0 + 0.08)
    o.connect(lp).connect(g).connect(audio.sfx); o.start(t0); o.stop(t0 + 0.09)
  },
  car() { audio.burst({ d: 3, g: 0.12, f: 400, q: 0.6, kind: 'pink', a: 1.3, f2: 200 }) },
  drip() { audio.tone({ f: rnd(900, 1400), d: 0.12, g: 0.04, f2: 1800 }) },
  clank() { audio.tone({ f: rnd(140, 200), d: 0.6, g: 0.1, type: 'square', lp: 800 }); audio.burst({ d: 0.2, g: 0.12, f: 2200, q: 6 }) },
  bird() { for (let i = 0; i < 3; i++) audio.tone({ f: rnd(2600, 3400), t: i * 0.12, d: 0.08, g: 0.012, f2: 2200 }) },
  tapeHiss(seconds: number) { audio.burst({ d: seconds, g: 0.025, f: 5000, q: 0.4, type: 'highpass', a: 0.2 }) },
}
export type SfxName = keyof typeof sfx
