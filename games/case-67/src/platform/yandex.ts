// Yandex Games adapter. The SDK (/sdk.js) is injected only into the yandex build; if it is missing
// (local testing) the adapter degrades to plain browser behaviour.
import { localStore, watchVisibility, type Platform } from './types'

interface YSDK {
  features: { LoadingAPI?: { ready(): void }; GameplayAPI?: { start(): void; stop(): void } }
  environment: { i18n: { lang: string } }
  on(ev: string, fn: () => void): void
  getPlayer(o?: { scopes: boolean }): Promise<{ getData(keys?: string[]): Promise<Record<string, unknown>>; setData(d: Record<string, unknown>, flush?: boolean): Promise<void> }>
}
declare global { interface Window { YaGames?: { init(): Promise<YSDK> } } }

export function yandexPlatform(): Platform {
  let sdk: YSDK | null = null
  let player: Awaited<ReturnType<YSDK['getPlayer']>> | null = null
  const pauseFns: ((p: boolean, r: string) => void)[] = []
  let lastCloud = 0
  let pending: string | null = null
  let playing = false
  const flushCloud = () => {
    if (!player || !pending) return
    const text = pending; pending = null; lastCloud = Date.now()
    player.setData({ auto: text }, false).catch(() => { /* rate limit or offline: next save retries */ })
  }
  return {
    name: 'yandex',
    storage: localStore(),
    async init() {
      watchVisibility((p, r) => pauseFns.forEach((f) => f(p, r)))
      try {
        if (!window.YaGames) await new Promise((r) => setTimeout(r, 1500))
        if (!window.YaGames) return
        sdk = await Promise.race([window.YaGames.init(), new Promise<never>((_, rej) => setTimeout(() => rej(new Error('timeout')), 6000))])
        sdk.on('game_api_pause', () => pauseFns.forEach((f) => f(true, 'platform')))
        sdk.on('game_api_resume', () => pauseFns.forEach((f) => f(false, 'platform')))
        player = await sdk.getPlayer({ scopes: false }).catch(() => null)
      } catch (e) { console.warn('[yandex] SDK unavailable, running standalone', e) }
    },
    cloudSave(text) {
      pending = text
      if (Date.now() - lastCloud > 60_000) flushCloud() // stay well under 100 setData / 5 min
      else setTimeout(flushCloud, 60_000 - (Date.now() - lastCloud))
    },
    async cloudLoad() {
      if (!player) return null
      try { const d = await player.getData(['auto']); return typeof d.auto === 'string' ? d.auto : null } catch { return null }
    },
    ready() { sdk?.features.LoadingAPI?.ready() },
    gameplayStart() { if (!playing) { playing = true; sdk?.features.GameplayAPI?.start() } },
    gameplayStop() { if (playing) { playing = false; sdk?.features.GameplayAPI?.stop() } },
    preferredLang() { const l = sdk?.environment.i18n.lang; return l ? (['ru', 'uk', 'be', 'kk', 'uz'].includes(l) ? 'ru' : 'en') : null },
    onBack() {},
    onPauseChange(fn) { pauseFns.push(fn) },
  }
}
