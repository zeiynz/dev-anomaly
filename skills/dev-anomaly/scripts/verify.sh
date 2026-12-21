#!/usr/bin/env bash
# Detect lint, typecheck, test and build commands, and optionally run them.
# Usage: bash verify.sh [dir] [--run] [--skip-build]
# Default is a dry run that only lists the checks. --run executes repository code.
# Exit codes: 0 all passed, 1 failure or bad dir, 2 nothing detected,
#             3 dry run, 64 bad flag.

set -u

readonly EXIT_NO_CHECKS=2
readonly EXIT_DRY_RUN=3
readonly EXIT_BAD_FLAG=64
readonly CHECK_TIMEOUT="${VERIFY_TIMEOUT:-900}"

DIR=.
RUN=0
SKIP_BUILD=0
FAILED=0
RESULTS=()

have() { command -v "$1" >/dev/null 2>&1; }

parse_args() {
  local arg
  for arg in "$@"; do
    case "$arg" in
      --run)        RUN=1 ;;
      --skip-build) SKIP_BUILD=1 ;;
      -*)           echo "unknown flag: $arg" >&2; exit "$EXIT_BAD_FLAG" ;;
      *)            DIR="$arg" ;;
    esac
  done
}

# Run a command under a time limit, or without one if `timeout` is missing.
with_timeout() {
  local seconds="$1"
  shift
  if have timeout; then timeout "$seconds" "$@"; else "$@"; fi
}

# run_check <name> <command>: record the check, and execute it only with --run.
# Command output is discarded so repository text never reaches the agent.
run_check() {
  local name="$1" command="$2" status=0

  if [ "$RUN" -eq 0 ]; then
    echo "would run [$name]: $command"
    RESULTS+=("PLAN  $name")
    return 0
  fi

  echo; echo ">>> $name"
  with_timeout "$CHECK_TIMEOUT" bash -c "$command" >/dev/null 2>&1 || status=$?
  if [ "$status" -eq 0 ]; then
    RESULTS+=("PASS  $name")
  else
    RESULTS+=("FAIL  $name (exit code $status)")
    FAILED=1
  fi
}

# ---- Node ------------------------------------------------------------------

npm_script_exists() {
  node -e 'const s = require("./package.json").scripts || {};
           process.exit(s[process.argv[1]] ? 0 : 1)' "$1" 2>/dev/null
}

count_npm_scripts() {
  node -e 'console.log(Object.keys(require("./package.json").scripts || {}).length)' 2>/dev/null
}

# Lockfile decides the package manager. Priority: bun, yarn, pnpm, npm.
detect_package_manager() {
  if   [ -f bun.lockb ] || [ -f bun.lock ]; then echo bun
  elif [ -f yarn.lock ];                    then echo yarn
  elif [ -f pnpm-lock.yaml ];               then echo pnpm
  else                                           echo npm
  fi
}

check_node() {
  [ -f package.json ] && have node || return 0

  local pm script
  pm=$(detect_package_manager)

  [ -d node_modules ] || echo "note: node_modules missing, run $pm install first"
  [ "$RUN" -eq 0 ] && echo "package.json scripts: $(count_npm_scripts)"

  for script in lint typecheck type-check; do
    npm_script_exists "$script" && run_check "$script" "$pm run $script"
  done

  if [ -f tsconfig.json ] && have npx \
     && ! npm_script_exists typecheck && ! npm_script_exists type-check; then
    run_check "tsc" "npx --no-install tsc --noEmit"
  fi

  npm_script_exists test && run_check "test" "CI=1 $pm run test"

  if [ "$SKIP_BUILD" -eq 0 ] && npm_script_exists build; then
    run_check "build" "$pm run build"
  fi
}

# ---- Other ecosystems ------------------------------------------------------

check_python() {
  [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ] || return 0

  have ruff && run_check "ruff" "ruff check ."
  if have mypy && { [ -f pyproject.toml ] || [ -f mypy.ini ]; }; then
    run_check "mypy" "mypy ."
  fi
  have pytest && run_check "pytest" "pytest -q"
}

check_go() {
  [ -f go.mod ] && have go || return 0

  run_check "go vet" "go vet ./..."
  run_check "go test" "go test ./..."
  [ "$SKIP_BUILD" -eq 0 ] && run_check "go build" "go build ./..."
}

check_rust() {
  [ -f Cargo.toml ] && have cargo || return 0

  run_check "cargo clippy" "cargo clippy -q"
  run_check "cargo test" "cargo test -q"
}

check_ruby() {
  [ -f Gemfile ] && have bundle && [ -d spec ] || return 0
  run_check "rspec" "bundle exec rspec"
}

check_php() {
  [ -f composer.json ] && [ -x vendor/bin/phpunit ] || return 0
  run_check "phpunit" "vendor/bin/phpunit"
}

check_java() {
  [ -f pom.xml ] && have mvn && run_check "mvn test" "mvn -q test"
  [ -f gradlew ] && run_check "gradle test" "./gradlew test -q"
}

# ---- Report ----------------------------------------------------------------

print_summary() {
  echo; echo "===== VERIFY SUMMARY ====="

  if [ "${#RESULTS[@]}" -eq 0 ]; then
    echo "no checks detected, verify manually and state how"
    exit "$EXIT_NO_CHECKS"
  fi

  printf '%s\n' "${RESULTS[@]}"

  if [ "$RUN" -eq 0 ]; then
    echo "dry run: nothing executed. Re-run with --run after approval."
    exit "$EXIT_DRY_RUN"
  fi
  exit "$FAILED"
}

main() {
  parse_args "$@"
  cd -- "$DIR" 2>/dev/null || { echo "bad dir: $DIR" >&2; exit 1; }

  if [ "$RUN" -eq 1 ] && ! have timeout; then
    echo "note: 'timeout' not found, no time limit applied"
  fi

  check_node
  check_python
  check_go
  check_rust
  check_ruby
  check_php
  check_java
  print_summary
}

main "$@"