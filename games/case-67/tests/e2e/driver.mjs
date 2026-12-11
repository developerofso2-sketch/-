// Playwright driver for CASE №67: plays the real build through the game's own APIs.
// Interactions happen exactly as a player's would (same game.interact / dialogue runner / UI),
// only walking between hotspots is replaced by teleporting next to them.
export function makeDriver(page, log = console.log) {
  const errors = []
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()) })
  page.on('pageerror', (e) => errors.push('pageerror: ' + e.message))
  // after the credits the game reloads to the title: read the final state from the autosave then
  const S = () => page.evaluate(() => document.getElementById('title') ? JSON.parse(localStorage.getItem('case67.save.auto')).data : window.__case67.state())

  /** Click through whatever UI is up until the game is idle again. `pick` decides dialogue choices. */
  async function pump(pick = [], maxMs = 60000) {
    const t0 = Date.now()
    let idle = 0
    while (Date.now() - t0 < maxMs) {
      const ui = await page.evaluate(() => ({ ready: !!window.__case67,
        choices: [...document.querySelectorAll('#choices button')].map((b) => ({ t: b.textContent, cls: b.className })),
        dlg: document.querySelector('#dlg.on') !== null,
        card: document.querySelector('.card-screen') !== null,
        chdone: document.querySelector('.chapter-done button') !== null,
        panel: document.querySelectorAll('.panel-bg').length,
        board: document.querySelector('#board') !== null,
        credits: document.querySelector('#credits') !== null,
        title: document.querySelector('.chapter-title') !== null,
        busy: window.__case67?.game.busy ?? 1,
        titleScreen: document.getElementById('title') !== null,
      })).catch(() => ({ ready: false, choices: [] }))
      if (ui.titleScreen) return 'title'
      if (!ui.ready) { await page.waitForTimeout(300); continue }
      if (ui.choices.length) {
        let idx = -1
        for (const want of pick) { idx = ui.choices.findIndex((c) => c.t.includes(want)); if (idx >= 0) { pick.splice(pick.indexOf(want), 1); break } }
        if (idx < 0) idx = ui.choices.findIndex((c) => !c.cls.includes('seen') && !c.cls.includes('leave') && !c.cls.includes('present') && !c.cls.includes('accuse'))
        if (idx < 0) idx = ui.choices.findIndex((c) => c.cls.includes('accuse'))
        if (idx < 0) idx = ui.choices.findIndex((c) => c.cls.includes('leave'))
        if (idx < 0) idx = ui.choices.findIndex((c) => !c.cls.includes('present'))
        await page.locator('#choices button').nth(idx).click({ timeout: 3000 }).catch(() => {})
        idle = 0; continue
      }
      if (ui.chdone) { await page.locator('.chapter-done button').click({ timeout: 3000 }).catch(() => {}); await page.waitForTimeout(700); idle = 0; continue }
      if (ui.credits) { await page.locator('#credits .skip').click({ timeout: 3000 }).catch(() => {}); await page.waitForTimeout(1200); idle = 0; continue }
      if (ui.panel) { await page.keyboard.press('Escape'); await page.waitForTimeout(300); idle = 0; continue }
      if (ui.board) { await page.keyboard.press('Escape'); await page.waitForTimeout(300); idle = 0; continue }
      if (ui.card) { await page.locator('.card-screen').click({ force: true }).catch(() => {}); await page.waitForTimeout(120); idle = 0; continue }
      if (ui.dlg) { await page.locator('#dlg').click({ force: true }).catch(() => {}); await page.waitForTimeout(40); idle = 0; continue }
      if (ui.busy || ui.title) { await page.waitForTimeout(120); continue }
      if (++idle > 3) return
      await page.waitForTimeout(120)
    }
    const snap = await page.evaluate(() => ({ choices: [...document.querySelectorAll('#choices button')].map((b) => b.className + ':' + b.textContent), dlg: document.querySelector('#dlg.on .line')?.textContent, busy: window.__case67.game.busy, overlays: [...document.querySelectorAll('#ui > *')].map((e) => e.id || e.className).join(' ') }))
    await page.screenshot({ path: (process.env.OUT ?? '/tmp') + '/pump-timeout.png' }).catch(() => {})
    throw new Error('pump timeout ' + JSON.stringify(snap))
  }

  /** Teleport next to an interactable (or NPC) in the current room and use it. */
  async function act(id, pick = []) {
    const ok = await page.evaluate((id) => {
      const g = window.__case67.game, r = g.room
      const h = r.hotspots.find((x) => x.def.id === id)
      const n = r.npcs.find((x) => x.place.id === id)
      if (!h && !n) return `no hotspot/npc "${id}" in ${r.def.id} (have: ${r.hotspots.map((x) => x.def.id).join(', ')} | npcs: ${r.npcs.map((x) => x.place.id).join(', ')})`
      const tx = h ? h.cx : n.actor.x, ty = h ? h.rect.y + h.rect.h : n.actor.y
      const spots = []
      for (let d = 2; d < 40; d += 3) spots.push([tx, ty + d], [tx - d, ty], [tx + d, ty], [tx, (h ? h.rect.y : ty) - d])
      const free = spots.find(([x, y]) => !r.blocked(x - 5, y - 4, 10, 5))
      if (free) { g.player.x = free[0]; g.player.y = free[1]; g.player.faceToward(tx, h ? h.cy : n.actor.y - 4) }
      g.interact(h ? { kind: 'hotspot', h } : { kind: 'npc', n })
      return true
    }, id)
    if (ok !== true) throw new Error(ok)
    await page.waitForTimeout(60)
    await pump(pick)
  }
  async function go(room, spawn) {
    await page.evaluate(([room, spawn]) => { void window.__case67.game.goTo(room, spawn) }, [room, spawn]) // not awaited: entry scripts wait for clicks
    await page.waitForTimeout(900)
    await pump()
  }
  /** Stand inside a trigger area (tile coords) and let the game fire it */
  async function stand(tx, ty, pick = []) {
    await page.evaluate(([x, y]) => { const g = window.__case67.game; g.player.x = x * 16 + 8; g.player.y = y * 16 + 12 }, [tx, ty])
    await page.waitForTimeout(300)
    await pump(pick)
  }
  async function link(a, b) {
    const made = await page.evaluate(([a, b]) => { const C = window.__case67; for (const id of [a, b]) { const e = C.state().evidence[id]; if (!e) throw new Error('missing evidence ' + id); e.pinned = true } return C.toggleLink(a, b) }, [a, b])
    log(`   link ${a} + ${b} → ${made.length ? made.join(',') : '—'}`)
    await page.waitForTimeout(100)
    await pump()
    return made
  }
  async function expect(cond, label) {
    const v = await page.evaluate((c) => window.__case67.check(c), cond)
    if (!v) throw new Error(`expectation failed: ${label ?? cond} (room ${(await S()).room}, chapter ${(await S()).chapter})`)
  }
  return { pump, act, go, stand, link, expect, state: S, errors }
}
