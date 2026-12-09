export type Outcome = 'correct' | 'wrong' | 'timeout'

export interface RunResult {
  groupId: number
  score: number
  correct: number
  wrong: number
  total: number
  outcomes: Outcome[]
  bestStreak: number
}
