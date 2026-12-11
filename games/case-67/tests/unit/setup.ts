// Minimal browser stand-ins for unit tests (the systems under test never draw).
const store = new Map<string, string>()
;(globalThis as Record<string, unknown>).localStorage = {
  getItem: (k: string) => (store.has(k) ? store.get(k)! : null),
  setItem: (k: string, v: string) => { store.set(k, String(v)) },
  removeItem: (k: string) => { store.delete(k) },
  clear: () => store.clear(),
}
;(globalThis as Record<string, unknown>).window = globalThis
;(globalThis as Record<string, unknown>).document = { documentElement: {}, addEventListener: () => {}, hidden: false }
export const memoryStore = store
