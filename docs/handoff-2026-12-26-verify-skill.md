# Handoff 2026-12-26: a `verify` skill, from hub to lyceora

- **From:** hub orchestrator session. **To:** a session started in `C:/Software/Evridigit/lyceora`.
- **Status:** approved by the owner on 2026-12-26. Nothing is built yet. This is the pilot: the other projects follow if it works.

## 1. Goal
Any session in lyceora can prove by itself, unattended and at no model cost, that a change works in the running app. Done means `.claude/skills/verify/SKILL.md` exists, every command in it has been run as written, and it has been shown to catch a deliberately broken change.

## 2. Acceptance tests
No feature ID: this is tooling, not a product feature.

| What | Acceptance test |
|---|---|
| The skill runs clean | Follow the skill from top to bottom on an unchanged checkout → every step passes; the output is quoted in the diary |
| The skill catches a break | Break one user-visible behaviour on purpose, follow the skill → it fails and points at the break. Edit the break back → it passes |
| It is safe | The skill uses fake models and a throwaway database; no step reads a production `DATABASE_URL` or calls a paid model |
| It leaves nothing behind | After a run, `git status --short` shows only intended changes, and the servers it started are stopped |

## 3. State
Read from the repository at `21b2ea2`; nothing was run.
- Unit tests: Vitest in `apps/web` and in the packages `agents`, `db`, `engine` and `taxonomy`.
- Browser tests already exist: `apps/web/e2e/recovery-path.spec.ts` (signup, diagnostic, session, teacher chat, language switch, parent page) and `apps/web/e2e/impersonation.spec.ts` (admin). Script: `test:e2e` in `apps/web/package.json`.
- `apps/web/playwright.config.ts` starts the app on port 3100 with `LYCEORA_FAKE_MODELS=1` and a fresh in-memory database on port 5503, so it needs no API keys and does not touch the manual development database (port 5502).
- Outside CI the config reuses a server already listening on 3100. A stale one could give a false result.
- `AGENTS.md` lists the unit tests and the build, but not `test:e2e`. It says the root `pnpm typecheck` fails.
- There is no `verify` skill and no `scripts/check.sh`.

## 4. Read first, in this order
1. `C:/Software/claude-orchestrator/kit/templates/verify-skill.md`: the template and what makes a good one
2. `apps/web/playwright.config.ts` and `apps/web/e2e/`: what is already covered
3. `AGENTS.md`, "How to run and test" and "Cloud context"

## 5. Decisions (binding)
- Pilot the `verify` skill in lyceora before the other projects (owner, 2026-12-26)

## 6. Scope
- **In:** the skill; `scripts/check.sh` if it keeps the skill short; the "How to run and test" section of `AGENTS.md`; small fixes to the existing browser tests if they fail for reasons of their own.
- **Out:** product features, production, the generated kit block in `AGENTS.md`, `.claude/settings.json`.
- How to split fast and slow checks, and what to explore by hand in the browser, is the receiving session's call. Start by finding out whether the existing browser tests pass today.

## 7. Dependencies
- None. If the browser tests expose a product bug, report it; do not widen this work to fix it.

## 8. Rules
- A push to `main` deploys `apps/web` to Vercel. Commit when the acceptance tests pass, and ask the owner before pushing.
- `docs/setup-notes.md` (git-ignored) holds credentials in plain text. Do not open or print it; this work does not need it.

## 9. How to report back
- First copy this handoff to `docs/handoff-2026-12-26-verify-skill.md` in lyceora.
- In the diary: the output of each acceptance test, how long a full run takes, and the commit.
- Say what in the template was wrong, missing or not needed. The hub fixes the template before the other projects use it.
- Update `docs/_notes-for-project-manager.md` in lyceora. List open decisions under "Needs human decision".
- Do not edit the hub's design folder.
