# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Source language: CoffeeScript → JavaScript

The authoritative source lives in `cs/` as CoffeeScript with embedded JSX. The `src/` directory is build output and `/src/**/*.js` is gitignored. **Never edit files under `src/`** — edit the corresponding `.coffee` file in `cs/` and recompile.

JSX inside CoffeeScript: ES module `import` statements are wrapped in backticks (passthrough verbatim to JS) at the top of each file, and JSX appears bare inside method bodies. The compile step requires the `-b` (bare) flag so the output is not wrapped in a closure.

## Commands

```sh
pnpm install           # install deps (project uses pnpm; do not use npm/yarn)
pnpm run compile       # coffee -c -o src/ -b cs/   (must run before dev/build)
pnpm dev               # Vite dev server (same as pnpm start)
pnpm start             # alias for pnpm dev
pnpm run build         # Vite production build → dist/
pnpm preview           # preview production build locally
pnpm test              # vitest
```

Workflow: edit `cs/Foo.coffee` → `pnpm run compile` → dev server picks up the regenerated `src/Foo.js`. There is no watch task; recompile manually after each change.

## Architecture

Single-page React app. `cs/index.coffee` mounts `<App>` into `#root` via `createRoot`. `cs/App.coffee` holds a `pages` map (Private Key / Public Key / Address / Mini key) and renders the active page based on `state.demo`; `cs/TopBar.coffee` is the tab strip that calls `selectDemo`.

Each page is a class component that owns its full demo state and re-derives all dependent values inside `setState`. The pattern is uniform across `PrivateKeyPage`, `PublicKeyPage`, `AddressPage`, `MiniKeyPage`:

- A constructor seeds state from a freshly generated key.
- One `handleXxxChange` per editable field; each handler validates input, sets every state field to `null` on failure, or recomputes the entire downstream chain on success.
- Render composes `<Paper>` sections (Derivation / Encoding / Decoding / Validation), wiring `<ModifiableText>` inputs to those handlers.

`cs/ModifiableText.coffee` is the shared validating text input — keeps an internal `value` state, calls `props.onChange` on Enter or refresh-icon click, and switches `<TextField>` between normal and `error` variants based on `props.validator`. The width is set via MUI's `sx={{ width: '140ch' }}` prop (replaces the old `makeStyles` from MUI v4).

## Crypto core: cs/Common.coffee

All Bitcoin primitives live here and are pure functions over Node `Buffer`:

- **Constants**: key sizes, prefix bytes (`P2PKH_PREFIX=0x00`, `P2SH_PREFIX=0x05`, WIF prefix `0x80`), `MIN_PRIVATE_KEY`/`MAX_PRIVATE_KEY` (secp256k1 range), `BASE58_ALPHABET`.
- **Validators**: `base58IsValid`, `hexIsValid`, `checksumIsValid`, `hexIsValidPrivateKey`, `hexIsValidPublicKey`, `hexIsValidPubkeyHash`, `wifIsValid`, `addressIsValid`.
- **Encoders**: `encodedWif(key, compressed, prefix)`, `base58Address(pubKey, prefix)`, `base58EncodedAddress(hash, prefix)` — all return `[encoded, checksum]`.
- **Decoders**: `decodedWif(wif)` → `[valid, privKey, compressed, check, prefix]`; `decodedBase58Address(addr)` → `[valid, hash, prefix, check]`. The leading `valid` flag is the signal — callers destructure and bail on `false`.
- **Derivations**: `publicKey(privKey, compressed)` uses Node's `crypto.createECDH('secp256k1')`; `pubKeyHash(pubKey)` is RIPEMD-160(SHA-256(·)); `checksum` is the first 4 bytes of double-SHA-256.
- **Mini key** (`cs/MiniKeyPage.coffee` defines its own helpers): 30-char string starting with `S`, validity check is `SHA-256(miniKey + '?')[0] == 0`; the private key is `SHA-256(miniKey)`.

`Buffer` is used everywhere; `crypto` and `Base58` are imported as ES imports via backtick blocks (not `require()`).

## Vite 8 configuration: vite.config.js

Three plugins:

1. **`jsxInJs`** (custom, `enforce: 'pre'`) — Vite 8 / Rolldown rejects JSX syntax in `.js` files by default. This plugin pre-transforms every `src/*.js` file with `transformWithOxc(..., { lang: 'jsx' })` before the built-in OXC pass sees it. Required because CoffeeScript always outputs `.js`, never `.jsx`.

2. **`vite-plugin-node-polyfills`** — polyfills `crypto`, `Buffer`, `stream` for browser. Required by `Common.coffee` which calls `Crypto.createECDH('secp256k1')`, `Crypto.createHash('ripemd160')`, and `Crypto.randomFillSync()` — all Node-only APIs not available in Web Crypto.

3. **`@vitejs/plugin-react`** — React Fast Refresh and JSX runtime setup.

The `index.html` is at the project root (Vite convention). Static assets (`favicon.ico`, icons, `manifest.json`) remain in `public/`.
