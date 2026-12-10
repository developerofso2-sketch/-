export interface Storage { get(k: string): string | null; set(k: string, v: string): void; remove(k: string): void }
export interface Platform {
  name: 'browser' | 'yandex' | 'android'
  storage: Storage
  /** Optional cloud copy of the autosave (Yandex player data) */
  cloudSave?: (text: string) => void
  cloudLoad?: () => Promise<string | null>
  init(): Promise<void>
  /** Game finished loading and is interactive */
  ready(): void
  gameplayStart(): void
  gameplayStop(): void
  preferredLang(): 'ru' | 'en' | null
  /** System back (Android) */
  onBack(fn: () => void): void
  exit?: () => void
  /** Called with true when the platform pauses us (tab hidden, ad, app in background) */
  onPauseChange(fn: (paused: boolean, reason: string) => void): void
}
export function localStore(): Storage {
  const mem = new Map<string, string>()
  let ok = true
  try { localStorage.setItem('case67.probe', '1'); localStorage.removeItem('case67.probe') } catch { ok = false }
  return {
    get: (k) => { try { return ok ? localStorage.getItem(k) : mem.get(k) ?? null } catch { return mem.get(k) ?? null } },
    set: (k, v) => { mem.set(k, v); if (ok) localStorage.setItem(k, v) },
    remove: (k) => { mem.delete(k); try { if (ok) localStorage.removeItem(k) } catch { /* ignore */ } },
  }
}
/** visibility / focus → pause, shared by all adapters */
export function watchVisibility(fn: (p: boolean, r: string) => void) {
  document.addEventListener('visibilitychange', () => fn(document.hidden, 'hidden'))
  window.addEventListener('pagehide', () => fn(true, 'pagehide'))
}
