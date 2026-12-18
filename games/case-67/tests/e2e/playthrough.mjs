// Full playthrough on the built game: new game → every chapter's critical path → ending → credits.
// Also checks: autosave/continue after a reload, console errors, chapter transitions.
// Usage: npm run build && node tests/e2e/playthrough.mjs [fromChapter] [toChapter]
import { createRequire } from 'node:module'
import { spawn } from 'node:child_process'
import { makeDriver } from './driver.mjs'
import { walkthrough as baseWalk, prereq as basePrereq } from './walkthrough.mjs'
import { readdirSync } from 'node:fs'
import { pathToFileURL } from 'node:url'
import { join, dirname } from 'node:path'
// chapter walkthroughs live in walk_chNN.mjs files next to this one (or WALK=path for a single file)
const walkthrough = { ...baseWalk }, prereq = { ...basePrereq }
const here = dirname(new URL(import.meta.url).pathname)
const files = process.env.WALK ? [join(process.cwd(), process.env.WALK)] : readdirSync(here).filter((f) => /^walk_ch\d+\.mjs$/.test(f)).map((f) => join(here, f))
for (const f of files) { const m = await import(pathToFileURL(f).href); Object.assign(walkthrough, m.steps ?? {}); Object.assign(prereq, m.prereq ?? {}) }
const require = createRequire(import.meta.url)
const { chromium } = require('playwright')
const from = Number(process.argv[2] ?? 1), to = Number(process.argv[3] ?? 8)
const PORT = Number(process.env.PORT ?? 4320)
const server = spawn('npx', ['vite', 'preview', '--port', String(PORT), '--strictPort', '--bypass-lock'], { stdio: 'ignore' })
for (let i = 0; i < 60; i++) { try { await fetch(`http://localhost:${PORT}/`); break } catch { await new Promise((r) => setTimeout(r, 500)) } }
const browser = await chromium.launch()
let failed = false
try {
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } })
  await page.addInitScript(() => localStorage.setItem('case67.settings', JSON.stringify({ textSpeed: 'instant', lang: 'ru', grain: false })))
  const d = makeDriver(page)
  await page.goto(`http://localhost:${PORT}/`)
  await page.waitForTimeout(1500)
  await page.getByText('Новое дело').click()
  await page.locator('.slot').first().click()
  await page.waitForTimeout(1500)
  await page.locator('#intro .skip').click({ timeout: 10000 }).catch(() => {})
  await page.waitForTimeout(1500)
  await d.pump()
  if (from > 1) {
    await page.evaluate((fx) => { const s = window.__case67.state(); for (const f of fx) s.flags[f.slice(5)] = true }, prereq[from] ?? [])
    await page.evaluate((n) => { void window.__case67.startChapter(n) }, from) // not awaited: the intro waits for clicks that pump() sends
    await page.waitForTimeout(800)
    await d.pump()
  }
  for (let ch = from; ch <= to; ch++) {
    const steps = walkthrough[ch]
    if (!steps) { console.log(`chapter ${ch}: no walkthrough — skipped`); if (ch < to) { await page.evaluate((n) => { void window.__case67.startChapter(n) }, ch + 1); await d.pump() } continue }
    console.log(`chapter ${ch}`)
    const t0 = Date.now()
    for (const [verb, ...args] of steps) {
      console.log(`  ${verb} ${args.map((a) => (Array.isArray(a) ? '[…]' : a)).join(' ')}`)
      if (verb === 'act') await d.act(args[0], args[1] ? [...args[1]] : [])
      else if (verb === 'go') await d.go(args[0], args[1])
      else if (verb === 'stand') await d.stand(args[0], args[1], args[2] ? [...args[2]] : [])
      else if (verb === 'link') await d.link(args[0], args[1])
      else if (verb === 'expect') { const st = await d.state(); if (st.flags.game_complete && await page.evaluate(() => !!document.getElementById('title'))) { const ok = args[0].startsWith('ending:') ? st.ending === args[0].slice(7) : true; if (!ok) throw new Error(`ending ${st.ending} != ${args[0]}`) } else await d.expect(args[0]) }
      else if (verb === 'give') await page.evaluate((id) => window.__case67.give(id), args[0])
      else if (verb === 'flag') await page.evaluate((f) => { window.__case67.state().flags[f] = true }, args[0])
      else throw new Error('unknown verb ' + verb)
    }
    const s = await d.state()
    console.log(`  ✓ chapter ${ch} done in ${((Date.now() - t0) / 1000).toFixed(0)}s · evidence ${Object.keys(s.evidence).length} · deductions ${s.board.deductions.length} · eggs ${s.eggs.length}`)
    if (ch === 2 || ch === 5) {
      // save/continue check: reload the page and continue from the autosave
      await page.waitForTimeout(1200)
      const before = await d.state()
      await page.reload(); await page.waitForTimeout(1500)
      await page.getByText('Продолжить').click(); await page.waitForTimeout(2000); await d.pump()
      const after = await d.state()
      if (after.chapter !== before.chapter || Object.keys(after.evidence).length !== Object.keys(before.evidence).length) throw new Error(`continue mismatch: ch ${before.chapter}→${after.chapter}, evidence ${Object.keys(before.evidence).length}→${Object.keys(after.evidence).length}`)
      console.log(`  ✓ reload + continue restored chapter ${after.chapter} with ${Object.keys(after.evidence).length} evidence`)
    }
  }
  const s = await d.state()
  console.log(`ending: ${s.ending ?? '—'} · decisions ${JSON.stringify(s.decisions)}`)
  if (d.errors.length) { console.log('CONSOLE ERRORS:\n  ' + d.errors.join('\n  ')); failed = true }
  else console.log('no console errors')
} catch (e) {
  console.error('FAILED:', e.message); failed = true
} finally {
  await browser.close(); server.kill()
}
process.exit(failed ? 1 : 0)
