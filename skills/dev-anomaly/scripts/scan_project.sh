#!/usr/bin/env bash
# Project recon: stack, layout, tests, CI and conventions at a glance.
# Usage: bash scan_project.sh [dir]
# Read only, no network, never runs project code. Output is metadata only.

# ls is used for display only and its output is sanitized, so SC2012 is safe to ignore.
# shellcheck disable=SC2012
set -u

readonly MAX_WIDTH=120
readonly MAX_LAYOUT_ROWS=60
readonly EXCLUDED_DIRS=(node_modules .git venv dist build)

# Files whose presence identifies the stack.
readonly MANIFESTS=(
  package.json pnpm-lock.yaml yarn.lock package-lock.json bun.lockb tsconfig.json
  pyproject.toml requirements.txt Pipfile poetry.lock setup.py
  go.mod Cargo.toml pom.xml build.gradle build.gradle.kts Gemfile composer.json
  mix.exs pubspec.yaml Package.swift
  Dockerfile docker-compose.yml docker-compose.yaml Makefile justfile
  next.config.js next.config.mjs vite.config.ts vite.config.js nuxt.config.ts
  prisma/schema.prisma alembic.ini manage.py terraform.tf serverless.yml vercel.json
)

section() { printf '\n== %s ==\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

# A hostile .git/config can execute programs. Disable the known hooks.
git() { command git -c core.fsmonitor=false -c log.showSignature=false "$@"; }

# File names are repository controlled text, so treat them as untrusted:
# keep printable ASCII only and cap the line width.
sanitize() { LC_ALL=C tr -cd '[:print:]\n' | cut -c1-"$MAX_WIDTH"; }

in_git_repo() { git rev-parse --is-inside-work-tree >/dev/null 2>&1; }

show_git() {
  section "GIT"
  if in_git_repo; then
    # Hash and date only: commit messages are third party text.
    git log -5 --format='%h %as' 2>/dev/null
  else
    echo "not a git repo"
  fi
}

show_stack() {
  section "STACK (manifests found)"
  local manifest
  for manifest in "${MANIFESTS[@]}"; do
    [ -e "$manifest" ] && echo "$manifest"
  done
}

show_npm_summary() {
  [ -f package.json ] && have node || return 0
  section "NPM SCRIPTS"
  node -e '
    try {
      const p = require("./package.json");
      console.log("scripts:", Object.keys(p.scripts || {}).length,
                  "dependencies:", Object.keys(p.dependencies || {}).length);
    } catch (e) { console.log("package.json: unreadable"); }'
}

show_layout() {
  section "LAYOUT (depth 2)"
  if in_git_repo; then
    git ls-files \
      | awk -F/ 'NF>1 {print $1"/"$2} NF==1 {print $1}' \
      | sort -u | head -n "$MAX_LAYOUT_ROWS" | sanitize
  else
    find . -maxdepth 2 -not -path '*/.*' -not -path '*/node_modules*' \
      | head -n "$MAX_LAYOUT_ROWS" | sanitize
  fi
}

show_size() {
  section "SIZE"
  in_git_repo || return 0
  echo "tracked files: $(git ls-files | wc -l | tr -d ' ')"
  git ls-files | sed -n 's/.*\.\([A-Za-z0-9]*\)$/\1/p' | sort | uniq -c | sort -rn | head -n 8
}

show_tests() {
  section "TESTS"
  find . -maxdepth 4 \
    \( -name '*test*' -o -name '*spec*' -o -name '__tests__' -o -name 'tests' \) \
    -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/venv/*' \
    2>/dev/null | head -n 10 | sanitize
}

show_ci() {
  section "CI"
  ls .github/workflows .gitlab-ci.yml .circleci azure-pipelines.yml Jenkinsfile \
    2>/dev/null | sanitize
}

show_conventions() {
  section "CONVENTIONS"
  ls README* CONTRIBUTING* ARCHITECTURE* docs AGENTS.md CLAUDE.md .editorconfig \
    .eslintrc* eslint.config.* .prettierrc* ruff.toml .flake8 .golangci.yml rustfmt.toml \
    2>/dev/null | sanitize
}

# Names only. Never print the contents of env files.
show_env_files() {
  section "ENV"
  ls .env* 2>/dev/null | sanitize | sed 's/$/  (do not print contents)/'
}

show_debt_signals() {
  section "DEBT SIGNALS"
  local marker='TODO|FIXME|HACK|XXX' dir
  local -a flags=()

  if have rg; then
    for dir in "${EXCLUDED_DIRS[@]}"; do flags+=(--glob "!$dir"); done
    rg -c "$marker" "${flags[@]}" --glob '!*.lock' . 2>/dev/null
  else
    for dir in "${EXCLUDED_DIRS[@]}"; do flags+=(--exclude-dir="$dir"); done
    grep -rIc -E "$marker" "${flags[@]}" . 2>/dev/null | grep -v ':0$'
  fi | sort -t: -k2 -rn | head -n 5 | sanitize
}

main() {
  local dir="${1:-.}"
  cd -- "$dir" 2>/dev/null || { echo "bad dir: $dir" >&2; exit 1; }

  show_git
  show_stack
  show_npm_summary
  show_layout
  show_size
  show_tests
  show_ci
  show_conventions
  show_env_files
  show_debt_signals
}

main "$@"