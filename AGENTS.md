# AGENTS.md

## Cursor Cloud specific instructions

### Project overview

NUCLEUS is a French-language team collaboration visualization SPA built with React 18, Vite 6, TypeScript, MUI v6, and Sigma.js. It connects to a hosted Supabase backend for auth and data (no backend code in this repo).

### Required environment variables

A `.env` file in the project root must contain:

- `VITE_SUPABASE_URL` — Supabase project URL
- `VITE_SUPABASE_ANON_KEY` — Supabase anonymous/public API key

Without these, the app will crash at runtime (`src/lib/supabase.ts` throws if missing). For dev server startup without a real backend, placeholder values work (the login form renders but auth calls will fail).

### Available scripts (see `package.json`)

| Command | Purpose |
|---------|---------|
| `npm run dev` | Start Vite dev server (default: `http://localhost:5173/sociogram/`) |
| `npm run build` | TypeScript check + Vite production build |
| `npm run lint` | Run ESLint |
| `npm run preview` | Preview the production build |

### Key caveats

- The Vite base path is `/sociogram/`, so the dev server serves at `http://localhost:5173/sociogram/` (not root).
- There are no automated tests configured in this project (no test script, no test framework).
- Lint has 14 pre-existing errors and 3 warnings (all `@typescript-eslint/no-explicit-any`, `@typescript-eslint/no-unused-vars`, `react-hooks/exhaustive-deps`, and `react-refresh/only-export-components`).
- The `dist/` directory contains a pre-built production bundle committed to the repo.
- Build requires Supabase env vars to be set (pass as env vars or via `.env` file); without them the build embeds `undefined` and the app crashes at runtime.
