# CASE №67 — Art Bible

## 1. Palette
One master palette (`src/art/palette.ts`, ~60 colours in ramps): inks (near-black blues), greys, woods, reds (brick,
blood-free alarm), ambers (lamp light), greens (institutional paint), night blues, skins, papers, teal, plum. Every sprite,
tile, portrait and close-up is painted from it; shades derive with `shade()` only.

## 2. Environment colours
Night streets: ink/blue ground, red-brown brick, amber pools. Interiors: warm wood + one muted wall colour per place
(hotel green, lobby oxblood, precinct brown panels, archive paper, hospital tile green). Danger zones (mill, basement):
desaturated greys, flashlight only. Daytime (market, St Brigid's yard) — grey-blue drizzle, lower darkness.

## 3. Character colours
Hero: cool grey coat `#3f434e`, darker hat; the only figure whose face is always a shadow. NPCs carry one signature colour:
Nora green, Martha red scarf, Brandt police blue, Morrow green suit, Iris plum, Fenn white coat, Owen tan, Gus brown work
jacket, Daniel — the hero's coat one step darker.

## 4. Lighting
Darkness overlay (0.55–0.94) tinted per room; lights cut soft radial holes (3 stops) and add a warm/cold additive glow.
Lamps flicker by deterministic noise; rare brown-outs. Flashlight is a 50° cone from the hero. Every room has at least
one readable light pool; no room is uniformly lit.

## 5. Shadows
Contact shadows under actors (2-row ellipse), AO under walls and beside wall columns baked into floors, dark bottom/right
edges on furniture (`box()`), props' own shading from top-left.

## 6. Weather
Rain: 260 screen-space streaks + world splashes + occasional lightning (disabled with "reduce flicker"); drizzle 90; fog:
tiled noise layer under the lighting so lamps light the fog. Wet asphalt gets cold highlights.

## 7. Architecture
3/4 view: walls show a 32-px face (two tile rows) with a dark cap row; brick, wallpaper, panels, plaster, tile, concrete,
metal, stone, fence styles. 1970s industrial: cast-iron, brick, enamel signs, phone booths, kiosks, sedans with chrome.

## 8. Proportions
Tiles 16 px. Characters 16×24 (head 6, torso 9–10, legs 5), bottom-centre anchor, 1-px dark outline at 75 %. Furniture
scaled to the character (desk 32×22, door 16×28, bed 24×34). Portraits 40×48 shown at 3× in dialogue.

## 9. Detail
Every room has: one focal piece, 3–6 story objects, ambient clutter (papers, cups, ashtrays), a light source and one
"wrong" detail that rewards looking (empty hook, cut-out photo, wet footprints).

## 10. UI style
Archive noir: near-black panels with thin warm hairlines; paper (#e8dcc0) for documents and cards; red stamp accents.
Type: Old Standard TT (headlines), PT Serif (prose), PT Mono (typed documents/HUD), Oswald (labels). One easing curve,
three durations (140/320/640 ms). Colour is never the only signal (icons § ✶ ≠ ✓, text states).

## 11. Interaction effects
Context prompt only for the object in front of the hero; optional subtle dots ("Явные подсказки"). Pick-up = act pose +
paper sound + toast card sliding in. Board: pin pop, thread draws in 420 ms, conclusion card flashes once.

## 12. Cutscene language
Same assets as gameplay; letterbox bars; slow pans with ease-in-out; fades through black between scenes; title cards
on black with a typewriter bell; the mirror scene is the only full-screen close-up (paper strips torn by the player,
steam hides the face). The opening sequence is an archive desk: folder, typewriter, clippings, polaroids, red stamp "67".
