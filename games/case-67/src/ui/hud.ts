// In-game HUD: current objective (fades after a while), menu buttons, context prompt; plus touch controls.
import { bus } from '../core/events'
import { input } from '../core/input'
import { t } from '../i18n/i18n'
import { state } from '../narrative/state'
import { settings } from '../save/settings'
import { h, ICON, uiRoot } from './dom'
import type { Focus } from '../game'

let hud: HTMLDivElement, objEl: HTMLDivElement, promptEl: HTMLDivElement, journalBtn: HTMLButtonElement, actBtn: HTMLButtonElement
let objTimer: number | undefined
export const hudActions = { journal: () => {}, board: () => {}, pause: () => {} }

export function verbLabel(f: Focus) {
  if (!f) return ''
  if (f.kind === 'npc') return t('verb.talk') + ': ' + t(`char.${f.n.place.id}.name`)
  return t(`verb.${f.h.def.verb}`)
}

export function mountHud() {
  objEl = h('div', { class: 'obj', role: 'status', onclick: () => showObjective() }, h('div', { class: 'label' }, t('ui.objective')), h('div', { class: 'txt' }))
  journalBtn = h('button', { class: 'icon-btn', 'aria-label': t('ui.journal'), title: `${t('ui.journal')} (J)`, html: ICON.journal, onclick: () => hudActions.journal() })
  const boardBtn = h('button', { class: 'icon-btn', 'aria-label': t('ui.board'), title: `${t('ui.board')} (B)`, html: ICON.board, onclick: () => hudActions.board() })
  const pauseBtn = h('button', { class: 'icon-btn', 'aria-label': t('ui.pause'), title: `${t('ui.pause')} (Esc)`, html: ICON.pause, onclick: () => hudActions.pause() })
  promptEl = h('div', { class: 'prompt' })
  hud = h('div', { id: 'hud', class: 'off' }, h('div', { class: 'top' }, objEl, h('div', { class: 'btns' }, journalBtn, boardBtn, pauseBtn)), promptEl)
  uiRoot().append(hud)
  bus.on('objective:changed', () => showObjective(true))
  bus.on('evidence:added', () => markJournal())
  bus.on('evidence:updated', () => markJournal())
  mountTouch()
}
function markJournal() {
  const fresh = Object.values(state.evidence).some((e) => e.fresh)
  journalBtn.querySelector('.dot')?.remove()
  if (fresh) journalBtn.append(h('span', { class: 'dot' }))
}
export function showObjective(flash = false) {
  const txt = objEl.querySelector('.txt')!
  txt.textContent = state.objective ? t(`obj.${state.objective}`) : ''
  objEl.classList.toggle('hidden', !state.objective)
  objEl.classList.remove('faded')
  if (flash) { objEl.classList.remove('flash'); void objEl.offsetWidth; objEl.classList.add('flash') }
  clearTimeout(objTimer)
  objTimer = window.setTimeout(() => objEl.classList.add('faded'), 7000)
}
export function setHudVisible(on: boolean) { hud.classList.toggle('off', !on); markJournal() }
export function updatePrompt(f: Focus, busy: boolean) {
  const on = !!f && !busy
  promptEl.classList.toggle('on', on)
  actBtn.classList.toggle('on', on)
  if (on) {
    const label = verbLabel(f)
    if (promptEl.dataset.l !== label) {
      promptEl.dataset.l = label
      promptEl.innerHTML = ''
      promptEl.append(h('kbd', {}, 'E'), label)
      actBtn.textContent = label.split(':')[0]
    }
  }
}

function mountTouch() {
  const stick = h('div', { class: 'stick' }, h('i'))
  const knob = stick.firstChild as HTMLElement
  const zone = h('div', { class: 'zone' })
  actBtn = h('button', { class: 'act', 'aria-label': t('verb.examine') })
  actBtn.addEventListener('pointerdown', (e) => { e.preventDefault(); input.press('interact') })
  const rot = h('div', { class: 'rotate allow' }, h('div', { style: { fontSize: '40px' } }, '⟳'), h('div', {}, t('ui.rotate')))
  const wrap = h('div', { id: 'touch' }, zone, stick, actBtn)
  uiRoot().append(wrap, rot)
  let id: number | null = null, cx = 0, cy = 0
  const R = () => 50 * settings.touchScale
  zone.addEventListener('pointerdown', (e) => {
    id = e.pointerId; cx = e.clientX; cy = e.clientY
    zone.setPointerCapture(e.pointerId)
    stick.style.left = `${cx}px`; stick.style.top = `${cy}px`; stick.classList.add('on')
    knob.style.transform = ''
  })
  zone.addEventListener('pointermove', (e) => {
    if (e.pointerId !== id) return
    let dx = e.clientX - cx, dy = e.clientY - cy
    const d = Math.hypot(dx, dy), r = R()
    if (d > r) { dx = (dx / d) * r; dy = (dy / d) * r }
    knob.style.transform = `translate(${dx}px, ${dy}px)`
    const k = Math.min(1, d / r)
    input.stick.x = d > 6 ? (dx / r) : 0
    input.stick.y = d > 6 ? (dy / r) : 0
    input.hold('run', k > 0.92)
  })
  const end = (e: PointerEvent) => { if (e.pointerId !== id) return; id = null; stick.classList.remove('on'); input.stick.x = input.stick.y = 0; input.hold('run', false) }
  zone.addEventListener('pointerup', end); zone.addEventListener('pointercancel', end)
  const apply = () => { wrap.classList.toggle('left-hand', settings.touchHand === 'left'); wrap.style.setProperty('--ts', String(settings.touchScale)) }
  apply(); bus.on('settings:changed', apply)
}
