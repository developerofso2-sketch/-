import raw from './questions.json'

/**
 * Questions are generated verbatim from «Сұрақтары_жауаптарымен.docx»
 * (tools: parse script, see README). Do not edit wording by hand.
 */
export interface Question {
  text: string
  options: [string, string, string]
  /** index into options: 0 = А, 1 = Ә, 2 = Б */
  correct: number
}

export interface Group {
  id: number
  name: string
  questions: Question[]
}

export const LETTERS = ['А', 'Ә', 'Б'] as const

export const GROUPS: Group[] = (raw as Question[][]).map((questions, i) => ({
  id: i + 1,
  name: `${i + 1}-топ`,
  questions,
}))
