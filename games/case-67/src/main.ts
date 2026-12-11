// Entry point: one game, every platform. Boot → platform adapter → title → game loop.
import './ui/styles.css'
import './content'
import { game } from './game'
import { input } from './core/input'
import { bus } from './core/events'
import { initView } from './render/view'
import { loadSettings, settings } from './save/settings'
import { latestSlot, loadSave, writeSave, adoptCloud, type Slot } from './save/save'
import { newState, setState, state } from './narrative/state'
import { bindGame, startChapter, runSteps } from './narrative/script'
import { ui } from './ui/ui'
import { mountHud, setHudVisible, showObjective, updatePrompt, hudActions } from './ui/hud'
import { openJournal } from './ui/journal'
import { openBoard, boardOpen } from './ui/board'
import { applySettingsToDom, openPause, showTitle } from './ui/menus'
import { playIntro } from './cinematics/scenes'
import { platform } from './platform'
import { audio } from './audio/engine'
import { ambience } from './audio/ambience'
import { music } from './audio/music'
import { t } from './i18n/i18n'
import { h, uiRoot } from './ui/dom'
import { camera } from './render/camera'
import { rooms } from './content/registry'
import { check } from './narrative/state'
import { toggleLink, give } from './investigation/investigation'

bindGame(game)
let closeTitle: (() => void) | null = null
let menuOpen = false

async function boot() {
  loadSettings()
  const loading = h('div', { class: 'loading' }, h('div', {}, 'CASE №67'), h('div', { class: 'bar' }, h('i')))
  uiRoot().append(loading)
  const bar = loading.querySelector('i')!
  await platform.init().catch(() => {})
  bar.style.width = '40%'
  if (settings.lang === 'auto') { const pl = platform.preferredLang(); if (pl) settings.lang = pl }
  applySettingsToDom()
  if (platform.cloudLoad) adoptCloud(await platform.cloudLoad())
  initView(document.getElementById('world') as HTMLCanvasElement)
  input.attach()
  input.touchMode = matchMedia('(pointer: coarse)').matches
  document.getElementById('app')!.classList.toggle('touch', input.touchMode)
  window.addEventListener('pointerdown', (e) => { const touch = e.pointerType === 'touch'; if (touch !== input.touchMode) { input.touchMode = touch; document.getElementById('app')!.classList.toggle('touch', touch) } }, { capture: true })
  ui.mount()
  mountHud()
  game.initPlayer()
  bar.style.width = '100%'
  await document.fonts?.ready
  loading.remove()
  // unlock audio on first gesture (autoplay policy)
  const unlock = () => { audio.unlock(); if (!game.active && music.state === 'none') music.play('title') }
  window.addEventListener('pointerdown', unlock, { capture: true })
  window.addEventListener('keydown', unlock, { capture: true })
  platform.onPauseChange((p) => {
    audio.setPaused(p, true)
    if (p) { if (game.active) writeSave('auto'); game.paused = true; platform.gameplayStop() }
    else { game.paused = menuOpen; if (game.active && !menuOpen) platform.gameplayStart() }
  })
  platform.onBack(() => {
    const top = [...document.querySelectorAll<HTMLElement>('.panel-bg')].pop()
    if (top) { top.querySelector<HTMLButtonElement>('header .icon-btn')?.click(); return }
    if (boardOpen()) { window.dispatchEvent(new KeyboardEvent('keydown', { code: 'Escape' })); return }
    if (game.active) { void pause(); return }
    platform.exit?.()
  })
  bus.on('room:entered', ({ id }) => { state.seen[`room.${id}`] = true })
  bus.on('settings:changed', () => applySettingsToDom())
  hudActions.journal = () => { if (canOpenMenu()) void withMenu(() => openJournal()) }
  hudActions.board = () => { if (canOpenMenu()) void withMenu(() => openBoard()) }
  hudActions.pause = () => { if (game.active) void pause() }
  loop()
  showWorldBackdrop()
  closeTitle = showTitle({ continue: () => { const s = latestSlot(); if (s) void startFromSave(s) }, newGame: (s) => void newGame(s), load: (s) => void startFromSave(s), credits: () => void ui.credits() })
  platform.ready()
  ;(window as unknown as { __case67: unknown }).__case67 = { game, state: () => state, runSteps, startChapter, rooms, check, writeSave, loadSave, toggleLink, give }
}

/** The title screen sits on top of the real engine: a rainy street, slowly panning. */
function showWorldBackdrop() {
  game.enterRoom('kettle_st', 'menu')
  game.active = true
  game.busy++
  game.player.hidden = true
  void camera.pan(camera.x + 120, camera.y, 40000)
}

function canOpenMenu() { return game.active && !game.busy && !menuOpen && !document.querySelector('.panel-bg, #board, #choices, .card-screen, #intro') }
async function withMenu(fn: () => Promise<void>) {
  menuOpen = true; game.paused = true; platform.gameplayStop()
  try { await fn() } finally { menuOpen = false; game.paused = false; platform.gameplayStart(); ui.autosaveSoon() }
}
async function pause() {
  if (menuOpen || document.querySelector('#intro, .card-screen, .chapter-done, #credits')) return
  await withMenu(() => new Promise<void>((resolve) => {
    void openPause({
      resume: resolve,
      journal: () => { resolve(); setTimeout(() => hudActions.journal(), 300) },
      board: () => { resolve(); setTimeout(() => hudActions.board(), 300) },
      title: () => { resolve(); location.reload() },
    })
  }))
}

async function beginPlay() {
  closeTitle?.(); closeTitle = null
  camera.release()
  game.busy = 0
  game.active = true
  game.player.hidden = false
  setHudVisible(true)
  platform.gameplayStart()
}
async function newGame(slot: Slot) {
  audio.unlock()
  setState(newState())
  state.vars.slot = ['auto', 's1', 's2', 's3'].indexOf(slot)
  try { if (localStorage.getItem('case67.konami')) state.eggs.push('konami') } catch { /* ignore */ }
  closeTitle?.(); closeTitle = null
  game.active = false
  await playIntro(true)
  await beginPlay()
  if (slot !== 'auto') writeSave(slot)
  await startChapter(1)
}
async function startFromSave(slot: Slot) {
  audio.unlock()
  if (!loadSave(slot)) { ui.toast(t('menu.loadFailed'), 'note'); return }
  await ui.fade(true, 400)
  await beginPlay()
  const r = rooms[state.room] ? state.room : 'hotel_room'
  game.enterRoom(r, [state.pos.x, state.pos.y, state.pos.dir])
  if (game.room!.blocked(state.pos.x - 5, state.pos.y - 4, 10, 5)) game.enterRoom(r, Object.keys(rooms[r].spawns)[0])
  showObjective(true)
  await ui.fade(false, 500)
  game.active = true
}

let last = performance.now()
function loop() {
  const now = performance.now()
  let dt = (now - last) / 1000
  last = now
  if (dt > 0.1) dt = 0.1
  if (!game.paused) {
    if (game.active && !game.busy && !menuOpen) {
      if (input.consume('journal')) hudActions.journal()
      else if (input.consume('board')) hudActions.board()
      else if (input.consume('pause')) hudActions.pause()
    }
    game.update(dt)
    ambience.update(dt)
  }
  game.draw()
  updatePrompt(game.focus, !!game.busy || menuOpen || input.worldBlocked)
  input.endFrame()
  requestAnimationFrame(loop)
}

window.addEventListener('beforeunload', () => { if (game.active && state.chapter > 0 && !closeTitle) writeSave('auto') })
void boot()
