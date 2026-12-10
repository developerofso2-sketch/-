// Unified input: keyboard + mouse (browser) and virtual stick + context buttons (touch).
// Game code reads actions only, never raw keys — platform differences stay here.
export type Action = 'up' | 'down' | 'left' | 'right' | 'interact' | 'journal' | 'board' | 'pause' | 'run' | 'confirm' | 'back' | 'skip'

const KEYMAP: Record<string, Action> = {
  ArrowUp: 'up', KeyW: 'up', ArrowDown: 'down', KeyS: 'down', ArrowLeft: 'left', KeyA: 'left', ArrowRight: 'right', KeyD: 'right',
  KeyE: 'interact', Space: 'interact', Enter: 'confirm', KeyJ: 'journal', Tab: 'journal', KeyB: 'board',
  Escape: 'pause', ShiftLeft: 'run', ShiftRight: 'run', Backspace: 'back',
}

class Input {
  private down = new Set<Action>()
  private pressed = new Set<Action>()
  /** Virtual stick vector from touch controls, -1..1 */
  stick = { x: 0, y: 0 }
  /** When a DOM screen is open the world ignores movement. */
  worldBlocked = false
  touchMode = false
  lastDevice: 'keyboard' | 'touch' | 'mouse' = 'keyboard'

  attach() {
    window.addEventListener('keydown', (e) => {
      const a = KEYMAP[e.code]
      this.lastDevice = 'keyboard'
      if (!a) return
      if (e.code === 'Tab' || e.code === 'Space' || e.code.startsWith('Arrow')) {
        const tag = (e.target as HTMLElement)?.tagName
        if (tag !== 'INPUT' && tag !== 'TEXTAREA') e.preventDefault()
      }
      if (!e.repeat) this.pressed.add(a)
      this.down.add(a)
    })
    window.addEventListener('keyup', (e) => {
      const a = KEYMAP[e.code]
      if (a) this.down.delete(a)
    })
    window.addEventListener('blur', () => { this.down.clear(); this.stick.x = this.stick.y = 0 })
    window.addEventListener('pointerdown', (e) => {
      this.lastDevice = e.pointerType === 'touch' ? 'touch' : 'mouse'
      if (e.pointerType === 'touch') this.touchMode = true
    }, { capture: true })
  }
  isDown(a: Action) { return this.down.has(a) }
  /** True once per key press; consumed on read. */
  consume(a: Action) {
    if (this.pressed.has(a)) { this.pressed.delete(a); return true }
    return false
  }
  peek(a: Action) { return this.pressed.has(a) }
  press(a: Action) { this.pressed.add(a) }
  hold(a: Action, on: boolean) { if (on) this.down.add(a); else this.down.delete(a) }
  axis() {
    let x = (this.isDown('right') ? 1 : 0) - (this.isDown('left') ? 1 : 0) + this.stick.x
    let y = (this.isDown('down') ? 1 : 0) - (this.isDown('up') ? 1 : 0) + this.stick.y
    const l = Math.hypot(x, y)
    if (l > 1) { x /= l; y /= l }
    return { x, y }
  }
  endFrame() { this.pressed.clear() }
  clear() { this.pressed.clear(); this.down.clear(); this.stick.x = this.stick.y = 0 }
}
export const input = new Input()
