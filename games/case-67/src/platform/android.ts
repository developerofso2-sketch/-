// Android adapter (Capacitor): hardware back button and app lifecycle. Same web build runs in the WebView.
import { App } from '@capacitor/app'
import { localStore, watchVisibility, type Platform } from './types'

export function androidPlatform(): Platform {
  const pauseFns: ((p: boolean, r: string) => void)[] = []
  let back: () => void = () => {}
  return {
    name: 'android',
    storage: localStore(),
    async init() {
      watchVisibility((p, r) => pauseFns.forEach((f) => f(p, r)))
      try {
        await App.addListener('backButton', () => back())
        await App.addListener('appStateChange', ({ isActive }) => pauseFns.forEach((f) => f(!isActive, 'app')))
      } catch (e) { console.warn('[android] Capacitor App plugin unavailable', e) }
    },
    ready() {}, gameplayStart() {}, gameplayStop() {},
    preferredLang: () => null,
    onBack(fn) { back = fn },
    exit() { void App.exitApp() },
    onPauseChange(fn) { pauseFns.push(fn) },
  }
}
