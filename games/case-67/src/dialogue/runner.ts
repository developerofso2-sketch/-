// Dialogue runner: nodes of consecutive lines → choices. Conditions/effects, "once" choices,
// hidden choices (cond), revisiting topics, presenting evidence. Text key: dlg.<id>.<node>.<i>, choices .c<i>
import { dialogues, evidence } from '../content/registry'
import type { ChoiceDef, DialogueDef } from '../content/types'
import { t } from '../i18n/i18n'
import { apply, check, state } from '../narrative/state'
import { runSteps } from '../narrative/script'
import { ui } from '../ui/ui'

export function startNode(d: DialogueDef) {
  return d.start.find((s) => check(s.cond))?.node ?? null
}

export async function runDialogue(id: string, speakerActorId?: string) {
  const d = dialogues[id]
  if (!d) { console.warn('[dialogue] missing', id); return }
  let node: string | null = startNode(d)
  ui.dialogueOpen(true)
  try {
    while (node) {
      const n: (typeof d.nodes)[string] | undefined = d.nodes[node]
      if (!n) { console.warn('[dialogue] missing node', id, node); break }
      for (let i = 0; i < n.who.length; i++) {
        const k = `dlg.${id}.${node}.${i}`
        const seen = !!state.seen[k]
        state.seen[k] = true
        await ui.say(n.who[i], t(k), { seen, speakerActorId })
      }
      apply(n.effects)
      if (n.steps) { ui.dialogueOpen(false); await runSteps(n.steps); ui.dialogueOpen(true) }
      state.seen[`dlg.${id}.${node}`] = true
      if (n.choices?.length) {
        const opts = n.choices.map((c, i) => ({ c, i })).filter(({ c, i }) => check(c.cond) && !(c.once && state.seen[`dlg.${id}.${node}.c${i}`]))
        const canAsk = !!(d.asks || d.askDefault) && Object.keys(state.evidence).length > 0
        const shown = opts.map(({ c, i }) => ({ text: t(`dlg.${id}.${node}.c${i}`), kind: c.kind ?? 'say', seen: !!state.seen[`dlg.${id}.${node}.c${i}`] }))
        if (canAsk) shown.push({ text: t('ui.presentEvidence'), kind: 'present' as ChoiceDef['kind'] & string, seen: false })
        const pick = await ui.choose(shown)
        if (canAsk && pick === shown.length - 1) {
          const ev = await ui.pickEvidence()
          if (!ev) continue
          const target = d.asks?.[ev] ?? d.askDefault
          state.seen[`ask.${id}.${ev}`] = true
          if (target) { await runNodeOnce(d, target); }
          else await ui.say('hale', t('ui.noReaction', { name: t(`ev.${ev}.name`) }), {})
          // return to the node with choices
          continue
        }
        const { c, i } = opts[pick]
        state.seen[`dlg.${id}.${node}.c${i}`] = true
        apply(c.effects)
        node = c.next
      } else node = n.next ?? null
    }
  } finally {
    ui.dialogueOpen(false)
  }
  void evidence
}

/** Play a response node chain (used for evidence presentation) and come back */
async function runNodeOnce(d: DialogueDef, start: string) {
  let node: string | null = start
  let guard = 0
  while (node && guard++ < 20) {
    const n: DialogueDef['nodes'][string] | undefined = d.nodes[node]
    if (!n) break
    for (let i = 0; i < n.who.length; i++) {
      const k = `dlg.${d.id}.${node}.${i}`
      const seen = !!state.seen[k]
      state.seen[k] = true
      await ui.say(n.who[i], t(k), { seen })
    }
    apply(n.effects)
    if (n.steps) await runSteps(n.steps)
    if (n.choices?.length) break
    node = n.next ?? null
  }
}
