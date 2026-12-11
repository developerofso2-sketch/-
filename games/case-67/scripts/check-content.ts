// Content validator: every reference between rooms, scripts, dialogues, evidence, deductions and locale keys must resolve.
// Run: npm run check:content [-- --lang ru|en|all]
import { readFileSync, readdirSync } from 'node:fs'
import { join, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'
;(globalThis as unknown as { window: unknown }).window = globalThis
;(globalThis as unknown as { localStorage: unknown }).localStorage = { getItem: () => null, setItem: () => {}, removeItem: () => {} }
;(globalThis as unknown as { document: unknown }).document = { documentElement: {}, addEventListener: () => {} }

const here = dirname(fileURLToPath(import.meta.url))
const src = join(here, '..', 'src')
const langArg = process.argv.includes('--lang') ? process.argv[process.argv.indexOf('--lang') + 1] : 'all'

const reg = await import('../src/content/registry')
await import('../src/content/characters')
const chaptersDir = join(src, 'content', 'chapters')
for (const f of readdirSync(chaptersDir).sort()) if (f.endsWith('.ts')) await import(join(chaptersDir, f))
const eggsMod = await import('../src/content/eggs').catch(() => null)
const { hasProp, propDef } = await import('../src/art/props')
const { hasArt } = await import('../src/art/evidenceArt')
const { sfx } = await import('../src/audio/sfx')
const { ambience } = await import('../src/audio/ambience')
import type { Cond, Effect, Step } from '../src/content/types'

const errors: string[] = []
const warn: string[] = []
const err = (m: string) => errors.push(m)
const required = new Set<string>()
const need = (k: string) => required.add(k)
const SCENES = new Set(['mirror', 'board', 'journal', 'train', 'intro', 'to_title'])
const MUSIC = new Set(['none', 'title', 'investigation', 'tension', 'melancholy', 'daniel', 'mirror', 'ending', 'calm'])
const objectiveIds = new Set(Object.values(reg.chapters).flatMap((c) => c.objectives.map((o) => o.id)))
const flagsSet = new Set<string>()
const flagsUsed = new Map<string, string>()

function checkCond(c: Cond | undefined, where: string) {
  if (c === undefined) return
  const list = Array.isArray(c) ? c : [c]
  for (let x of list) {
    x = x.trim()
    if (x.startsWith('any(')) { x.slice(4, -1).split('|').forEach((y) => checkCond(y, where)); continue }
    if (x.startsWith('!')) x = x.slice(1)
    const i = x.indexOf(':')
    const kind = i < 0 ? x.replace(/[<>=!].*$/, '') : x.slice(0, i), arg = x.slice(i + 1)
    if (kind === 'ev' || kind === 'studied') { if (!reg.evidence[arg]) err(`${where}: cond unknown evidence ${arg}`) }
    else if (kind === 'ded') { if (!reg.deductions[arg]) err(`${where}: cond unknown deduction ${arg}`) }
    else if (kind === 'room') { if (!reg.rooms[arg]) err(`${where}: cond unknown room ${arg}`) }
    else if (kind === 'seen') {
      if (arg.startsWith('dlg.')) { const [, d, n] = arg.split('.'); if (!reg.dialogues[d] || !reg.dialogues[d].nodes[n]) err(`${where}: cond seen unknown dialogue node ${arg}`) }
    }
    else if (kind === 'flag') { if (!flagsUsed.has(arg)) flagsUsed.set(arg, where) }
    else if (!['var', 'trust', 'ch', 'egg', 'dec', 'used', 'link'].includes(kind)) err(`${where}: unknown cond kind ${x}`)
  }
}
function checkEffects(list: Effect[] | undefined, where: string) {
  for (const e of list ?? []) {
    const i = e.indexOf(':'), kind = e.slice(0, i), arg = e.slice(i + 1)
    if (kind === 'give') { if (!reg.evidence[arg]) err(`${where}: give unknown evidence ${arg}`) }
    else if (kind === 'obj') { if (arg !== 'none' && !objectiveIds.has(arg)) err(`${where}: unknown objective ${arg}`); if (arg !== 'none') need(`obj.${arg}`) }
    else if (kind === 'flag') flagsSet.add(arg)
    else if (kind === 'egg') { if (eggsMod && !eggsMod.eggs.some((x: { id: string }) => x.id === arg)) err(`${where}: egg ${arg} missing from eggs registry`) }
    else if (!['unflag', 'var', 'trust', 'dec', 'hide', 'show', 'pin'].includes(kind)) err(`${where}: unknown effect ${e}`)
  }
}
function checkSteps(steps: Step[] | undefined, where: string) {
  for (const s of steps ?? []) {
    const w = `${where} [${s[0]}]`
    switch (s[0]) {
      case 'note': case 'card': case 'toast': need(s[1]); break
      case 'say': need(s[2]); break
      case 'dialogue': if (!reg.dialogues[s[1]]) err(`${w}: unknown dialogue ${s[1]}`); break
      case 'give': case 'doc': if (!reg.evidence[s[1]]) err(`${w}: unknown evidence ${s[1]}`); break
      case 'effects': checkEffects(s.slice(1) as Effect[], w); break
      case 'go': { const r = reg.rooms[s[1]]; if (!r) err(`${w}: unknown room ${s[1]}`); else if (!r.spawns[s[2]]) err(`${w}: room ${s[1]} has no spawn ${s[2]}`); break }
      case 'if': checkCond(s[1], w); checkSteps(s[2], w); checkSteps(s[3], w); break
      case 'objective': if (s[1] && !objectiveIds.has(s[1])) err(`${w}: unknown objective ${s[1]}`); if (s[1]) need(`obj.${s[1]}`); break
      case 'sfx': if (!(s[1] in sfx)) err(`${w}: unknown sfx ${s[1]}`); break
      case 'music': if (!MUSIC.has(s[1])) err(`${w}: unknown music ${s[1]}`); break
      case 'ambience': if (!ambience.presets().includes(s[1])) err(`${w}: unknown ambience ${s[1]}`); break
      case 'scene': if (!SCENES.has(s[1])) err(`${w}: unknown scene ${s[1]}`); break
      case 'choose': need(s[1]); for (const [k, st] of s.slice(2) as [string, Step[]][]) { need(k); checkSteps(st, w) } break
      case 'chapterEnd': if (!reg.chapters[s[1]]) err(`${w}: no chapter ${s[1]}`); break
      case 'title': need(`chapter.${s[1]}.title`); break
      case 'ending': need(`ending.${s[1]}.title`); break
    }
  }
}

// rooms
for (const r of Object.values(reg.rooms)) {
  const w = `room ${r.id}`
  need(`room.${r.id}.name`)
  const width = r.tiles[0].length
  r.tiles.forEach((row, i) => { if (row.length !== width) err(`${w}: row ${i} width ${row.length} != ${width}`) })
  const walk = (x: number, y: number) => { const c = r.tiles[Math.floor(y)]?.[Math.floor(x)]; return c !== undefined && c !== '#' && c !== 'x' && c !== ' ' && c !== '~' }
  for (const [n, [x, y]] of Object.entries(r.spawns)) if (!walk(x, y + 0.7)) err(`${w}: spawn ${n} at ${x},${y} not on floor`)
  if (!ambience.presets().includes(r.ambience)) err(`${w}: unknown ambience ${r.ambience}`)
  if (r.music && !MUSIC.has(r.music)) err(`${w}: unknown music ${r.music}`)
  for (const p of r.props) {
    if (!hasProp(p.kind)) { err(`${w}: unknown prop ${p.kind}`); continue }
    checkCond(p.cond, `${w} prop ${p.kind}`)
    if (p.interact) {
      const iw = `${w} interact ${p.interact.id}`
      checkCond(p.interact.cond, iw)
      if (!p.interact.steps) need(`int.${p.interact.id}`)
      checkSteps(p.interact.steps, iw)
      need(`verb.${p.interact.verb}`)
    }
    const d = propDef(p.kind)
    if (d.layer === 'obj' && d.solid && (p.solid ?? true)) {
      for (const [n, [sx, sy]] of Object.entries(r.spawns)) {
        const px = sx * 16 + 8, py = sy * 16 + 12, fx = p.x * 16, fy = p.y * 16
        if (px > fx - 4 && px < fx + d.fw + 4 && py > fy - 1 && py < fy + d.fh + 4) err(`${w}: spawn ${n} inside prop ${p.kind}`)
      }
    }
  }
  for (const e of r.exits ?? []) {
    const t = reg.rooms[e.to]
    if (!t) err(`${w}: exit to unknown room ${e.to}`)
    else if (!t.spawns[e.spawn]) err(`${w}: exit to ${e.to} unknown spawn ${e.spawn}`)
    checkCond(e.cond, `${w} exit`)
    if (e.lockedNote) need(e.lockedNote)
  }
  for (const n of r.npcs ?? []) {
    if (!reg.characterDefs[n.id]) err(`${w}: npc unknown character ${n.id}`)
    if (!reg.dialogues[n.dialogue]) err(`${w}: npc ${n.id} unknown dialogue ${n.dialogue}`)
    checkCond(n.cond, `${w} npc ${n.id}`)
    if (!walk(n.x, n.y + 0.7)) err(`${w}: npc ${n.id} not on floor`)
  }
  for (const t of r.triggers ?? []) { checkCond(t.cond, `${w} trigger ${t.id}`); checkSteps(t.steps, `${w} trigger ${t.id}`) }
  checkSteps(r.onEnter, `${w} onEnter`)
  for (const l of r.lights ?? []) checkCond(l.cond, `${w} light`)
}
// evidence
for (const e of Object.values(reg.evidence)) {
  const w = `evidence ${e.id}`
  need(`ev.${e.id}.name`); need(`ev.${e.id}.desc`)
  if (!reg.rooms[e.source]) err(`${w}: unknown source room ${e.source}`)
  for (const l of e.locations) if (!reg.rooms[l]) err(`${w}: unknown location ${l}`)
  if (e.view === 'document' || e.view === 'note' || e.view === 'newspaper') for (let i = 1; i <= (e.pages ?? 1); i++) need(`ev.${e.id}.p${i}`)
  if (e.view === 'newspaper') need(`ev.${e.id}.headline`)
  if (e.view === 'testimony') need(`ev.${e.id}.quote`)
  if (e.view === 'audio') (e.transcript ?? []).forEach((_, i) => need(`ev.${e.id}.l${i + 1}`))
  if (e.view === 'photo') { if (!e.art || !hasArt(e.art)) err(`${w}: photo without art`); for (const h of e.hotspots ?? []) { need(`ev.${e.id}.h.${h.id}`); checkEffects(h.effects, w) } }
  if (e.art && !hasArt(e.art)) err(`${w}: unknown art ${e.art}`)
  if (e.reinterpretedBy) { checkCond(e.reinterpretedBy, w); need(`ev.${e.id}.re`) }
}
// deductions
for (const d of Object.values(reg.deductions)) {
  const w = `deduction ${d.id}`
  need(`ded.${d.id}.title`); need(`ded.${d.id}.text`)
  if (!reg.questions[d.question]) err(`${w}: unknown question ${d.question}`)
  for (const [a, b] of d.links) { if (!reg.evidence[a]) err(`${w}: unknown evidence ${a}`); if (!reg.evidence[b]) err(`${w}: unknown evidence ${b}`) }
  for (const r of d.refutes ?? []) if (!reg.deductions[r]) err(`${w}: refutes unknown ${r}`)
  checkEffects(d.effects, w)
  const maxCh = Math.max(...d.links.flat().map((id) => reg.evidence[id]?.chapter ?? 0))
  if (maxCh > d.chapter) err(`${w}: uses evidence from chapter ${maxCh} but is chapter ${d.chapter}`)
}
for (const q of Object.values(reg.questions)) { need(`q.${q.id}`); if (!Object.values(reg.deductions).some((d) => d.question === q.id)) err(`question ${q.id}: no deduction answers it`) }
for (const c of reg.comparisons) { if (!reg.evidence[c.a] || !reg.evidence[c.b]) err(`comparison ${c.key}: unknown evidence`); need(`cmp.${c.key}`); checkEffects(c.effects, `comparison ${c.key}`) }
// dialogues
for (const d of Object.values(reg.dialogues)) {
  const w = `dialogue ${d.id}`
  for (const s of d.start) { checkCond(s.cond, w); if (!d.nodes[s.node]) err(`${w}: start node ${s.node} missing`) }
  const reach = new Set<string>(d.start.map((s) => s.node))
  for (const [nid, n] of Object.entries(d.nodes)) {
    const nw = `${w}.${nid}`
    n.who.forEach((who, i) => { need(`dlg.${d.id}.${nid}.${i}`); if (who !== 'narr' && !reg.characterDefs[who] && !['voice', 'hale71', 'clerk', 'vey'].includes(who)) err(`${nw}: unknown speaker ${who}`) })
    if (n.next) { if (!d.nodes[n.next]) err(`${nw}: next ${n.next} missing`); reach.add(n.next) }
    checkEffects(n.effects, nw); checkSteps(n.steps, nw)
    n.choices?.forEach((c, i) => { need(`dlg.${d.id}.${nid}.c${i}`); checkCond(c.cond, nw); checkEffects(c.effects, nw); if (c.next) { if (!d.nodes[c.next]) err(`${nw}: choice ${i} -> missing ${c.next}`); reach.add(c.next) } })
    if (!n.who.length && !n.choices?.length) err(`${nw}: empty node`)
  }
  for (const [ev, node] of Object.entries(d.asks ?? {})) { if (!reg.evidence[ev]) err(`${w}: asks unknown evidence ${ev}`); if (!d.nodes[node]) err(`${w}: asks node ${node} missing`); reach.add(node) }
  if (d.askDefault) { if (!d.nodes[d.askDefault]) err(`${w}: askDefault missing`); reach.add(d.askDefault) }
  for (const nid of Object.keys(d.nodes)) if (!reach.has(nid)) warn.push(`${w}: node ${nid} unreachable`)
}
// chapters
for (const c of Object.values(reg.chapters)) {
  const w = `chapter ${c.n}`
  need(`chapter.${c.n}.title`); need(`chapter.${c.n}.done`)
  if (!reg.rooms[c.room]?.spawns[c.spawn]) err(`${w}: start ${c.room}:${c.spawn} invalid`)
  checkSteps(c.intro, w)
  for (const o of c.objectives) { checkCond(o.doneWhen, `${w} obj ${o.id}`); need(`obj.${o.id}`) }
}
for (let n = 1; n <= 8; n++) if (!reg.chapters[n]) warn.push(`chapter ${n} not implemented`)
// characters
for (const [id, c] of Object.entries(reg.characterDefs)) { need(`char.${id}.name`); if (id !== 'vey') need(`char.${id}.role`); c.bios.forEach((b, i) => { checkCond(b, `char ${id}`); need(`char.${id}.bio${i + 1}`) }) }
for (const [f, where] of flagsUsed) if (!flagsSet.has(f) && !['mirror_seen', 'ch2_wetcoat_seen'].includes(f)) warn.push(`flag ${f} checked (${where}) but never set by content`)
// eggs
if (eggsMod) for (const e of eggsMod.eggs) { need(`egg.${e.id}.name`) }

// locales
function loadLang(l: string) {
  const dir = join(src, 'locales', l)
  const out: Record<string, string> = {}
  for (const f of readdirSync(dir)) if (f.endsWith('.json')) { const j = JSON.parse(readFileSync(join(dir, f), 'utf8')); for (const k of Object.keys(j)) { if (k in out) err(`locale ${l}: duplicate key ${k} (${f})`); out[k] = j[k] } }
  return out
}
const langs = langArg === 'all' ? ['ru', 'en'] : [langArg]
const dicts: Record<string, Record<string, string>> = {}
for (const l of langs) {
  try { dicts[l] = loadLang(l) } catch { err(`locale ${l} missing`); continue }
  const missing = [...required].filter((k) => !(k in dicts[l]))
  if (missing.length) err(`locale ${l}: ${missing.length} missing keys:\n    ${missing.slice(0, 60).join('\n    ')}${missing.length > 60 ? '\n    …' : ''}`)
}
if (dicts.ru && dicts.en) {
  const extraEn = Object.keys(dicts.en).filter((k) => !(k in dicts.ru))
  const extraRu = Object.keys(dicts.ru).filter((k) => !(k in dicts.en))
  if (extraEn.length) warn.push(`en has ${extraEn.length} keys not in ru: ${extraEn.slice(0, 10).join(', ')}`)
  if (extraRu.length) err(`ru has ${extraRu.length} keys missing in en: ${extraRu.slice(0, 20).join(', ')}${extraRu.length > 20 ? '…' : ''}`)
  for (const k of Object.keys(dicts.ru)) if (k in dicts.en) { const pr = (dicts.ru[k].match(/\{\w+\}/g) ?? []).sort().join(), pe = (dicts.en[k].match(/\{\w+\}/g) ?? []).sort().join(); if (pr !== pe) err(`placeholder mismatch in ${k}: ru ${pr} en ${pe}`) }
}

console.log(`rooms ${Object.keys(reg.rooms).length} · evidence ${Object.keys(reg.evidence).length} · deductions ${Object.keys(reg.deductions).length} · dialogues ${Object.keys(reg.dialogues).length} · chapters ${Object.keys(reg.chapters).length} · text keys required ${required.size}`)
for (const l of langs) if (dicts[l]) console.log(`locale ${l}: ${Object.keys(dicts[l]).length} keys, ${Object.values(dicts[l]).join(' ').split(/\s+/).length} words`)
if (warn.length) console.log(`\nWARNINGS (${warn.length}):\n  ` + warn.join('\n  '))
if (errors.length) { console.log(`\nERRORS (${errors.length}):\n  ` + errors.join('\n  ')); process.exit(1) }
console.log('\ncontent OK')
