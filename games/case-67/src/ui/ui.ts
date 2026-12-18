// UI façade used by game systems. Every method is awaitable so scripts read like a screenplay.
import { characters } from '../content/characters'
import { bus } from '../core/events'
import { input } from '../core/input'
import { t } from '../i18n/i18n'
import { state } from '../narrative/state'
import { settings, textCps } from '../save/settings'
import { writeSave } from '../save/save'
import { portraitURL } from '../art/portraits'
import { sfx } from '../audio/sfx'
import { audio } from '../audio/engine'
import { h, md, uiRoot, wait } from './dom'
import { eggs } from '../content/eggs'
const eggsTotal = () => eggs.length

type ChoiceView = { text: string; kind?: string; seen: boolean }
let dlgEl: HTMLDivElement, nameEl: HTMLDivElement, lineEl: HTMLDivElement, moreEl: HTMLDivElement, portraitEl: HTMLImageElement
let fadeEl: HTMLDivElement, toastsEl: HTMLDivElement
let advance: (() => void) | null = null
let autosaveTimer: number | undefined
let dialogueDepth = 0

/** Lazily imported heavy screens (journal/board/menus) register themselves here */
export const screens = {
  openEvidence: async (_id: string) => {},
  pickEvidence: async (): Promise<string | null> => null,
  chapterComplete: async (_n: number) => {},
  credits: async () => {},
}

function onAdvanceKey() {
  if (!advance) return false
  const a = advance; advance = null; a(); return true
}

export const ui = {
  mount() {
    const root = uiRoot()
    fadeEl = h('div', { id: 'fade' })
    toastsEl = h('div', { id: 'toasts', 'aria-live': 'polite' })
    portraitEl = h('img', { class: 'portrait', alt: '' })
    nameEl = h('div', { class: 'name' })
    lineEl = h('div', { class: 'line' })
    moreEl = h('div', { class: 'more' })
    dlgEl = h('div', { id: 'dlg', role: 'dialog', 'aria-live': 'polite' }, portraitEl, h('div', { class: 'box' }, nameEl, lineEl, moreEl))
    dlgEl.addEventListener('pointerdown', (e) => { e.preventDefault(); onAdvanceKey() })
    root.append(dlgEl, toastsEl, fadeEl)
    window.addEventListener('keydown', (e) => {
      if ((e.code === 'Space' || e.code === 'Enter' || e.code === 'KeyE') && advance && !document.querySelector('.panel-bg, #board, #choices')) { e.preventDefault(); e.stopPropagation(); onAdvanceKey() }
    }, { capture: true })
    bus.on('toast', ({ text, kind }) => this.toast(text, kind))
    bus.on('egg:found', ({ id }) => { sfx.egg(); this.toast(`${t(`egg.${id}.name`)} · ${state.eggs.length}/${eggsTotal()}`, 'secret') })
  },
  dialogueOpen(on: boolean) {
    dialogueDepth = Math.max(0, dialogueDepth + (on ? 1 : -1))
    if (!dialogueDepth) dlgEl.classList.remove('on')
  },
  /** Typewriter line with voice blips. Tap once to finish the line, again to continue. */
  async say(who: string, text: string, opts: { seen?: boolean; speakerActorId?: string } = {}) {
    const ch = characters[who]
    const narrator = who === 'narr'
    if (!narrator && who !== 'hale' && characters[who]) state.seen[`met.${who}`] = true
    dlgEl.classList.toggle('note', narrator)
    portraitEl.classList.toggle('none', narrator || !ch)
    if (ch && !narrator) portraitEl.src = portraitURL(ch.portrait, who === 'daniel' ? 'dark' : 'neutral')
    nameEl.textContent = narrator ? '' : t(`char.${who}.name`)
    nameEl.className = `name ${who === 'hale' ? 'hale' : ''}`
    dlgEl.classList.add('on')
    moreEl.classList.remove('on')
    await this.typeInto(lineEl, text, opts.seen && settings.skipSeen, ch?.voice)
    moreEl.classList.add('on')
    await new Promise<void>((r) => { advance = r })
    sfx.ui()
  },
  async typeInto(el: HTMLElement, text: string, fastOk: boolean | undefined, voice?: { pitch: number; rate: number; wave: OscillatorType }) {
    const html = md(text)
    const cps = fastOk ? 400 : textCps()
    if (cps > 5000) { el.innerHTML = html; return }
    // type plain characters while preserving tags: build by revealing a growing prefix of the raw text
    const plain = text
    let shown = 0, skip = false
    advance = () => { skip = true }
    const start = performance.now()
    let lastBlip = 0
    while (shown < plain.length && !skip) {
      await wait(16)
      const target = Math.floor(((performance.now() - start) / 1000) * cps)
      if (target > shown) {
        shown = Math.min(plain.length, target)
        el.innerHTML = md(plain.slice(0, shown)) + `<span style="opacity:0">${md(plain.slice(shown))}</span>`
        if (voice && performance.now() - lastBlip > 100 / voice.rate && /[\p{L}\d]/u.test(plain[shown - 1] ?? '')) { sfx.blip(voice.pitch, voice.wave); lastBlip = performance.now() }
      }
    }
    el.innerHTML = html
    advance = null
    await wait(60)
  },
  /** Hale's inner thoughts / observations */
  async note(text: string) {
    dlgEl.classList.add('note', 'on')
    portraitEl.classList.add('none')
    nameEl.textContent = ''
    moreEl.classList.remove('on')
    await this.typeInto(lineEl, text, false)
    moreEl.classList.add('on')
    await new Promise<void>((r) => { advance = r })
    sfx.ui()
    if (!dialogueDepth) dlgEl.classList.remove('on')
  },
  async choose(options: ChoiceView[], prompt?: string): Promise<number> {
    const wrap = h('div', { id: 'choices', role: 'menu' })
    if (prompt) wrap.append(h('div', { class: 'prompt-q' }, prompt))
    dlgEl.classList.remove('on')
    input.worldBlocked = true
    let sel = 0
    let done: (i: number) => void = () => {}
    const result = new Promise<number>((r) => { done = r })
    const buttons = options.map((o, i) => h('button', { class: `${o.kind ?? ''} ${o.seen ? 'seen' : ''}`, role: 'menuitem', onclick: () => done(i), onpointerenter: () => { sel = i; mark() } }, o.text))
    const mark = () => buttons.forEach((b, i) => b.classList.toggle('sel', i === sel))
    wrap.append(...buttons)
    uiRoot().append(wrap)
    buttons.forEach((b, i) => setTimeout(() => b.classList.add('in'), 40 * i))
    mark()
    const key = (e: KeyboardEvent) => {
      if (e.code === 'ArrowDown' || e.code === 'KeyS') { sel = (sel + 1) % buttons.length; mark(); sfx.hover(); e.preventDefault() }
      else if (e.code === 'ArrowUp' || e.code === 'KeyW') { sel = (sel - 1 + buttons.length) % buttons.length; mark(); sfx.hover(); e.preventDefault() }
      else if (e.code === 'Enter' || e.code === 'Space' || e.code === 'KeyE') { e.preventDefault(); e.stopPropagation(); done(sel) }
      else if (/^Digit[1-9]$/.test(e.code)) { const i = Number(e.code.slice(5)) - 1; if (i < buttons.length) done(i) }
    }
    window.addEventListener('keydown', key, { capture: true })
    const res = await result
    window.removeEventListener('keydown', key, { capture: true })
    sfx.ui()
    wrap.remove()
    input.worldBlocked = false
    input.clear()
    return res
  },
  pickEvidence: () => screens.pickEvidence(),
  openEvidence: (id: string) => screens.openEvidence(id),
  chapterComplete: (n: number) => screens.chapterComplete(n),
  credits: () => screens.credits(),
  async fade(out: boolean, ms = 400) {
    fadeEl.style.transitionDuration = `${ms}ms`
    fadeEl.classList.toggle('on', out)
    await wait(ms + 20)
  },
  letterbox(on: boolean) { document.getElementById('app')!.classList.toggle('letterbox', true); document.getElementById('app')!.classList.toggle('on', on); document.getElementById('hud')?.classList.toggle('off', on) },
  async card(text: string) {
    const txt = h('div', { class: 'txt' })
    txt.innerHTML = md(text)
    const el = h('div', { class: 'card-screen' }, txt)
    uiRoot().append(el)
    await wait(60); txt.classList.add('in')
    await Promise.race([wait(Math.max(2200, text.length * 55)), new Promise<void>((r) => el.addEventListener('pointerdown', () => r()))])
    txt.classList.remove('in'); await wait(650); el.remove()
  },
  async chapterTitle(n: number) {
    const el = h('div', { class: 'chapter-title' }, h('div', { class: 'num' }, t('ui.chapterN', { n })), h('div', { class: 'rule' }), h('div', { class: 'name' }, t(`chapter.${n}.title`)), h('div', { class: 'rule' }))
    uiRoot().append(el)
    sfx.typeBell()
    await wait(80); el.classList.add('in')
    await wait(2600)
    el.style.transition = 'opacity 700ms'; el.style.opacity = '0'
    await wait(700); el.remove()
  },
  toast(text: string, kind: 'evidence' | 'note' | 'objective' | 'secret' = 'note') {
    const label = kind === 'evidence' ? t('ui.toast.evidence') : kind === 'objective' ? t('ui.toast.objective') : kind === 'secret' ? t('ui.toast.secret') : t('ui.toast.note')
    const body = kind === 'evidence' ? t(`ev.${text}.name`) : text
    const el = h('div', { class: `toast ${kind}` }, h('div', { class: 'stamp' }, kind === 'evidence' ? '§' : kind === 'secret' ? '✶' : '!'), h('div', {}, h('div', { class: 'k' }, label), h('div', { class: 't' }, body)))
    toastsEl.append(el)
    requestAnimationFrame(() => el.classList.add('in'))
    setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 400) }, 3400)
  },
  /** Debounced autosave; `now` forces immediate */
  autosaveSoon(now = false) {
    clearTimeout(autosaveTimer)
    const run = () => { if (state.chapter > 0) writeSave('auto') }
    if (now) run(); else autosaveTimer = window.setTimeout(run, 800)
  },
  unlockAudio() { audio.unlock() },
}
