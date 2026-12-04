# Debugging and testing

## Debug loop
1. Reproduce reliably. Capture exact input, env, version, error text, stack trace, logs.
2. Make it small: minimal repro, bisect by commit (`git bisect`), by input, or by disabling components.
3. Form hypotheses ranked by likelihood and cost to test. Test one at a time with evidence (logging, debugger, assertions, queries).
4. Identify the root cause and the exact line or condition. Explain why it produces the symptom.
5. Fix the cause with the smallest change. Check for the same defect elsewhere (grep the pattern).
6. Add a regression test that fails before the fix and passes after.
7. Remove temporary instrumentation.

Rules: do not change code at random hoping it works. Do not fix what you cannot explain. If two fixes are tried without understanding, stop and re-read the evidence.

## Testing by risk
| Change risk | Minimum verification |
|---|---|
| Trivial (text, comment, style) | Lint or build passes |
| Local logic | Unit tests for new and edge paths, run related suite |
| Shared module or API | Unit and integration tests, check all callers |
| Data, auth, payments, infra | Full suite, migration dry run, rollback tested, manual end to end check |

* Test behavior, not implementation. Cover happy path, boundaries, failure modes.
* Tests must be deterministic. Fix flakiness, do not retry around it.
* Run the whole relevant suite before delivering, not only the new test.
* Regression check: compare behavior of adjacent features, public contracts, and performance where relevant.
* If something cannot be tested here (no env, no credentials), say so and give exact manual steps.
