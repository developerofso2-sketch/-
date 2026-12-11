// Journal (case objectives, evidence, people, places) and the evidence viewers.
import { characterDefs, chapters, evidence, rooms } from '../content/registry'
import { eggs } from '../content/eggs'
import { characters } from '../content/characters'
import type { EvCategory, EvidenceDef } from '../content/types'
import { input } from '../core/input'
import { t, tOpt } from '../i18n/i18n'
import { apply, check, state } from '../narrative/state'
import { compare, markStudied, owned, pin } from '../investigation/investigation'
import { paintEvidence } from '../art/evidenceArt'
import { portraitURL } from '../art/portraits'
import { sfx } from '../audio/sfx'
import { audio } from '../audio/engine'
import { h, ICON, md, uiRoot, wait } from './dom'
import { screens } from './ui'

const CATS: EvCategory[] = ['physical', 'document', 'photo', 'audio', 'testimony', 'personal', 'archive', 'secret', 'contradiction', 'insight']
const CAT_ICON: Record<EvCategory, string> = { physical: '◆', document: '≡', photo: '▣', audio: '◉', testimony: '❝', personal: '✦', archive: '▤', secret: '✶', contradiction: '≠', insight: '!' }

export function panel(title: string, opts: { small?: boolean; onClose?: () => void } = {}) {
  const close = h('button', { class: 'icon-btn', 'aria-label': t('ui.close'), html: ICON.close })
  const body = h('div', { class: 'body' })
  const p = h('div', { class: `panel ${opts.small ? 'small' : ''}`, role: 'dialog', 'aria-modal': 'true' }, h('header', {}, h('h2', {}, title), close), body)
  const bg = h('div', { class: 'panel-bg' }, p)
  uiRoot().append(bg)
  input.worldBlocked = true
  requestAnimationFrame(() => bg.classList.add('in'))
  let closed = false
  let resolveClosed: () => void = () => {}
  const done = new Promise<void>((r) => { resolveClosed = r })
  const doClose = () => {
    if (closed) return
    closed = true
    sfx.uiBack()
    bg.classList.remove('in')
    window.removeEventListener('keydown', key, { capture: true })
    setTimeout(() => { bg.remove(); if (!document.querySelector('.panel-bg, #board')) { input.worldBlocked = false; input.clear() } resolveClosed() }, 260)
    opts.onClose?.()
  }
  const key = (e: KeyboardEvent) => { if (e.code === 'Escape' || e.code === 'Backspace') { if (bg === [...document.querySelectorAll('.panel-bg')].pop()) { e.preventDefault(); e.stopPropagation(); doClose() } } }
  window.addEventListener('keydown', key, { capture: true })
  close.onclick = doClose
  bg.addEventListener('pointerdown', (e) => { if (e.target === bg) doClose() })
  return { bg, panel: p, body, close: doClose, done, header: p.querySelector('header')! }
}

// ---------------- evidence viewer ----------------
function metaLine(d: EvidenceDef) {
  return h('div', { class: 'meta' },
    h('span', {}, `${CAT_ICON[d.category]} ${t(`cat.${d.category}`)}`),
    tOpt(`ev.${d.id}.time`) ? h('span', {}, t(`ev.${d.id}.time`)) : null,
    h('span', {}, `${t('ui.source')}: ${t(`room.${d.source}.name`)}`))
}

function documentView(d: EvidenceDef, kind: 'doc' | 'note' | 'news') {
  const pages = d.pages ?? 1
  let page = 1
  const sheet = h('div', { class: `sheet ${kind === 'note' ? 'note' : kind === 'news' ? 'news' : ''}` })
  const pager = h('div', { class: 'pager' })
  const render = () => {
    sheet.innerHTML = ''
    if (kind === 'news') sheet.append(h('div', { class: 'mast' }, t('ui.ledger')), h('div', { class: 'date' }, tOpt(`ev.${d.id}.time`) ?? ''), h('h4', { html: md(t(`ev.${d.id}.headline`)) }))
    if (kind === 'doc' && tOpt(`ev.${d.id}.stamp`)) sheet.append(h('div', { class: 'stampmark' }, t(`ev.${d.id}.stamp`)))
    const body = h('div', { html: md(t(`ev.${d.id}.p${page}`)) })
    sheet.append(body)
    if (pages > 1) sheet.append(h('div', { class: 'pageno' }, `${page}/${pages}`))
    pager.innerHTML = ''
    if (pages > 1) {
      const prev = h('button', { class: 'icon-btn', 'aria-label': t('ui.prev'), html: ICON.left, onclick: () => go(-1) }) as HTMLButtonElement
      const next = h('button', { class: 'icon-btn', 'aria-label': t('ui.next'), html: ICON.right, onclick: () => go(1) }) as HTMLButtonElement
      prev.disabled = page === 1; next.disabled = page === pages
      pager.append(prev, h('span', {}, t('ui.pageOf', { a: page, b: pages })), next)
    }
    if (page === pages) markStudied(d.id)
  }
  const go = (k: number) => {
    const np = Math.min(pages, Math.max(1, page + k))
    if (np === page) return
    sfx.page()
    sheet.classList.add('flip-out')
    setTimeout(() => { page = np; sheet.classList.remove('flip-out'); render(); sheet.classList.add('flip-in'); setTimeout(() => sheet.classList.remove('flip-in'), 320) }, 250)
  }
  render()
  const wrap = h('div', {}, sheet, pager)
  wrap.tabIndex = 0
  wrap.addEventListener('keydown', (e) => { if (e.code === 'ArrowRight') go(1); if (e.code === 'ArrowLeft') go(-1) })
  return wrap
}

function photoView(d: EvidenceDef) {
  const art = paintEvidence(d.art ?? 'street_rain', true)
  const frame = h('div', { class: 'frame' })
  frame.append(art)
  const notes = h('div', { class: 'photo-notes' })
  const ph = h('div', { class: 'photo' }, frame, h('div', { class: 'cap' }, tOpt(`ev.${d.id}.caption`) ?? ''))
  let z = 1, ox = 0, oy = 0
  const fit = () => {
    const W = frame.clientWidth || 520, s = W / 160
    art.style.width = `${160 * s}px`; art.style.height = `${120 * s}px`
    art.style.transform = `translate(${ox}px, ${oy}px) scale(${z})`
    frame.querySelectorAll<HTMLElement>('.found').forEach((el) => {
      const hs = d.hotspots!.find((x) => x.id === el.dataset.id)!
      el.style.left = `${(hs.x - hs.r) * s * z + ox}px`; el.style.top = `${(hs.y - hs.r) * s * z + oy}px`; el.style.width = el.style.height = `${hs.r * 2 * s * z}px`
    })
  }
  const clampPan = () => { const W = frame.clientWidth, H = frame.clientHeight; ox = Math.min(0, Math.max(W - W * z, ox)); oy = Math.min(0, Math.max(H - H * z, oy)) }
  const showFound = (id: string, announce: boolean) => {
    if (frame.querySelector(`[data-id="${id}"]`)) return
    frame.append(h('div', { class: 'found', 'data-id': id }))
    notes.append(h('div', { html: md(t(`ev.${d.id}.h.${id}`)) }))
    if (announce) sfx.note()
    fit()
  }
  for (const hs of d.hotspots ?? []) if (state.seen[`hs.${d.id}.${hs.id}`]) showFound(hs.id, false)
  // tap to inspect; drag to pan when zoomed; wheel/pinch/double-tap zoom
  let down: { x: number; y: number; ox: number; oy: number; moved: boolean } | null = null
  const pts = new Map<number, { x: number; y: number }>()
  let pinch0 = 0, z0 = 1
  frame.addEventListener('pointerdown', (e) => { frame.setPointerCapture(e.pointerId); pts.set(e.pointerId, { x: e.clientX, y: e.clientY }); down = { x: e.clientX, y: e.clientY, ox, oy, moved: false }; if (pts.size === 2) { const [a, b] = [...pts.values()]; pinch0 = Math.hypot(a.x - b.x, a.y - b.y); z0 = z } })
  frame.addEventListener('pointermove', (e) => {
    if (!pts.has(e.pointerId)) return
    pts.set(e.pointerId, { x: e.clientX, y: e.clientY })
    if (pts.size === 2) { const [a, b] = [...pts.values()]; z = Math.min(3, Math.max(1, (z0 * Math.hypot(a.x - b.x, a.y - b.y)) / pinch0)); clampPan(); fit(); if (down) down.moved = true; return }
    if (!down) return
    const dx = e.clientX - down.x, dy = e.clientY - down.y
    if (Math.hypot(dx, dy) > 6) down.moved = true
    if (z > 1 && down.moved) { ox = down.ox + dx; oy = down.oy + dy; clampPan(); fit() }
  })
  frame.addEventListener('pointerup', (e) => {
    pts.delete(e.pointerId)
    if (!down || down.moved) { down = null; return }
    const r = frame.getBoundingClientRect(), s = r.width / 160
    const px = (e.clientX - r.left - ox) / (s * z), py = (e.clientY - r.top - oy) / (s * z)
    down = null
    const hit = (d.hotspots ?? []).find((hs) => Math.hypot(hs.x - px, hs.y - py) <= hs.r + 3)
    if (hit) {
      const k = `hs.${d.id}.${hit.id}`
      if (!state.seen[k]) { state.seen[k] = true; apply(hit.effects); showFound(hit.id, true) }
    } else if (z === 1) { z = 2; ox = -(px * s) ; oy = -(py * s); clampPan(); fit() }
    else { z = 1; ox = oy = 0; fit() }
    if ((d.hotspots ?? []).every((hs) => state.seen[`hs.${d.id}.${hs.id}`])) markStudied(d.id)
  })
  frame.addEventListener('wheel', (e) => { e.preventDefault(); z = Math.min(3, Math.max(1, z - Math.sign(e.deltaY) * 0.25)); clampPan(); fit() }, { passive: false })
  requestAnimationFrame(fit)
  window.addEventListener('resize', fit)
  if (!d.hotspots?.length) markStudied(d.id)
  return h('div', {}, ph, h('div', { class: 'label', style: { marginTop: '10px', textAlign: 'center' } }, t('ui.photoHint')), notes)
}

function audioView(d: EvidenceDef) {
  const lines = h('div', { class: 'lines', 'aria-live': 'polite' })
  const bar = h('i')
  const btn = h('button', { class: 'icon-btn', 'aria-label': t('ui.play'), html: ICON.play })
  const wrap = h('div', { class: 'tape' }, h('div', { class: 'deck' }, h('div', { class: 'reel' }), h('div', {}, h('div', { class: 'label' }, t(`ev.${d.id}.name`)), h('div', { class: 'bar', style: { marginTop: '10px' } }, bar)), h('div', { style: { display: 'flex', gap: '8px', alignItems: 'center' } }, h('div', { class: 'reel' }), btn)), lines)
  let playing = false
  const tr = d.transcript ?? []
  const play = async () => {
    if (playing) return
    playing = true; wrap.classList.add('playing'); lines.innerHTML = ''
    audio.unlock(); sfx.cassette(); sfx.tapeHiss(tr.length * 2.6 + 1)
    for (let i = 0; i < tr.length; i++) {
      if (!wrap.isConnected) return
      const who = tr[i]
      const text = t(`ev.${d.id}.l${i + 1}`)
      lines.append(h('p', { html: `<b>${who === '—' ? '' : t(`char.${who}.name`) + ':'}</b> ${md(text)}` }))
      lines.scrollTop = lines.scrollHeight
      bar.style.width = `${((i + 1) / tr.length) * 100}%`
      const ch = characters[who]
      const n = Math.min(24, text.length / 3)
      for (let k = 0; k < n && wrap.isConnected; k++) { if (ch) sfx.blip(ch.voice.pitch * 0.9, ch.voice.wave); await wait(55) }
      await wait(Math.max(900, text.length * 30))
    }
    sfx.click(); wrap.classList.remove('playing'); playing = false
    markStudied(d.id)
  }
  btn.onclick = play
  for (let i = 0; i < tr.length && state.evidence[d.id]?.studied; i++) lines.append(h('p', { html: `<b>${tr[i] === '—' ? '' : t(`char.${tr[i]}.name`) + ':'}</b> ${md(t(`ev.${d.id}.l${i + 1}`))}` }))
  return wrap
}

function testimonyView(d: EvidenceDef) {
  const who = d.characters[0]
  const ch = characters[who]
  markStudied(d.id)
  return h('div', { class: 'index-card' }, h('div', { class: 'who' }, ch ? h('img', { src: portraitURL(ch.portrait), alt: '' }) : null, ch ? t(`char.${who}.name`) : ''), h('div', { html: md(t(`ev.${d.id}.quote`)) }))
}
function objectView(d: EvidenceDef) {
  const cv = paintEvidence(d.art ?? '', false)
  markStudied(d.id)
  return h('div', { class: 'object-view' }, cv)
}

export async function openEvidence(id: string) {
  const d = evidence[id]
  if (!d) return
  const p = panel(t(`ev.${id}.name`))
  sfx.paper()
  const e = state.evidence[id]
  if (e) e.fresh = false
  const stage = h('div', { class: 'stage' })
  switch (d.view) {
    case 'document': stage.append(documentView(d, 'doc')); break
    case 'note': stage.append(documentView(d, 'note')); break
    case 'newspaper': stage.append(documentView(d, 'news')); break
    case 'photo': stage.append(photoView(d)); break
    case 'audio': stage.append(audioView(d)); break
    case 'testimony': stage.append(testimonyView(d)); break
    default: stage.append(objectView(d))
  }
  const info = h('div', { style: { display: 'grid', gap: '8px' } }, metaLine(d), h('p', { class: 'desc', html: md(t(`ev.${id}.desc`)) }))
  if (d.reinterpretedBy && check(d.reinterpretedBy)) info.append(h('div', { class: 're', html: md(t(`ev.${id}.re`)) }))
  const links = h('div', { class: 'links' }, ...d.characters.filter((c) => characterDefs[c] || characters[c]).map((c) => h('span', {}, t(`char.${c}.name`))), ...d.locations.map((l) => h('span', {}, t(`room.${l}.name`))))
  const pinBtn = h('button', { class: 'btn', onclick: () => { pin(id, 60 + (Object.values(state.evidence).filter((x) => x.pinned).length % 6) * 170, 60 + Math.floor(Object.values(state.evidence).filter((x) => x.pinned).length / 6) * 190); pinBtn.textContent = t('ui.pinned'); pinBtn.setAttribute('disabled', '') } }, e?.pinned ? t('ui.pinned') : t('ui.pin'))
  if (e?.pinned) pinBtn.setAttribute('disabled', '')
  const cmpBtn = h('button', { class: 'btn', onclick: async () => {
    const other = await pickEvidence(t('ui.compareWith'), id)
    if (!other) return
    const key = compare(id, other)
    const res = h('div', { class: 're', html: md(key ? t(`cmp.${key}`) : t('ui.noRelation')) })
    info.append(res)
    if (key) sfx.deduction(); else sfx.note()
  } }, t('ui.compare'))
  p.body.append(h('div', { class: 'viewer' }, info, stage, h('div', { style: { display: 'grid', gap: '10px' } }, links, h('div', { class: 'actions' }, pinBtn, cmpBtn))))
  if (!e) { pinBtn.remove(); cmpBtn.remove() }
  await p.done
}

/** Modal list to choose one piece of evidence */
export function pickEvidence(title = t('ui.chooseEvidence'), exclude?: string): Promise<string | null> {
  return new Promise((resolve) => {
    let chosen: string | null = null
    const p = panel(title, { small: true, onClose: () => resolve(chosen) })
    const list = h('div', { class: 'jlist' })
    for (const id of owned()) {
      if (id === exclude) continue
      const d = evidence[id]
      list.append(h('button', { class: 'jitem', onclick: () => { chosen = id; p.close() } }, h('span', { class: 'ic' }, CAT_ICON[d.category]), h('span', {}, t(`ev.${id}.name`)), h('span', { class: 'st' }, t(`cat.${d.category}`))))
    }
    if (!list.childElementCount) list.append(h('div', { class: 'empty' }, t('ui.noEvidence')))
    p.body.append(list)
    ;(list.querySelector('button') as HTMLElement | null)?.focus()
  })
}

// ---------------- journal ----------------
export async function openJournal(tab: 'case' | 'evidence' | 'people' | 'places' = 'case') {
  const p = panel(t('ui.journal'))
  const tabs = h('div', { class: 'tabs', role: 'tablist' })
  const content = h('div', { style: { height: '100%' } })
  const names = ['case', 'evidence', 'people', 'places'] as const
  const show = (name: (typeof names)[number]) => {
    tabs.querySelectorAll('button').forEach((b) => b.classList.toggle('on', b.dataset.t === name))
    content.innerHTML = ''
    if (name === 'case') content.append(caseTab())
    else if (name === 'evidence') content.append(evidenceTab())
    else if (name === 'people') content.append(peopleTab())
    else content.append(placesTab())
  }
  for (const n of names) tabs.append(h('button', { role: 'tab', 'data-t': n, onclick: () => { sfx.ui(); show(n) } }, t(`ui.tab.${n}`)))
  p.panel.insertBefore(tabs, p.body)
  p.panel.style.gridTemplateRows = 'auto auto 1fr'
  p.body.append(content)
  show(tab)
  await p.done
}

function caseTab() {
  const box = h('div', {})
  for (let n = state.chapter; n >= 1; n--) {
    const ch = chapters[n]
    if (!ch) continue
    box.append(h('div', { class: 'label', style: { margin: '6px 0 8px' } }, `${t('ui.chapterN', { n })} — ${t(`chapter.${n}.title`)}`))
    const ul = h('ul', { class: 'obj-list', style: { padding: 0, margin: '0 0 18px' } })
    for (const o of ch.objectives) {
      const done = check(o.doneWhen)
      const cur = state.objective === o.id
      if (!done && !cur) continue
      ul.append(h('li', { class: done ? 'done' : 'cur' }, t(`obj.${o.id}`)))
    }
    if (!ul.childElementCount) ul.append(h('li', {}, '…'))
    box.append(ul)
    if (n === state.chapter && tOpt(`chapter.${n}.summary`)) box.append(h('p', { style: { color: '#bdb5a2', fontStyle: 'italic', margin: '-6px 0 18px' } }, t(`chapter.${n}.summary`)))
  }
  const ded = state.board.deductions
  box.append(h('div', { class: 'label', style: { margin: '10px 0 8px' } }, t('ui.conclusions')))
  if (!ded.length) box.append(h('div', { class: 'empty' }, t('ui.noConclusions')))
  for (const id of ded) box.append(h('p', { style: { margin: '0 0 8px', textDecoration: state.board.refuted.includes(id) ? 'line-through' : 'none', color: state.board.refuted.includes(id) ? '#8e8879' : '#e6dfcf' }, html: `<b>${md(t(`ded.${id}.title`))}</b> — ${md(t(`ded.${id}.text`))}` }))
  box.append(h('div', { class: 'label', style: { margin: '18px 0 8px' } }, t('ui.secrets', { n: state.eggs.length, total: eggs.length })))
  box.append(h('div', { class: 'label', style: { margin: '4px 0 8px' } }, t('ui.playtime', { m: Math.floor(state.playtime / 60) })))
  return box
}

function evidenceTab() {
  let filter: EvCategory | 'all' = 'all'
  let sort: 'order' | 'cat' = 'order'
  const grid = h('div', { class: 'jgrid' })
  const left = h('div', { style: { display: 'grid', gridTemplateRows: 'auto 1fr', minHeight: '0' } })
  const filters = h('div', { class: 'jfilters' })
  const list = h('div', { class: 'jlist', role: 'listbox' })
  const right = h('div', { style: { overflow: 'auto', minHeight: '0' } })
  const ids = owned()
  const used = new Set(ids.map((i) => evidence[i].category))
  const draw = () => {
    filters.innerHTML = ''
    filters.append(h('button', { class: `chip ${filter === 'all' ? 'on' : ''}`, onclick: () => { filter = 'all'; draw() } }, t('ui.all')))
    for (const c of CATS) if (used.has(c)) filters.append(h('button', { class: `chip ${filter === c ? 'on' : ''}`, onclick: () => { filter = c; draw() } }, `${CAT_ICON[c]} ${t(`cat.${c}`)}`))
    filters.append(h('button', { class: 'chip', onclick: () => { sort = sort === 'order' ? 'cat' : 'order'; draw() } }, sort === 'order' ? t('ui.sortTime') : t('ui.sortCat')))
    list.innerHTML = ''
    let arr = ids.filter((i) => filter === 'all' || evidence[i].category === filter)
    if (sort === 'cat') arr = arr.sort((a, b) => CATS.indexOf(evidence[a].category) - CATS.indexOf(evidence[b].category))
    for (const id of arr) {
      const e = state.evidence[id], d = evidence[id]
      const st = e.fresh ? t('ui.new') : e.studied ? '✓' : t('ui.unstudied')
      list.append(h('button', { class: 'jitem', role: 'option', onclick: () => select(id) }, h('span', { class: 'ic' }, CAT_ICON[d.category]), h('span', {}, t(`ev.${id}.name`), d.reinterpretedBy && check(d.reinterpretedBy) ? h('span', { style: { color: '#a8322b' } }, ' *') : null), h('span', { class: `st ${e.fresh ? 'new' : ''}` }, st)))
    }
    if (!arr.length) list.append(h('div', { class: 'empty' }, t('ui.noEvidence')))
  }
  const select = (id: string) => {
    list.querySelectorAll('.jitem').forEach((b) => b.classList.toggle('sel', b.textContent?.startsWith(CAT_ICON[evidence[id].category] + t(`ev.${id}.name`)) ?? false))
    const d = evidence[id]
    right.innerHTML = ''
    right.append(h('h3', { style: { font: '700 22px/1.2 var(--f-head)', color: 'var(--paper)', margin: '0 0 6px' } }, t(`ev.${id}.name`)), metaLine(d), h('p', { class: 'desc', html: md(t(`ev.${id}.desc`)) }))
    if (d.reinterpretedBy && check(d.reinterpretedBy)) right.append(h('div', { class: 're', html: md(t(`ev.${id}.re`)) }))
    right.append(h('div', { class: 'links', style: { margin: '10px 0' } }, ...d.characters.map((c) => h('span', {}, t(`char.${c}.name`))), ...d.locations.map((l) => h('span', {}, t(`room.${l}.name`)))))
    right.append(h('button', { class: 'btn primary', onclick: () => openEvidence(id).then(draw) }, t('ui.examine')))
  }
  left.append(filters, list)
  grid.append(left, right)
  draw()
  if (ids.length) select(ids[ids.length - 1])
  else right.append(h('div', { class: 'empty' }, t('ui.noEvidence')))
  return grid
}

function peopleTab() {
  const box = h('div', {})
  for (const [id, def] of Object.entries(characterDefs)) {
    if (id === 'hale' ? false : !state.seen[`met.${id}`]) continue
    const bios = def.bios.map((c, i) => (check(c) ? t(`char.${id}.bio${i + 1}`) : null)).filter(Boolean) as string[]
    box.append(h('div', { class: 'person' }, h('img', { src: portraitURL(def.portrait, id === 'daniel' ? 'dark' : 'neutral'), alt: '' }), h('div', {}, h('h3', {}, t(`char.${id}.name`)), h('div', { class: 'label', style: { marginBottom: '6px' } }, def.age ? t('ui.age', { n: def.age }) + ' · ' + t(`char.${id}.role`) : t(`char.${id}.role`)), ...bios.map((b) => h('p', { html: md(b) })))))
  }
  return box
}
function placesTab() {
  const box = h('div', {})
  for (const id of Object.keys(rooms)) {
    if (!state.seen[`room.${id}`]) continue
    box.append(h('div', { class: 'row' }, h('div', { class: 'k' }, t(`room.${id}.name`), h('small', {}, tOpt(`room.${id}.desc`) ?? ''))))
  }
  return box
}

screens.openEvidence = openEvidence
screens.pickEvidence = () => pickEvidence()
