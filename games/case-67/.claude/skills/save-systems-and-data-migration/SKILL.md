---
name: save-systems-and-data-migration
description: Use when touching CASE №67's saves - 3 manual slots + autosave in localStorage, JSON with version + checksum + backup copy, migrations between versions, storage adapters, optional Yandex cloud saves. Triggers - "save", "load", "autosave", "slot", "continue", "corrupt save", "migration", "save version", "player.setData", "cloud save".
---

# Save Systems & Data Migration (CASE №67)

## 1. Purpose
Never lose or break a player's investigation: robust saves that survive crashes, app kills,
updates and platform quirks, with forward migrations for every format change.

## 2. When to use
- Adding/removing/renaming any field in `GameState`.
- Implementing save UI, autosave triggers or cloud sync.
- Investigating "my save disappeared/crashes on load".

## 3. Tasks it solves
- Envelope: `{ version, savedAt, chapter, room, playtimeSec, locale, checksum, data }`.
- Keys: `case67.slot.1..3`, `case67.auto`, each with `.bak` backup copy; `case67.settings` separate.
- Checksum (e.g. FNV-1a/CRC32 over the canonical JSON of `data`).
- Migration chain `migrations[v] : (data_v) => data_v+1`.
- Storage adapter interface (`get/set/remove/keys`) with localStorage default and optional Yandex
  `player.setData/getData` cloud mirror.

## 4. Step-by-step method
1. Serialise only canonical state (flags, evidence ids, board pins/links/theories, dialogue visited,
   chapter, room, position, facing, settings refs). No caches, no DOM, no derived data.
2. Write order: serialise → compute checksum → copy current primary to `.bak` → write primary →
   read back and verify checksum. On failure keep `.bak`, show non-blocking error.
3. Load order: read primary → parse → verify checksum → migrate to current version → validate
   (ids exist via content registry) → else try `.bak` → else report corrupted slot (do not delete).
4. Version bump for every schema change; write `migrate_N_to_N+1` + a fixture JSON of version N in
   `tests/unit/fixtures/saves/`.
5. Autosave on: room change, chapter start, after deduction, before final report, on pause/hidden/
   Android `appStateChange` inactive. Throttle to ≥ 10 s except lifecycle events.
6. Never autosave mid-cutscene step or mid-dialogue node unless state is resumable.
7. Cloud (Yandex): on load pick newest by `savedAt` between local and cloud; on save debounce
   `player.setData` (rate-limited); failure must never block local save.
8. Handle quota errors (`QuotaExceededError`) and private mode gracefully.

## 5. Quality rules
- Loading an old save never throws to the user; worst case a clear message + backup offer.
- Migrations are pure, idempotent per step, and never skip versions.
- Removed content ids in old saves are dropped with a log, not a crash.
- Settings are stored separately and survive save deletion.

## 6. Common mistakes
- Changing state shape without bumping version.
- Writing primary before backup → crash mid-write leaves nothing.
- Checksum over non-canonical JSON (key order changes → false corruption).
- Saving `Map`/`Set` directly (becomes `{}`).
- Calling `localStorage` outside the adapter; awaiting cloud saves on app pause.

## 7. Tools & tech
- `src/save/{envelope,checksum,migrations,storage,saveManager}.ts`, `src/platform/*` storage adapters.
- vitest with an in-memory storage adapter; Playwright for real localStorage persistence.
- Installed `save-systems` skill for general patterns.

## 8. How to verify
- Unit: round-trip save/load equality; every fixture version migrates to current and validates;
  corrupted primary falls back to `.bak`; checksum mismatch detected; quota error handled.
- e2e: play → save slot 2 → reload page → load → same room/evidence/board.
- Simulate kill: write half JSON to primary → loads from backup.

## 9. Definition of done
- Version bumped, migration + fixture + tests added, backup/checksum path verified,
  autosave triggers fire on all lifecycle events, old saves load.
