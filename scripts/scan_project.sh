#!/usr/bin/env bash
# Project recon. Usage: bash scan_project.sh [dir]. Read only, fast, no network.
cd "${1:-.}" 2>/dev/null || { echo "bad dir"; exit 1; }
sec() { printf '\n== %s ==\n' "$1"; }
has() { command -v "$1" >/dev/null 2>&1; }
# A hostile .git/config can execute programs. Disable the known hooks for the commands used here.
git() { command git -c core.fsmonitor=false -c log.showSignature=false "$@"; }

sec "ROOT"; pwd
sec "GIT"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "branch: $(git branch --show-current 2>/dev/null)"
  # No "git status" (can run repo configured filters). No commit subjects (prompt injection).
  git log -5 --format='%h %as' 2>/dev/null
else echo "not a git repo"; fi

sec "STACK (manifests found)"
for f in package.json pnpm-lock.yaml yarn.lock package-lock.json bun.lockb tsconfig.json \
  pyproject.toml requirements.txt Pipfile poetry.lock setup.py go.mod Cargo.toml pom.xml \
  build.gradle build.gradle.kts Gemfile composer.json mix.exs pubspec.yaml Package.swift \
  Dockerfile docker-compose.yml docker-compose.yaml Makefile justfile \
  next.config.js next.config.mjs vite.config.ts vite.config.js nuxt.config.ts \
  prisma/schema.prisma alembic.ini manage.py terraform.tf serverless.yml vercel.json; do
  [ -e "$f" ] && echo "$f"
done

if [ -f package.json ] && has node; then
  sec "NPM SCRIPTS"
  node -e 'try{const p=require("./package.json");console.log("name:",p.name||"-","| type:",p.type||"cjs");console.log(JSON.stringify(p.scripts||{},null,1));console.log("deps:",Object.keys(p.dependencies||{}).slice(0,25).join(", "))}catch(e){console.log("unreadable package.json")}'
fi
[ -f Makefile ] && { sec "MAKE TARGETS"; grep -E '^[a-zA-Z0-9_.-]+:' Makefile | cut -d: -f1 | head -20 | tr '\n' ' '; echo; }

sec "LAYOUT (depth 2)"
if has git && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git ls-files | awk -F/ 'NF>1{print $1"/"$2} NF==1{print $1}' | sort -u | head -60
else
  find . -maxdepth 2 -not -path '*/.*' -not -path '*/node_modules*' | head -60
fi

sec "SIZE"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "tracked files: $(git ls-files | wc -l | tr -d ' ')"
  git ls-files | sed -n 's/.*\.\([A-Za-z0-9]*\)$/\1/p' | sort | uniq -c | sort -rn | head -8
fi

sec "TESTS"
find . -maxdepth 4 \( -name '*test*' -o -name '*spec*' -o -name '__tests__' -o -name 'tests' \) \
  -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/venv/*' 2>/dev/null | head -10
sec "CI"
ls .github/workflows .gitlab-ci.yml .circleci azure-pipelines.yml Jenkinsfile 2>/dev/null
sec "CONVENTIONS"
ls README* CONTRIBUTING* ARCHITECTURE* docs AGENTS.md CLAUDE.md .editorconfig .eslintrc* eslint.config.* \
  .prettierrc* ruff.toml .flake8 .golangci.yml rustfmt.toml 2>/dev/null
sec "ENV"
ls .env* 2>/dev/null | sed 's/$/  (do not print contents)/'
sec "DEBT SIGNALS"
if has rg; then rg -c 'TODO|FIXME|HACK|XXX' --glob '!node_modules' --glob '!*.lock' . 2>/dev/null | sort -t: -k2 -rn | head -5
else grep -rIc -E 'TODO|FIXME|HACK|XXX' --exclude-dir={node_modules,.git,venv,dist,build} . 2>/dev/null | grep -v ':0$' | sort -t: -k2 -rn | head -5; fi
exit 0
