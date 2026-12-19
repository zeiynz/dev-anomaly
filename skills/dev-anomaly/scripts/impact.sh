#!/usr/bin/env bash
# Impact analysis. Usage: bash impact.sh <symbol|path|string> [dir]
# Lists everywhere a symbol is referenced, grouped, with tests and non code mentions.
[ -z "$1" ] && { echo "usage: impact.sh <symbol|path> [dir]"; exit 1; }
q="$1"; cd "${2:-.}" || exit 1
base=$(basename "$q"); base="${base%.*}"
if command -v rg >/dev/null 2>&1; then
  S() { rg -l -F --glob '!node_modules' --glob '!.git' --glob '!dist' --glob '!build' --glob '!*.lock' -- "$1" . 2>/dev/null; }
else
  S() { grep -rlF --exclude-dir={node_modules,.git,dist,build,venv} --exclude='*.lock' -- "$1" . 2>/dev/null; }
fi
out=$( { S "$q"; [ -n "$base" ] && [ "$base" != "$q" ] && S "$base"; } | sort -u)
[ -z "$out" ] && { echo "no matching files"; exit 0; }
echo "== MATCHING FILES: $(printf '%s\n' "$out" | wc -l | tr -d ' ') =="
printf '%s\n' "$out"
exit 0
