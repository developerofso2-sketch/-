---
name: narrative-design-and-dialogue
description: Use when writing or structuring story, characters and branching dialogue for CASE №67 - conditions, effects, ask-about-evidence, chapter beats, the three endings, RU/EN text. Triggers - "dialogue", "branching", "write scene", "character voice", "interrogation", "ask about evidence", "ending", "chapter outline", "plot", "localisation text".
---

# Narrative Design & Dialogue (CASE №67)

## 1. Purpose
Write a psychological noir story across 8 chapters in Greywood, 1978, delivered through data-driven
branching dialogue that reacts to evidence, flags and the player's deductions, ending in one of
three endings chosen by the final report.

## 2. When to use
- Writing a new dialogue tree, interrogation, or chapter outline.
- Adding "ask about evidence" topics, conditions or effects.
- Designing setups/payoffs for the mirror twist and Daniel Hale's arrival in the final chapter.

## 3. Tasks it solves
- Dialogue data: nodes with `speaker`, `textKey`, `choices[]`, `conditions`, `effects`,
  `askAbout: { [evidenceId]: nodeId }`, `fallbackAsk`.
- Conditions: `hasEvidence`, `flag`, `deduction`, `chapter`, `visited`, `not`, `all/any`.
- Effects: `setFlag`, `giveEvidence`, `addTestimony`, `unlockDeduction`, `startScript`, `relationship`.
- Character voice sheets, chapter beat sheets, ending conditions.

## 4. Step-by-step method
1. Beat sheet per chapter: question the chapter asks, clues introduced, lie/contradiction to expose,
   emotional turn, hook into the next chapter.
2. Plan the twist: Thomas Hale's own double-ring burn scar matches the killer's symbol. Seed it early
   (gloves he never removes, others glancing at his hand, burned-ring evidence) without stating it.
3. Write nodes in `src/content/chapters/<npc>.ts` — ids only; text in
   `src/locales/ru/chNN.json` and `en/...` with identical keys.
4. Interrogations: each key NPC has 2–4 evidence topics that unlock new info or catch a lie
   (contradiction → creates `contradiction` evidence). Provide a generic in-character fallback.
5. Branch budget: choices change tone/info, converge within 2–4 nodes; real consequences go to flags.
6. Endings: final report fields (suspect, motive, key evidence, Hale's own role) → evaluate rules
   → ending A/B/C. Each ending must be reachable and justified by evidence the player could hold.
7. Write RU first or EN first consistently, then translate meaning (not word-for-word); keep tone noir.
8. Run `npm run check:content` to validate ids, keys, unreachable nodes.

## 5. Quality rules
- Lines ≤ ~140 characters per text box; break long speeches into beats.
- Each NPC has a distinct voice (vocabulary, rhythm); Hale is terse, tired, introspective.
- No exposition dumps; information is earned via evidence and questions.
- Every clue needed for the "true" ending is obtainable without luck or pixel hunting.
- Never describe Hale's face in text either.
- 1978 setting: no anachronisms (no mobiles, no internet; payphones, film photos, cassette tapes).

## 6. Common mistakes
- Text inside TS files; RU/EN key mismatch.
- Conditions referencing evidence that cannot exist yet in that chapter.
- Dead-end nodes without exit choices.
- Twist that isn't fairly foreshadowed, or is given away in chapter 1.
- "Ask about" with no fallback → silent failure.

## 7. Tools & tech
- `src/content/chapters/`, `src/locales/{ru,en}/*.json`, dialogue runner in `src/game.ts + src/narrative/`.
- `scripts/check-content.ts` (references, keys, reachability).
- Installed `dialogue-systems` skill for generic runner patterns.

## 8. How to verify
- `npm run check:content` clean (no missing keys/ids, no orphan nodes).
- Unit tests for condition/effect evaluation and ending selection.
- Read-through: export a chapter's dialogue to plain text in both languages and read aloud.
- e2e: playthrough path reaches each ending.

## 9. Definition of done
- Tree is data-only, validated, bilingual, reachable, with fallbacks.
- Story beats and twist setups recorded; continuity checked (`narrative-continuity-qa`).
