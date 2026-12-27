# PM notes: lyceora

<!-- status:start -->
| Field | Value |
|---|---|
| Health | green |
| Phase | Onboarded into the orchestration; goals and features still to discuss |
| Last session | 2026-12-27 |
| Next step | Owner decides whether to push the `verify` skill (a push deploys) |
| Blockers | none |
<!-- status:end -->

## To-dos
- **Todo | owner:** Delete or push the local-only branches `feature/m2` and `feature/m2.1` (2026-12-18)

- **Todo | agent:** Fix the lint error in `apps/web/src/components/BadgeToast.tsx` (setState inside an effect), then add lint to `scripts/check.sh` (2026-12-27)

## Needs human decision
- Push `main` with the `verify` skill? It changes no product code, but every push deploys to production (2026-12-27)

## Decisions (newest first)
- **2026-12-27 (agent):** Which server do the browser tests use? → the production build, not `next dev`: the dev server once answered 404 for routes that exist, on an unchanged checkout → `apps/web/playwright.config.ts`
- **2026-12-26 (owner):** Pilot a `verify` skill here before the other projects? → yes → `.claude/skills/verify/SKILL.md`, `docs/handoff-2026-12-26-verify-skill.md`
- **2026-12-26 (owner):** Rotate the Anthropic API key and the Neon password of role `neondb_owner`, both printed in a hub session transcript the same day? → yes, both rotated; the old key is deleted and the old password is rejected on all three stored URLs; production login and the AI teacher work → live values only in Vercel (`ANTHROPIC_API_KEY`, `DATABASE_URL`); old values removed from the git-ignored `docs/setup-notes.md`
- **2026-12-18 (owner):** Manage this repository from the Evridigit hub? → yes, level `full`, specialists: none → `C:/Software/claude-orchestrator/registry.toml`
