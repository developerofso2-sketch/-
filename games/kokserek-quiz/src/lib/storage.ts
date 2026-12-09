// Versioned LocalStorage save (save-systems skill: plain data, version stamp, defensive load).
const KEY = 'kokserek-quiz'
const VERSION = 1

export type TimerSetting = 0 | 20 | 30 | 45 // 0 = off

export interface GroupResult {
  score: number
  correct: number
  total: number
  date: string
}

export interface SaveData {
  version: number
  settings: { sound: boolean; timer: TimerSetting }
  groups: Record<string, { best: GroupResult; last: GroupResult; plays: number }>
}

export const defaultSave = (): SaveData => ({
  version: VERSION,
  settings: { sound: true, timer: 30 },
  groups: {},
})

export function loadSave(): SaveData {
  try {
    const txt = localStorage.getItem(KEY)
    if (!txt) return defaultSave()
    const data = JSON.parse(txt) as Partial<SaveData>
    if (typeof data !== 'object' || data === null || data.version !== VERSION) return defaultSave()
    const d = defaultSave()
    const timer = data.settings?.timer
    return {
      version: VERSION,
      settings: {
        sound: typeof data.settings?.sound === 'boolean' ? data.settings.sound : d.settings.sound,
        timer: timer === 0 || timer === 20 || timer === 30 || timer === 45 ? timer : d.settings.timer,
      },
      groups: data.groups && typeof data.groups === 'object' ? data.groups : {},
    }
  } catch {
    return defaultSave()
  }
}

export function writeSave(data: SaveData) {
  try {
    localStorage.setItem(KEY, JSON.stringify(data))
  } catch {
    /* private mode / quota: game keeps working without persistence */
  }
}

/** Record a finished run; returns the new save and whether it is a new best. */
export function recordResult(data: SaveData, groupId: number, r: GroupResult): { save: SaveData; isBest: boolean } {
  const prev = data.groups[groupId]
  const isBest = !prev || r.score > prev.best.score
  const save: SaveData = {
    ...data,
    groups: {
      ...data.groups,
      [groupId]: { best: isBest ? r : prev.best, last: r, plays: (prev?.plays ?? 0) + 1 },
    },
  }
  return { save, isBest }
}
