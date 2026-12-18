import { defineConfig, type Plugin } from 'vite'

// One codebase, several launch targets. `mode` only selects the platform adapter
// (see src/platform/index.ts) and the HTML shell; game code and content are identical.
const platformHtml = (mode: string): Plugin => ({
  name: 'case67-platform-html',
  transformIndexHtml(html) {
    // Yandex Games serves its SDK from the game's own origin at /sdk.js (relative path inside the archive)
    return html.replace('<!--YANDEX_SDK-->', mode === 'yandex' ? '<script src="/sdk.js"></script>' : '')
  },
})

export default defineConfig(({ mode }) => ({
  base: './',
  plugins: [platformHtml(mode)],
  define: { __PLATFORM__: JSON.stringify(mode === 'yandex' || mode === 'android' ? mode : 'browser') },
  build: {
    outDir: mode === 'yandex' ? 'dist-yandex' : mode === 'android' ? 'dist-android' : mode === 'single' ? 'dist-single' : 'dist',
    // single-file build: one JS bundle so it can be inlined into one HTML (for HTML→APK converter apps)
    rollupOptions: mode === 'single' ? { output: { inlineDynamicImports: true } } : {},
    assetsInlineLimit: 0,
    target: 'es2020',
    chunkSizeWarningLimit: 1500,
  },
  test: { include: ['tests/unit/**/*.test.ts'], environment: 'node' },
}))
