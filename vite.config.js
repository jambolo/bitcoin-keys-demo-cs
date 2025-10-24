import { defineConfig, transformWithOxc } from 'vite'
import react from '@vitejs/plugin-react'
import { nodePolyfills } from 'vite-plugin-node-polyfills'

// CoffeeScript compiles JSX to .js — pre-transform with OXC before Vite's
// built-in transform rejects JSX in .js files (Vite 8 / Rolldown default).
// See: https://github.com/vitejs/vite/discussions/21505
const jsxInJs = () => ({
  name: 'jsx-in-js',
  enforce: 'pre',
  async transform(code, id) {
    if (!id.match(/[/\\]src[/\\].*\.js(\?|$)/)) return null
    return transformWithOxc(code, id, { lang: 'jsx' })
  },
})

export default defineConfig({
  plugins: [
    jsxInJs(),
    nodePolyfills({
      // crypto, buffer, stream needed by Common.coffee (secp256k1, SHA-256, RIPEMD-160)
      include: ['crypto', 'buffer', 'stream'],
      globals: { Buffer: true, process: true },
    }),
    react(),
  ],
  publicDir: 'public',
})
