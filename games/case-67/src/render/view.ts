// Low-res world canvas scaled by an integer factor so pixels stay crisp at any window size.
export const view = { w: 320, h: 180, scale: 3 }
let canvasEl: HTMLCanvasElement
let ctx: CanvasRenderingContext2D
export function initView(el: HTMLCanvasElement) {
  canvasEl = el
  ctx = el.getContext('2d', { alpha: false })!
  resize()
  window.addEventListener('resize', resize)
  window.visualViewport?.addEventListener('resize', resize)
}
export function resize() {
  const ww = window.visualViewport?.width ?? window.innerWidth
  const wh = window.visualViewport?.height ?? window.innerHeight
  const k = Math.max(1, Math.round(wh / 200))
  view.scale = k
  view.h = Math.max(140, Math.floor(wh / k))
  view.w = Math.min(460, Math.max(200, Math.floor(ww / k)))
  canvasEl.width = view.w
  canvasEl.height = view.h
  canvasEl.style.width = `${view.w * k}px`
  canvasEl.style.height = `${view.h * k}px`
  ctx.imageSmoothingEnabled = false
}
export const worldCtx = () => ctx
