// Special scenes composited in DOM/canvas with the game's own art: the opening title sequence and the mirror.
import { t } from '../i18n/i18n'
import { scenes } from '../narrative/script'
import { state } from '../narrative/state'
import { settings } from '../save/settings'
import { paintEvidence } from '../art/evidenceArt'
import { sfx } from '../audio/sfx'
import { music } from '../audio/music'
import { audio } from '../audio/engine'
import { input } from '../core/input'
import { h, md, uiRoot, wait } from '../ui/dom'

function cancellable() {
  let cancelled = false
  const timers: number[] = []
  return {
    get cancelled() { return cancelled },
    cancel() { cancelled = true; timers.forEach(clearTimeout) },
    at(ms: number, fn: () => void) { timers.push(window.setTimeout(() => { if (!cancelled) fn() }, ms)) },
  }
}
async function typeText(el: HTMLElement, text: string, cps: number, c: { cancelled: boolean }) {
  el.textContent = ''
  for (const ch of text) {
    if (c.cancelled) { el.textContent = text; return }
    el.textContent += ch
    if (ch === '\n') { sfx.carriage(); await wait(260) } else if (ch !== ' ') { sfx.type(); await wait(1000 / cps + Math.random() * 40) } else await wait(1000 / cps)
  }
}

/** Opening title sequence. Plays once on a new game, can be replayed from the title, skippable. */
export async function playIntro(firstTime: boolean) {
  const root = h('div', { id: 'intro', role: 'img', 'aria-label': t('intro.aria') })
  const desk = h('div', { class: 'desk' })
  const flicker = h('div', { class: 'flicker' })
  const typed = h('div', { class: 'typed' })
  const skip = h('button', { class: 'skip' }, t('ui.skip'))
  root.append(desk, typed, flicker, skip)
  uiRoot().append(root)
  input.worldBlocked = true
  const c = cancellable()
  let finish: () => void = () => {}
  const done = new Promise<void>((r) => { finish = r })
  const end = () => { c.cancel(); finish() }
  skip.style.opacity = firstTime ? '0' : '1'
  setTimeout(() => (skip.style.opacity = '1'), firstTime ? 3000 : 0)
  skip.onclick = end
  const key = (e: KeyboardEvent) => { if (e.code === 'Escape' || (e.code === 'Enter' && skip.style.opacity === '1')) end() }
  window.addEventListener('keydown', key)

  // projector ambience: scratches and light leaks
  const scratches = window.setInterval(() => {
    if (settings.reduceMotion) return
    if (Math.random() < 0.4) { const s = h('div', { class: 'scratch', style: { left: `${Math.random() * 100}%`, opacity: String(Math.random() * 0.6) } }); root.append(s); setTimeout(() => s.remove(), 120) }
    if (!settings.reduceFlicker && Math.random() < 0.08) { flicker.style.opacity = '0.05'; setTimeout(() => (flicker.style.opacity = '0'), 60) }
  }, 140)
  audio.burst({ d: 60, g: 0.02, f: 3000, q: 0.3, kind: 'pink', a: 1 }) // film noise bed
  music.play('title')

  const place = (el: HTMLElement, x: string, y: string, rot: number, from: string) => {
    Object.assign(el.style, { left: x, top: y, transform: `${from} rotate(${rot * 2}deg)` })
    root.insertBefore(el, typed)
    requestAnimationFrame(() => requestAnimationFrame(() => { el.classList.add('in'); el.style.transform = `rotate(${rot}deg)` }))
    sfx.paper()
  }
  const seq = async () => {
    await wait(1200); if (c.cancelled) return
    await typeText(typed, t('intro.l1'), 16, c)
    await wait(1600); if (c.cancelled) return
    typed.style.transition = 'opacity 700ms'; typed.style.opacity = '0'
    await wait(800)
    desk.classList.add('in')
    const folder = h('div', { class: 'item folder' }, h('div', { class: 'tab' }), h('div', { class: 'lbl' }), h('div', { class: 'num' }, '67'))
    root.insertBefore(folder, typed)
    await wait(80); folder.classList.add('in')
    sfx.paper()
    await wait(1100); if (c.cancelled) return
    await typeText(folder.querySelector('.lbl')!, t('intro.folder'), 18, c)
    await wait(400); if (c.cancelled) return
    folder.querySelector('.num')!.classList.add('in'); sfx.thunder(); sfx.click()
    await wait(1700); if (c.cancelled) return
    const clip = (k: string) => h('div', { class: 'item clip', html: `<h5>${md(t(`intro.${k}.h`))}</h5>${md(t(`intro.${k}.b`))}` })
    const pol = (art: string, cap: string) => { const el = h('div', { class: 'item pol' }, paintEvidence(art, true), h('span', {}, t(cap))); return el }
    place(clip('clip1'), '4%', '8%', -4, 'translateX(-40px)'); await wait(2300); if (c.cancelled) return
    place(pol('street_rain', 'intro.pol1'), '68%', '10%', 5, 'translateY(-30px)'); await wait(2300); if (c.cancelled) return
    place(clip('clip2'), '6%', '58%', 3, 'translateX(-40px)'); await wait(2300); if (c.cancelled) return
    place(pol('mill_ruins', 'intro.pol2'), '70%', '56%', -6, 'translateY(30px)'); await wait(2300); if (c.cancelled) return
    const bio = h('div', { class: 'item bio' })
    place(bio, '36%', '64%', -1, 'translateY(40px)')
    await typeText(bio, t('intro.bio'), 22, c); await wait(900); if (c.cancelled) return
    const mir = pol('mirror_covered', 'intro.pol3')
    place(mir, '40%', '4%', 2, 'scale(1.1)'); await wait(1300); if (c.cancelled) return
    // red pencil circle around the twin rings on the clipping
    const ring = h('div', { class: 'item', style: { left: '14%', top: '12%', width: '120px', height: '70px', border: '3px solid rgba(168,50,43,0.85)', borderRadius: '50%', boxShadow: 'none' } })
    place(ring, '13%', '11%', -8, 'scale(1.4)'); sfx.paper(); await wait(2400); if (c.cancelled) return
    // everything sinks into darkness
    root.querySelectorAll<HTMLElement>('.item').forEach((el) => { el.style.transition = 'opacity 2.2s, transform 3s'; el.style.opacity = '0'; el.style.transform += ' scale(0.96)' })
    desk.classList.remove('in')
    sfx.heartbeat(); await wait(900); sfx.heartbeat(); await wait(1600); if (c.cancelled) return
    const finale = h('div', { class: 'finale' }, h('h1', {}, 'CASE №67'), h('div', { class: 'ru' }, t('intro.sub')))
    root.append(finale); await wait(60); finale.classList.add('in'); sfx.sting()
    await wait(4200)
    end()
  }
  void seq()
  await done
  clearInterval(scratches)
  window.removeEventListener('keydown', key)
  root.style.transition = 'opacity 900ms'; root.style.opacity = '0'
  await wait(900); root.remove()
  input.worldBlocked = false
}

/** The mirror. The player tears the paper away themselves; the reflection shows the scar, never the face. */
scenes.mirror = async () => {
  input.worldBlocked = true
  const W = 160, H = 120
  const base = paintEvidence('scar_mirror', true)
  const cv = h('canvas', { width: String(W), height: String(H), style: { width: 'min(84vw, 720px)', imageRendering: 'pixelated', display: 'block' } }) as HTMLCanvasElement
  const ctx = cv.getContext('2d')!
  const line = h('div', { style: { font: 'italic calc(18px * var(--fs))/1.5 var(--f-body)', color: '#d6d0c2', minHeight: '3em', textAlign: 'center', maxWidth: '44ch' } })
  const root = h('div', { class: 'card-screen', style: { background: '#000', display: 'grid', gap: '18px', placeItems: 'center' } }, cv, line)
  uiRoot().append(root)
  music.play('mirror')
  // paper strips covering the glass
  const strips = Array.from({ length: 7 }, (_, i) => ({ x: 14 + i * 19, y: 8, w: 19, h: 104, fall: 0, gone: false }))
  let steam = 1, ringGlow = 0, dark = 0, torn = 0, raf = 0
  const draw = () => {
    ctx.drawImage(base, 0, 0)
    // the scar itself only exists under the steam
    ctx.fillStyle = `rgba(220,230,240,${0.55 * steam})`; ctx.fillRect(14, 8, 132, 104)
    if (ringGlow > 0) { ctx.strokeStyle = `rgba(200,60,50,${ringGlow * 0.5})`; ctx.lineWidth = 1; for (const x of [74, 83]) { ctx.beginPath(); ctx.arc(x, 84, 7, 0, Math.PI * 2); ctx.stroke() } }
    for (const s of strips) {
      if (s.gone) continue
      ctx.save(); ctx.translate(s.x + s.w / 2, s.y + s.fall * 40); ctx.rotate(s.fall * 0.5)
      ctx.fillStyle = '#e8dcc0'; ctx.fillRect(-s.w / 2, 0, s.w - 1, s.h); ctx.fillStyle = '#c8b48a'
      for (let y = 6; y < s.h; y += 9) ctx.fillRect(-s.w / 2, y, s.w - 1, 1)
      ctx.restore()
    }
    if (dark > 0) { ctx.fillStyle = `rgba(0,0,0,${dark})`; ctx.fillRect(0, 0, W, H) }
    raf = requestAnimationFrame(draw)
  }
  draw()
  const say = async (k: string, ms = 2600) => { line.innerHTML = md(t(k)); line.style.opacity = '1'; await wait(ms) }
  await say('mirror.1', 3000)
  await say('mirror.2', 2200)
  line.innerHTML = md(t('mirror.tear'))
  // interactive: tear the strips (click / tap / interact key)
  await new Promise<void>((resolve) => {
    const tear = () => {
      const s = strips.find((x) => !x.gone && x.fall === 0)
      if (!s) return
      sfx.paper(); torn++
      const t0 = performance.now()
      const anim = () => { s.fall = Math.min(1.6, (performance.now() - t0) / 500); if (s.fall < 1.6) requestAnimationFrame(anim); else s.gone = true }
      anim()
      if (torn === 3) sfx.heartbeat()
      if (strips.every((x) => x.fall > 0)) { cv.removeEventListener('pointerdown', tear); window.removeEventListener('keydown', key); setTimeout(resolve, 900) }
    }
    const key = (e: KeyboardEvent) => { if (['Space', 'Enter', 'KeyE'].includes(e.code)) { e.preventDefault(); tear() } }
    cv.addEventListener('pointerdown', tear); window.addEventListener('keydown', key)
  })
  await say('mirror.3', 2600)
  // the lamp flickers; steam clears
  for (let i = 0; i < 4; i++) { if (!settings.reduceFlicker) { dark = 0.9; sfx.switch(); await wait(90); dark = 0 } await wait(380) }
  sfx.drone(8)
  const t0 = performance.now()
  await new Promise<void>((r) => { const step = () => { steam = Math.max(0, 1 - (performance.now() - t0) / 3500); ringGlow = 1 - steam; if (steam > 0) requestAnimationFrame(step); else r() }; step() })
  sfx.heartbeat(); await wait(700); sfx.heartbeat()
  await say('mirror.4', 3400)
  await say('mirror.5', 3600)
  line.innerHTML = ''
  await wait(2200)
  root.style.transition = 'opacity 1.5s'; root.style.opacity = '0'; await wait(1500)
  cancelAnimationFrame(raf); root.remove()
  state.flags.mirror_seen = true
  input.worldBlocked = false
}

scenes.board = async () => { const { openBoard } = await import('../ui/board'); await openBoard() }
scenes.journal = async () => { const { openJournal } = await import('../ui/journal'); await openJournal('evidence') }
scenes.train = async () => {
  const { game } = await import('../game')
  const r = game.room!
  const wagon = { kind: 'train_wagon', frames: (await import('../art/props')).propSprite('train_wagon'), frame: 0, x: -400, y: 0, sortY: 0 }
  const y = Math.round(r.h / 2 - 30)
  sfx.train()
  for (let i = 0; i < 6; i++) r.props.push({ ...wagon, x: -90 - i * 84, y, sortY: y + 36 })
  const cars = r.props.slice(-6)
  const t0 = performance.now()
  await new Promise<void>((res) => { const step = () => { const k = (performance.now() - t0) / 1000; cars.forEach((c, i) => (c.x = -90 - i * 84 + k * 260)); if (k < (r.w + 600) / 260) requestAnimationFrame(step); else res() }; step() })
  r.props = r.props.filter((p) => !cars.includes(p as never))
}
scenes.to_title = async () => { await new Promise((r) => setTimeout(r, 400)); location.reload() }
