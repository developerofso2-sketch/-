# Authoring chapters (rooms, evidence, dialogue, scripts)

Read first: `docs/STORY_BIBLE.md` (plot, cast, exact IDs, cross-chapter contract), `src/content/types.ts` (data model),
`src/content/chapters/ch1.ts` + `src/locales/ru/ch1.json` (the reference chapter — copy its patterns).

## Files per chapter
* `src/content/chapters/chN.ts` — data only, calls `register({...})`. Add the import to `src/content/index.ts`.
* `src/locales/ru/chN.json` — every Russian string for that chapter. English (`src/locales/en/chN.json`) is written later.
* New props: `src/art/props_chN.ts` using `defineProp()` from `src/art/props.ts`, imported at the top of chN.ts.
* New evidence art: `src/art/art_chN.ts` using `definePainter()` from `src/art/evidenceArt.ts` (160×120 photos, 96×72 objects).
* Do not edit other chapters' files. If you need a hook in a room you don't own, write it down in your report.

## Rooms
* Grid of 16-px tiles. `#` wall, `.` floor, `,` floor2, `:` floor3, `x` void. All rows equal length.
* 3/4 view: put **3 rows of `#` at the top** (row 0 = roof/cap, rows 1–2 = visible wall face 32 px tall); side columns `#`,
  last row `#`. Exits through the bottom are a gap in the last wall row plus one row of `x`→floor below (see precinct).
* Wall props (`door`, `window*`, `painting`, `poster`, `mirror`, `corkboard`, `sign`, `clock`, `calendar`…) use the
  sprite's **top-left** as (x, y) in tiles: doors at y = 1.25, windows at y ≈ 1.3, small frames at y ≈ 1.5.
* Floor/obj props use the **top-left of the footprint** (collision box, bottom of the sprite). Keep 1 free tile row in
  front of interactables; never block spawns or the path between exits (the validator checks spawns, not paths).
* Small `item_*` props have no collision; place them at the desk's y + 0.1…0.3 so they sit on the surface.
* `dark` 0.55–0.9 (interiors 0.6–0.8, night streets 0.84–0.9), add `lights` or lamp props — every room needs visible
  light pools. `tint` is the darkness colour. `weather`: rain | drizzle | fog | none. `flashlight: true` for pitch-dark places.
* Ambience presets: rain_street, drizzle_street, night_street, day_street, room_rain, room_quiet, office, factory,
  railyard, hospital, archive, basement, wind, river, void. Music: title, investigation, tension, melancholy, daniel,
  mirror, ending, calm, none.
* Props available: see `allProps()` in src/art/props.ts (bed, desk, desk_small, typewriter_desk, table, table_round, chair,
  chair_back, armchair, sofa, wardrobe, cabinet, filing, bookshelf, shelf_archive, boxes, crate, barrel, coatrack, plant,
  radiator, lamp_floor, streetlamp, phone_booth, kiosk, bench, car, trashcan, hydrant, mailbox, tree_bare, fence,
  wire_fence, machine, boiler, pipes, conveyor, train_wagon, signal_box, signal_post, crane_hook, rubble, burnt_beam,
  hospital_bed, curtain, trolley, counter, water_cooler, chair_row, cell_bars, vending, piano, stove, fridge, sink, bathtub,
  tv, radio, jukebox, swing, stairs_down, rug, puddle, manhole, chalk_ring, paper_scatter, blood_stain, shadow_patch,
  window, window_lit, window_dark, window_broken, door, door_glass, door_metal, elevator, painting, portrait_frame, poster,
  wanted, corkboard, clock, mirror, mirror_covered, key_rack, calendar, sign, xray, blackboard, crucifix, logo_rings,
  graffiti67, suitcase, bus_stop, item_paper, item_folder, item_photo, item_cassette, item_key, item_bottle, item_cups,
  item_book, item_box, item_typewriter, item_phone, item_lamp, item_ashtray, item_glove, item_doll, item_badge,
  item_matches, item_ring_mark, item_letter, item_tools, item_flowers, item_coat, item_reel, item_cigarette).
* Evidence art painters: chalk_door, logo_plate, polaroid_back, mill_door, orphan_group, fenn_flash, nine_chairs,
  street_rain, mill_ruins, mirror_covered, scar_mirror (photos); matchbook, cups, glasses, cassette, letters, calendar,
  key67, coin, duck (objects).

## Scripts (Step lists)
`note` (Hale's thought, key), `say` (speaker, key), `dialogue` id, `give` evidence, `effects` (…effects), `wait` ms,
`fade` in|out, `go` room spawn, `move` actor x y [speed], `face` actor dir…, `anim` actor act|talk|none, `cam` pan x y ms /
zoom z ms / follow, `letterbox` true|false, `sfx` name, `music` state, `ambience` preset, `title` n, `card` key, `doc`
evidence (opens viewer), `if` cond then [else], `objective` id, `chapterEnd` n, `npc` id show|hide, `light` id on|off,
`scene` mirror|board|journal|train, `ending` id, `credits`, `autosave`, `toast` key, `choose` promptKey [optKey, steps]….
SFX names: see `src/audio/sfx.ts`.

Conditions: `flag:x`, `!flag:x`, `ev:id`, `studied:id`, `ded:id`, `seen:dlg.<dialogue>.<node>`, `used:<interactId>`,
`var:n>=2`, `trust:nora>=1`, `ch>=3`, `dec:nora=honest`, `egg:id`, arrays = AND, `any(a|b)` = OR.
Effects: `flag:x`, `unflag:x`, `give:ev`, `obj:id`, `var:n+=1`, `trust:nora+=1`, `dec:key=value`, `egg:id`, `hide:npc`, `show:npc`.

## Text keys
* Rooms: `room.<id>.name`, `room.<id>.desc`.
* Interactions without explicit steps show `int.<interactId>`; any key used in `note`/`card`/`choose` must exist.
* Evidence: `ev.<id>.name`, `.desc`, `.time` (optional), document/note/newspaper pages `.p1…pN`, newspaper `.headline`,
  `.stamp` (optional), photo `.caption` + hotspots `.h.<hotspotId>`, testimony `.quote`, audio `.l1…lN`, reinterpretation `.re`.
* Dialogue lines: `dlg.<dialogueId>.<nodeId>.<i>` for each speaker in `who`; choices `dlg.<dialogueId>.<nodeId>.c<i>`.
* Board: `q.<questionId>`, `ded.<id>.title`, `ded.<id>.text`; comparisons `cmp.<key>`; objectives `obj.<id>`;
  chapter `chapter.<n>.title`, `.summary`, `.done`.
* Inline markup: `*italic*`, `**bold**`, `\n` new line.

## Writing rules (RU)
* Natural Russian, no bureaucratese, no AI-story clichés ("в воздухе повисла тишина", "сердце пропустило удар", "что-то
  было не так"). Short sentences for Hale, concrete details, nouns over adjectives.
* Every character has a distinct voice (see the bible). Not everyone is suspicious.
* Don't explain the obvious; let evidence carry facts. No monologues longer than 4 lines unless it is a key scene.
* Hale's face is never described. Never diagnose; never link mental illness to violence.
* Fictional city; no real people, brands or quotes from films.

## Validate
`npm run check:content -- --lang ru` must report no errors for your chapter (references to later chapters are fine only
if the bible lists them). `npx tsc --noEmit` must pass. Look at your rooms: start `npx vite build && npx vite preview
--port 4300` and use the room screenshot script in `tests/e2e/rooms.cjs` (`node tests/e2e/rooms.cjs room_id ...`).

## Adding to rooms you don't own
Use `extendRoom(roomId, { props, triggers, npcs, lights, exits, spawns })` from `src/content/registry.ts` inside your
chapter file (after the owner chapter is imported — chapter files load in order ch1…ch8). Guard everything with
`cond: 'ch>=N'` / `ch=N` so earlier chapters are unaffected.
