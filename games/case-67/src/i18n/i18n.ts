// Localization: flat key→string maps per language, merged from src/locales/<lang>/*.json.
// Text never lives in game logic; missing keys show as ⟦key⟧ so QA can spot them.
export type Lang = 'ru' | 'en'
const modules = import.meta.glob('../locales/*/*.json', { eager: true, import: 'default' }) as Record<string, Record<string, string>>
const dicts: Record<Lang, Record<string, string>> = { ru: {}, en: {} }
for (const [path, data] of Object.entries(modules)) {
  const lang = path.split('/')[2] as Lang
  if (dicts[lang]) Object.assign(dicts[lang], data)
}
let lang: Lang = 'ru'
export const getLang = () => lang
export function setLang(l: Lang) {
  lang = dicts[l] ? l : 'ru'
  document.documentElement.lang = lang
}
export function has(key: string) { return key in dicts[lang] || key in dicts.ru }
export function t(key: string, params?: Record<string, string | number>): string {
  let s = dicts[lang][key] ?? dicts.ru[key]
  if (s === undefined) return `⟦${key}⟧`
  if (params) s = s.replace(/\{(\w+)\}/g, (_, k) => String(params[k] ?? ''))
  return s
}
/** Optional key: returns null instead of the missing marker */
export function tOpt(key: string, params?: Record<string, string | number>) { return has(key) ? t(key, params) : null }
export function allKeys(l: Lang) { return Object.keys(dicts[l]) }
export function detectLang(): Lang {
  const n = (navigator.language || 'ru').slice(0, 2)
  return n === 'ru' || n === 'uk' || n === 'be' || n === 'kk' ? 'ru' : 'en'
}
