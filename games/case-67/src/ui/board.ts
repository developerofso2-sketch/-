// Investigation board: pinned evidence cards, threads, conclusion cards, open questions.
// Pan (drag background), zoom (wheel/pinch/buttons), drag cards, tap-tap to link. Wrong links are allowed.
import { deductions, evidence, questions } from '../content/registry'
import { input } from '../core/input'
import { t } from '../i18n/i18n'
import { hasLink, state } from '../narrative/state'
import { pin, toggleLink, unpin } from '../investigation/investigation'
import { paintEvidence } from '../art/evidenceArt'
import { sfx } from '../audio/sfx'
import { h, ICON, md, uiRoot } from './dom'
import { openEvidence } from './journal'

let open = false
export function boardOpen() { return open }

export async function openBoard(): Promise<void> {
  if (open) return
  open = true
  input.worldBlocked = true
  sfx.paper()
  const cork = h('div', { class: 'cork' })
  const world = h('div', { class: 'world' })
  const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg')
  svg.setAttribute('class', 'threads'); svg.setAttribute('width', '4000'); svg.setAttribute('height', '3000')
  world.append(svg)
  cork.append(world)
  const tray = h('div', { class: 'tray', 'aria-label': t('ui.tray') })
  const side = h('div', { class: 'side' })
  const hint = h('div', { class: 'hint' })
  const closeBtn = h('button', { class: 'icon-btn', 'aria-label': t('ui.close'), html: ICON.close })
  const sideBtn = h('button', { class: 'icon-btn', 'aria-label': t('ui.questions'), title: t('ui.questions'), html: ICON.side, onclick: () => side.classList.toggle('closed') })
  const zin = h('button', { class: 'icon-btn', 'aria-label': '+', html: ICON.plus, onclick: () => zoomBy(1.2) })
  const zout = h('button', { class: 'icon-btn', 'aria-label': '−', html: ICON.minus, onclick: () => zoomBy(1 / 1.2) })
  const root = h('div', { id: 'board', role: 'dialog', 'aria-label': t('ui.board') }, h('div', { class: 'bar' }, h('h2', {}, t('ui.board')), hint, zout, zin, sideBtn, closeBtn), cork, tray)
  root.append(side)
  uiRoot().append(root)
  requestAnimationFrame(() => root.classList.add('in'))
  if (window.innerWidth < 760) side.classList.add('closed')

  const view = state.board.view
  let linkFrom: string | null = null
  let traySel: string | null = null
  const applyView = () => { world.style.transform = `translate(${view.x}px, ${view.y}px) scale(${view.z})` }
  const zoomBy = (k: number, cx = cork.clientWidth / 2, cy = cork.clientHeight / 2) => {
    const nz = Math.min(1.8, Math.max(0.35, view.z * k))
    view.x = cx - ((cx - view.x) * nz) / view.z; view.y = cy - ((cy - view.y) * nz) / view.z; view.z = nz
    applyView()
  }
  const setHint = () => { hint.textContent = linkFrom ? t('ui.board.linkHint') : traySel ? t('ui.board.placeHint') : t('ui.board.hint') }

  const cardEls = new Map<string, HTMLElement>()
  const pos = (id: string) => {
    if (id.startsWith('ded:')) { const el = cardEls.get(id); return el ? { x: parseFloat(el.style.left) + 85, y: parseFloat(el.style.top) + 20 } : { x: 0, y: 0 } }
    const e = state.evidence[id]
    return { x: e.x + 75, y: e.y + 12 }
  }
  const drawThreads = () => {
    svg.innerHTML = ''
    for (const [a, b] of state.board.links) {
      if (!state.evidence[a]?.pinned || !state.evidence[b]?.pinned) continue
      const pa = pos(a), pb = pos(b)
      const l = document.createElementNS('http://www.w3.org/2000/svg', 'line')
      l.setAttribute('x1', String(pa.x)); l.setAttribute('y1', String(pa.y)); l.setAttribute('x2', String(pb.x)); l.setAttribute('y2', String(pb.y))
      const inDed = state.board.deductions.some((d) => deductions[d]?.links.some(([x, y]) => (x === a && y === b) || (x === b && y === a)))
      if (inDed) l.setAttribute('class', 'ded')
      svg.append(l)
    }
    // conclusion cards connect to their evidence
    for (const d of state.board.deductions) {
      const el = cardEls.get(`ded:${d}`)
      if (!el) continue
      const pd = pos(`ded:${d}`)
      const first = deductions[d].links[0][0]
      if (!state.evidence[first]?.pinned) continue
      const pe = pos(first)
      const l = document.createElementNS('http://www.w3.org/2000/svg', 'line')
      l.setAttribute('x1', String(pd.x)); l.setAttribute('y1', String(pd.y)); l.setAttribute('x2', String(pe.x)); l.setAttribute('y2', String(pe.y)); l.setAttribute('class', 'ded pending')
      svg.append(l)
    }
  }
  const ctxMenu = (id: string, x: number, y: number) => {
    world.querySelector('.ctx')?.remove()
    const m = h('div', { class: 'ctx', style: { left: `${x}px`, top: `${y}px` } },
      h('button', { onclick: () => { m.remove(); linkFrom = id; cardEls.get(id)?.classList.add('linksrc'); setHint() } }, t('ui.board.link')),
      h('button', { onclick: () => { m.remove(); void openEvidence(id).then(() => render()) } }, t('ui.examine')),
      h('button', { onclick: () => { m.remove(); unpin(id); render() } }, t('ui.board.unpin')))
    world.append(m)
  }
  const makeCard = (id: string) => {
    const d = evidence[id], e = state.evidence[id]
    const el = h('div', { class: `bcard ${d.view === 'photo' ? 'photo-card' : ''}`, style: { left: `${e.x}px`, top: `${e.y}px`, transform: `rotate(${((e.order * 37) % 7) - 3}deg)` }, tabindex: '0', role: 'button', 'aria-label': t(`ev.${id}.name`) },
      h('div', { class: 'cat' }, t(`cat.${d.category}`)))
    if (d.art) el.append(paintEvidence(d.art, d.view === 'photo'))
    el.append(h('div', {}, t(`ev.${id}.name`)))
    // drag / tap
    let start: { x: number; y: number; ex: number; ey: number; moved: boolean } | null = null
    el.addEventListener('pointerdown', (ev) => { ev.stopPropagation(); el.setPointerCapture(ev.pointerId); start = { x: ev.clientX, y: ev.clientY, ex: e.x, ey: e.y, moved: false } })
    el.addEventListener('pointermove', (ev) => {
      if (!start) return
      const dx = (ev.clientX - start.x) / view.z, dy = (ev.clientY - start.y) / view.z
      if (Math.hypot(dx, dy) > 5) start.moved = true
      if (start.moved) { e.x = Math.round(start.ex + dx); e.y = Math.round(start.ey + dy); el.style.left = `${e.x}px`; el.style.top = `${e.y}px`; drawThreads() }
    })
    el.addEventListener('pointerup', () => {
      if (!start) return
      const moved = start.moved; start = null
      if (moved) return
      if (linkFrom && linkFrom !== id) {
        const made = toggleLink(linkFrom, id)
        cardEls.get(linkFrom)?.classList.remove('linksrc')
        linkFrom = null; setHint()
        render(made)
      } else if (linkFrom === id) { el.classList.remove('linksrc'); linkFrom = null; setHint() }
      else ctxMenu(id, e.x + 20, e.y + 30)
    })
    el.addEventListener('keydown', (ev) => { if (ev.code === 'Enter' || ev.code === 'Space') { ev.preventDefault(); if (linkFrom && linkFrom !== id) { const made = toggleLink(linkFrom, id); linkFrom = null; render(made) } else ctxMenu(id, e.x + 20, e.y + 30) } })
    return el
  }
  const render = (made: string[] = []) => {
    world.querySelectorAll('.bcard, .ctx').forEach((n) => n.remove())
    cardEls.clear()
    for (const [id, e] of Object.entries(state.evidence)) if (e.pinned && evidence[id]) { const el = makeCard(id); cardEls.set(id, el); world.append(el) }
    // conclusion cards placed near the midpoint of their first link
    state.board.deductions.forEach((d, i) => {
      const def = deductions[d]
      const [a, b] = def.links[0]
      const ea = state.evidence[a], eb = state.evidence[b]
      const x = ea && eb ? (ea.x + eb.x) / 2 + 10 : 80 + i * 190, y = ea && eb ? Math.max(ea.y, eb.y) + 170 : 520
      const refuted = state.board.refuted.includes(d)
      const el = h('div', { class: `bcard ded ${refuted ? 'refuted' : ''} ${made.includes(d) ? 'flash' : ''}`, style: { left: `${x}px`, top: `${y}px` } }, h('div', { class: 'cat' }, refuted ? t('ui.board.refuted') : t('ui.board.version')), h('div', { html: `<b>${md(t(`ded.${d}.title`))}</b>` }))
      el.addEventListener('pointerdown', (ev) => ev.stopPropagation())
      el.addEventListener('pointerup', () => { sideOpen(d) })
      cardEls.set(`ded:${d}`, el)
      world.append(el)
    })
    drawThreads()
    // tray: owned but unpinned
    tray.innerHTML = ''
    const unp = Object.entries(state.evidence).filter(([, e]) => !e.pinned).sort((a, b) => a[1].order - b[1].order)
    if (!unp.length) tray.append(h('div', { class: 'empty' }, t('ui.board.trayEmpty')))
    for (const [id] of unp) tray.append(h('button', { class: `tcard ${traySel === id ? 'sel' : ''}`, onclick: () => { traySel = traySel === id ? null : id; setHint(); render() } }, t(`ev.${id}.name`)))
    renderSide(made)
    if (made.length) { const d = made[0]; sideOpen(d) }
  }
  const renderSide = (made: string[]) => {
    side.innerHTML = ''
    side.append(h('h3', {}, t('ui.questions')))
    const qs = Object.values(questions).filter((q) => q.chapter <= state.chapter).sort((a, b) => b.chapter - a.chapter)
    for (const q of qs) {
      const answers = Object.values(deductions).filter((d) => d.question === q.id && state.board.deductions.includes(d.id))
      const box = h('div', { class: 'q' }, h('div', { class: 'qq' }, t(`q.${q.id}`)))
      if (!answers.length) box.append(h('div', { class: 'open' }, q.required ? t('ui.board.openReq') : t('ui.board.open')))
      for (const a of answers) box.append(h('div', { class: `qa ${state.board.refuted.includes(a.id) ? 'ref' : ''}`, html: `${md(t(`ded.${a.id}.title`))}${made.includes(a.id) ? ' ✶' : ''}<br><span style="color:#cfc6b0">${md(t(`ded.${a.id}.text`))}</span>` }))
      side.append(box)
    }
  }
  const sideOpen = (_d: string) => { side.classList.remove('closed') }

  // pan & zoom on the cork
  const pts = new Map<number, { x: number; y: number }>()
  let panStart: { x: number; y: number; vx: number; vy: number } | null = null
  let pinch: { d: number; z: number } | null = null
  cork.addEventListener('pointerdown', (e) => {
    world.querySelector('.ctx')?.remove()
    cork.setPointerCapture(e.pointerId)
    pts.set(e.pointerId, { x: e.clientX, y: e.clientY })
    if (pts.size === 1) panStart = { x: e.clientX, y: e.clientY, vx: view.x, vy: view.y }
    if (pts.size === 2) { const [a, b] = [...pts.values()]; pinch = { d: Math.hypot(a.x - b.x, a.y - b.y), z: view.z }; panStart = null }
  })
  cork.addEventListener('pointermove', (e) => {
    if (!pts.has(e.pointerId)) return
    pts.set(e.pointerId, { x: e.clientX, y: e.clientY })
    if (pinch && pts.size === 2) { const [a, b] = [...pts.values()]; const r = cork.getBoundingClientRect(); zoomBy((pinch.z * Math.hypot(a.x - b.x, a.y - b.y)) / pinch.d / view.z, (a.x + b.x) / 2 - r.left, (a.y + b.y) / 2 - r.top); return }
    if (panStart) { view.x = panStart.vx + e.clientX - panStart.x; view.y = panStart.vy + e.clientY - panStart.y; applyView() }
  })
  const up = (e: PointerEvent) => {
    const wasTap = panStart && Math.hypot(e.clientX - panStart.x, e.clientY - panStart.y) < 6
    pts.delete(e.pointerId); if (pts.size < 2) pinch = null; panStart = null
    if (wasTap && traySel) {
      const r = cork.getBoundingClientRect()
      pin(traySel, Math.round((e.clientX - r.left - view.x) / view.z - 75), Math.round((e.clientY - r.top - view.y) / view.z - 20))
      traySel = null; setHint(); render()
    } else if (wasTap && linkFrom) { cardEls.get(linkFrom)?.classList.remove('linksrc'); linkFrom = null; setHint() }
  }
  cork.addEventListener('pointerup', up); cork.addEventListener('pointercancel', up)
  cork.addEventListener('wheel', (e) => { e.preventDefault(); const r = cork.getBoundingClientRect(); zoomBy(e.deltaY < 0 ? 1.1 : 1 / 1.1, e.clientX - r.left, e.clientY - r.top) }, { passive: false })

  applyView(); setHint(); render()
  await new Promise<void>((resolve) => {
    const close = () => {
      window.removeEventListener('keydown', key, { capture: true })
      root.classList.remove('in'); sfx.uiBack()
      setTimeout(() => { root.remove(); open = false; if (!document.querySelector('.panel-bg')) { input.worldBlocked = false; input.clear() } resolve() }, 260)
    }
    const key = (e: KeyboardEvent) => {
      if (document.querySelector('.panel-bg')) return
      if (e.code === 'Escape' || e.code === 'KeyB' || e.code === 'Backspace') { e.preventDefault(); e.stopPropagation(); if (linkFrom) { cardEls.get(linkFrom)?.classList.remove('linksrc'); linkFrom = null; setHint() } else close() }
    }
    window.addEventListener('keydown', key, { capture: true })
    closeBtn.onclick = close
  })
  void hasLink
}
