# PM notes: lyceora

<!-- status:start -->
| Field | Value |
|---|---|
| Health | green |
| Phase | Onboarded into the orchestration; goals and features still to discuss |
| Last session | 2026-12-26 |
| Next step | First orchestrated session |
| Blockers | none |
<!-- status:end -->

## To-dos
- **Todo | owner:** Delete or push the local-only branches `feature/m2` and `feature/m2.1` (2026-12-18)

## Decisions (newest first)
- **2026-12-26 (owner):** Rotate the Anthropic API key and the Neon password of role `neondb_owner`, both printed in a hub session transcript the same day? → yes, both rotated; the old key is deleted and the old password is rejected on all three stored URLs; production login and the AI teacher work → live values only in Vercel (`ANTHROPIC_API_KEY`, `DATABASE_URL`); old values removed from the git-ignored `docs/setup-notes.md`
- **2026-12-18 (owner):** Manage this repository from the Evridigit hub? → yes, level `full`, specialists: none → `C:/Software/claude-orchestrator/registry.toml`
