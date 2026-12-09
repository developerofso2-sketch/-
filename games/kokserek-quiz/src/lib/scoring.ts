export const BASE_POINTS = 100
export const MAX_SPEED_BONUS = 50
export const STREAK_STEP = 25
export const MAX_STREAK_BONUS = 100

export interface AnswerScore {
  base: number
  speed: number
  streak: number
  total: number
}

/**
 * Score one answer.
 * @param correct   was the answer correct
 * @param streak    streak length INCLUDING this answer (1 = first in a row)
 * @param remaining seconds left, or null when the timer is off
 * @param limit     timer length in seconds (ignored when remaining is null)
 */
export function scoreAnswer(correct: boolean, streak: number, remaining: number | null, limit: number): AnswerScore {
  if (!correct) return { base: 0, speed: 0, streak: 0, total: 0 }
  const speed = remaining === null || limit <= 0 ? 0 : Math.round((MAX_SPEED_BONUS * Math.max(0, remaining)) / limit)
  const streakBonus = Math.min(MAX_STREAK_BONUS, Math.max(0, streak - 1) * STREAK_STEP)
  return { base: BASE_POINTS, speed, streak: streakBonus, total: BASE_POINTS + speed + streakBonus }
}
