// Tiny Web Audio synth: no audio files to load. Each cue is short, quiet and
// slightly pitch-varied so repeats don't sound mechanical (audio-design skill).
let ctx: AudioContext | null = null
let enabled = true

export function setSoundEnabled(v: boolean) {
  enabled = v
}

function ac(): AudioContext | null {
  if (!enabled) return null
  try {
    if (!ctx) {
      const C = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext
      if (!C) return null
      ctx = new C()
    }
    if (ctx.state === 'suspended') void ctx.resume()
    return ctx
  } catch {
    return null
  }
}

function tone(freq: number, start: number, dur: number, type: OscillatorType = 'sine', gain = 0.12) {
  const c = ac()
  if (!c) return
  const t0 = c.currentTime + start
  const osc = c.createOscillator()
  const g = c.createGain()
  osc.type = type
  osc.frequency.setValueAtTime(freq, t0)
  g.gain.setValueAtTime(0.0001, t0)
  g.gain.exponentialRampToValueAtTime(gain, t0 + 0.012)
  g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur)
  osc.connect(g).connect(c.destination)
  osc.start(t0)
  osc.stop(t0 + dur + 0.02)
}

const vary = (f: number) => f * (1 + (Math.random() - 0.5) * 0.03)

export const sfx = {
  tap: () => tone(vary(660), 0, 0.07, 'triangle', 0.06),
  correct: () => {
    tone(vary(523.25), 0, 0.16, 'triangle', 0.11)
    tone(vary(783.99), 0.09, 0.26, 'triangle', 0.11)
  },
  wrong: () => {
    tone(vary(220), 0, 0.22, 'sawtooth', 0.045)
    tone(vary(174.6), 0.1, 0.3, 'sine', 0.09)
  },
  tick: () => tone(1046, 0, 0.04, 'square', 0.025),
  timeout: () => {
    tone(392, 0, 0.18, 'triangle', 0.08)
    tone(311, 0.16, 0.32, 'triangle', 0.08)
  },
  finish: () => [523.25, 659.25, 783.99, 1046.5].forEach((f, i) => tone(f, i * 0.09, 0.4, 'triangle', 0.08)),
}
