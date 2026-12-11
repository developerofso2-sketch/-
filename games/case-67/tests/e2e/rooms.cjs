// Screenshot rooms for visual review. Usage:
//   BASE=http://localhost:4300 OUT=/some/dir node tests/e2e/rooms.cjs room_id[:spawn] ...
// Prints console errors. Requires a running `vite preview`.
const { chromium } = require('playwright')
const path = require('path')
const BASE = process.env.BASE || 'http://localhost:4300/'
const OUT = process.env.OUT || require('os').tmpdir()
;(async () => {
  const b = await chromium.launch()
  const p = await b.newPage({ viewport: { width: 1280, height: 720 } })
  const errs = []
  p.on('console', (m) => { if (m.type() === 'error' || m.type() === 'warning') errs.push(m.type() + ': ' + m.text()) })
  p.on('pageerror', (e) => errs.push('pageerror: ' + e.message))
  await p.goto(BASE)
  await p.waitForTimeout(1500)
  await p.evaluate(() => { document.getElementById('title')?.remove(); const g = window.__case67.game; g.busy = 0; g.player.hidden = false; g.active = true })
  for (const r of process.argv.slice(2)) {
    const [id, spawn] = r.split(':')
    await p.evaluate(([id, spawn]) => { const C = window.__case67; C.game.room = null; C.game.enterRoom(id, spawn || Object.keys(C.rooms[id].spawns)[0]); C.game.busy = 1 }, [id, spawn])
    await p.waitForTimeout(700)
    const file = path.join(OUT, `room_${id}${spawn ? '_' + spawn : ''}.png`)
    await p.screenshot({ path: file })
    console.log('saved', file)
  }
  console.log(errs.slice(0, 20).join('\n') || 'no console errors')
  await b.close()
})()
