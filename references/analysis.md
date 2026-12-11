# Understanding and analysis checklist

## Before touching code
* Goal: what outcome, for whom, how will we know it is done.
* Scope: what is explicitly out of scope.
* Existing behavior: how the system does this today, from code and not memory.
* Conventions: naming, folder layout, error handling style, test style, commit style.
* Environment: runtime and tool versions, env vars, services, feature flags.

## Reading a project fast
1. Manifests and lockfiles: stack, dependencies, scripts.
2. Entry points: main, server bootstrap, routes, CLI, workers, cron.
3. Data layer: schema, migrations, models, external services.
4. Boundaries: public APIs, events, queues, shared types, config.
5. Tests and CI: what is covered, what gates merges.
6. Follow one real request end to end through the code before designing.

## Impact analysis
* Find all usages: callers, importers, subclasses, config keys, docs, tests, scripts (`<SKILL_DIR>/scripts/impact.sh`).
* Check contracts: API shape, DB schema, events, file formats, env names, CLI flags.
* Check consumers outside the repo: clients, other services, data pipelines.
* Check data: migrations, backfills, nullability, existing rows, rollback.
* Check cross cutting concerns: auth, logging, caching, i18n, permissions, error paths.
* Classify risk: low (local, covered), medium (shared code), high (contract, data, auth, money, prod infra).

## Asking questions
Ask only if the answer changes the design materially, it is not discoverable, and a wrong guess is costly. Format: one question, your default assumption, what depends on it. Otherwise proceed and state the assumption in the report.
