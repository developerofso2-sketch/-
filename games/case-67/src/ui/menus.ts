// Title screen, save slots, settings, pause, chapter summary and credits.
import { chapters, deductions, evidence } from '../content/registry'
import { input } from '../core/input'
import { getLang, setLang, t, detectLang } from '../i18n/i18n'
import { state } from '../narrative/state'
import { settings, saveSettings, defaults, type Settings } from '../save/settings'
import { deleteSave, readMeta, SLOTS, writeSave, type Slot } from '../save/save'
import { audio } from '../audio/engine'
import { sfx } from '../audio/sfx'
import { h, md, uiRoot, wait } from './dom'
import { panel } from './journal'
import { screens } from './ui'

const fmtTime = (s: number) => { const m = Math.floor(s / 60); return m >= 60 ? `${Math.floor(m / 60)} ${t('ui.h')} ${m % 60} ${t('ui.min')}` : `${m} ${t('ui.min')}` }
const fmtDate = (ms: number) => new Date(ms).toLocaleString(getLang() === 'ru' ? 'ru-RU' : 'en-GB', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' })

export function applySettingsToDom() {
  const root = document.documentElement
  root.dataset.size = settings.textSize
  document.getElementById('app')!.classList.toggle('no-grain', !settings.grain || settings.reduceMotion)
  document.getElementById('app')!.classList.toggle('reduce-motion', settings.reduceMotion)
  setLang(settings.lang === 'auto' ? detectLang() : settings.lang)
  audio.applyVolumes()
}

export interface TitleActions { continue: () => void; newGame: (slot: Slot) => void; load: (slot: Slot) => void; credits: () => void }
export function showTitle(actions: TitleActions): () => void {
  const hasAny = SLOTS.some((s) => { const m = readMeta(s); return m && !m.corrupted })
  const nav = h('nav', { 'aria-label': t('ui.mainMenu') })
  const add = (label: string, fn: () => void, disabled = false) => { const b = h('button', { onclick: () => { sfx.ui(); fn() }, onpointerenter: () => sfx.hover() }, label); if (disabled) b.setAttribute('disabled', ''); nav.append(b); return b }
  add(t('menu.continue'), actions.continue, !hasAny)
  add(t('menu.new'), () => slotPicker('new', actions))
  add(t('menu.load'), () => slotPicker('load', actions), !hasAny)
  add(t('menu.settings'), () => void openSettings())
  add(t('menu.credits'), actions.credits)
  const el = h('div', { id: 'title' }, h('div', {}, h('div', { class: 'brand' }, h('div', { class: 'case' }, t('menu.caseLine')), h('h1', {}, t('menu.title')), h('div', { class: 'sub' }, t('menu.subtitle'))), nav), h('div', { class: 'foot' }, t('menu.foot')))
  uiRoot().append(el)
  ;(nav.querySelector('button:not([disabled])') as HTMLElement)?.focus()
  // keyboard navigation
  const key = (e: KeyboardEvent) => {
    if (document.querySelector('.panel-bg')) return
    const btns = [...nav.querySelectorAll<HTMLButtonElement>('button:not([disabled])')]
    const i = btns.indexOf(document.activeElement as HTMLButtonElement)
    if (e.code === 'ArrowDown' || e.code === 'KeyS') { btns[(i + 1) % btns.length].focus(); sfx.hover(); e.preventDefault() }
    if (e.code === 'ArrowUp' || e.code === 'KeyW') { btns[(i - 1 + btns.length) % btns.length].focus(); sfx.hover(); e.preventDefault() }
  }
  window.addEventListener('keydown', key)
  // ↑↑↓↓←→←→BA — "NOT THAT HALE" stamp (easter egg `konami`, credited to the next new game)
  const code = ['ArrowUp', 'ArrowUp', 'ArrowDown', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'ArrowLeft', 'ArrowRight', 'KeyB', 'KeyA']
  let pos = 0
  const konami = (e: KeyboardEvent) => {
    pos = e.code === code[pos] ? pos + 1 : e.code === code[0] ? 1 : 0
    if (pos < code.length) return
    pos = 0
    sfx.egg(); sfx.click()
    try { localStorage.setItem('case67.konami', '1') } catch { /* private mode */ }
    const stamp = h('div', { style: { position: 'absolute', left: '8vw', top: '26vh', border: '4px solid rgba(168,50,43,0.9)', color: 'rgba(168,50,43,0.95)', font: '700 28px/1 var(--f-mono)', padding: '8px 14px', transform: 'rotate(-12deg) scale(1.6)', opacity: '0', transition: 'all 260ms cubic-bezier(0.2,0.9,0.3,1.2)', letterSpacing: '0.12em', pointerEvents: 'none' } }, t('ui.konami'))
    el.append(stamp)
    requestAnimationFrame(() => { stamp.style.opacity = '1'; stamp.style.transform = 'rotate(-12deg) scale(1)' })
  }
  window.addEventListener('keydown', konami)
  return () => { window.removeEventListener('keydown', key); window.removeEventListener('keydown', konami); el.style.transition = 'opacity 500ms'; el.style.opacity = '0'; setTimeout(() => el.remove(), 500) }
}

function slotPicker(mode: 'new' | 'load' | 'save', actions?: TitleActions) {
  const p = panel(mode === 'save' ? t('menu.save') : mode === 'new' ? t('menu.chooseSlot') : t('menu.load'), { small: true })
  const draw = () => {
    p.body.innerHTML = ''
    for (const s of SLOTS) {
      if (mode !== 'load' && s === 'auto') continue
      const m = readMeta(s)
      if (mode === 'load' && !m) continue
      const d = !m ? h('div', { class: 'd' }, t('menu.empty')) : m.corrupted ? h('div', { class: 'd', style: { color: '#e7a99a' } }, t('menu.corrupted')) : h('div', { class: 'd' }, `${t('ui.chapterN', { n: m.chapter })} — ${t(`chapter.${m.chapter}.title`)}`, h('div', { class: 'w' }, `${t(`room.${m.room}.name`)} · ${fmtTime(m.playtime)} · ${fmtDate(m.savedAt)}${m.fromBackup ? ' · ' + t('menu.backup') : ''}`))
      const btn = h('button', { class: 'slot', onclick: async () => {
        if (mode === 'load') { if (m && !m.corrupted) { p.close(); actions?.load(s) } return }
        if (mode === 'new') {
          if (m && !(await confirmBox(t('menu.overwrite')))) return
          p.close(); actions?.newGame(s); return
        }
        if (m && !(await confirmBox(t('menu.overwrite')))) return
        if (writeSave(s)) { sfx.typeBell(); draw() }
      } }, h('div', {}, h('div', { class: 'n' }, s === 'auto' ? t('menu.autosave') : t('menu.slot', { n: s.slice(1) })), d), m && s !== 'auto' && mode !== 'new' ? h('span', { class: 'btn danger', role: 'button', onclick: async (e: Event) => { e.stopPropagation(); if (await confirmBox(t('menu.deleteQ'))) { deleteSave(s); draw() } } }, t('menu.delete')) : h('span'))
      p.body.append(btn)
    }
  }
  draw()
}
export function confirmBox(text: string): Promise<boolean> {
  return new Promise((resolve) => {
    let v = false
    const p = panel(t('menu.confirm'), { small: true, onClose: () => resolve(v) })
    p.body.append(h('p', { style: { marginTop: 0 } }, text), h('div', { style: { display: 'flex', gap: '10px', justifyContent: 'flex-end' } }, h('button', { class: 'btn', onclick: () => p.close() }, t('menu.no')), h('button', { class: 'btn primary', onclick: () => { v = true; p.close() } }, t('menu.yes'))))
  })
}

export async function openSettings() {
  const p = panel(t('menu.settings'))
  const seg = <K extends keyof Settings>(k: K, opts: [Settings[K], string][]) => {
    const s = h('div', { class: 'seg' })
    const draw = () => { s.innerHTML = ''; for (const [v, label] of opts) s.append(h('button', { class: settings[k] === v ? 'on' : '', 'aria-pressed': String(settings[k] === v), onclick: () => { settings[k] = v; saveSettings(); applySettingsToDom(); sfx.ui(); draw(); if (k === 'lang') { p.close(); void openSettings() } } }, label)) }
    draw(); return s
  }
  const range = (k: 'master' | 'music' | 'ambience' | 'sfx' | 'touchScale', min = 0, max = 1) => {
    const r = h('input', { type: 'range', min: String(min), max: String(max), step: '0.05', value: String(settings[k]), 'aria-label': t(`set.${k}`) }) as HTMLInputElement
    r.oninput = () => { settings[k] = Number(r.value); saveSettings(); audio.applyVolumes() }
    r.onchange = () => sfx.ui()
    return r
  }
  const toggle = (k: 'muteMusic' | 'muteAmbience' | 'muteSfx' | 'reduceFlicker' | 'reduceMotion' | 'grain' | 'skipSeen' | 'runToggle') => {
    const b = h('button', { class: `toggle ${settings[k] ? 'on' : ''}`, role: 'switch', 'aria-checked': String(settings[k]), 'aria-label': t(`set.${k}`) })
    b.onclick = () => { settings[k] = !settings[k]; saveSettings(); applySettingsToDom(); b.classList.toggle('on', settings[k]); b.setAttribute('aria-checked', String(settings[k])); sfx.ui() }
    return b
  }
  const row = (k: string, ctrl: HTMLElement, small?: string) => h('div', { class: 'row' }, h('div', { class: 'k' }, t(`set.${k}`), small ? h('small', {}, small) : null), ctrl)
  const head = (k: string) => h('div', { class: 'label', style: { margin: '18px 0 2px' } }, t(`set.h.${k}`))
  p.body.append(
    head('lang'), row('lang', seg('lang', [['auto', t('set.auto')], ['ru', 'Русский'], ['en', 'English']])),
    head('audio'), row('master', range('master')), row('music', range('music')), row('muteMusic', toggle('muteMusic')), row('ambience', range('ambience')), row('muteAmbience', toggle('muteAmbience')), row('sfx', range('sfx')), row('muteSfx', toggle('muteSfx')),
    head('text'), row('textSpeed', seg('textSpeed', [['slow', t('set.slow')], ['normal', t('set.normal')], ['fast', t('set.fast')], ['instant', t('set.instant')]])), row('textSize', seg('textSize', [['small', 'A−'], ['medium', 'A'], ['large', 'A+']])), row('skipSeen', toggle('skipSeen'), t('set.skipSeenHint')),
    head('comfort'), row('hints', seg('hints', [['off', t('set.off')], ['subtle', t('set.subtle')], ['clear', t('set.clear')]]), t('set.hintsHint')), row('reduceFlicker', toggle('reduceFlicker')), row('reduceMotion', toggle('reduceMotion')), row('grain', toggle('grain')),
    head('controls'), row('runToggle', toggle('runToggle'), t('set.runHint')), row('touchHand', seg('touchHand', [['right', t('set.right')], ['left', t('set.left')]])), row('touchScale', range('touchScale', 0.75, 1.4)),
    h('div', { class: 'row' }, h('div', { class: 'k' }, t('set.keys'), h('small', {}, t('set.keysList')))),
    h('div', { style: { marginTop: '16px' } }, h('button', { class: 'btn', onclick: () => { Object.assign(settings, defaults); saveSettings(); applySettingsToDom(); p.close(); void openSettings() } }, t('set.reset'))),
  )
  await p.done
}

export async function openPause(actions: { resume: () => void; title: () => void; journal: () => void; board: () => void }) {
  let next: (() => void) | null = null
  const p = panel(t('ui.pause'), { small: true, onClose: () => (next ?? actions.resume)() })
  const b = (label: string, fn: () => void, cls = 'btn') => h('button', { class: cls, style: { width: '100%' }, onclick: () => { next = fn; p.close() } }, label)
  p.body.append(h('div', { class: 'menu-list' },
    b(t('menu.resume'), actions.resume, 'btn primary'),
    b(t('ui.journal'), actions.journal),
    b(t('ui.board'), actions.board),
    h('button', { class: 'btn', style: { width: '100%' }, onclick: () => slotPicker('save') }, t('menu.save')),
    h('button', { class: 'btn', style: { width: '100%' }, onclick: () => void openSettings() }, t('menu.settings')),
    b(t('menu.toTitle'), () => { writeSave('auto'); actions.title() }, 'btn danger'),
  ), h('p', { class: 'label', style: { marginTop: '14px' } }, t('menu.autosaveNote')))
  await p.done
}

screens.chapterComplete = async (n: number) => {
  sfx.typeBell()
  const evCount = Object.values(evidence).filter((e) => e.chapter === n).length
  const got = Object.keys(state.evidence).filter((id) => evidence[id]?.chapter === n).length
  const dTotal = Object.values(deductions).filter((d) => d.chapter === n && !d.wrong).length
  const dGot = state.board.deductions.filter((d) => deductions[d]?.chapter === n).length
  const sheet = h('div', { class: 'sheet' },
    h('div', { class: 'label', style: { color: '#7a1d1d' } }, t('ui.chapterN', { n })),
    h('h3', {}, t(`chapter.${n}.title`)),
    h('div', { html: md(t(`chapter.${n}.done`)) }),
    h('div', { class: 'stats' }, h('div', {}, h('b', {}, `${got}/${evCount}`), t('ui.stat.evidence')), h('div', {}, h('b', {}, `${dGot}/${dTotal}`), t('ui.stat.conclusions')), h('div', {}, h('b', {}, String(state.eggs.length)), t('ui.stat.secrets'))),
    h('div', { class: 'stamp2' }, t('ui.chapterClosed')),
    h('div', { style: { marginTop: '18px', display: 'flex', justifyContent: 'flex-end' } }, h('button', { class: 'btn primary', style: { background: '#24201a', color: '#e8dcc0' } }, chapters[n + 1] ? t('ui.nextChapter') : t('ui.continue'))))
  const el = h('div', { class: 'chapter-done' }, sheet)
  uiRoot().append(el)
  input.worldBlocked = true
  writeSave('auto')
  await new Promise<void>((r) => { (sheet.querySelector('button') as HTMLButtonElement).onclick = () => r(); (sheet.querySelector('button') as HTMLButtonElement).focus() })
  sfx.ui()
  el.style.transition = 'opacity 500ms'; el.style.opacity = '0'; await wait(500); el.remove()
  input.worldBlocked = false
}

screens.credits = async () => {
  const roll = h('div', { class: 'roll' })
  roll.innerHTML = t('credits.html')
  const el = h('div', { id: 'credits' }, roll, h('button', { class: 'skip', style: { position: 'absolute', right: '18px', bottom: '16px', color: '#77705f', font: '500 12px/1 var(--f-label)', letterSpacing: '0.16em', textTransform: 'uppercase', padding: '12px' } }, t('ui.skip')))
  uiRoot().append(el)
  input.worldBlocked = true
  const H = () => roll.offsetHeight + window.innerHeight
  const dur = 70_000
  const start = performance.now()
  await new Promise<void>((resolve) => {
    let done = false
    const finish = () => { if (done) return; done = true; window.removeEventListener('keydown', key); resolve() }
    const key = (e: KeyboardEvent) => { if (e.code === 'Escape' || e.code === 'Enter' || e.code === 'Space') finish() }
    window.addEventListener('keydown', key)
    ;(el.querySelector('.skip') as HTMLElement).onclick = finish
    const step = () => {
      if (done) return
      const k = Math.min(1, (performance.now() - start) / dur)
      roll.style.transform = `translate(-50%, ${-k * H()}px)`
      if (k >= 1) finish(); else requestAnimationFrame(step)
    }
    requestAnimationFrame(step)
  })
  el.style.transition = 'opacity 1s'; el.style.opacity = '0'; await wait(1000); el.remove()
  input.worldBlocked = false
}
export { slotPicker }
