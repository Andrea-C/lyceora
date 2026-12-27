#!/usr/bin/env bash
# Checks the whole product with fake models and throwaway databases. The verify skill calls it.
#   bash scripts/check.sh        unit tests, types, production build, browser tests
#   bash scripts/check.sh fast   unit tests and types only
set -uo pipefail
cd "$(dirname "$0")/.."

# Nothing here may reach production or a paid model, whatever the calling shell exports.
# Fake models are switched on in apps/web/playwright.config.ts, not here: a unit test needs them off.
unset DATABASE_URL ANTHROPIC_API_KEY OPENAI_API_KEY GEMINI_API_KEY OPENROUTER_API_KEY LYCEORA_FAKE_MODELS

if command -v pnpm >/dev/null; then PNPM=(pnpm); else PNPM=(npx --yes pnpm@10.0.0); fi

failed=()
step() {
  local name=$1 start=$SECONDS result=PASS
  shift
  echo "=== $name: $*"
  "$@" || { result=FAIL; failed+=("$name"); }
  echo "=== $name: $result ($((SECONDS - start))s)"
}

before=$(git status --porcelain)

step unit "${PNPM[@]}" -r --no-bail test
step types "${PNPM[@]}" -r --no-bail exec tsc --noEmit
if [ "${1:-}" != fast ]; then
  step browser "${PNPM[@]}" --filter web test:e2e
  # Playwright stops its own app server (3100) and database (5503). Prove it.
  step ports-free node -e '
    const net = require("node:net");
    const busy = (port) => new Promise((done) => {
      const s = net.connect(port, "localhost");
      s.on("connect", () => { s.destroy(); done(true); }).on("error", () => done(false));
    });
    Promise.all([3100, 5503].map(async (p) => (await busy(p)) && p)).then((r) => {
      const left = r.filter(Boolean);
      if (left.length) { console.error("still listening:", left.join(", ")); process.exit(1); }
    });'
fi
step tree-unchanged test "$before" = "$(git status --porcelain)"

if [ ${#failed[@]} -gt 0 ]; then
  echo "CHECK FAILED: ${failed[*]}"
  exit 1
fi
echo "CHECK PASSED in ${SECONDS}s"
