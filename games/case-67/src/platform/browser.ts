import { localStore, watchVisibility, type Platform } from './types'

export function browserPlatform(): Platform {
  const pauseFns: ((p: boolean, r: string) => void)[] = []
  return {
    name: 'browser',
    storage: localStore(),
    async init() { watchVisibility((p, r) => pauseFns.forEach((f) => f(p, r))) },
    ready() {}, gameplayStart() {}, gameplayStop() {},
    preferredLang: () => null,
    onBack() {},
    onPauseChange(fn) { pauseFns.push(fn) },
  }
}
