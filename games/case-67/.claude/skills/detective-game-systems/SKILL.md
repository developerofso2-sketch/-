---
name: detective-game-systems
description: Use when building or tuning CASE №67's investigation mechanics - evidence collection and categories, the cork investigation board with strings, deductions vs theories, contradictions, the final report and ending selection. Triggers - "evidence", "clue", "investigation board", "cork board", "strings", "deduction", "theory", "contradiction", "final report", "case file".
---

# Detective Game Systems (CASE №67)

## 1. Purpose
Make the player feel like a detective: collect evidence, connect it on a cork board, form
deductions (or wrong "theories"), expose contradictions, and file a final report that decides the ending.

## 2. When to use
- Adding/editing evidence, deductions, board behaviour, contradictions or the final report.
- Players get stuck, brute-force links, or solve without understanding.

## 3. Tasks it solves
- Evidence model: `{ id, category, titleKey, descKey, iconId, chapter, source, tags[] }` with
  categories `physical | document | photo | audio | testimony | personal | archive | secret | contradiction`.
- Board model: pins (evidence ids + positions), links `{a, b}` → matched against deduction recipes.
- Deductions: `{ id, requires: [evIdA, evIdB, ...], resultKey, effects }`; unmatched links stay as
  "theories" (allowed, saved, never rewarded).
- Contradictions: testimony vs evidence pair → new `contradiction` evidence, unlocks dialogue.
- Final report: fields chosen from known evidence/deductions → ending rule evaluation.

## 4. Step-by-step method
1. Define evidence in `src/content/chapters/chNN.ts`; text in locales; icon in `src/art/`.
2. Design deductions as small recipes (2–3 items). Map each to a story question.
3. Link rules: a link is a normalised unordered pair; a deduction fires when all its required
   pairs/items are connected in one connected component (or explicit pair set — choose and document).
4. Theory handling: wrong links stay visible (grey dashed string), with optional Hale inner-voice
   comment; no penalty except opportunity cost. Limit hints, never auto-solve.
5. Feedback: deduction confirmed → string turns red, short sting, notebook entry, effects applied.
6. Contradiction flow: in dialogue "present evidence" → if `contradicts` matches → create
   contradiction evidence + flag.
7. Final report UI: choose suspect, motive, key evidence, conclusion about Hale; evaluate with a
   pure function `selectEnding(report, state) → 'A'|'B'|'C'`.
8. Save board state (pins, links, theories) as plain data; deductions recomputed or stored as ids.

## 5. Quality rules
- Every deduction is solvable with evidence obtainable earlier in the same or previous chapters.
- No pixel hunting: interactables highlight when near; evidence always announced.
- Board works with touch (tap pin A, tap pin B) and mouse (drag string) and keyboard.
- Logic is pure and unit-tested; UI only renders state.
- Secret evidence must be optional and never required for the base ending.

## 6. Common mistakes
- Order-sensitive links (A→B works, B→A not).
- Firing deductions repeatedly when re-linking.
- Board positions in screen pixels → broken on resize; store normalised 0..1 coordinates.
- Ending logic scattered across dialogues instead of one function.
- Evidence ids referenced before they can be obtained.

## 7. Tools & tech
- `src/investigation/investigation.ts`, `src/ui/board.ts`, `src/content/chapters/ch8.ts`; UI in `src/ui/board.ts`
  (DOM pins + SVG strings), `src/content/chapters/`, `src/content/chapters/`.
- `scripts/check-content.ts` checks every `requires` id exists and chapter ordering is valid.
- vitest for link/deduction/ending logic; Playwright for board interaction.

## 8. How to verify
- Unit tests: link normalisation, deduction firing once, theory persistence, `selectEnding` table tests.
- Content check: all deductions reachable in chapter order.
- e2e: collect evidence → link on board → deduction confirmed → report → expected ending.
- Save/load mid-board: pins, links and theories identical.

## 9. Definition of done
- Evidence, deductions, contradictions and report defined as data, validated and bilingual.
- Logic tested, board usable by touch/mouse/keyboard, state persists, all 3 endings reachable.
