// Packs dist-yandex/ into case67-yandex.zip with index.html at the archive root (Yandex Games requirement 1.22:
// no spaces or Cyrillic in file names; requirement 1.21: under 100 MB unpacked).
import { execSync } from 'node:child_process'
import { readdirSync, statSync, rmSync } from 'node:fs'
import { join } from 'node:path'
const dir = 'dist-yandex'
let total = 0
const walk = (d) => { for (const f of readdirSync(d)) { const p = join(d, f); const s = statSync(p); if (s.isDirectory()) walk(p); else { total += s.size; if (/[^\x21-\x7e]/.test(f)) throw new Error(`bad file name for Yandex: ${p}`) } } }
walk(dir)
if (total > 100 * 1024 * 1024) throw new Error('build exceeds 100 MB')
rmSync('case67-yandex.zip', { force: true })
execSync(`cd ${dir} && zip -qr ../case67-yandex.zip .`)
console.log(`case67-yandex.zip — ${(total / 1024).toFixed(0)} KB unpacked, index.html at root`)
