// Player settings: stored separately from progress so a corrupt save never resets accessibility choices.
import { bus } from '../core/events'
import type { Lang } from '../i18n/i18n'

export interface Settings {
  lang: Lang | 'auto'
  master: number; music: number; ambience: number; sfx: number
  muteMusic: boolean; muteAmbience: boolean; muteSfx: boolean
  textSpeed: 'slow' | 'normal' | 'fast' | 'instant'
  textSize: 'small' | 'medium' | 'large'
  reduceFlicker: boolean
  reduceMotion: boolean
  grain: boolean
  hints: 'off' | 'subtle' | 'clear'
  skipSeen: boolean
  touchHand: 'right' | 'left'
  touchScale: number
  runToggle: boolean
}
const KEY = 'case67.settings'
export const defaults: Settings = {
  lang: 'auto', master: 0.9, music: 0.6, ambience: 0.7, sfx: 0.8, muteMusic: false, muteAmbience: false, muteSfx: false,
  textSpeed: 'normal', textSize: 'medium', reduceFlicker: false, reduceMotion: false, grain: true, hints: 'subtle', skipSeen: true,
  touchHand: 'right', touchScale: 1, runToggle: false,
}
export const settings: Settings = { ...defaults }
export function loadSettings() {
  try {
    const raw = localStorage.getItem(KEY)
    if (raw) {
      const s = JSON.parse(raw)
      for (const k of Object.keys(defaults) as (keyof Settings)[]) if (typeof s[k] === typeof defaults[k]) (settings as unknown as Record<string, unknown>)[k] = s[k]
    }
  } catch { /* defaults */ }
  if (window.matchMedia?.('(prefers-reduced-motion: reduce)').matches && !localStorage.getItem(KEY)) { settings.reduceMotion = true; settings.reduceFlicker = true }
}
export function saveSettings() {
  try { localStorage.setItem(KEY, JSON.stringify(settings)) } catch { /* private mode */ }
  bus.emit('settings:changed')
}
export function textCps() { return { slow: 28, normal: 52, fast: 110, instant: 100000 }[settings.textSpeed] }
