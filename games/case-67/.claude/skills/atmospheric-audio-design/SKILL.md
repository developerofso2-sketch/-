---
name: atmospheric-audio-design
description: Use when creating or mixing CASE №67's procedural Web Audio sound - rain, city hum, footsteps, typewriter ticks, stings, noir music states, buses, ducking, crossfades, mute on hide. Triggers - "sound", "audio", "music", "ambience", "sfx", "synth", "Web Audio", "ducking", "crossfade", "volume slider", "too loud", "no sound on Android".
---

# Atmospheric Audio Design (CASE №67)

## 1. Purpose
Build the entire soundscape procedurally with the Web Audio API (no audio files): noir music,
rain and city ambience, footsteps, UI clicks and story stings, mixed through
master / music / ambience / sfx buses.

## 2. When to use
- New sound, ambience layer, music state, or mix change.
- Audio is silent on mobile, clips, pumps, or masks dialogue text moments.

## 3. Tasks it solves
- Bus graph: `source → bus gain (music|ambience|sfx) → master gain → compressor/limiter → destination`.
- Volume sliders (0–100 → dB curve), persisted in settings.
- Ducking music/ambience during dialogue and stings.
- Music states (explore, tension, interrogation, revelation, chase-free dread, ending) with crossfades.
- Procedural recipes: rain (filtered noise + random droplets), hum (low saws through lowpass),
  footsteps (short noise bursts filtered per surface), typewriter (click + thunk), sting (detuned
  brass-like saw stack + reverb), drone (slow detuned oscillators + LFO).

## 4. Step-by-step method
1. Create one `AudioContext` lazily on the first user gesture; resume on gesture after any suspend.
2. Build buses once in `src/audio/engine.ts`; expose `setVolume(bus, 0..1)` mapped to dB
   (`gain = v === 0 ? 0 : 10 ** ((-40 * (1 - v)) / 20)`).
3. Implement sounds as functions `play(name, params)` in `src/audio/sfx.ts*.ts` that schedule nodes
   on `ctx.currentTime` and disconnect on `ended`.
4. Reverb: generate an impulse response buffer procedurally once (decaying noise) for a ConvolverNode.
5. Music: generative sequencer scheduling notes ~100 ms ahead (lookahead scheduler), state machine
   with 2–4 s equal-power crossfades between state layers.
6. Ducking: on `dialogue:start` ramp music −8 dB and ambience −4 dB over 150 ms with
   `setTargetAtTime`; restore over 600 ms on end.
7. Visibility/pause: via platform adapter, ramp master to 0 and `ctx.suspend()`; resume restores user volumes.
8. Map game events → sounds in one place (`src/audio/sfx.ts`), not across gameplay code.

## 5. Quality rules
- No clicks: every gain change uses ramps (≥ 5 ms attack/release).
- Master peak ≤ −1 dBFS (DynamicsCompressor as safety limiter); dialogue moments stay intelligible.
- Variation: randomise pitch ±3–5% and filter cutoff for repeated sfx (footsteps, typewriter).
- Node budget: cap simultaneous voices per sound (e.g. 6 footsteps, 8 droplets).
- Silent while hidden on every platform; mute toggle and per-bus sliders persist.

## 6. Common mistakes
- Creating `AudioContext` at import time (blocked/autoplay warnings, suspended on Android).
- Leaking nodes (never disconnected) → CPU climbs over a long session.
- Using `setTimeout` for musical timing → drift.
- Linear volume sliders (feel wrong); setting `gain.value` directly (zipper noise).
- Rain ambience at full level hiding stings.

## 7. Tools & tech
- Web Audio API: OscillatorNode, AudioBufferSourceNode (noise), BiquadFilterNode, GainNode,
  ConvolverNode, DynamicsCompressorNode, StereoPannerNode.
- `src/audio/{mixer,music,cues}.ts`, `src/audio/sfx.ts`.
- Installed `audio-design` skill for general mixing theory.

## 8. How to verify
- Unit test dB mapping and the music state machine (with a mocked context).
- Playwright: verify `ctx.state` transitions on visibilitychange; count live nodes after 5 min
  playthrough does not grow unbounded (dev counter).
- Optional: `OfflineAudioContext` render of a sound → check peak/RMS numbers.
- Listen on phone speakers and headphones.

## 9. Definition of done
- Sound procedurally generated, routed to correct bus, varied, click-free, within voice budget.
- Ducking, crossfades, mute on hide and saved volumes all work on browser, Yandex and Android.
