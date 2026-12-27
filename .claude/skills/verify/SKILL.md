---
name: verify
description: "Use before committing any change to what Lyceora does (app, API, engine, taxonomy, database schema, translations), or when asked whether a change works in the running app. Not for changes to docs or tests alone."
---

# Verify a Lyceora change

Run everything from the repository root in Bash (Git Bash on Windows). It uses fake models, in-memory databases and its own ports (app 3100, database 5503). Never point it at the production `DATABASE_URL` or a real model key, and never run `db:migrate` or `evals` as part of it.

1. **Run all checks**, in the background, because it takes several minutes: `bash scripts/check.sh`. Pass: the last line is `CHECK PASSED` and the exit code is 0. It runs the unit tests, the type checks, a production build, and two browser journeys through that build. While you are still editing, `bash scripts/check.sh fast` skips the build and the browser.

2. **Exercise your change as a user would, then try to break it.** Do this even when step 1 passes: the two journeys in `apps/web/e2e/` only cover the main path. When step 1 has finished, write `apps/web/e2e/scratch.spec.ts` from the example below, replace its last part with your change, and run `pnpm --filter web test:e2e scratch`. Try what fits: empty or huge input, the same action twice, a reload halfway, the English pages (`/en`), a phone-sized window. Open the screenshot and look at it. Pass: every assertion holds and the screenshot looks right.

3. **Clean up.** If the scratch test protects something worth keeping, rename it and commit it; otherwise delete it. `git status --short` must show only your intended changes.

4. **Report** each command, its result and what you saw. Quote failures verbatim. If something could not run, say so and why; that is not a pass.

## Scratch test

```ts
import { randomUUID } from "node:crypto";
import { test, expect } from "@playwright/test";

test("scratch", async ({ page }) => {
  // A new parent account and child profile; the database is empty at the start of every run.
  await page.goto("/it");
  await page.getByRole("button", { name: "Crea account" }).click();
  await page.getByLabel("Nome").fill("Genitore");
  await page.getByLabel("Email").fill(`scratch-${randomUUID()}@lyceora.test`);
  await page.getByLabel("Password").fill("correct horse battery staple");
  await page.getByRole("button", { name: "Crea account", exact: true }).click();
  await page.waitForURL(/\/it\/app\/profiles$/);
  await page.getByLabel("Nome").fill("Marco");
  await page.getByTestId("profile-create").click();
  await page.waitForURL(/\/it\/app$/);

  // Replace from here with your change.
  await page.reload();
  await page.getByTestId("locale-switch").click();
  await page.waitForURL(/\/en\/app$/);
  await expect(page.getByTestId("choose-subject")).toBeVisible();
  await page.screenshot({ path: "test-results/scratch.png", fullPage: true });
});
```

To go deeper (diagnostic, session, lesson, teacher chat, parent and admin pages), copy the steps and test ids from `apps/web/e2e/recovery-path.spec.ts` and `impersonation.spec.ts`. The diagnostic goes straight to the next question; only a session shows feedback after an answer.

With fake models every exercise is "2^3" with the answer `8`, and the teacher always gives the same short reply.

## When it fails

| Message | Meaning |
|---|---|
| `http://localhost:3100/it is already used` or `EADDRINUSE` on 5503 | Another run is active or was killed. Find the process. Stop it only if you started it. |
| `net::ERR_NETWORK_IO_SUSPENDED` | The computer went to sleep. Run it again. |
| A failed browser step | Read `error-context.md` in `apps/web/test-results/`: it shows what was on the page. |

## Not covered

- Real model output: exercise quality, grading of open answers, the teacher's tone. `pnpm --filter @lyceora/agents evals` checks those with paid calls; ask the owner first.
- Neon and Vercel: production migrations, environment variables, function limits. Check the deployed site after a push.
- Upgrading existing data: every run migrates an empty database.
- Lint: `pnpm --filter web lint` already fails on `BadgeToast.tsx`. Check only that you add no new errors.
- Browsers other than Chromium, and whether the maths and the Italian are right.
