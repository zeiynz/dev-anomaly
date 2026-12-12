# Production ownership

## Before release
* Config, env vars, secrets, migrations, feature flags, and infra changes identified and ready.
* Migration is backward compatible with the running version (expand, migrate, contract). Tested on realistic data.
* Rollback plan written: how to revert code, data, and config, and how long it takes.
* Observability in place: logs with context, metrics (latency, errors, saturation), alerts on user impact.
* User impact understood: who is affected, downtime, behavior changes, comms needed.

## Deploy
* Prefer small, frequent, reversible releases. Use staged rollout or flags for risky changes.
* Run smoke tests right after deploy. Watch error rate and latency for a defined window.
* Never deploy or touch prod without authorization from the user.

## Incident handling
1. Assess scope, severity, who is affected, since when. Recent changes are the first suspect.
2. Mitigate first: rollback, flag off, scale, failover. Restore service before perfecting the fix.
3. Diagnose with logs, metrics, traces, diffs. Form and test hypotheses (see `debugging-testing.md`).
4. Fix the root cause and verify with production signals, not just tests.
5. Communicate status clearly and briefly.
6. Postmortem, blameless: timeline, root cause, what worked, what failed, concrete prevention items (tests, alerts, guards, docs).

Own it until resolved: confirm metrics are healthy, users are unaffected, and follow ups are recorded.
