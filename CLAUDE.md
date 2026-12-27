@AGENTS.md

## Claude Code notes

- The main session runs as the `orchestrator` agent from the `core-kit` plugin (see `.claude/settings.json`).
- Specialists live in `.claude/agents/`. Keep two to four.
- Close every substantive session with `core-kit:session-diarist`: a diary in `docs/diaries/` and updated PM notes.

## DevOps

**Build/test** — pnpm monorepo, Node ≥22. On this Mac `pnpm` is not on PATH: use `npx --yes pnpm@10.0.0 …`. Root `pnpm typecheck` fails (no root tsconfig — pre-existing gap); typecheck/test per package instead: `pnpm --filter @lyceora/taxonomy|@lyceora/agents|web test`. Full build: `pnpm -r build` (verified green on this machine).

**Deploy** — push to `main` on GitHub (`Andrea-C/lyceora`) → Vercel auto-builds and deploys `apps/web` (project linkage in gitignored `.vercel/project.json`). Database: Neon Postgres (eu-central-1). Production migrations: export `DATABASE_URL` (Neon URL) in that shell only, then `pnpm --filter @lyceora/db db:migrate`. Firebase/GCloud are NOT used by this project.

**Secrets** — all gitignored, never commit: `docs/setup-notes.md` (setup notes only, no values: never store a secret there), `apps/web/.env.local` and `packages/db/.env` (local dev: `DATABASE_URL` points at the localhost PGlite dev server from `db:dev`; keep it that way so `db:migrate` can't hit prod by accident). Production env vars (`DATABASE_URL`, `ANTHROPIC_API_KEY` and others) live in the Vercel dashboard, which does not show saved secret values; for a production migration, copy the connection string from the Neon console.
