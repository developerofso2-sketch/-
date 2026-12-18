// Builds ONE self-contained HTML file (JS, CSS, fonts and icon inlined) for HTML→APK converter apps.
// Usage: npx vite build --mode single && node scripts/single-html.mjs
import { readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
const dir = 'dist-single'
let html = readFileSync(join(dir, 'index.html'), 'utf8')
const dataUri = (file, mime) => `data:${mime};base64,${readFileSync(join(dir, file)).toString('base64')}`
const mimeOf = (f) => (f.endsWith('.woff2') ? 'font/woff2' : f.endsWith('.ttf') ? 'font/ttf' : f.endsWith('.svg') ? 'image/svg+xml' : 'image/png')
// CSS with fonts as data URIs
html = html.replace(/<link rel="stylesheet"[^>]*href="\.\/(assets\/[^"]+\.css)"[^>]*>/g, (_, f) => {
  const css = readFileSync(join(dir, f), 'utf8').replace(/url\((?:\.\.\/|\.\/|\/)?(fonts\/[^)]+)\)/g, (_m, font) => `url(${dataUri(font, mimeOf(font))})`)
  return `<style>${css}</style>`
})
// JS bundle inline (module script must stay at the end of body so #app exists)
let js = ''
html = html.replace(/<script type="module" crossorigin src="\.\/(assets\/[^"]+\.js)"><\/script>/g, (_, f) => { js = readFileSync(join(dir, f), 'utf8'); return '' })
html = html.replace(/<link rel="modulepreload"[^>]*>/g, '')
html = html.replace('</body>', `<script type="module">${js.replace(/<\/script>/g, '<\\/script>')}</script>\n</body>`)
html = html.replace(/href="\.\/icon\.svg"/, `href="${dataUri('icon.svg', 'image/svg+xml')}"`)
if (/src="\.\/assets|href="\.\/assets/.test(html)) throw new Error('external asset reference left in HTML')
writeFileSync('case67.html', html)
console.log(`case67.html — ${(html.length / 1024 / 1024).toFixed(2)} MB, fully self-contained`)
