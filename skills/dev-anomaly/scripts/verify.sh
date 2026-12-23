#!/usr/bin/env bash
# verify.sh: detect lint, typecheck, test and build checks in a project and,
# with --run, execute them. Output is streamed to the terminal and saved to a
# per-check log file. Nothing is hidden from the caller.
#
# Usage: bash verify.sh [DIR] [--run] [--skip-build]
#   default       dry run: lists the checks that would run, executes nothing
#   --run         executes project code (package scripts, tests, builds).
#                 Run only after the user has approved execution.
#   --skip-build  skip build steps
#
# Environment:  VERIFY_TIMEOUT  per-check time limit in seconds (default 900)
# Exit codes:   0 all passed | 1 check failed or bad directory
#               2 no checks detected | 3 dry run | 64 bad flag

set -uo pipefail

readonly EXIT_FAIL=1
readonly EXIT_NO_CHECKS=2
readonly EXIT_DRY_RUN=3
readonly EXIT_BAD_FLAG=64
readonly TIMEOUT_STATUS=124
readonly KILL_GRACE=10

DIR=.
RUN=0
SKIP_BUILD=0
FAILED=0
PM=npm
LOG_DIR=""
CHECK_TIMEOUT="${VERIFY_TIMEOUT:-900}"
RESULTS=()

die() { echo "error: $*" >&2; exit "$EXIT_FAIL"; }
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
run_with_limit() {
  if have timeout; then
    timeout --kill-after="$KILL_GRACE" "$CHECK_TIMEOUT" "$@"
  else
    "$@"
  fi
}

# run_check <name> <command> [args...]
# The command is passed as an argument array, never as a string, so no shell
# parsing happens on it. Output goes to the terminal and to a log file.
run_check() {
  local name="$1" log status
  shift

  if (( ! RUN )); then
    printf 'would run [%s]: %s\n' "$name" "$*"
    RESULTS+=("PLAN  $name")
    return 0
  fi

  log="$LOG_DIR/$(tr -c 'A-Za-z0-9' '_' <<<"$name").log"
  printf '\n>>> [%s] %s\n' "$name" "$*"
  run_with_limit "$@" 2>&1 | tee "$log"
  status=${PIPESTATUS[0]}

  case "$status" in
    0)                RESULTS+=("PASS  $name  (log: $log)") ;;
    "$TIMEOUT_STATUS") RESULTS+=("FAIL  $name (timed out after ${CHECK_TIMEOUT}s, log: $log)"); FAILED=1 ;;
    *)                RESULTS+=("FAIL  $name (exit $status, log: $log)"); FAILED=1 ;;
  esac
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
  if   [[ -f bun.lockb || -f bun.lock ]]; then echo bun
  elif [[ -f yarn.lock ]];                then echo yarn
  elif [[ -f pnpm-lock.yaml ]];           then echo pnpm
  else                                         echo npm
  fi
}

check_node() {
  if [[ ! -f package.json ]] || ! have node; then return 0; fi

  PM=$(detect_package_manager)
  [[ -d node_modules ]] || echo "note: node_modules missing; run '$PM install' first"
  (( RUN )) || echo "package.json scripts: $(count_npm_scripts)"

  local s
  for s in lint typecheck type-check; do
    if npm_script_exists "$s"; then run_check "$s" "$PM" run "$s"; fi
  done

  if [[ -f tsconfig.json ]] && have npx \
     && ! npm_script_exists typecheck && ! npm_script_exists type-check; then
    run_check tsc npx --no-install tsc --noEmit
  fi

  if npm_script_exists test; then run_check test env CI=1 "$PM" run test; fi

  if (( ! SKIP_BUILD )) && npm_script_exists build; then
    run_check build "$PM" run build
  fi
}

# ---- Other ecosystems ------------------------------------------------------

check_python() {
  if [[ ! -f pyproject.toml && ! -f requirements.txt && ! -f setup.py ]]; then return 0; fi

  if have ruff; then run_check ruff ruff check .; fi
  if have mypy && [[ -f pyproject.toml || -f mypy.ini ]]; then run_check mypy mypy .; fi
  if have pytest; then run_check pytest pytest -q; fi
}

check_go() {
  if [[ ! -f go.mod ]] || ! have go; then return 0; fi

  run_check "go vet" go vet ./...
  run_check "go test" go test ./...
  if (( ! SKIP_BUILD )); then run_check "go build" go build ./...; fi
}

check_rust() {
  if [[ ! -f Cargo.toml ]] || ! have cargo; then return 0; fi

  run_check "cargo clippy" cargo clippy -q
  run_check "cargo test" cargo test -q
}

check_ruby() {
  if [[ -f Gemfile && -d spec ]] && have bundle; then
    run_check rspec bundle exec rspec
  fi
}

check_php() {
  if [[ -f composer.json && -x vendor/bin/phpunit ]]; then
    run_check phpunit vendor/bin/phpunit
  fi
}

check_java() {
  if [[ -f pom.xml ]] && have mvn; then run_check "mvn test" mvn -q test; fi
  if [[ -x ./gradlew ]]; then run_check "gradle test" ./gradlew test -q; fi
}

# ---- Report ----------------------------------------------------------------

print_summary() {
  echo; echo "===== VERIFY SUMMARY ====="

  if (( ${#RESULTS[@]} == 0 )); then
    echo "no checks detected; verify manually and state how"
    exit "$EXIT_NO_CHECKS"
  fi

  printf '%s\n' "${RESULTS[@]}"

  if (( ! RUN )); then
    echo "dry run: nothing executed. Re-run with --run after approval."
    exit "$EXIT_DRY_RUN"
  fi

  (( FAILED )) && exit "$EXIT_FAIL"
  exit 0
}

main() {
  parse_args "$@"

  [[ "$CHECK_TIMEOUT" =~ ^[0-9]+$ ]] || die "VERIFY_TIMEOUT must be an integer"
  cd -- "$DIR" 2>/dev/null || die "bad dir: $DIR"

  if (( RUN )); then
    LOG_DIR=$(mktemp -d "${TMPDIR:-/tmp}/verify.XXXXXX") || die "cannot create log dir"
    echo "WARNING: --run executes project code in $(pwd)."
    echo "Output is streamed below and saved under $LOG_DIR."
    have timeout || echo "note: 'timeout' not found; no time limit applied"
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