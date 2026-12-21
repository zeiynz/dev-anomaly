#!/usr/bin/env bash
# Impact analysis: list the files that mention a symbol, file name or string.
# Usage: bash impact.sh <symbol|path|string> [dir]
# Output is file names and a count only, never the matched content.

set -u

readonly MAX_FILES=200
readonly MAX_WIDTH=120
readonly EXCLUDED_DIRS=(node_modules .git dist build venv)
readonly EXCLUDED_FILES='*.lock'

# Print the files under . that contain the literal string $1.
search_files() {
  local pattern="$1" dir
  local -a flags=()

  if command -v rg >/dev/null 2>&1; then
    for dir in "${EXCLUDED_DIRS[@]}"; do flags+=(--glob "!$dir"); done
    rg --files-with-matches --fixed-strings "${flags[@]}" \
      --glob "!$EXCLUDED_FILES" -- "$pattern" . 2>/dev/null
  else
    for dir in "${EXCLUDED_DIRS[@]}"; do flags+=(--exclude-dir="$dir"); done
    grep -rlF "${flags[@]}" --exclude="$EXCLUDED_FILES" -- "$pattern" . 2>/dev/null
  fi
}

# File names come from the repository, so treat them as untrusted text:
# keep printable ASCII only and cap the line width.
sanitize() {
  LC_ALL=C tr -cd '[:print:]\n' | cut -c1-"$MAX_WIDTH"
}

main() {
  if [ $# -lt 1 ] || [ -z "$1" ]; then
    echo "usage: impact.sh <symbol|path|string> [dir]" >&2
    exit 1
  fi

  local query="$1" dir="${2:-.}"
  cd -- "$dir" 2>/dev/null || { echo "bad dir: $dir" >&2; exit 1; }

  # Also search the bare name, so "src/auth.ts" finds code that imports "auth".
  local stem
  stem=$(basename -- "$query")
  stem="${stem%.*}"

  local matches
  matches=$(
    {
      search_files "$query"
      if [ -n "$stem" ] && [ "$stem" != "$query" ]; then
        search_files "$stem"
      fi
    } | sort -u
  )

  if [ -z "$matches" ]; then
    echo "no matching files"
    exit 0
  fi

  echo "== MATCHING FILES: $(printf '%s\n' "$matches" | wc -l | tr -d ' ') =="
  printf '%s\n' "$matches" | head -n "$MAX_FILES" | sanitize
}

main "$@"