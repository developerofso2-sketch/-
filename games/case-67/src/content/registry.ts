// Central content registry. Chapter modules register their data here; systems only read from it.
import type { ChapterDef, CharacterDef, ComparisonDef, DeductionDef, DialogueDef, EvidenceDef, QuestionDef, RoomDef } from './types'

export const rooms: Record<string, RoomDef> = {}
export const dialogues: Record<string, DialogueDef> = {}
export const evidence: Record<string, EvidenceDef> = {}
export const deductions: Record<string, DeductionDef> = {}
export const questions: Record<string, QuestionDef> = {}
export const comparisons: ComparisonDef[] = []
export const chapters: Record<number, ChapterDef> = {}
export const characterDefs: Record<string, CharacterDef> = {}

export interface ChapterContent {
  rooms?: RoomDef[]; dialogues?: DialogueDef[]; evidence?: EvidenceDef[]; deductions?: DeductionDef[]
  questions?: QuestionDef[]; comparisons?: ComparisonDef[]; chapter?: ChapterDef
}
export function register(c: ChapterContent) {
  const put = <T extends { id: string }>(map: Record<string, T>, list: T[] | undefined, what: string) => {
    for (const x of list ?? []) { if (map[x.id]) throw new Error(`Duplicate ${what}: ${x.id}`); map[x.id] = x }
  }
  put(rooms, c.rooms, 'room'); put(dialogues, c.dialogues, 'dialogue'); put(evidence, c.evidence, 'evidence')
  put(deductions, c.deductions, 'deduction'); put(questions, c.questions, 'question')
  comparisons.push(...(c.comparisons ?? []))
  if (c.chapter) chapters[c.chapter.n] = c.chapter
}
