#!/usr/bin/env bash
# Auto detect and run lint, typecheck, tests, build. Usage: bash verify.sh [dir] [--skip-build]
# Runs every check (does not stop at first failure), prints a PASS/FAIL table, exits 1 if any failed.
cd "${1:-.}" 2>/dev/null || { echo "bad dir"; exit 1; }
SKIP_BUILD=0; for a in "$@"; do [ "$a" = "--skip-build" ] && SKIP_BUILD=1; done
has() { command -v "$1" >/dev/null 2>&1; }
RES=(); FAIL=0
run() { # name, command
  local n="$1"; shift
  echo; echo ">>> $n: $*"
  if timeout "${VERIFY_TIMEOUT:-900}" bash -c "$*" 2>&1 | tail -n "${VERIFY_TAIL:-40}"; [ "${PIPESTATUS[0]}" -eq 0 ]; then
    RES+=("PASS  $n")
  else RES+=("FAIL  $n"); FAIL=1; fi
}
npm_has() { node -e 'const s=(require("./package.json").scripts)||{};process.exit(s[process.argv[1]]?0:1)' "$1" 2>/dev/null; }

if [ -f package.json ] && has node; then
  pm=npm; [ -f pnpm-lock.yaml ] && pm=pnpm; [ -f yarn.lock ] && pm=yarn; [ -f bun.lockb ] && pm=bun
  [ -d node_modules ] || echo "note: node_modules missing, run $pm install first"
  for s in lint typecheck type-check; do npm_has $s && run "$s" "$pm run $s" ; done
  [ -f tsconfig.json ] && ! npm_has typecheck && ! npm_has type-check && has npx && run "tsc" "npx --no-install tsc --noEmit"
  npm_has test && run "test" "CI=1 $pm test"
  [ $SKIP_BUILD -eq 0 ] && npm_has build && run "build" "$pm run build"
fi
if [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ]; then
  has ruff && run "ruff" "ruff check ."
  has mypy && [ -f pyproject.toml -o -f mypy.ini ] && run "mypy" "mypy ."
  has pytest && run "pytest" "pytest -q"
fi
[ -f go.mod ] && has go && { run "go vet" "go vet ./..."; run "go test" "go test ./..."; [ $SKIP_BUILD -eq 0 ] && run "go build" "go build ./..."; }
[ -f Cargo.toml ] && has cargo && { run "cargo clippy" "cargo clippy -q"; run "cargo test" "cargo test -q"; }
[ -f Gemfile ] && has bundle && { [ -d spec ] && run "rspec" "bundle exec rspec"; }
[ -f composer.json ] && [ -x vendor/bin/phpunit ] && run "phpunit" "vendor/bin/phpunit"
[ -f pom.xml ] && has mvn && run "mvn test" "mvn -q test"
[ -f gradlew ] && run "gradle test" "./gradlew test -q"

echo; echo "===== VERIFY SUMMARY ====="
if [ ${#RES[@]} -eq 0 ]; then echo "no checks detected, verify manually and state how"; exit 2; fi
printf '%s\n' "${RES[@]}"
exit $FAIL
