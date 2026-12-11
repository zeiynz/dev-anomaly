#!/usr/bin/env bash
# Impact analysis. Usage: bash impact.sh <symbol|path|string> [dir]
# Lists everywhere a symbol is referenced, grouped, with tests and non code mentions.
[ -z "$1" ] && { echo "usage: impact.sh <symbol|path> [dir]"; exit 1; }
q="$1"; cd "${2:-.}" || exit 1
base=$(basename "$q"); base="${base%.*}"
if command -v rg >/dev/null 2>&1; then
  S() { rg -n --no-heading -F --glob '!node_modules' --glob '!.git' --glob '!dist' --glob '!build' --glob '!*.lock' -- "$1" . 2>/dev/null; }
else
  S() { grep -rInF --exclude-dir={node_modules,.git,dist,build,venv} --exclude='*.lock' -- "$1" . 2>/dev/null; }
fi
out=$( { S "$q"; [ -n "$base" ] && [ "$base" != "$q" ] && S "$base"; } | sort -u)
[ -z "$out" ] && { echo "no references to '$q' (check dynamic use, config, string building)"; exit 0; }
echo "== TOTAL: $(echo "$out" | wc -l | tr -d ' ') hits in $(echo "$out" | cut -d: -f1 | sort -u | wc -l | tr -d ' ') files =="
echo; echo "== BY DIRECTORY =="
echo "$out" | cut -d: -f1 | while IFS= read -r f; do dirname -- "$f"; done | sort | uniq -c | sort -rn | head -15
echo; echo "== TESTS =="
echo "$out" | cut -d: -f1 | grep -Ei 'test|spec|__tests__' | sort -u | head -15
echo; echo "== CONFIG, DOCS, INFRA =="
echo "$out" | cut -d: -f1 | grep -Ei '\.(md|ya?ml|json|toml|env|ini|tf|sql)$|Dockerfile|Makefile' | sort -u | head -15
echo; echo "== SAMPLE (first 25 hits) =="
echo "$out" | head -25
echo; echo "Next: check contracts (API, schema, events), external consumers, and dynamic references."
exit 0
