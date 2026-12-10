import { defineConfig } from 'vite'

// One codebase, several launch targets. `mode` only selects the platform adapter
// (see src/platform/index.ts); game code and content are identical.
export default defineConfig(({ mode }) => ({
  base: './',
  define: { __PLATFORM__: JSON.stringify(mode === 'yandex' || mode === 'android' ? mode : 'browser') },
  build: {
    outDir: mode === 'yandex' ? 'dist-yandex' : mode === 'android' ? 'dist-android' : 'dist',
    assetsInlineLimit: 0,
    target: 'es2020',
    chunkSizeWarningLimit: 1500,
  },
  test: { include: ['tests/unit/**/*.test.ts'] },
}))
