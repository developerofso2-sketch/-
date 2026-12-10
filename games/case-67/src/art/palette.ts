// CASE №67 master palette (see docs/ART_BIBLE.md). Every sprite is painted from these.
export const P = {
  ink0: '#0b0c0f', ink1: '#15161b', ink2: '#1f2128', ink3: '#2a2d36',
  grey0: '#3a3e49', grey1: '#4f5461', grey2: '#6b7080', grey3: '#8d92a0', grey4: '#b4b8c2', grey5: '#d9dbe0',
  wood0: '#2b1d16', wood1: '#3d2a1f', wood2: '#57402f', wood3: '#75573f', wood4: '#9a7651', wood5: '#c19a6b',
  red0: '#3a1013', red1: '#5c1a1c', red2: '#7a1d1d', red3: '#a8322b', red4: '#d0563d',
  amb0: '#4a3414', amb1: '#6b4a1a', amb2: '#a37321', amb3: '#d9a441', amb4: '#f2d37a', amb5: '#fff1c1',
  grn0: '#18221c', grn1: '#1f2b24', grn2: '#2f4136', grn3: '#46604e', grn4: '#6e8b72', grn5: '#9fb59b',
  blu0: '#0e141d', blu1: '#121a26', blu2: '#1c2a3b', blu3: '#2b3f57', blu4: '#46627f', blu5: '#7393b0', blu6: '#a9c1d6',
  skin0: '#f0cfb2', skin1: '#e0b89a', skin2: '#c8916b', skin3: '#8f5d3e', skin4: '#5e3b28',
  pap0: '#f1e7d0', pap1: '#e8dcc0', pap2: '#c8b48a', pap3: '#9c8a62',
  teal0: '#16302f', teal1: '#23504b', teal2: '#3d7a70',
  plum0: '#241823', plum1: '#3b2638', plum2: '#5a3a55',
} as const
export type PColor = keyof typeof P

export function shade(hex: string, f: number) {
  const n = parseInt(hex.slice(1), 16)
  const r = (n >> 16) & 255, g = (n >> 8) & 255, b = n & 255
  const m = (c: number) => Math.max(0, Math.min(255, Math.round(f < 0 ? c * (1 + f) : c + (255 - c) * f)))
  return `#${((1 << 24) | (m(r) << 16) | (m(g) << 8) | m(b)).toString(16).slice(1)}`
}
export function rgba(hex: string, a: number) {
  const n = parseInt(hex.slice(1), 16)
  return `rgba(${(n >> 16) & 255},${(n >> 8) & 255},${n & 255},${a})`
}
