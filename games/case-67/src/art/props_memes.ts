// Sprites for the meme easter eggs: small, readable, 2-frame bob so they catch the eye. Same palette as the world.
import { P, shade } from './palette'
import { box, circleRing, defineProp, ellipse, hline, px, rect, vline } from './props'
import type { Ctx } from './pixel'

type Draw = (c: Ctx, f: number) => void
const W = 18, H = 18
function meme(name: string, draw: Draw) {
  defineProp(`meme_${name}`, { w: W, h: H, fw: 0, fh: 0, layer: 'obj', solid: false, frames: 2, draw: (c, f) => {
    ellipse(c, 9, 16, 6, 1, 'rgba(0,0,0,0.35)')
    c.save(); c.translate(0, f ? -1 : 0); draw(c, f); c.restore()
  } })
}
const eye = (c: Ctx, x: number, y: number) => { px(c, x, y, P.ink0) }
const shades = (c: Ctx, x: number, y: number, w = 6) => { rect(c, x, y, w, 2, P.ink0); px(c, x + 1, y, P.blu5) }
const fedora = (c: Ctx, x: number, y: number, k: string = P.ink2) => { rect(c, x + 1, y - 3, 5, 3, k); hline(c, x - 1, y, 9, k); hline(c, x + 1, y - 1, 5, P.red2) }
const crown = (c: Ctx, x: number, y: number) => { rect(c, x, y - 2, 6, 2, P.amb3); px(c, x, y - 3, P.amb4); px(c, x + 3, y - 3, P.amb4); px(c, x + 5, y - 3, P.amb4) }

// birds
function pigeon(c: Ctx, acc: string) {
  ellipse(c, 9, 11, 5, 4, P.grey3); ellipse(c, 12, 7, 3, 3, P.grey4); px(c, 13, 6, P.ink0); rect(c, 15, 7, 2, 1, P.amb2)
  rect(c, 11, 9, 3, 1, P.teal2); hline(c, 4, 10, 3, P.grey2); vline(c, 8, 15, 1, P.red3); vline(c, 10, 15, 1, P.red3)
  if (acc === 'spy') { shades(c, 11, 6, 5); fedora(c, 10, 4) }
  if (acc === 'crown') crown(c, 10, 4)
  if (acc === 'muscle') { ellipse(c, 6, 10, 2, 2, P.grey4); ellipse(c, 12, 11, 2, 2, P.grey4) }
  if (acc === 'heart') { px(c, 15, 2, P.red4); px(c, 17, 2, P.red4); rect(c, 15, 3, 3, 1, P.red4); px(c, 16, 4, P.red4) }
  if (acc === 'mail') { box(c, 2, 12, 6, 4, P.pap1); hline(c, 2, 13, 6, P.pap3) }
  if (acc === 'jaw') { rect(c, 11, 9, 5, 2, P.grey5) }
  if (acc === 'paper') { box(c, 1, 6, 7, 6, P.pap0); hline(c, 2, 8, 5, P.grey3); hline(c, 2, 10, 4, P.grey3) }
}
for (const a of ['plain', 'spy', 'crown', 'muscle', 'heart', 'mail', 'jaw', 'paper']) meme(`pigeon_${a}`, (c) => pigeon(c, a))
meme('goose', (c) => { ellipse(c, 8, 12, 5, 3, P.grey5); vline(c, 12, 4, 7, P.grey5); vline(c, 13, 4, 7, P.grey5); ellipse(c, 13, 4, 2, 2, P.grey5); rect(c, 15, 4, 2, 1, P.amb3); eye(c, 13, 3); rect(c, 1, 9, 4, 3, P.wood1) })
meme('duck_knife', (c) => { ellipse(c, 8, 12, 5, 3, P.amb3); ellipse(c, 11, 7, 3, 3, P.amb3); eye(c, 12, 6); rect(c, 14, 7, 2, 1, P.red4); hline(c, 3, 9, 5, P.grey4); px(c, 2, 9, P.wood1) })
meme('penguin', (c) => { ellipse(c, 9, 10, 4, 6, P.ink2); ellipse(c, 9, 11, 2, 4, P.grey5); eye(c, 8, 6); px(c, 10, 6, P.amb3); rect(c, 7, 16, 2, 1, P.amb3); rect(c, 10, 16, 2, 1, P.amb3) })
// cats & co
function cat(c: Ctx, body: string, acc: string) {
  ellipse(c, 9, 12, 5, 4, body); ellipse(c, 9, 7, 4, 3, body); px(c, 6, 3, body); px(c, 6, 4, body); px(c, 12, 3, body); px(c, 12, 4, body)
  eye(c, 7, 7); eye(c, 11, 7); px(c, 9, 8, P.red3); vline(c, 15, 8, 6, body)
  if (acc === 'sad') { px(c, 7, 8, P.blu5); px(c, 11, 8, P.blu5); px(c, 7, 9, P.blu5) }
  if (acc === 'glasses') shades(c, 6, 6, 7)
  if (acc === 'banana') { rect(c, 4, 9, 10, 7, P.amb4); hline(c, 4, 9, 10, P.amb3); rect(c, 8, 3, 2, 2, P.grn3) }
  if (acc === 'bread') { box(c, 3, 9, 12, 7, P.wood4); rect(c, 4, 10, 10, 5, P.pap1) }
  if (acc === 'cucumber') { rect(c, 1, 12, 5, 2, P.grn3); px(c, 7, 4, P.amb4); px(c, 11, 4, P.amb4) }
  if (acc === 'bucket') { box(c, 4, 10, 10, 6, P.grey3) }
  if (acc === 'lamp') { rect(c, 5, 0, 8, 2, P.amb4) }
  if (acc === 'mic') { vline(c, 14, 6, 6, P.ink2); ellipse(c, 14, 5, 1, 1, P.grey3) }
}
for (const [n, b, a] of [['cat', P.grey2, ''], ['cat_sad', P.pap2, 'sad'], ['cat_glasses', P.ink3, 'glasses'], ['cat_banana', P.pap1, 'banana'], ['cat_bread', P.wood3, 'bread'], ['cat_cucumber', P.grey3, 'cucumber'], ['cat_bucket', P.amb2, 'bucket'], ['cat_lamp', P.grey4, 'lamp'], ['cat_mic', P.pap2, 'mic']] as const) meme(n, (c) => cat(c, b, a))
meme('floppa', (c) => { cat(c, P.wood4, ''); rect(c, 5, 1, 2, 3, P.ink2); rect(c, 12, 1, 2, 3, P.ink2); rect(c, 7, 9, 5, 1, P.pap1) })
meme('quadro_mask', (c) => { ellipse(c, 9, 10, 6, 5, P.grey5); rect(c, 3, 4, 3, 4, P.grey5); rect(c, 12, 4, 3, 4, P.grey5); rect(c, 4, 5, 1, 2, P.red4); rect(c, 13, 5, 1, 2, P.red4); eye(c, 7, 9); eye(c, 11, 9); px(c, 9, 11, P.red3); hline(c, 2, 15, 14, P.wood2) })
// mammals
function capy(c: Ctx, acc: string) { box(c, 3, 8, 12, 7, P.wood3); rect(c, 11, 6, 6, 6, P.wood3); eye(c, 14, 8); rect(c, 16, 9, 1, 2, P.wood1); vline(c, 4, 15, 2, P.wood1); vline(c, 13, 15, 2, P.wood1)
  if (acc === 'orange') { ellipse(c, 14, 4, 2, 2, P.red4); px(c, 14, 2, P.grn3) }
  if (acc === 'chill') { hline(c, 13, 8, 3, P.ink1) } }
meme('capybara', (c) => capy(c, 'chill')); meme('capy_orange', (c) => capy(c, 'orange'))
function dog(c: Ctx, body: string, acc: string) { ellipse(c, 9, 12, 5, 4, body); ellipse(c, 11, 6, 4, 3, body); px(c, 9, 3, body); px(c, 13, 3, body); ellipse(c, 12, 7, 2, 1, P.pap0); eye(c, 10, 5); eye(c, 13, 5); px(c, 14, 7, P.ink0)
  if (acc === 'sweater') { rect(c, 4, 10, 10, 5, P.grey4); hline(c, 4, 12, 10, P.grey3) }
  if (acc === 'bat') { vline(c, 3, 3, 10, P.wood3); rect(c, 2, 2, 3, 3, P.wood4) }
  if (acc === 'hat') fedora(c, 9, 3) }
meme('dog_chill', (c) => dog(c, P.wood4, 'sweater')); meme('shiba', (c) => dog(c, P.amb2, 'hat')); meme('shiba_bonk', (c) => dog(c, P.amb2, 'bat'))
function hamster(c: Ctx, acc: string) { ellipse(c, 9, 11, 6, 5, P.amb2); ellipse(c, 9, 12, 4, 3, P.pap1); rect(c, 5, 5, 2, 2, P.amb1); rect(c, 11, 5, 2, 2, P.amb1)
  if (acc === 'eyes') { ellipse(c, 7, 9, 2, 2, P.ink0); ellipse(c, 11, 9, 2, 2, P.ink0); px(c, 7, 8, P.grey5); px(c, 11, 8, P.grey5) } else { eye(c, 7, 9); eye(c, 11, 9) }
  if (acc === 'phone') { box(c, 12, 9, 5, 7, P.ink2); rect(c, 13, 10, 3, 4, P.blu5) } }
meme('hamster_eyes', (c) => hamster(c, 'eyes')); meme('hamster_phone', (c) => hamster(c, 'phone'))
function beaver(c: Ctx, acc: string) { ellipse(c, 9, 10, 4, 5, P.wood2); ellipse(c, 9, 5, 3, 3, P.wood2); eye(c, 8, 4); eye(c, 10, 4); rect(c, 8, 7, 2, 2, P.pap0); ellipse(c, 9, 15, 5, 1, P.wood0)
  if (acc === 'mask') { rect(c, 6, 3, 7, 2, P.ink1); eye(c, 8, 4) }
  if (acc === 'yell') { rect(c, 8, 6, 3, 3, P.red0) } }
meme('beaver_yell', (c) => beaver(c, 'yell')); meme('beaver_bandit', (c) => beaver(c, 'mask'))
meme('raccoon', (c) => { ellipse(c, 9, 11, 5, 4, P.grey2); ellipse(c, 9, 6, 4, 3, P.grey2); rect(c, 6, 5, 7, 2, P.ink1); eye(c, 7, 5); eye(c, 11, 5); for (let i = 0; i < 4; i++) px(c, 15, 9 + i, i % 2 ? P.ink2 : P.grey3); ellipse(c, 4, 12, 2, 2, P.pap0) })
meme('hedgehog', (c) => { ellipse(c, 9, 11, 6, 4, P.wood1); for (let i = 0; i < 9; i++) px(c, 4 + i, 7 - (i % 2), P.wood0); ellipse(c, 14, 12, 2, 2, P.skin2); eye(c, 14, 11); ellipse(c, 9, 11, 7, 5, 'rgba(200,205,215,0.12)') })
meme('monkey', (c) => { ellipse(c, 9, 11, 4, 4, P.wood2); ellipse(c, 9, 6, 4, 3, P.wood2); ellipse(c, 9, 7, 2, 2, P.skin1); eye(c, 8, 6); eye(c, 10, 6); px(c, 4, 6, P.skin1); px(c, 14, 6, P.skin1) })
meme('monkey_banana', (c) => { rect(c, 4, 4, 10, 12, P.amb4); hline(c, 4, 4, 10, P.amb3); ellipse(c, 9, 7, 3, 2, P.wood2); eye(c, 8, 7); eye(c, 10, 7); vline(c, 9, 1, 3, P.grn3) })
meme('elephant_cactus', (c) => { ellipse(c, 9, 10, 5, 4, P.grn3); for (let i = 0; i < 5; i++) px(c, 5 + i * 2, 8, P.grn5); rect(c, 13, 10, 2, 5, P.grn3); rect(c, 4, 13, 2, 3, P.amb3); rect(c, 12, 13, 2, 3, P.amb3); eye(c, 12, 9) })
meme('gnome', (c) => { rect(c, 6, 9, 6, 6, P.blu3); ellipse(c, 9, 8, 3, 2, P.skin1); rect(c, 7, 9, 4, 3, P.grey5); for (let i = 0; i < 5; i++) hline(c, 9 - Math.floor(i / 2), 6 - i, 1 + i, P.red3); eye(c, 8, 7); eye(c, 10, 7) })
// brainrot-style parodies
meme('shark_shoes', (c) => { ellipse(c, 9, 8, 7, 3, P.blu4); ellipse(c, 9, 9, 6, 1, P.grey5); px(c, 8, 4, P.blu4); px(c, 8, 5, P.blu4); eye(c, 13, 7); hline(c, 12, 9, 3, P.ink0); box(c, 4, 12, 4, 3, P.grey5); box(c, 10, 12, 4, 3, P.grey5); hline(c, 4, 14, 4, P.blu5); hline(c, 10, 14, 4, P.blu5) })
meme('croc_plane', (c) => { rect(c, 2, 8, 14, 4, P.grn3); rect(c, 14, 9, 3, 2, P.grn2); eye(c, 13, 8); hline(c, 6, 6, 6, P.grey3); hline(c, 6, 13, 6, P.grey3); rect(c, 1, 7, 2, 2, P.grey2); for (let i = 3; i < 14; i += 3) px(c, i, 8, P.grn5) })
meme('log_bat', (c) => { box(c, 5, 3, 7, 12, P.wood3); for (let y = 5; y < 14; y += 3) hline(c, 6, y, 5, P.wood2); eye(c, 7, 6); eye(c, 10, 6); hline(c, 7, 9, 4, P.ink1); vline(c, 14, 2, 11, P.wood4); rect(c, 13, 1, 3, 3, P.wood4) })
meme('cup_ballerina', (c) => { box(c, 5, 4, 8, 6, P.grey5); rect(c, 6, 4, 6, 2, P.wood1); eye(c, 7, 7); eye(c, 10, 7); for (let i = 0; i < 12; i++) px(c, 3 + i, 11 + (i % 2), P.red4); vline(c, 8, 12, 4, P.skin1); vline(c, 10, 12, 4, P.skin1) })
meme('cup_hood', (c) => { box(c, 5, 6, 8, 8, P.pap1); rect(c, 6, 6, 6, 2, P.wood1); rect(c, 4, 2, 10, 5, P.ink2); rect(c, 6, 4, 6, 2, P.ink0); px(c, 7, 5, P.red4); px(c, 10, 5, P.red4); hline(c, 13, 10, 3, P.grey4) })
meme('tractor', (c) => { box(c, 3, 7, 10, 5, P.red3); box(c, 9, 3, 5, 5, P.red2); rect(c, 10, 4, 3, 2, P.blu5); ellipse(c, 5, 13, 3, 3, P.ink2); ellipse(c, 13, 13, 2, 2, P.ink2); eye(c, 4, 9) })
// objects
meme('dumpling', (c) => { ellipse(c, 9, 11, 6, 3, P.pap0); for (let i = 0; i < 5; i++) px(c, 5 + i * 2, 8 + (i % 2), P.pap2); eye(c, 7, 11); eye(c, 11, 11) })
meme('chocolate', (c) => { box(c, 3, 6, 12, 8, P.wood1); for (let x = 5; x < 14; x += 3) vline(c, x, 7, 6, P.wood0); rect(c, 3, 12, 12, 2, P.grn4); hline(c, 3, 5, 12, P.amb3) })
meme('shawarma', (c) => { box(c, 5, 3, 8, 12, P.pap1); rect(c, 6, 2, 6, 3, P.grn3); px(c, 7, 2, P.red4); px(c, 10, 2, P.red3); hline(c, 5, 9, 8, P.pap2) })
meme('bento', (c) => { box(c, 3, 9, 12, 6, P.pap0); ellipse(c, 9, 9, 5, 3, P.plum2); hline(c, 6, 9, 6, P.pap0); rect(c, 3, 8, 12, 1, P.grey5) })
meme('matcha', (c) => { box(c, 6, 5, 6, 10, P.grey5); rect(c, 7, 6, 4, 6, P.grn4); vline(c, 10, 1, 5, P.grn2) })
meme('can', (c) => { box(c, 6, 4, 6, 11, P.blu4); hline(c, 6, 7, 6, P.amb3); px(c, 8, 9, P.amb4); px(c, 9, 10, P.amb4); px(c, 8, 11, P.amb4) })
meme('brick_phone', (c) => { box(c, 6, 3, 6, 12, P.grey1); rect(c, 7, 5, 4, 3, P.grn4); for (let y = 9; y < 14; y += 2) hline(c, 7, y, 4, P.grey3); vline(c, 10, 0, 3, P.ink2) })
meme('spinner', (c, f) => { const a = f ? 0.6 : 0; for (let i = 0; i < 3; i++) { const r = a + (i * Math.PI * 2) / 3; ellipse(c, 9 + Math.cos(r) * 4, 10 + Math.sin(r) * 3, 2, 2, P.blu4) } ellipse(c, 9, 10, 1, 1, P.grey5) })
meme('tamagotchi', (c) => { ellipse(c, 9, 10, 5, 6, P.plum2); rect(c, 6, 7, 6, 4, P.grn5); px(c, 8, 8, P.ink1); px(c, 10, 9, P.ink1); px(c, 7, 13, P.amb3); px(c, 9, 14, P.amb3); px(c, 11, 13, P.amb3) })
meme('popit', (c) => { box(c, 3, 7, 12, 8, P.red4); for (let y = 8; y < 14; y += 3) for (let x = 5; x < 14; x += 3) ellipse(c, x, y, 1, 1, shade(P.red4, -0.25)) })
meme('squish', (c) => { ellipse(c, 9, 11, 6, 4, P.red3); ellipse(c, 7, 9, 2, 1, P.red4); rect(c, 8, 6, 3, 2, P.grn3); eye(c, 7, 11); eye(c, 11, 11) })
meme('plush_monster', (c) => { ellipse(c, 9, 10, 5, 5, P.wood4); rect(c, 5, 2, 2, 5, P.wood4); rect(c, 11, 2, 2, 5, P.wood4); eye(c, 7, 9); eye(c, 11, 9); for (let i = 0; i < 5; i++) px(c, 7 + i, 12, i % 2 ? P.grey5 : P.ink1) })
meme('rock_eyes', (c) => { ellipse(c, 9, 11, 6, 4, P.grey2); ellipse(c, 7, 10, 1, 1, P.grey5); ellipse(c, 11, 10, 1, 1, P.grey5); eye(c, 7, 10); eye(c, 11, 10) })
meme('potato_eyes', (c) => { ellipse(c, 9, 11, 5, 4, P.wood4); ellipse(c, 7, 10, 2, 2, P.grey5); ellipse(c, 11, 10, 2, 2, P.grey5); eye(c, 7, 10); eye(c, 11, 10); px(c, 9, 13, P.wood1) })
meme('dirt_cube', (c) => { box(c, 4, 5, 10, 10, P.wood2); rect(c, 4, 5, 10, 3, P.grn3); for (let i = 0; i < 6; i++) px(c, 5 + ((i * 3) % 9), 9 + (i % 3) * 2, P.wood1) })
meme('trophy', (c) => { rect(c, 6, 3, 6, 6, P.amb3); px(c, 5, 4, P.amb3); px(c, 12, 4, P.amb3); vline(c, 9, 9, 3, P.amb2); rect(c, 6, 12, 6, 3, P.wood2); px(c, 8, 4, P.amb5) })
meme('skull_glasses', (c) => { ellipse(c, 9, 8, 5, 5, P.grey5); rect(c, 6, 12, 6, 3, P.grey5); shades(c, 5, 7, 8); vline(c, 7, 13, 2, P.ink2); vline(c, 10, 13, 2, P.ink2) })
meme('jaw_statue', (c) => { rect(c, 5, 12, 8, 4, P.grey3); ellipse(c, 9, 7, 4, 5, P.grey4); rect(c, 5, 8, 8, 4, P.grey4); hline(c, 6, 10, 6, P.grey3); eye(c, 7, 6); eye(c, 11, 6) })
meme('waiting_blob', (c) => { ellipse(c, 9, 10, 6, 6, P.grey3); ellipse(c, 6, 6, 2, 2, P.grey3); ellipse(c, 12, 6, 2, 2, P.grey3); hline(c, 6, 8, 2, P.ink2); hline(c, 10, 8, 2, P.ink2); ellipse(c, 9, 12, 3, 1, P.grey2) })
meme('cassette', (c) => { box(c, 2, 6, 14, 8, P.ink3); rect(c, 4, 7, 10, 3, P.red3); ellipse(c, 6, 11, 1, 1, P.grey3); ellipse(c, 12, 11, 1, 1, P.grey3) })
meme('mug', (c) => { box(c, 5, 6, 8, 9, P.grey5); vline(c, 13, 8, 4, P.grey4); rect(c, 6, 9, 6, 2, P.amb3); px(c, 8, 8, P.red3) })
meme('laptop', (c) => { box(c, 3, 4, 12, 8, P.grey2); rect(c, 4, 5, 10, 6, P.blu3); hline(c, 5, 7, 6, P.grey5); rect(c, 2, 12, 14, 2, P.grey3) })
meme('sign', (c) => { vline(c, 9, 6, 10, P.wood1); box(c, 2, 1, 14, 7, P.pap1); hline(c, 4, 3, 10, P.ink3); hline(c, 4, 5, 7, P.ink3) })
meme('note', (c) => { box(c, 4, 8, 10, 7, P.pap0); hline(c, 5, 10, 8, P.grey3); hline(c, 5, 12, 6, P.grey3); px(c, 12, 9, P.red3) })
meme('vent', (c) => { box(c, 3, 6, 12, 9, P.grey1); for (let y = 8; y < 14; y += 2) hline(c, 4, y, 10, P.ink3); ellipse(c, 9, 10, 2, 2, P.red3); rect(c, 9, 9, 2, 1, P.blu5) })
meme('portrait6', (c) => { box(c, 3, 2, 12, 13, P.amb1); rect(c, 5, 4, 8, 9, P.blu3); ellipse(c, 9, 6, 2, 2, P.skin1); for (let i = 0; i < 6; i++) vline(c, 6 + i, 11, 2, P.skin1) })
meme('crab', (c) => { ellipse(c, 9, 11, 5, 3, P.red3); rect(c, 2, 6, 3, 3, P.red4); rect(c, 13, 6, 3, 3, P.red4); eye(c, 7, 9); eye(c, 11, 9); for (let i = 0; i < 3; i++) { px(c, 4 - i, 13 + i, P.red3); px(c, 14 + i, 13 + i, P.red3) } })
meme('frog_hat', (c) => { ellipse(c, 9, 11, 5, 4, P.grn3); ellipse(c, 7, 8, 2, 2, P.grn3); ellipse(c, 11, 8, 2, 2, P.grn3); eye(c, 7, 8); eye(c, 11, 8); ellipse(c, 9, 5, 5, 2, P.red3); px(c, 7, 4, P.grey5); px(c, 11, 5, P.grey5) })
meme('snail', (c) => { ellipse(c, 10, 10, 4, 4, P.wood4); circleRing(c, 10, 10, 2, P.wood2); rect(c, 3, 13, 10, 2, P.pap2); vline(c, 4, 9, 4, P.pap2); px(c, 4, 8, P.ink0) })
export const MEME_SPRITES = true
