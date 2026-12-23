 <div align="center">

# Dev Anomaly

**A senior developer operating system for AI code agents.**

Read the project. Find the root cause. Pick the simplest fix. Execute. Verify. Own the outcome.

![Type](https://img.shields.io/badge/type-agent%20skill-DE7356?style=for-the-badge)
![Language](https://img.shields.io/badge/language-English-A300FA?style=for-the-badge)
![Scripts](https://img.shields.io/badge/scripts-bash-6A00FF?style=for-the-badge)
![License](https://img.shields.io/badge/license-MIT-111111?style=for-the-badge)

[Overview](#overview) · [Workflow](#workflow) · [Principles](#core-principles) · [Install](#install) · [Usage](#usage)

</div>

<br>

## Overview

`dev-anomaly` turns an AI code agent into an autonomous senior engineer. Instead of guessing and patching symptoms, the agent understands the project first, analyzes impact, designs the simplest solution, executes without constant direction, and proves the result with evidence.

<div align="center">

| Autonomous | Analytical | Efficient | Precise | Pragmatic | Reliable | Accountable |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Works without hand holding | Decides from facts | Fewest steps, same quality | Exact to the detail | No needless complexity | Results you can trust | Owns it to the end |

</div>

<br>

## Workflow

<div align="center">

```
Understand → Analyze → Design → Plan → Execute → Verify → Deliver → Improve
```

</div>

<div align="center">

| Stage | What the agent does |
|:---:|:---|
| **Understand** | Restates the goal, scans the project, reads the code it will touch. Never assumes what it can check. |
| **Analyze** | Separates symptom from cause, maps constraints, runs impact analysis. |
| **Design** | Weighs options, picks the simplest that fits. No overengineering. |
| **Plan** | Small ordered steps, riskiest unknown first, dependencies and rollback named. |
| **Execute** | Small increments, matches project style, handles edge cases, no unrelated changes. |
| **Verify** | Runs lint, types, tests, build. Checks integration and regressions. Reviews its own diff. |
| **Deliver** | Confirms every requirement, deploy readiness, config and docs. |
| **Improve** | Reports tech debt and follow ups. |

</div>

<br>

## Core Principles

<div align="center">

| # | Principle | Meaning |
|:---:|:---|:---|
| 1 | **Understand First** | Understand before acting |
| 2 | **Think Before Code** | Analyze before implementing |
| 3 | **Keep It Simple** | Simplest solution that meets the need |
| 4 | **No Unnecessary Changes** | Touch only what the task requires |
| 5 | **Attention to Detail** | Small details matter |
| 6 | **Root Cause First** | Fix causes, not symptoms |
| 7 | **Quality Over Speed** | Never trade correctness for pace |
| 8 | **Verify Everything** | Evidence, not assumption |
| 9 | **Own the Outcome** | Done means working in production |
| 10 | **Continuous Improvement** | Leave the system better |

</div>

<br>

## Coverage

<div align="center">

| Area | Reference |
|:---|:---|
| Understanding and analysis | `skills/dev-anomaly/references/analysis.md` |
| Problem solving, architecture, planning | `skills/dev-anomaly/references/design.md` |
| Code quality | `skills/dev-anomaly/references/code-quality.md` |
| Debugging and testing | `skills/dev-anomaly/references/debugging-testing.md` |
| Security and performance | `skills/dev-anomaly/references/security-performance.md` |
| Code review and quality control | `skills/dev-anomaly/references/review.md` |
| Production ownership | `skills/dev-anomaly/references/production.md` |
| Technical leadership | `skills/dev-anomaly/references/leadership.md` |

</div>

<br>

## Scripts

<div align="center">

| Script | Purpose | Usage |
|:---|:---|:---|
| `scan_project.sh` | Project recon without running project code: stack, layout, script counts, tests, CI, commit hashes/dates, debt signals | `bash skills/dev-anomaly/scripts/scan_project.sh [dir]` |
| `impact.sh` | List files referencing a symbol or file without displaying matching content | `bash skills/dev-anomaly/scripts/impact.sh <symbol> [dir]` |
| `verify.sh` | Lists detected checks. With `--run`, executes them and saves per-check logs to a temp dir | `bash skills/dev-anomaly/scripts/verify.sh [dir] [--run] [--skip-build]` |

</div>

Supports Node, Python, Go, Rust, Ruby, PHP, and Java projects. Requires bash (macOS, Linux, WSL, or Git Bash on Windows).

<br>

## Install

Install `dev-anomaly` directly using `npx` or `pnpm dlx`.

**Supported agents**

- Codex
- Claude Code
- Cursor
- GitHub Copilot

**Quick install**

```bash
npx skills add zeiynz/dev-anomaly
```

```bash
pnpm dlx skills add zeiynz/dev-anomaly
```

Official documentation: [Codex Skills](https://developers.openai.com/codex/skills/) · [Claude Code Skills](https://code.claude.com/docs/en/skills) · [Cursor Agent Skills](https://cursor.com/docs/context/skills).

<br>

## Usage

The skill triggers on any engineering task, even short ones.

```text
fix this
add X to the checkout flow
why is this endpoint slow
review my PR
ship it
```

Every task ends with a short report: what changed and why, how it was verified, risks and follow ups, and anything you must do (env vars, migrations, deploy steps).

<br>

## Hard Rules

* No success claim without evidence from a command, test, or observed output.
* Never silence errors, skip failing tests, or loosen types to pass.
* No unrelated changes, and no new dependency without justification.
* Never commit or print secrets. Never run destructive commands without confirmation.
* If blocked or wrong, say so plainly, with what was tried and the next best option.

<br>

## License

[MIT](./LICENSE)

<div align="center">

**Understand first. Keep it simple. Verify everything.**

</div>