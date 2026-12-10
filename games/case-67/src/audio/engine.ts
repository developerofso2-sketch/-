// Web Audio core: master → {music, ambience, sfx} buses with independent volume/mute and ducking.
// All sounds are synthesised at runtime (no audio files to download: small build, works offline).
import { settings } from '../save/settings'

class AudioEngine {
  ctx: AudioContext | null = null
  master!: GainNode
  music!: GainNode
  ambience!: GainNode
  sfx!: GainNode
  duckNode!: GainNode
  private noiseBuf: Record<string, AudioBuffer> = {}
  private paused = false
  private externalMute = false

  /** Must be called from a user gesture (browser autoplay rules). Safe to call repeatedly. */
  unlock() {
    if (!this.ctx) {
      const C = window.AudioContext ?? (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext
      if (!C) return
      this.ctx = new C({ latencyHint: 'interactive' })
      const comp = this.ctx.createDynamicsCompressor()
      comp.threshold.value = -14; comp.ratio.value = 3; comp.attack.value = 0.01; comp.release.value = 0.25
      this.master = this.ctx.createGain()
      this.master.connect(comp).connect(this.ctx.destination)
      this.duckNode = this.ctx.createGain(); this.duckNode.connect(this.master)
      this.music = this.ctx.createGain(); this.music.connect(this.duckNode)
      this.ambience = this.ctx.createGain(); this.ambience.connect(this.duckNode)
      this.sfx = this.ctx.createGain(); this.sfx.connect(this.master)
      this.applyVolumes()
    }
    if (this.ctx.state === 'suspended' && !this.paused && !this.externalMute) void this.ctx.resume().catch(() => {})
  }
  get ready() { return !!this.ctx }
  applyVolumes() {
    if (!this.ctx) return
    const t = this.ctx.currentTime
    const set = (g: GainNode, v: number) => g.gain.setTargetAtTime(v, t, 0.08)
    set(this.master, settings.master)
    set(this.music, settings.muteMusic ? 0 : settings.music * 0.5)
    set(this.ambience, settings.muteAmbience ? 0 : settings.ambience * 0.6)
    set(this.sfx, settings.muteSfx ? 0 : settings.sfx * 0.8)
  }
  /** Pause everything (tab hidden, app backgrounded, platform ad) */
  setPaused(p: boolean, external = false) {
    if (external) this.externalMute = p
    else this.paused = p
    if (!this.ctx) return
    if (this.paused || this.externalMute) void this.ctx.suspend().catch(() => {})
    else void this.ctx.resume().catch(() => {})
  }
  duck(amount: number, seconds: number) {
    if (!this.ctx) return
    const g = this.duckNode.gain, t = this.ctx.currentTime
    g.cancelScheduledValues(t); g.setTargetAtTime(amount, t, 0.08); g.setTargetAtTime(1, t + seconds, 0.6)
  }
  noise(kind: 'white' | 'pink' | 'brown' = 'white'): AudioBuffer {
    const ctx = this.ctx!
    if (this.noiseBuf[kind]) return this.noiseBuf[kind]
    const len = ctx.sampleRate * 3
    const b = ctx.createBuffer(1, len, ctx.sampleRate)
    const d = b.getChannelData(0)
    let b0 = 0, b1 = 0, b2 = 0, last = 0
    for (let i = 0; i < len; i++) {
      const w = Math.random() * 2 - 1
      if (kind === 'white') d[i] = w
      else if (kind === 'pink') { b0 = 0.997 * b0 + w * 0.029591; b1 = 0.985 * b1 + w * 0.032534; b2 = 0.95 * b2 + w * 0.048056; d[i] = (b0 + b1 + b2 + w * 0.05) * 1.6 }
      else { last = (last + 0.02 * w) / 1.02; d[i] = last * 3.5 }
    }
    this.noiseBuf[kind] = b
    return b
  }
  /** A looping noise source through a filter into a bus; returns its gain for fades */
  noiseLoop(kind: 'white' | 'pink' | 'brown', filter: BiquadFilterType, freq: number, q: number, gain: number, bus: AudioNode) {
    const ctx = this.ctx!
    const src = ctx.createBufferSource(); src.buffer = this.noise(kind); src.loop = true
    src.loopStart = Math.random(); src.playbackRate.value = 0.9 + Math.random() * 0.2
    const f = ctx.createBiquadFilter(); f.type = filter; f.frequency.value = freq; f.Q.value = q
    const g = ctx.createGain(); g.gain.value = 0
    src.connect(f).connect(g).connect(bus)
    src.start(ctx.currentTime, Math.random() * 2)
    g.gain.setTargetAtTime(gain, ctx.currentTime, 0.8)
    return { src, f, g }
  }
  /** One-shot tone with envelope */
  tone(o: { f: number; type?: OscillatorType; t?: number; a?: number; d: number; g: number; bus?: AudioNode; f2?: number; detune?: number; lp?: number }) {
    const ctx = this.ctx
    if (!ctx) return
    const t0 = ctx.currentTime + (o.t ?? 0)
    const osc = ctx.createOscillator(); osc.type = o.type ?? 'sine'
    osc.frequency.setValueAtTime(o.f, t0)
    if (o.f2) osc.frequency.exponentialRampToValueAtTime(o.f2, t0 + o.d)
    if (o.detune) osc.detune.value = o.detune
    const g = ctx.createGain()
    g.gain.setValueAtTime(0.0001, t0)
    g.gain.exponentialRampToValueAtTime(o.g, t0 + (o.a ?? 0.005))
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + (o.a ?? 0.005) + o.d)
    let node: AudioNode = osc
    if (o.lp) { const f = ctx.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = o.lp; node.connect(f); node = f }
    node.connect(g).connect(o.bus ?? this.sfx)
    osc.start(t0); osc.stop(t0 + (o.a ?? 0.005) + o.d + 0.05)
  }
  /** One-shot filtered noise burst */
  burst(o: { t?: number; d: number; g: number; f: number; q?: number; type?: BiquadFilterType; kind?: 'white' | 'pink' | 'brown'; a?: number; bus?: AudioNode; f2?: number }) {
    const ctx = this.ctx
    if (!ctx) return
    const t0 = ctx.currentTime + (o.t ?? 0)
    const src = ctx.createBufferSource(); src.buffer = this.noise(o.kind ?? 'white')
    const f = ctx.createBiquadFilter(); f.type = o.type ?? 'bandpass'; f.frequency.setValueAtTime(o.f, t0); f.Q.value = o.q ?? 1
    if (o.f2) f.frequency.exponentialRampToValueAtTime(o.f2, t0 + o.d)
    const g = ctx.createGain()
    g.gain.setValueAtTime(0.0001, t0); g.gain.exponentialRampToValueAtTime(o.g, t0 + (o.a ?? 0.003)); g.gain.exponentialRampToValueAtTime(0.0001, t0 + (o.a ?? 0.003) + o.d)
    src.connect(f).connect(g).connect(o.bus ?? this.sfx)
    src.start(t0, Math.random() * 2); src.stop(t0 + o.d + 0.1)
  }
}
export const audio = new AudioEngine()
