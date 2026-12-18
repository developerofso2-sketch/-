// Minimal typed event bus. Systems talk through events instead of importing each other's internals.
export interface GameEvents {
  'evidence:added': { id: string }
  'evidence:updated': { id: string }
  'objective:changed': { id: string | null }
  'flag:set': { name: string; value: boolean }
  'room:entered': { id: string }
  'chapter:started': { n: number }
  'chapter:completed': { n: number }
  'deduction:made': { id: string }
  'board:changed': void
  'toast': { text: string; kind?: 'evidence' | 'note' | 'objective' | 'secret' }
  'save:done': { slot: string }
  'settings:changed': void
  'pause': { reason: string }
  'resume': { reason: string }
  'egg:found': { id: string }
}
type Handler<T> = (payload: T) => void

class Bus {
  private map = new Map<string, Set<Handler<unknown>>>()
  on<K extends keyof GameEvents>(type: K, fn: Handler<GameEvents[K]>): () => void {
    let set = this.map.get(type)
    if (!set) this.map.set(type, (set = new Set()))
    set.add(fn as Handler<unknown>)
    return () => set!.delete(fn as Handler<unknown>)
  }
  emit<K extends keyof GameEvents>(type: K, ...payload: GameEvents[K] extends void ? [] : [GameEvents[K]]) {
    const set = this.map.get(type)
    if (!set) return
    for (const fn of [...set]) {
      try { fn(payload[0]) } catch (e) { console.warn('[bus]', type, e) }
    }
  }
}
export const bus = new Bus()
