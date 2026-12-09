import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

// base './' so the built dist/ works from any static host or sub-folder
export default defineConfig({
  base: './',
  plugins: [react(), tailwindcss()],
})
