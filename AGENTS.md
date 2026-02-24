# AGENTS.md

## Cursor Cloud specific instructions

### Project overview

NUCLEUS is a French-language team collaboration visualization SPA built with React 18, Vite 6, TypeScript, MUI v6, and Sigma.js. It connects to Supabase for auth and data (no backend code in this repo).

### Local Supabase setup

A local Supabase instance is configured via `supabase/config.toml` and `supabase/migrations/`. To start it:

1. Ensure Docker is running (`sudo dockerd` if needed; `sudo chmod 666 /var/run/docker.sock` for permissions).
2. Run `supabase start` from the workspace root. This starts PostgreSQL, GoTrue (auth), PostgREST (API), Studio, and other services.
3. Credentials are printed by `supabase status`. The API URL is `http://127.0.0.1:54321` and the anon key is a fixed demo JWT.
4. Seed data (5 team members, 7 collaborations, roles, departments) is applied automatically from `supabase/seed.sql`.
5. Create a `.env` file with `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` from the `supabase status` output.

To create a test user for login: `curl -X POST http://127.0.0.1:54321/auth/v1/signup -H "apikey: <ANON_KEY>" -H "Content-Type: application/json" -d '{"email":"test@nucleus.local","password":"TestPassword1!"}'`

To stop: `supabase stop`. To reset DB: `supabase db reset`.

### Required environment variables

A `.env` file in the project root must contain:

- `VITE_SUPABASE_URL` — Supabase project URL (local: `http://127.0.0.1:54321`)
- `VITE_SUPABASE_ANON_KEY` — Supabase anonymous/public API key (from `supabase status`)

Without these, the app will crash at runtime (`src/lib/supabase.ts` throws if missing).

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
- The existing migrations in `supabase/migrations_backup/` don't match the current app schema (the app expects separate `roles` and `departments` tables with FK joins, not inline text columns). The corrected migration is in `supabase/migrations/20240101000000_init_schema.sql`.
- The database schema the app expects: `roles(id, name)`, `departments(id, name)`, `team_members(id, label, role_id FK, department_id FK, email, created_at)`, `collaborations(id, source FK, target FK, score, direction, timestamp)`.
- Docker in this environment requires `fuse-overlayfs` storage driver and `iptables-legacy`. See the system prompt for full Docker setup commands.
